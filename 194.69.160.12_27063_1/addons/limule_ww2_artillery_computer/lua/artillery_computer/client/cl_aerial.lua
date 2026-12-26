-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_aerial.lua
--[[ Calculateur d'Artillerie — vue aérienne (fond de la grille tactique).

     Une caméra orthogonale placée au-dessus du monde rend UNE fois la zone
     autour de la pièce dans une texture (16 ms sur rp_coutances_remaster) :
     aucun calibrage, n'importe quelle map. Hors du monde, le moteur dessine
     toute la map sans tri de visibilité, et le plafond de ciel n'a pas de
     face tournée vers le haut : on voit le sol.

     Seul le décor est rendu. Toute entité qui ne vient pas de la map (joueurs,
     armes, véhicules, pièces, constructions posées) est masquée le temps de la
     prise de vue : la carte ne doit pas servir de renseignement.

     Pièges constatés en jeu le 18/09 :
       · l'alpha écrit par RenderView est inutilisable (0 par endroits) : une
         texture RGBA dessinée ensuite était transparente → texture RGB888 ;
       · la texture est plus grande que l'écran → profondeur séparée ;
       · prise de vue dans PostRender, comme la texture des traits. ]]

ArtilleryComputer = ArtilleryComputer or {}
local Aerial = ArtilleryComputer.Aerial or {}
ArtilleryComputer.Aerial = Aerial

local SIZE = 2048
local CLAMP_ST = 0x4 + 0x8 -- TEXTUREFLAGS_CLAMPS + CLAMPT (constantes absentes du Lua)
local SNAP = 512           -- zones arrondies : deux ouvertures voisines partagent la prise

local rt
local shot      -- { key, min, max, ms } : dernière prise réussie
local pending   -- clé de la prise programmée
local failure   -- message de la dernière erreur
local materials = {}

local function target()
    rt = rt or GetRenderTargetEx("artillery_computer_aerial_" .. SIZE, SIZE, SIZE,
        RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, CLAMP_ST, 0, IMAGE_FORMAT_RGB888)
    return rt
end

-- Styles : couleurs relevées (l'éclairage des maps WW2 est sombre vu d'en
-- haut), ou photo de reconnaissance en noir et blanc. g_colourmodify lit la
-- texture par les coordonnées des sommets : quads et polygones restent exacts.
-- (Une teinte sépia par add/mul ne prend pas : la désaturation passe après.)
local function colourModify(name, params)
    local data = {
        ["$fbtexture"] = target():GetName(), ["$ignorez"] = 1,
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    }
    for k, v in pairs(params) do data["$pp_colour_" .. k] = v end
    return CreateMaterial(name, "g_colourmodify", data)
end

local STYLES = {
    couleur = function(name)
        return colourModify(name, { brightness = 0.06, contrast = 1.2, colour = 1.2 })
    end,
    reco = function(name)
        return colourModify(name, { colour = 0, contrast = 1.25, brightness = 0.04 })
    end,
}

function Aerial.Styles()
    return { "couleur", "reco" }
end

-- CreateMaterial rend le matériau déjà créé sous ce nom pendant la session :
-- changer un réglage de style => monter MAT_REV, sinon le rechargement à chaud
-- garde l'ancien rendu.
local MAT_REV = 2

function Aerial.Material(style)
    if not STYLES[style] then style = "couleur" end
    materials[style] = materials[style] or STYLES[style](("ArtilleryComputer_Aerial_%s_%d"):format(style, MAT_REV))
    return materials[style]
end

-- Zone carrée autour d'un point, rognée aux bornes du monde, arrondie à SNAP.
function Aerial.Region(center, half)
    local wmin, wmax = game.GetWorld():GetModelBounds()
    local function snapDown(v) return math.floor(v / SNAP) * SNAP end
    local function snapUp(v) return math.ceil(v / SNAP) * SNAP end
    local minX = snapDown(math.max(center.x - half, wmin.x))
    local maxX = snapUp(math.min(center.x + half, wmax.x))
    local minY = snapDown(math.max(center.y - half, wmin.y))
    local maxY = snapUp(math.min(center.y + half, wmax.y))
    if maxX <= minX or maxY <= minY then return nil end
    -- Carré : la texture l'est, un pixel reste carré dans le monde.
    local side = math.max(maxX - minX, maxY - minY)
    local cx, cy = (minX + maxX) * 0.5, (minY + maxY) * 0.5
    return Vector(cx - side * 0.5, cy - side * 0.5, 0), Vector(cx + side * 0.5, cy + side * 0.5, 0)
end

local function keyOf(min, max)
    return string.format("%s:%d:%d:%d:%d", game.GetMap(), min.x, min.y, max.x, max.y)
end

-- Masque tout ce qui n'est pas du décor de la map ; renvoie de quoi rétablir.
local function hideForeign()
    local hidden = {}
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and not ent:IsWorld() and not ent:CreatedByMap() and not ent:GetNoDraw() then
            ent:SetNoDraw(true)
            hidden[#hidden + 1] = ent
        end
    end
    return hidden
end

local function restore(hidden)
    for _, ent in ipairs(hidden) do
        if IsValid(ent) then ent:SetNoDraw(false) end
    end
end

-- Hauteur de la caméra : juste au-dessus du plafond de ciel à la verticale du
-- centre (une salle de ciel 3D posée plus haut reste derrière la caméra), à
-- défaut au-dessus du monde entier.
local function cameraHeight(center)
    local wmin, wmax = game.GetWorld():GetModelBounds()
    local top = wmax.z + 64
    local tr = util.TraceLine({
        start = Vector(center.x, center.y, center.z + 16),
        endpos = Vector(center.x, center.y, top),
        mask = MASK_SOLID_BRUSHONLY,
    })
    local z = (tr.HitSky and tr.HitPos.z + 2) or top
    return z, z - wmin.z + 256
end

local capturing = false
hook.Add("PreDrawSkyBox", "ArtilleryComputer.Aerial", function()
    if capturing then return true end
end)
hook.Add("SetupWorldFog", "ArtilleryComputer.Aerial", function()
    if capturing then
        render.FogMode(MATERIAL_FOG_NONE)
        return true
    end
end)

local function capture(min, max, key, gunPos)
    local center = Vector((min.x + max.x) * 0.5, (min.y + max.y) * 0.5, gunPos and gunPos.z or 0)
    local half = (max.x - min.x) * 0.5
    local z, zfar = cameraHeight(gunPos or center)
    local hidden = hideForeign()
    local t0 = SysTime()

    render.PushRenderTarget(target())
    render.Clear(0, 0, 0, 255, true, true)
    capturing = true
    local ok, err = pcall(render.RenderView, {
        -- Pitch 90 : on regarde vers le bas ; lacet 90 : haut de l'image = +Y
        -- (nord de la grille), droite = +X, comme WorldToScreen.
        origin = Vector(center.x, center.y, z), angles = Angle(90, 90, 0),
        x = 0, y = 0, w = SIZE, h = SIZE, aspect = 1,
        ortho = { left = -half, right = half, top = -half, bottom = half },
        znear = 1, zfar = zfar,
        drawhud = false, drawviewmodel = false, drawmonitors = false,
        dopostprocess = false, bloomtone = false,
    })
    capturing = false
    render.PopRenderTarget()
    restore(hidden)

    if ok then
        shot = { key = key, min = min, max = max, ms = (SysTime() - t0) * 1000 }
        failure = nil
    else
        failure = tostring(err)
    end
end

-- Image prête pour la zone, ou nil (la prise part à la prochaine image).
function Aerial.Get(center, half, gunPos)
    local min, max = Aerial.Region(center, half)
    if not min then return nil end
    local key = keyOf(min, max)
    if shot and shot.key == key then return shot end
    if pending ~= key and not failure then
        pending = key
        hook.Add("PostRender", "ArtilleryComputer.Aerial", function()
            hook.Remove("PostRender", "ArtilleryComputer.Aerial")
            pending = nil
            capture(min, max, key, gunPos)
        end)
    end
    return nil
end

function Aerial.Status()
    if failure then return "erreur : " .. failure end
    if pending then return "prise programmée" end
    if shot then
        return string.format("prête (%.0f ms, %d × %d unités)", shot.ms, shot.max.x - shot.min.x, shot.max.y - shot.min.y)
    end
    return "pas encore prise"
end

-- Préférence du joueur, gardée d'une session à l'autre.
local cvar = CreateClientConVar("artillery_computer_aerial", "1", true, false,
    "Vue aérienne de la map sous la grille tactique du calculateur d'artillerie (0/1)")

function Aerial.Enabled()
    local cfg = ArtilleryComputer.Config and ArtilleryComputer.Config.UI or {}
    return cfg.Aerial ~= false and cvar:GetBool()
end

function Aerial.SetEnabled(on)
    RunConsoleCommand("artillery_computer_aerial", on and "1" or "0")
end

