-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/client/20_rendu.lua
--[[ Dessin des icônes. Le modèle est rendu dans une texture de 256 px sur un fond à la teinte de sa catégorie, réduit à
     128 px (lissé), puis gardé en PNG dans data/lbdh_icones/<classe>/ : la fois suivante, l'icône est relue telle
     quelle. Sans modèle, un glyphe Phosphor prend sa place.
     Chaque icône est un matériau « !lbdhico_<classe> » : son image peut changer après coup (modèle relevé par le
     serveur, config) sans toucher au menu Q. Les rendus attendent dans une file, traitée dans PostRender. ]]--

local I = Icones

local SIZE, BIG = 128, 256
local DIR = "lbdh_icones"
local STYLE = 1          -- à monter quand le dessin change : les PNG en cache sont refaits
local BUDGET = 0.008     -- secondes de rendu par image au plus (au moins une icône par image)
local STEP = 2           -- pas de lecture des pixels pour cadrer

-- Cadre visé, en fractions de l'icône : centré, un peu haut ; le bas reste au nom écrit par le menu Q.
local BOX_W, BOX_H, BOX_Y = 0.84, 0.70, 0.42

I.Mats = I.Mats or {}    -- classe -> { kind, class, mat, name, hash, job, queued }
I.Queue = I.Queue or {}

local FLAGS = bit.bor(4, 8, 256, 512)  -- clamp S/T, sans mipmaps ni LOD
local function target(name, size, depth)
    return GetRenderTargetEx(name, size, size, RT_SIZE_LITERAL, depth, FLAGS, 0, IMAGE_FORMAT_RGBA8888)
end
local rtBig = target("lbdh_icones_big", BIG, MATERIAL_RT_DEPTH_SEPARATE)
local rtSmall = target("lbdh_icones_small", SIZE, MATERIAL_RT_DEPTH_NONE)
local rtWait = target("lbdh_icones_wait", 16, MATERIAL_RT_DEPTH_NONE)
local matBig = CreateMaterial("lbdh_icones_bigmat", "UnlitGeneric",
    { ["$basetexture"] = rtBig:GetName(), ["$ignorez"] = 1, ["$vertexcolor"] = 1 })
local matWhite = Material("models/debug/debugwhite")

function I.Salt()
    return cookie.GetNumber("lbdh_icones_sel", 0)
end

-- === Matériaux et cache ======================================================================

local function loadPng(path)
    for _, prefix in ipairs({ "data/", "../data/" }) do
        local m = Material(prefix .. path, "smooth mips")
        if m and not m:IsError() then return m:GetTexture("$basetexture") end
    end
end

local function job(kind, class)
    local info = I.Info(kind, class)
    local j = { kind = kind, class = class, name = info.name, hue = I.Hue(info.cat), recipe = I.Recipe(kind, class) }
    j.glyph = I.Glyph(kind, class, info)
    local parts = {}
    for _, p in ipairs(j.recipe and j.recipe.parts or {}) do
        parts[#parts + 1] = string.format("%s@%.1f,%.1f,%.1f:%s:%s:%s", p.m, p.p.x, p.p.y, p.p.z,
            tostring(p.seq or ""), tostring(p.skin or ""), tostring(p.bg or ""))
    end
    j.hash = util.CRC(table.concat({ STYLE, I.Salt(), kind, j.recipe and j.recipe.view or "", j.glyph, j.hue,
        table.concat(parts, "|") }, "#"))
    return j
end

-- Recalcule ce qu'il faut dessiner ; relit le PNG en cache s'il existe, sinon met l'icône dans la file.
function I.Update(e)
    local j = job(e.kind, e.class)
    if e.hash == j.hash then return end
    e.hash, e.job, e.failed = j.hash, j, nil
    local path = DIR .. "/" .. e.class .. "/" .. j.hash .. ".png"
    if file.Exists(path, "DATA") then
        local tex = loadPng(path)
        if tex then
            e.mat:SetTexture("$basetexture", tex)
            return
        end
    end
    if not e.queued then
        e.queued = true
        I.Queue[#I.Queue + 1] = e
    end
end

-- Nom (« !lbdhico_<classe> ») et matériau de l'icône d'une classe, créés au premier appel.
function I.Material(kind, class)
    local e = I.Mats[class]
    if not e then
        local name = "lbdhico_" .. class
        local mat = CreateMaterial(name, "UnlitGeneric",
            { ["$basetexture"] = rtWait:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        e = { kind = kind, class = class, mat = mat, name = "!" .. name }
        I.Mats[class] = e
        I.Update(e)
    end
    return e.name, e.mat
end

-- === État du rendu : tout ce qui est ouvert est refermé, même si un dessin plante ============

local open = { rt = 0, cam = nil, filter = false }

local function pushRT(rt) render.PushRenderTarget(rt) open.rt = open.rt + 1 end
local function popRT() render.PopRenderTarget() open.rt = open.rt - 1 end
local function start2D() cam.Start2D() open.cam = "2D" end
local function end2D() cam.End2D() open.cam = nil end

local function restore()
    if open.cam == "3D" then cam.End3D() elseif open.cam == "2D" then cam.End2D() end
    open.cam = nil
    if open.filter then
        render.PopFilterMag()
        render.PopFilterMin()
        open.filter = false
    end
    render.MaterialOverride()
    render.SuppressEngineLighting(false)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    while open.rt > 0 do popRT() end
end

-- === Modèles ===================================================================================

local PERSO_SEQ = { "idle_all_01", "idle_subtle", "idle", "idle01", "lineidle01", "idle_unarmed" }

local function pose(ent, seq)
    local id = isnumber(seq) and seq or (isstring(seq) and ent:LookupSequence(seq)) or -1
    if id >= 0 then
        ent:ResetSequence(id)
        ent:SetCycle(0)
    end
    ent:InvalidateBoneCache()
    ent:SetupBones()
end

-- Pose les modèles de la recette (dans created, pour les retirer ensuite). Renvoie la liste et la vue.
local function spawn(recipe, created)
    local list = {}
    for _, p in ipairs(recipe.parts) do
        local ent = ClientsideModel(p.m, RENDERGROUP_OPAQUE)
        if IsValid(ent) then
            created[#created + 1] = ent
            ent:SetNoDraw(true)
            ent:SetPos(p.p)
            ent:SetAngles(Angle(0, 0, 0))
            if p.skin then ent:SetSkin(p.skin) end
            if p.bg then ent:SetBodyGroups(p.bg) end
            list[#list + 1] = { ent = ent, seq = p.seq }
        end
    end
    if #list == 0 then return end

    -- Un personnage seul (PNJ) : de face, en buste, au repos.
    local view, first = recipe.view, list[1].ent
    if view == "objet" and #list == 1 and first:LookupBone("ValveBiped.Bip01_Head1")
        and first:LookupBone("ValveBiped.Bip01_Pelvis") then
        view = "perso"
        for _, s in ipairs(PERSO_SEQ) do
            if first:LookupSequence(s) >= 0 then list[1].seq = s break end
        end
    end

    local models = {}
    for i, it in ipairs(list) do
        pose(it.ent, it.seq)
        models[i] = it.ent
    end
    return models, view
end

local function bounds(models)
    local mn, mx
    for _, ent in ipairs(models) do
        local a, b = ent:GetRenderBounds()
        local p = ent:GetPos()
        a, b = p + a, p + b
        if not mn then
            mn, mx = a, b
        else
            mn = Vector(math.min(mn.x, a.x), math.min(mn.y, a.y), math.min(mn.z, a.z))
            mx = Vector(math.max(mx.x, b.x), math.max(mx.y, b.y), math.max(mx.z, b.z))
        end
    end
    return mn, mx
end

-- Arme : de profil, canon vers la gauche, un peu de trois quarts. Objet : comme les icônes de props de GMod.
local function viewAngle(view, mn, mx)
    if view == "arme" then
        local d = mx - mn
        return d.x >= d.y and Angle(8, -78, 0) or Angle(8, 192, 0)
    elseif view == "perso" then
        return Angle(4, 198, 0)
    end
    return Angle(24, 222, 0)
end

-- Lumières tournées avec la caméra : principale devant en haut à gauche, douce à droite, contre-jour derrière.
-- Faces du cube de lumière dans l'ordre du moteur (0 +x, 1 -x, 2 +y, 3 -y, 4 +z, 5 -z), sans passer par les noms BOX_*.
local LIGHT_DIRS = {
    [0] = Vector(1, 0, 0), [1] = Vector(-1, 0, 0),
    [2] = Vector(0, 1, 0), [3] = Vector(0, -1, 0),
    [4] = Vector(0, 0, 1), [5] = Vector(0, 0, -1),
}

local function lights(ang)
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    local key = (u * 0.9 - f - r * 0.5):GetNormalized()
    local fill = (r * 0.8 - f):GetNormalized()
    local rim = (f + u * 0.5):GetNormalized()
    for box, n in pairs(LIGHT_DIRS) do
        local v = 0.14 + math.max(n:Dot(key), 0) + math.max(n:Dot(fill), 0) * 0.35 + math.max(n:Dot(rim), 0) * 0.5
        render.SetModelLighting(box, v, v, v * 0.97)
    end
end

--[[ Cadre f = { center, ang, half, dist, radius } : la caméra regarde center depuis dist, et half est la moitié du
     champ au niveau de center. La distance ne bouge pas d'un essai à l'autre (seul le champ change) : la
     perspective reste la même, ce qui est mesuré au premier passage vaut pour le dessin final. ]]--
local function drawModels(models, f, flat)
    local pos = f.center - f.ang:Forward() * f.dist
    local fov = 2 * math.deg(math.atan(f.half / f.dist))
    cam.Start3D(pos, f.ang, fov, 0, 0, BIG, BIG, math.max(1, f.dist - f.radius * 3), f.dist + f.radius * 3)
    open.cam = "3D"
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(f.center)
    if flat then
        render.ResetModelLighting(1, 1, 1)
        render.MaterialOverride(matWhite)
    else
        render.ResetModelLighting(0.2, 0.2, 0.2)
        lights(f.ang)
    end
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    for _, ent in ipairs(models) do ent:DrawModel() end
    render.MaterialOverride()
    render.SuppressEngineLighting(false)
    cam.End3D()
    open.cam = nil
end

--[[ Taille réelle d'un pixel par rapport au calcul (champ donné à cam.Start3D -> champ vu), mesurée une fois avec une
     sphère de taille connue : le moteur peut corriger le champ selon le format de l'image. ]]--
local fovScale
local function calibrate()
    pushRT(rtBig)
    render.Clear(0, 0, 0, 255, true, true)
    cam.Start3D(Vector(-200, 0, 0), Angle(0, 0, 0), 2 * math.deg(math.atan(20 / 200)), 0, 0, BIG, BIG, 1, 1000)
    open.cam = "3D"
    render.SetColorMaterial()
    render.DrawSphere(Vector(0, 0, 0), 10, 32, 32, Color(255, 255, 255))
    cam.End3D()
    open.cam = nil
    render.CapturePixels()
    local a, b
    for x = 0, BIG - 1 do
        if render.ReadPixel(x, BIG / 2) > 128 then
            a = a or x
            b = x
        end
    end
    popRT()
    -- Attendu : la moitié de l'image (rayon 10 dans un champ de ±20).
    fovScale = a and math.Clamp((b - a + 1) / (BIG / 2), 0.5, 2) or 1
end

-- Silhouette blanche sur noir, puis lecture des pixels : boîte occupée et étendue de chaque ligne.
local function silhouette(models, f)
    pushRT(rtBig)
    render.Clear(0, 0, 0, 255, true, true)
    drawModels(models, f, true)
    render.CapturePixels()
    local rows, x0, y0, x1, y1 = {}
    for y = 0, BIG - 1, STEP do
        local a
        for x = 0, BIG - 1, STEP do
            if render.ReadPixel(x, y) > 24 then a = x break end
        end
        if a then
            local b = a
            for x = BIG - STEP, a, -STEP do
                if render.ReadPixel(x, y) > 24 then b = x break end
            end
            rows[#rows + 1] = { y, a, b + STEP }
            x0 = x0 and math.min(x0, a) or a
            x1 = x1 and math.max(x1, b + STEP) or b + STEP
            y0 = y0 or y
            y1 = y + STEP
        end
    end
    popRT()
    if not x0 then return end
    return { x0 = x0, y0 = y0, x1 = x1, y1 = y1, rows = rows,
        edge = x0 <= 0 or y0 <= 0 or x1 >= BIG or y1 >= BIG }
end

-- Cadre serré sur ce que le modèle montre vraiment (les boîtes des modèles de vue sont souvent trop grandes).
local function frame(models, view)
    local mn, mx = bounds(models)
    local r = math.max((mx - mn):Length() * 0.5, 1)
    local ang = viewAngle(view, mn, mx)
    local f = { center = (mn + mx) * 0.5, ang = ang, half = r * 1.25, dist = r * 14, radius = r }
    local widened
    for _ = 1, 4 do
        local s = silhouette(models, f)
        if not s then
            -- Rien dans le cadre : boîte du modèle fausse, on regarde plus large une fois.
            if widened then return end
            widened = true
            f.half = f.half * 4
        elseif s.edge then
            f.half = f.half * 1.8
        else
            local x0, x1, y0, y1 = s.x0, s.x1, s.y0, s.y1
            if view == "perso" then
                -- Buste : du haut de la tête jusqu'à la ceinture.
                y1 = y0 + (y1 - y0) * 0.45
                x0, x1 = nil, nil
                for _, row in ipairs(s.rows) do
                    if row[1] <= y1 then
                        x0 = x0 and math.min(x0, row[2]) or row[2]
                        x1 = x1 and math.max(x1, row[3]) or row[3]
                    end
                end
            end
            local px = 2 * f.half / BIG / fovScale
            local u0, u1 = (x0 - BIG / 2) * px, (x1 - BIG / 2) * px
            local v0, v1 = (BIG / 2 - y1) * px, (BIG / 2 - y0) * px
            local k = math.max((u1 - u0) / BOX_W, (v1 - v0) / BOX_H, 0.01)
            local nf = {
                center = f.center + ang:Right() * ((u0 + u1) / 2) + ang:Up() * ((v0 + v1) / 2 - (0.5 - BOX_Y) * k),
                ang = ang, half = k / 2 * fovScale, dist = f.dist, radius = r,
            }
            -- Petit dans ce cadre : on recadre et on remesure, pour plus de précision.
            if view ~= "perso" and math.max(x1 - x0, y1 - y0) < BIG * 0.35 then
                f = nf
            else
                return nf
            end
        end
    end
    return f
end

-- === Fond et glyphe ==============================================================================

-- Dégradé vertical en bandes de 2 px (lissées par la réduction à 128 px).
local function gradient(y0, y1, c0, c1)
    for y = y0, y1 - 1, 2 do
        local t = (y - y0 + 1) / (y1 - y0)
        surface.SetDrawColor(Lerp(t, c0.r, c1.r), Lerp(t, c0.g, c1.g), Lerp(t, c0.b, c1.b), Lerp(t, c0.a, c1.a))
        surface.DrawRect(0, y, BIG, 2)
    end
end

local glowPolys
local function glow(color)
    if not glowPolys then
        glowPolys = {}
        local cx, cy, n = BIG / 2, BIG * BOX_Y, 18
        for i = 1, n do
            local rad = BIG * 0.5 * (1 - (i - 1) / n)
            local poly = {}
            for s = 0, 47 do
                local a = s / 48 * math.pi * 2
                poly[#poly + 1] = { x = cx + math.cos(a) * rad, y = cy + math.sin(a) * rad }
            end
            glowPolys[i] = poly
        end
    end
    draw.NoTexture()
    surface.SetDrawColor(color.r, color.g, color.b, 9)
    for _, poly in ipairs(glowPolys) do surface.DrawPoly(poly) end
end

local function background(j)
    local top, bottom = HSVToColor(j.hue, 0.30, 0.30), HSVToColor(j.hue, 0.36, 0.10)
    top.a, bottom.a = 255, 255
    gradient(0, BIG, top, bottom)
    glow(HSVToColor(j.hue, 0.20, 0.80))
end

-- Bas assombri : le nom écrit par le menu Q se lit sur tous les fonds.
local function shade()
    gradient(math.floor(BIG * 0.62), BIG, Color(0, 0, 0, 0), Color(0, 0, 0, 140))
end

local fontsReady
local function glyph(j)
    if not fontsReady then
        fontsReady = true
        local fam = Limule.UI and Limule.UI.Families
        surface.CreateFont("icones.glyph", { font = fam and fam.icon.fill or "Phosphor-Fill", size = 132,
            extended = true, antialias = true })
        surface.CreateFont("icones.letter", { font = fam and fam.text[700] or "Roboto", size = 110, weight = 700,
            extended = true, antialias = true })
    end
    local g, font = Limule.UI and Limule.UI.Icon and Limule.UI.Icon(j.glyph), "icones.glyph"
    if not g then
        g, font = string.upper(string.match(j.name or "", "%w") or "?"), "icones.letter"
    end
    local cx, cy = BIG / 2, BIG * BOX_Y
    local fg = HSVToColor(j.hue, 0.10, 0.96)
    fg.a = 255
    draw.SimpleText(g, font, cx + 3, cy + 5, Color(0, 0, 0, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(g, font, cx, cy, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- === Rendu d'une icône ===========================================================================

-- Dessine dans rtBig, réduit dans rtSmall et renvoie le PNG (nil si la capture échoue : rtSmall garde l'image).
local function paint(j, recipe, created)
    if not fovScale then calibrate() end
    local models, view
    if recipe then models, view = spawn(recipe, created) end
    local f = models and frame(models, view)

    pushRT(rtBig)
    render.Clear(0, 0, 0, 255, true, true)
    start2D()
    background(j)
    if not f then glyph(j) end
    end2D()
    if f then
        render.ClearDepth()
        drawModels(models, f, false)
    end
    start2D()
    shade()
    end2D()
    popRT()

    pushRT(rtSmall)
    render.Clear(0, 0, 0, 255)
    start2D()
    render.PushFilterMin(TEXFILTER.LINEAR)
    render.PushFilterMag(TEXFILTER.LINEAR)
    open.filter = true
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(matBig)
    surface.DrawTexturedRect(0, 0, SIZE, SIZE)
    render.PopFilterMag()
    render.PopFilterMin()
    open.filter = false
    end2D()
    local data = render.Capture({ format = "png", x = 0, y = 0, w = SIZE, h = SIZE, alpha = false })
    popRT()
    return data
end

local function save(e, data)
    local folder = DIR .. "/" .. e.class
    local path = folder .. "/" .. e.hash .. ".png"
    file.CreateDir(folder)
    file.Write(path, data)
    for _, name in ipairs((file.Find(folder .. "/*.png", "DATA"))) do
        if folder .. "/" .. name ~= path then file.Delete(folder .. "/" .. name) end
    end
    local tex = loadPng(path)
    if tex then
        e.mat:SetTexture("$basetexture", tex)
        return true
    end
end

function I.Render(e)
    local created = {}
    local recipe = not e.failed and e.job.recipe or nil
    local ok, data = pcall(paint, e.job, recipe, created)
    restore()
    for _, ent in ipairs(created) do
        if IsValid(ent) then ent:Remove() end
    end
    if not ok then
        -- Le modèle ne se dessine pas : un essai avec le glyphe, gardé pour cette session seulement.
        if recipe then
            e.failed = true
            e.queued = true
            I.Queue[#I.Queue + 1] = e
        end
        error(data, 0)
    end
    if not e.failed and isstring(data) and #data > 0 and save(e, data) then return end
    -- Pas de PNG (capture ou lecture refusée, ou glyphe de secours) : une copie dans sa propre texture.
    local rt = target("lbdhico_rt_" .. e.class, SIZE, MATERIAL_RT_DEPTH_NONE)
    render.CopyTexture(rtSmall, rt)
    e.mat:SetTexture("$basetexture", rt)
end

local waitReady
hook.Add("PostRender", "icones", function()
    if not waitReady then
        waitReady = true
        render.PushRenderTarget(rtWait)
        render.Clear(34, 36, 40, 255)
        render.PopRenderTarget()
    end
    if #I.Queue == 0 then return end
    local start = SysTime()
    while #I.Queue > 0 and SysTime() - start < BUDGET do
        local e = table.remove(I.Queue, 1)
        e.queued = nil
        Limule.Try("icones " .. e.class, I.Render, e)
    end
end)

