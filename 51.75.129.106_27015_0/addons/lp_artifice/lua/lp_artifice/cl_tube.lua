-- oink.industries
-- lua source: addons/lp_artifice/lua/lp_artifice/cl_tube.lua
--[[-------------------------------------------------------------------------
    lp_artifice : dessin du tube (client)
    Étiquette dessinée une fois dans une texture de rendu (marque fictive « LIBERTY FIRE »), cylindre construit
    une fois (Mesh), éclairé comme le monde autour. Aucun fichier à télécharger.
    A.DessinerTube(debut, direction, longueur, rayon).
---------------------------------------------------------------------------]]
local A = LPArtifice

local W, H = 512, 128
local rt, mats = nil, {}

surface.CreateFont("LPArtifice.Etiquette", { font = "Roboto", size = 34, weight = 900, extended = true })
surface.CreateFont("LPArtifice.Petit", { font = "Roboto", size = 18, weight = 700, extended = true })

local function etoile(x, y, r, c)
    surface.SetDrawColor(c[1], c[2], c[3], 255)
    for i = 0, 7 do
        local a = i * math.pi / 4
        surface.DrawLine(x, y, x + math.cos(a) * r, y + math.sin(a) * r)
    end
end

-- étiquette du mortier : jaune vif à un bout (comme les vrais), noir étoilé, liseré orange
local function peindre()
    rt = GetRenderTarget("lp_artifice_etiquette_v2", W, H)
    render.PushRenderTarget(rt)
    render.Clear(15, 15, 18, 255, true, true)
    cam.Start2D()
        -- chandelle romaine : jaune vif à un bout, noir étoilé, liseré orange
        surface.SetDrawColor(235, 205, 40, 255) surface.DrawRect(0, 0, 150, H)
        surface.SetDrawColor(18, 18, 22, 255) surface.DrawRect(150, 0, W - 150, H)
        surface.SetDrawColor(230, 110, 30, 255) surface.DrawRect(150, 0, 6, H) surface.DrawRect(W - 22, 0, 22, H)
        for i = 0, 5 do etoile(190 + i * 52, 30 + (i % 2) * 60, 14, A.Config.Couleurs[i % #A.Config.Couleurs + 1]) end
        draw.SimpleText("LIBERTY FIRE", "LPArtifice.Etiquette", 75, H / 2 - 12, Color(20, 20, 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(A.Config.Chandelle.Coups .. " COUPS", "LPArtifice.Petit", 75, H / 2 + 20, Color(20, 20, 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("MORTIER", "LPArtifice.Petit", 360, H - 24, Color(240, 240, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End2D()
    render.PopRenderTarget()
    mats[1] = CreateMaterial("lp_artifice_tube_v2", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$model"] = 1 })
    mats.fond = CreateMaterial("lp_artifice_fond", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = 1 })
end

-- cylindre unité le long de x (0 → 1), rayon 1, avec ses deux bouts
local cylindre, bouts
local N = 18
local function construire()
    local tris, caps = {}, {}
    for i = 0, N - 1 do
        local a0, a1 = i / N * math.pi * 2, (i + 1) / N * math.pi * 2
        local y0, z0, y1, z1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        local u0, u1 = i / N, (i + 1) / N
        local function v(x, y, z, u, vv) return { pos = Vector(x, y, z), normal = Vector(0, y, z), u = vv, v = u } end
        -- la texture s'enroule autour du tube : u (largeur) le long du tube, v (hauteur) autour
        tris[#tris + 1] = v(0, y0, z0, u0, 0) tris[#tris + 1] = v(1, y0, z0, u0, 1) tris[#tris + 1] = v(1, y1, z1, u1, 1)
        tris[#tris + 1] = v(0, y0, z0, u0, 0) tris[#tris + 1] = v(1, y1, z1, u1, 1) tris[#tris + 1] = v(0, y1, z1, u1, 0)
        for _, x in ipairs({ 0, 1 }) do
            local nx = x == 0 and -1 or 1
            local A1 = { pos = Vector(x, 0, 0), normal = Vector(nx, 0, 0), u = 0.5, v = 0.5 }
            local B = { pos = Vector(x, y0, z0), normal = Vector(nx, 0, 0), u = 0.5, v = 0.5 }
            local C = { pos = Vector(x, y1, z1), normal = Vector(nx, 0, 0), u = 0.5, v = 0.5 }
            if x == 0 then caps[#caps + 1] = A1 caps[#caps + 1] = C caps[#caps + 1] = B
            else caps[#caps + 1] = A1 caps[#caps + 1] = B caps[#caps + 1] = C end
        end
    end
    cylindre = Mesh() cylindre:BuildFromTriangles(tris)
    bouts = Mesh() bouts:BuildFromTriangles(caps)
end

-- l'étiquette est peinte au premier rendu (contexte de dessin valide), sinon au premier tube dessiné
hook.Add("PreRender", "LPArtifice.Etiquette", function()
    hook.Remove("PreRender", "LPArtifice.Etiquette")
    if not rt then peindre() end
end)

local function pret()
    if not rt then peindre() end
    if not cylindre then construire() end
    return true
end

-- modèle 3D (pack Workshop) : utilisé s'il est présent chez le joueur, sinon le cylindre dessiné ci-dessous
local MODELE, MODELE_L, MODELE_R = "models/lp_artifice/mortier.mdl", 34, 1.4
local modele, modeleOk
local function dessinerModele(debut, dir, longueur, rayon)
    if modeleOk == nil then modeleOk = util.IsValidModel(MODELE) end
    if not modeleOk then return false end
    if not IsValid(modele) then
        modele = ClientsideModel(MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(modele) then modeleOk = false return false end
        modele:SetNoDraw(true)
        local m = Matrix()
        m:Scale(Vector(longueur / MODELE_L, rayon / MODELE_R, rayon / MODELE_R))
        modele:EnableMatrix("RenderMultiply", m)
    end
    modele:SetPos(debut + dir * (longueur / 2))       -- l'origine du modèle est au milieu du tube
    -- studiomdl a tourné le modèle de 90° : sa longueur est sur son axe Y local (et non X) ; on compense
    local ang = dir:Angle()
    ang:RotateAroundAxis(ang:Up(), 90)       -- 1.3.0 : +90 (le bout jaune vers l'arrière, côté mains)
    modele:SetAngles(ang)
    modele:SetupBones()
    modele:DrawModel()
    return true
end

local matrice = Matrix()
function A.DessinerTube(debut, dir, longueur, rayon)
    if dessinerModele(debut, dir, longueur, rayon) then return end
    if not pret() then return end
    local lum = render.GetLightColor(debut + dir * (longueur / 2))
    local k = math.Clamp(math.max(lum.x, lum.y, lum.z) * 1.6 + 0.12, 0.15, 1)
    matrice:Identity()
    matrice:SetTranslation(debut)
    matrice:SetAngles(dir:Angle())
    matrice:Scale(Vector(longueur, rayon, rayon))
    cam.PushModelMatrix(matrice)
        local m = mats[1]
        m:SetVector("$color", Vector(k, k, k))
        render.SetMaterial(m)
        cylindre:Draw()
        mats.fond:SetVector("$color", Vector(0.55 * k, 0.45 * k, 0.32 * k))   -- bouts en carton
        render.SetMaterial(mats.fond)
        bouts:Draw()
    cam.PopModelMatrix()
end

