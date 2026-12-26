-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_icones.lua
--[[ LBDH — Menu Q : vignettes nettes. GMod rend ses icônes de spawn en 64 px, floues dans une case de
     80 px et plus. On refait les nôtres en 128 px : rendu hors écran d'un ClientsideModel dans une cible de
     rendu (cadrage PositionSpawnIcon de GMod, éclairage neutre), capturé en PNG avec transparence et gardé
     dans data/lbdh_spawnmenu/icones/ sur le disque du joueur. Un rendu par image au plus, seulement pour les
     vignettes visibles, tant que le menu est ouvert. ]]--

local SM = LBDH_SpawnMenu
SM.Icones = SM.Icones or {}
local I = SM.Icones

local DOSSIER = "lbdh_spawnmenu/icones/"
local TAILLE = SM.Config.TailleIcone or 128

local cache = {}      -- modele -> IMaterial, ou false si le modèle n'existe pas
local enAttente = {}  -- modele -> true
local file_attente = {}
local rt, ent
local echecs = 0
I.Desactive = false

file.CreateDir(DOSSIER)

local function Chemin(mdl)
    return DOSSIER .. util.CRC(string.lower(mdl)) .. "_" .. TAILLE .. ".png"
end

local function Charger(mdl, chemin)
    local mat = Material("../data/" .. chemin, "smooth mips")
    if not mat or mat:IsError() then return nil end
    cache[mdl] = mat
    return mat
end

-- Matériau de la vignette, ou nil (en file d'attente : revenir plus tard). false = introuvable.
function I.Get(mdl)
    if not isstring(mdl) then return nil end
    local m = cache[mdl]
    if m ~= nil then return m or nil end
    local chemin = Chemin(mdl)
    if file.Exists(chemin, "DATA") then
        local mat = Charger(mdl, chemin)
        if mat then return mat end
        file.Delete(chemin) -- PNG illisible : on le refera
    end
    if I.Desactive then return nil end
    if not enAttente[mdl] then
        enAttente[mdl] = true
        file_attente[#file_attente + 1] = mdl
    end
    return nil
end

function I.Introuvable(mdl)
    return cache[mdl] == false
end

-- Oublie la vignette (menu contextuel « Refaire la vignette »).
function I.Oublier(mdl)
    cache[mdl] = nil
    local chemin = Chemin(mdl)
    if file.Exists(chemin, "DATA") then file.Delete(chemin) end
end

function I.EnAttente()
    return #file_attente
end

local LUMIERES = {
    [BOX_TOP] = { 1.15, 1.12, 1.05 },
    [BOX_BOTTOM] = { 0.35, 0.35, 0.38 },
    [BOX_FRONT] = { 0.95, 0.93, 0.9 },
    [BOX_BACK] = { 0.55, 0.55, 0.6 },
    [BOX_LEFT] = { 0.8, 0.8, 0.82 },
    [BOX_RIGHT] = { 0.7, 0.7, 0.75 },
}

local function Rendre(mdl)
    -- Pas util.IsValidModel : côté client il répond faux pour tout modèle que le serveur n'a pas précaché
    -- (la plupart des props du catalogue). Le fichier monté suffit pour un ClientsideModel.
    if not file.Exists(mdl, "GAME") then
        cache[mdl] = false
        return
    end

    if not IsValid(ent) then
        ent = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(ent) then cache[mdl] = false return end
        ent:SetNoDraw(true)
    else
        ent:SetModel(mdl)
    end
    if string.lower(ent:GetModel() or "") ~= string.lower(mdl) then
        cache[mdl] = false
        return
    end
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(angle_zero)
    ent:SetupBones()

    local ok, vue = pcall(PositionSpawnIcon, ent, Vector(0, 0, 0), false)
    if not ok or not istable(vue) then
        cache[mdl] = false
        return
    end

    rt = rt or GetRenderTargetEx("lbdh_sm_icone_" .. TAILLE, TAILLE, TAILLE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
        bit.bor(TEXTUREFLAGS_CLAMPS, TEXTUREFLAGS_CLAMPT, TEXTUREFLAGS_EIGHTBITALPHA), 0, IMAGE_FORMAT_RGBA8888)

    render.PushRenderTarget(rt)
    render.Clear(0, 0, 0, 0, true, true)
    cam.Start3D(vue.origin, vue.angles, vue.fov, 0, 0, TAILLE, TAILLE, vue.znear or 1, vue.zfar or 4096)
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(ent:GetPos())
        render.ResetModelLighting(0.6, 0.6, 0.6)
        for face, c in pairs(LUMIERES) do render.SetModelLighting(face, c[1], c[2], c[3]) end
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        pcall(ent.DrawModel, ent)
        render.SuppressEngineLighting(false)
    cam.End3D()
    local png = render.Capture({ format = "png", alpha = true, x = 0, y = 0, w = TAILLE, h = TAILLE })
    render.PopRenderTarget()

    if not isstring(png) or #png < 100 then
        -- Capture vide : contexte de rendu refusé plutôt que modèle en cause. Après quelques échecs on
        -- renonce pour la partie (les tuiles gardent l'icône GMod).
        echecs = echecs + 1
        if echecs >= 5 then
            I.Desactive = true
            MsgN("[lbdh_spawnmenu] vignettes 128 px coupées : la capture ne rend rien.")
        end
        return
    end
    echecs = 0
    local chemin = Chemin(mdl)
    file.Write(chemin, png)
    if not Charger(mdl, chemin) then cache[mdl] = false end
end

-- Un rendu par image, seulement quand le menu est ouvert (les demandes viennent des vignettes visibles).
hook.Add("PostRender", "lbdh_spawnmenu_icones", function()
    if #file_attente == 0 or I.Desactive then return end
    if not (SM.Menu and SM.Menu.EstOuvert and SM.Menu.EstOuvert()) then return end
    for _ = 1, SM.Config.RendusParImage or 1 do
        local mdl = table.remove(file_attente, 1)
        if not mdl then break end
        enAttente[mdl] = nil
        if cache[mdl] == nil then
            local ok, err = pcall(Rendre, mdl)
            if not ok then
                cache[mdl] = false
                MsgN("[lbdh_spawnmenu] vignette ratée : " .. tostring(mdl) .. " : " .. tostring(err))
            end
        end
    end
end)

-- Vide la file (fermeture du menu ou changement de page : inutile de rendre ce qui n'est plus affiché).
function I.ViderFile()
    for _, mdl in ipairs(file_attente) do enAttente[mdl] = nil end
    file_attente = {}
end

