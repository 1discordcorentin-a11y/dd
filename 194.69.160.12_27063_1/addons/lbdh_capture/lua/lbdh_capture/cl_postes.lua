-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_postes.lua
--[[ LBDH Capture - client : décor du poste de garde (radio, chaise, filet),
     panneau du poste en 3D2D (nom, régiment, insigne, lisible des deux côtés)
     et lanterne au sommet du mât du panneau. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

C.PostesCl = C.PostesCl or {}   -- [zoneId] = { ents = {}, panneau = piece, lanterne = Vector }

local matGlow = Material("sprites/light_glow02_add")

local function Nettoyer(id)
    local p = C.PostesCl[id]
    if not p then return end
    for _, e in ipairs(p.ents or {}) do if IsValid(e) then e:Remove() end end
    C.PostesCl[id] = nil
end

local function Poser(z)
    Nettoyer(z.id)
    if not z.posteYaw then return end
    local pieces = C.LayoutPosteVariante(z.posteCentre or z.pos, z.posteYaw, z.posteVariante or C.Config.Postes.niveau or "complet")
    local p = { ents = {} }
    for _, piece in ipairs(pieces) do
        if piece.panneau then
            p.panneau = piece
            p.lanterne = piece.lanterne
        end
        if not piece.solide and util.IsValidModel(piece.mdl) then
            local e = ClientsideModel(piece.mdl, RENDERGROUP_OPAQUE)
            if IsValid(e) then
                e:SetPos(piece.pos) e:SetAngles(piece.ang)
                p.ents[#p.ents + 1] = e
            end
        end
    end
    C.PostesCl[z.id] = p
end

local function ToutReposer()
    for id in pairs(C.PostesCl) do Nettoyer(id) end
    for _, z in pairs(C.Zones) do Poser(z) end
end

C.Ecouter("postes", function(evt)
    if evt.type == C.EVT.SNAPSHOT then
        timer.Simple(0.1, ToutReposer)
    end
end)

-- Rechargement à chaud : le décor des zones déjà connues.
timer.Simple(1.5, function()
    if next(C.Zones) then ToutReposer() end
end)

--[[ Panneau : un rectangle de bois avec le nom de la zone, le régiment du camp
     qui la tient et son insigne. Deux faces.

     10/11 : les deux textes passent sur les polices de LimuleLib v3, en casse normale. Un texte 3D2D dessiné
     à l'échelle 1 pour 1 avec une petite police sort flou de près : le panneau est donc dessiné à une échelle
     réduite avec des polices doublées (48 et 28 au lieu de 24 et 14). L'échelle suit la taille réelle de la
     police (elle change avec la résolution et l'échelle de la lib) pour que le panneau garde sa taille dans
     le monde : 66 unités de large, 6,6 pour la ligne du nom. Sans la lib : polices du jeu, même taille. ]]

-- Triangles de l'étoile : calculés une fois par échelle de dessin.
local etoiles = {}
local function Etoile(k)
    local tris = etoiles[k]
    if tris then return tris end
    local cx, cy, r = 0, 66 * k, 22 * k
    local pts = {}
    for i = 0, 9 do
        local a = math.rad(-90 + i * 36)
        local rr = (i % 2 == 0) and r or r * 0.42
        pts[i + 1] = { x = cx + math.cos(a) * rr, y = cy + math.sin(a) * rr }
    end
    tris = {}
    for i = 1, 10 do tris[i] = { { x = cx, y = cy }, pts[i], pts[i % 10 + 1] } end
    etoiles[k] = tris
    return tris
end

local COUL_NOM = Color(238, 226, 196)
local HALO, COEUR = Color(255, 200, 120, 140), Color(255, 240, 210, 200)
local HAUT_NOM = 6.6   -- hauteur de la ligne du nom, en unités du monde

local function Face(pos, ang, z)
    local UI = C.UIv3()
    local fNom, fRegiment, px = "Trebuchet24", "Trebuchet18", 24
    if UI then
        fNom, fRegiment, px = UI.Font(48, 700), UI.Font(28, 600), UI.FontPx(48)
    end
    local echelle = HAUT_NOM / px     -- unités du monde par pixel dessiné
    local k = 0.1 / echelle           -- le panneau est décrit en dixièmes d'unité : k pixels pour un dixième
    local function R(x, y, w, h) surface.DrawRect(math.Round(x * k), math.Round(y * k), math.Round(w * k), math.Round(h * k)) end

    cam.Start3D2D(pos, ang, echelle)
        -- Planches peintes : fond, quatre lattes, cadre.
        surface.SetDrawColor(74, 56, 34, 255)
        R(-330, -110, 660, 220)
        for i = 0, 3 do
            local t = (i % 2 == 0) and 12 or 4
            surface.SetDrawColor(112 + t, 84 + t, 52 + t, 255)
            R(-322, -102 + i * 52, 644, 48)
        end
        surface.SetDrawColor(40, 30, 20, 255)
        surface.DrawOutlinedRect(math.Round(-326 * k), math.Round(-106 * k), math.Round(652 * k), math.Round(212 * k), math.max(1, math.Round(5 * k)))

        local col = C.CouleurFaction(z.owner)
        local d = C.Faction(z.owner)
        local nom, regiment = tostring(z.nom or ""), d and d.regiment or "Position neutre"
        if UI then
            UI.TextMidFit(nil, nom, fNom, 0, math.Round(-52 * k), math.Round(620 * k), COUL_NOM, TEXT_ALIGN_CENTER)
            UI.TextMidFit(nil, regiment, fRegiment, 0, math.Round(18 * k), math.Round(620 * k), col, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText(nom, fNom, 0, -52 * k, COUL_NOM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(regiment, fRegiment, 0, 18 * k, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        draw.NoTexture()
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        if d and d.insigne == "etoile" then
            local tris = Etoile(k)
            for i = 1, 10 do surface.DrawPoly(tris[i]) end
        elseif d and d.insigne == "croix" then
            R(-7, 44, 14, 44)
            R(-22, 59, 44, 14)
        else
            surface.DrawOutlinedRect(math.Round(-14 * k), math.Round(52 * k), math.Round(28 * k), math.Round(28 * k), math.max(1, math.Round(3 * k)))
        end
    cam.End3D2D()
end
C.FacePanneau = Face   -- pour l'aperçu sans le jeu

-- Géométrie du panneau (base, axe, position et angle de chaque face) : elle ne
-- change qu'avec le poste, reposé à chaque instantané, ou son orientation.
-- Calculée une fois, mêmes opérations ; plus de Vector ni d'Angle par image.
local HAUT_PANNEAU = Vector(0, 0, 92)
local function Geometrie(p, piece, yaw)
    local g = p.geo
    if g and g.piece == piece and g.yaw == yaw then return g end
    local base = piece.pos + HAUT_PANNEAU
    local f = Angle(0, yaw, 0):Forward()
    g = { piece = piece, yaw = yaw, base = base, f = f,
          posA = base + f * 1, angA = Angle(0, yaw + 90, 90),
          posB = base - f * 1, angB = Angle(0, yaw - 90, 90) }
    p.geo = g
    return g
end

local vOeil = Vector()   -- œil - base

hook.Add("PostDrawTranslucentRenderables", "lbdh_capture_panneaux", function(depth, sky)
    if sky or depth then return end
    local eye = EyePos()
    for id, p in pairs(C.PostesCl) do
        local z = C.Zones[id]
        if z and p.panneau then
            local piece = p.panneau
            local d2 = eye:DistToSqr(piece.pos)
            if d2 < 2200 * 2200 then
                local g = Geometrie(p, piece, z.posteYaw or 0)
                -- Le panneau est perpendiculaire à l'axe de l'entrée. Le dessin
                -- 3D2D n'écrit pas la profondeur : on ne dessine que la face
                -- tournée vers l'œil, sinon l'autre la recouvre.
                vOeil:Set(eye)
                vOeil:Sub(g.base)
                if vOeil:Dot(g.f) >= 0 then
                    Face(g.posA, g.angA, z)
                else
                    Face(g.posB, g.angB, z)
                end
            end
            if p.lanterne and d2 < 3000 * 3000 then
                render.SetMaterial(matGlow)
                local pulse = 0.85 + 0.15 * math.sin(RealTime() * 3 + id)
                render.DrawSprite(p.lanterne, 22 * pulse, 22 * pulse, HALO)
                render.DrawSprite(p.lanterne, 8, 8, COEUR)
            end
        end
    end
end)

