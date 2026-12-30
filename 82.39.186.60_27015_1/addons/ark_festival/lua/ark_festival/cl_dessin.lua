-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_dessin.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────


-- L'entrée d'un stand, dessinée à la largeur que donne la map : deux poteaux, une poutre, l'enseigne
-- gravée, la plaque d'état, le tableau des temps, un portillon à deux battants, la neige dessus et
-- une guirlande qui s'allume quand le stand est ouvert.
--
-- Les volumes sont bâtis UNE fois par entrée (IMesh) et éclairés comme un modèle. Hors du champ de
-- vision, le moteur ne nous appelle pas : aucun coût.

if not CLIENT then return end

local F = ARK_FESTIVAL
F.Dessin = F.Dessin or {}
local D = F.Dessin

D.Maille = nil                       -- ce que GetRenderMesh rend pendant l'appel en cours

local BLANC, CREME = Color(255, 255, 255), Color(244, 232, 208)
local GLACE, SOMBRE = Color(150, 212, 255), Color(176, 160, 138)
local OMBRE = Color(18, 9, 4, 220)

-- ── Matières ────────────────────────────────────────────────────────────────

local bois, neige, lueur
local function Matieres()
    if bois then return end
    bois = CreateMaterial("ark_fest_bois3", "VertexLitGeneric", {
        ["$basetexture"] = "arkaia/slayn/129/wood_patio01", ["$model"] = 1, ["$color2"] = "[1.7 1.5 1.32]",
    })
    neige = CreateMaterial("ark_fest_neige3", "VertexLitGeneric", {
        ["$basetexture"] = "models/debug/debugwhite", ["$model"] = 1, ["$nocull"] = 1, ["$color2"] = "[1.1 1.14 1.2]",
    })
    lueur = Material("sprites/light_glow02_add")
end

-- ── Pavés de bois ───────────────────────────────────────────────────────────

local ECH = 1 / 84                   -- la texture couvre 84 unités : des planches d'une dizaine
local X, Y, Z = Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1)

local function Face(T, c, u, v, n, hu, hv, du, dv)
    local a, b = u * hu, v * hv
    local p1, p2, p3, p4 = c - a - b, c + a - b, c + a + b, c - a + b
    local ud = { u.x, u.y, u.z, 1 }
    local function S(p, x, y)
        T[#T + 1] = { pos = p, normal = n, u = (x * hu) * ECH + du, v = (y * hv) * ECH + dv, userdata = ud }
    end
    -- sens horaire vu de face
    if u:Cross(v):Dot(n) > 0 then
        S(p1, -1, 1) S(p3, 1, -1) S(p2, 1, 1)
        S(p1, -1, 1) S(p4, -1, -1) S(p3, 1, -1)
    else
        S(p1, -1, 1) S(p2, 1, 1) S(p3, 1, -1)
        S(p1, -1, 1) S(p3, 1, -1) S(p4, -1, -1)
    end
end

local graine = 0
--- Un pavé : centre, axes, demi-tailles. Le fil du bois suit le premier axe.
local function Pave(T, c, ax, ay, az, hx, hy, hz)
    graine = graine + 1
    local du, dv = (graine * 0.37) % 1, (graine * 0.61) % 1
    Face(T, c + ay * hy, ax, az, ay, hx, hz, du, dv)
    Face(T, c - ay * hy, ax, az, -ay, hx, hz, du, dv)
    Face(T, c + az * hz, ax, ay, az, hx, hy, du, dv)
    Face(T, c - az * hz, ax, ay, -az, hx, hy, du, dv)
    Face(T, c + ax * hx, ay, az, ax, hy, hz, du, dv)
    Face(T, c - ax * hx, ay, az, -ax, hy, hz, du, dv)
end

--- Un bourrelet de neige posé sur une arête : une coupe en dôme qui ondule sur la longueur, les
--- bouts arrondis. Normales lissées : rien ne trahit les facettes.
local COUPE = 6
local function Neige(T, c, long, large, haut)
    local n = math.Clamp(math.floor(long / 5), 3, 44)
    local function Point(i, j)
        local k = i / n
        -- bouts arrondis, crête qui ondule
        local e = math.min(1, math.sqrt(math.max(0, 1 - (math.abs(k - 0.5) * 2) ^ 8)) + 0.04)
        local o = 0.72 + 0.16 * math.sin(i * 1.7 + long) + 0.12 * math.sin(i * 0.63 + long * 1.9)
        local a = math.pi * j / COUPE
        local r = large / 2 * e * (0.94 + 0.12 * math.sin(i * 1.1 + j))
        return Vector(math.cos(a) * r, (k - 0.5) * long, math.sin(a) ^ 0.8 * haut * 1.5 * o * e),
               Vector(math.cos(a) * 0.8, 0, math.sin(a) + 0.15):GetNormalized()
    end
    local ud = { 0, 1, 0, 1 }
    local function S(p, nn) T[#T + 1] = { pos = c + p, normal = nn, u = p.y / 40, v = p.x / 40, userdata = ud } end
    for i = 0, n - 1 do
        for j = 0, COUPE - 1 do
            local p1, n1 = Point(i, j)
            local p2, n2 = Point(i + 1, j)
            local p3, n3 = Point(i + 1, j + 1)
            local p4, n4 = Point(i, j + 1)
            S(p1, n1) S(p3, n3) S(p2, n2)
            S(p1, n1) S(p4, n4) S(p3, n3)
        end
    end
end

-- ── Les formes (X = dehors, Y = droite du visiteur, Z = haut) ───────────────

local HAUT_POUTRE, HAUT_PORTILLON = 122, 44

--- La plaque suspendue : l'état sous la poutre du portique ; le nom et l'état sous le bandeau d'une façade.
local function Plaque(T, N, p)
    Pave(T, Vector(p.x, 0, p.z), Y, X, Z, p.demi, 1, p.h)
    local l = math.max(p.haut - p.z - p.h, 2) / 2
    for _, s in ipairs({ -1, 1 }) do
        Pave(T, Vector(p.x, s * (p.demi - 8), p.z + p.h + l), Z, X, Y, l, 0.4, 0.4)
        if p.bande then                                                                 -- son cadre
            Pave(T, Vector(p.x + 0.5, 0, p.z + s * p.h), Y, X, Z, p.demi + 1.4, 1.5, 1.1)
            Pave(T, Vector(p.x + 0.5, s * p.demi, p.z), Z, X, Y, p.h, 1.5, 1.1)
        end
    end
    Neige(N, Vector(p.x + (p.bande and 0.4 or 0), 0, p.z + p.h + (p.bande and 1 or 0)), p.demi * 2, p.bande and 3.4 or 2.4, p.bande and 1.6 or 1)
end

local function Structure(L, portique, temps, plaque, modele)
    local T, N = {}, {}
    local y = L / 2 + (modele and 5 or 2)
    local h = portique and HAUT_POUTRE + 6 or HAUT_PORTILLON + 12
    -- le portillon du festival a ses propres poteaux : sans portique, rien à ajouter
    for _, s in ipairs((portique or not modele) and { -1, 1 } or {}) do
        Pave(T, Vector(0, s * y, h / 2), Z, X, Y, h / 2, 3.6, 3.6)
        Pave(T, Vector(0, s * y, 4), Z, X, Y, 4, 5, 5)                                  -- socle
        Pave(T, Vector(0, s * y, h + 1), Y, X, Z, 5, 5, 1.2)                            -- chapeau
        Neige(N, Vector(0, s * y, h + 2.2), 9, 9, 2.6)
        if portique then                                                                -- jambe de force
            local a = Vector(0, -s * 0.7071, 0.7071)
            Pave(T, Vector(0, s * (y - 11), HAUT_POUTRE - 15), a, X, a:Cross(X), 14, 1.8, 2)
        end
    end
    if portique then
        Pave(T, Vector(0, 0, HAUT_POUTRE), Y, X, Z, y + 15, 3, 4)
        Neige(N, Vector(0, 0, HAUT_POUTRE + 4), (y + 14) * 2, 6.4, 2.4)
        local w = D.LargeurEnseigne(L)
        for _, s in ipairs({ -1, 1 }) do Pave(T, Vector(-1.6, s * w * 0.32, HAUT_POUTRE + 20), Z, X, Y, 17, 1.4, 2) end
        Pave(T, Vector(0, 0, HAUT_POUTRE + 25), Y, X, Z, w / 2, 1.3, 17)                -- l'enseigne
        for _, s in ipairs({ -1, 1 }) do                                                -- son cadre
            Pave(T, Vector(0.6, 0, HAUT_POUTRE + 25 + s * 17), Y, X, Z, w / 2 + 2.4, 2.2, 1.7)
            Pave(T, Vector(0.6, s * w / 2, HAUT_POUTRE + 25), Z, X, Y, 17, 2.2, 1.7)
        end
        Neige(N, Vector(0.4, 0, HAUT_POUTRE + 43.6), w + 4, 5.4, 3)
    end
    Plaque(T, N, plaque)
    if temps then
        -- une façade a son comptoir à gauche : le tableau passe à droite, devant le panneau plein
        local c = Vector(plaque.bande and 6 or 0, plaque.bande and y + 72 or -(y + 33), 0)
        Pave(T, c + Vector(0, 0, 66), Y, X, Z, 25, 1.2, 31)
        for _, s in ipairs({ -1, 1 }) do
            Pave(T, c + Vector(-1, s * 22, 50), Z, X, Y, 50, 1.8, 1.8)
            Pave(T, c + Vector(0.6, 0, 66 + s * 31), Y, X, Z, 27, 2, 1.5)
        end
        Neige(N, c + Vector(0, 0, 98.5), 54, 4.6, 2.4)
    end
    return T, N
end

--- Un battant, gond à l'origine, étendu vers +Y. `s` retourne l'écharpe pour le battant de droite.
local function Battant(long)
    local T, N = {}, {}
    local n = math.max(3, math.floor(long / 8.5))
    local pas = long / n
    for i = 1, n do
        local k = (i - 0.5) / n
        local h = HAUT_PORTILLON - 7 + 8 * math.sin(k * math.pi * 0.5)
        Pave(T, Vector(0.9, pas * (i - 0.5), 4 + h / 2), Z, X, Y, h / 2, 0.8, pas / 2 - 0.9)
        Pave(T, Vector(0.9, pas * (i - 0.5), 4 + h + 0.9), Z, X, Y, 0.9, 0.8, pas / 2 - 2)
        Neige(N, Vector(0.9, pas * (i - 0.5), 4 + h + 1.6), pas - 2.4, 3, 2)
    end
    for _, z in ipairs({ 13, 33 }) do Pave(T, Vector(-1, long / 2, z), Y, X, Z, long / 2, 1.1, 2) end
    local a = Vector(0, long - 4, 20)
    local l = a:Length()
    a:Normalize()
    Pave(T, Vector(-1.1, long / 2, 23), a, X, a:Cross(X), l / 2 - 1, 0.9, 1.7)
    return T, N
end

function D.LargeurEnseigne(L) return math.Clamp(L + 8, 96, 190) end

local function Maille(T)
    if #T == 0 then return nil end
    local m = Mesh()
    m:BuildFromTriangles(T)
    return m
end

-- ── Le portillon du festival (modèles), et l'enseigne en volume ─────────────
--
-- Deux modèles fixes, fermé et ouvert. Entre les deux, le temps du mouvement, le modèle fermé est
-- dessiné en trois morceaux par plans de coupe : les poteaux, puis chaque battant autour de son gond.

local RACINE = "models/slayn/arkaia/arkaia_festival_"
local function Chemin(nom) return RACINE .. nom .. "/arkaia_festival_" .. nom .. ".mdl" end
local BLASON = { nourriture = "enseigne_chope", photo = "enseigne_photo" }

local function Modele(f, nom)
    local ch = Chemin(nom)
    if not file.Exists(ch, "GAME") then return nil end
    local e = ClientsideModel(ch, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    f.modeles[#f.modeles + 1] = e
    return e
end

local function Poser(e, pos, ang)
    if e.ArkPos == pos and e.ArkAng == ang then return end
    e.ArkPos, e.ArkAng = pos, ang
    e:SetPos(pos)
    e:SetAngles(ang)
    e:SetupBones()
end

--- Dessine `e` là où `n1` (et `n2`) gardent : chaque plan est { normale, point }.
local function Coupe(e, n1, p1, n2, p2)
    render.PushCustomClipPlane(n1, n1:Dot(p1))
    if n2 then render.PushCustomClipPlane(n2, n2:Dot(p2)) end
    e:DrawModel()
    if n2 then render.PopCustomClipPlane() end
    render.PopCustomClipPlane()
end

local TOUR = 102                     -- degrés : portillon grand ouvert, vers l'intérieur

local function Portillon(f, o, k)
    local ang = f.ang
    if k <= 0 or k >= 1 then
        local e = k <= 0 and f.ferme or f.ouvert
        Poser(e, o, ang)
        e:DrawModel()
        return
    end
    local y, demi = ang:Right() * -1, f.large / 2
    local avant = render.EnableClipping(true)
    Poser(f.ferme, o, ang)
    Coupe(f.ferme, y, o + y * demi)
    Coupe(f.ferme, -y, o - y * demi)
    for s = -1, 1, 2 do
        local gond = o + y * (s * demi)
        local a = Angle(0, ang.y - s * k * TOUR, 0)
        local ya = a:Right() * -1
        local c = gond - ya * (s * demi)               -- le milieu du portillon, tourné avec ce battant
        f.battant.ArkPos = nil
        Poser(f.battant, c, a)
        Coupe(f.battant, ya * s, c, ya * -s, gond)
    end
    render.EnableClipping(avant)
end

local Formes = {}                    -- [entité] = les volumes de cette entrée

function D.Oublier(ent)
    local f = Formes[ent]
    if not f then return end
    Formes[ent] = nil
    for _, m in ipairs(f.mailles) do if m.Mesh then m.Mesh:Destroy() end end
    for _, e in ipairs(f.modeles) do if IsValid(e) then e:Remove() end end
end

local function Former(ent)
    Matieres()
    graine = ent:GetRang() * 7
    local L, st = ent:GetLargeur(), F.Stand(ent:GetRang())
    local def = F.DEF[F.ORDRE[ent:GetRang()] or ""] or {}
    local b = st and st.bandeau
    local plaque = { x = 0, z = HAUT_POUTRE - 17, haut = HAUT_POUTRE - 4, demi = 33, h = 7 }
    if b then
        local p = WorldToLocal(b.pos, angle_zero, ent:GetPos(), Angle(0, ent:GetCap(), 0))
        plaque = { x = p.x + 5, z = p.z - b.haut / 2 - 18, haut = p.z - b.haut / 2, demi = 42, h = 13.5, bande = true }
    end
    local f = { modeles = {} }
    for _, n in ipairs({ 64, 96, 128 }) do
        if math.abs(L - n) <= 5 then
            f.ferme, f.battant, f.ouvert = Modele(f, "barriere_" .. n), Modele(f, "barriere_" .. n), Modele(f, "barriere_" .. n .. "_ouverte")
        end
    end
    f.modele = f.ferme ~= nil and f.battant ~= nil and f.ouvert ~= nil
    local A, N = Structure(L, ent:GetPortique(), def.chrono, plaque, f.modele)
    local B, BN = {}, {}
    if not f.modele then B, BN = Battant(L / 2 - 4) end
    table.Merge(f, { large = L, portique = ent:GetPortique(), chrono = def.chrono, plaque = plaque, etat = st ~= nil })
    f.mailles = {
        { Mesh = Maille(A), Material = bois }, { Mesh = Maille(N), Material = neige },
        { Mesh = Maille(B), Material = bois }, { Mesh = Maille(BN), Material = neige },
    }
    -- repère monde : X dehors, Y à droite du visiteur
    local ang = Angle(0, ent:GetCap(), 0)
    f.base = Matrix()                -- s'ajoute à la position et à l'angle de l'entité
    f.base:SetAngles(Angle(0, ent:GetCap() - ent:GetAngles().y, 0))
    f.ang = ang
    f.mat = Matrix()
    -- plan du texte, face au visiteur ; puis l'envers, pour qui sort
    local t = Angle(ang)
    t:RotateAroundAxis(t:Up(), 90)
    t:RotateAroundAxis(t:Forward(), 90)
    f.face = t
    t = Angle(ang)
    t:RotateAroundAxis(t:Up(), -90)
    t:RotateAroundAxis(t:Forward(), 90)
    f.dos = t
    f.ampoules = {}
    f.blason = f.portique and BLASON[F.ORDRE[ent:GetRang()] or ""] and Modele(f, BLASON[F.ORDRE[ent:GetRang()]]) or nil
    if f.blason then
        Poser(f.blason, LocalToWorld(Vector(2.6, 0, HAUT_POUTRE + 55), angle_zero, ent:GetPos(), ang), Angle(ang))
    end
    if f.portique then
        local y = L / 2 + 15
        local n = math.max(4, math.floor(y * 2 / 15))
        for i = 0, n do
            local k = i / n
            local creux = math.abs(math.sin(k * math.pi * math.max(2, math.floor(n / 4)))) * 5
            f.ampoules[#f.ampoules + 1] = LocalToWorld(Vector(4.4, -y + k * y * 2, HAUT_POUTRE - 3 - creux), angle_zero, ent:GetPos(), ang)
        end
    end
    f.st = st
    Formes[ent] = f
    return f
end

-- ── Écriture dans le monde ──────────────────────────────────────────────────

surface.CreateFont("ARK_Fest_Enseigne", { font = "Chinese Rocks Rg", size = 190, weight = 500, antialias = true, extended = true })
surface.CreateFont("ARK_Fest_Plaque",   { font = "Poppins", size = 112, weight = 700, antialias = true, extended = true })
surface.CreateFont("ARK_Fest_PlaqueL",  { font = "Poppins", size = 102, weight = 500, antialias = true, extended = true })
surface.CreateFont("ARK_Fest_Tab",      { font = "Poppins", size = 76, weight = 500, antialias = true, extended = true })
surface.CreateFont("ARK_Fest_TabB",     { font = "Poppins", size = 76, weight = 700, antialias = true, extended = true })
surface.CreateFont("ARK_Fest_TabN",     { font = "Chakra Petch", size = 78, weight = 600, antialias = true, extended = true })

local C, M = TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
--- Lettres peintes : une ombre sombre décalée, puis la couleur.
local function Grave(txt, police, x, y, col, ax)
    draw.SimpleText(txt, police, x + 3, y + 4, OMBRE, ax or C, M)
    return draw.SimpleText(txt, police, x, y, col, ax or C, M)
end

local function Echelle(txt, police, large)
    surface.SetFont(police)
    local w = surface.GetTextSize(txt)
    return w > large and large / w or 1
end

local function Ecrire(ent, f, dist)
    local st = F.Stand(ent:GetRang())
    if not st then return end
    local o, ang = ent:GetPos(), f.ang
    local ouvert = st.ouvert
    local vu = (EyePos() - o):Dot(ang:Forward()) > 0
    if f.portique then
        local w = D.LargeurEnseigne(f.large)
        local pos = LocalToWorld(Vector(vu and 1.5 or -3.2, 0, HAUT_POUTRE + 25), angle_zero, o, ang)
        -- 0,19 unité par pixel ; un nom long se resserre au lieu de déborder
        local k = Echelle(st.titre, "ARK_Fest_Enseigne", (w - 18) / 0.19) * 0.19
        cam.Start3D2D(pos, vu and f.face or f.dos, k)
            Grave(vu and st.titre or "SORTIE", "ARK_Fest_Enseigne", 0, 0, CREME)
        cam.End3D2D()
    elseif f.plaque.bande and vu then
        local k = Echelle(st.titre, "ARK_Fest_Enseigne", (f.plaque.demi * 2 - 8) / 0.078) * 0.078
        cam.Start3D2D(LocalToWorld(Vector(f.plaque.x + 1.2, 0, f.plaque.z + 4.6), angle_zero, o, ang), f.face, k)
            Grave(st.titre, "ARK_Fest_Enseigne", 0, 0, CREME)
        cam.End3D2D()
    end
    if vu and dist < 1800 then
        local bas = f.plaque.bande and 7.2 or 0
        local pos = LocalToWorld(Vector(f.plaque.x + 1.2, 0, f.plaque.z - bas), angle_zero, o, ang)
        cam.Start3D2D(pos, f.face, f.plaque.bande and 0.075 or 0.1)
            if ouvert and st.prix > 0 then
                draw.SimpleText("OUVERT", "ARK_Fest_Plaque", -300, 0, GLACE, TEXT_ALIGN_LEFT, M)
                Grave(st.prixTxt, "ARK_Fest_PlaqueL", 300, 0, CREME, TEXT_ALIGN_RIGHT)
            else
                Grave(ouvert and "OUVERT" or "FERMÉ", "ARK_Fest_Plaque", 0, 0, ouvert and GLACE or SOMBRE)
            end
        cam.End3D2D()
    end
    if f.chrono and vu and dist < 900 then
        local pos = LocalToWorld(Vector(f.plaque.bande and 7.4 or 1.4, (f.large / 2 + (f.modele and 5 or 2) + (f.plaque.bande and 72 or 33)) * (f.plaque.bande and 1 or -1), 66), angle_zero, o, ang)
        cam.Start3D2D(pos, f.face, 0.064)
            Grave(F.DEF[st.id].points and "SCORES DU SOIR" or "TEMPS DU SOIR", "ARK_Fest_TabB", 0, -400, GLACE)
            for i = 1, 5 do
                local e = st.meilleurs[i]
                local y = -400 + i * 138
                if e then
                    Grave(e.court, i == 1 and "ARK_Fest_TabB" or "ARK_Fest_Tab", -350, y, CREME, TEXT_ALIGN_LEFT)
                    Grave(e.temps, "ARK_Fest_TabN", 350, y, i == 1 and BLANC or CREME, TEXT_ALIGN_RIGHT)
                else
                    surface.SetDrawColor(244, 232, 208, 40)
                    surface.DrawRect(-350, y, 700, 3)
                end
            end
        cam.End3D2D()
    end
end

-- ── Le dessin d'une image ───────────────────────────────────────────────────

local CHAUD = Color(255, 190, 104)

local function Passe(ent, m, mat)
    if not m.Mesh then return end
    m.Matrix = mat
    D.Maille = m
    ent:DrawModel()
end

function D.Entree(ent)
    local f = Formes[ent]
    -- l'entité peut arriver avant l'état du festival : on reforme quand le bandeau est connu
    if not f or f.large ~= ent:GetLargeur() or f.portique ~= ent:GetPortique()
        or (not f.etat and F.Stand(ent:GetRang())) then
        if f then D.Oublier(ent) end
        f = Former(ent)
    end
    local dist = EyePos():Distance(ent:GetPos())

    -- le portillon suit l'heure du serveur : qui arrive en cours de route le voit au bon endroit
    local k = math.Clamp((CurTime() - ent:GetDepuis()) / 0.55, 0, 1)
    k = 1 - (1 - k) ^ 3
    if not ent:GetOuvert() then k = 1 - k end

    Passe(ent, f.mailles[1], f.base)
    if dist < 2600 then Passe(ent, f.mailles[2], f.base) end
    if f.modele then Portillon(f, ent:GetPos(), k) end
    if f.blason and dist < 2600 then f.blason:DrawModel() end
    for s = -1, f.modele and -2 or 1, 2 do
        local m = f.mat
        m:Set(f.base)
        m:Translate(Vector(0, s * (f.large / 2 - 1), 0))
        -- le battant part du poteau vers le milieu ; celui de droite est le même, retourné
        m:Rotate(Angle(0, s == -1 and k * TOUR or 180 - k * TOUR, 0))
        Passe(ent, f.mailles[3], m)
        if dist < 1600 then Passe(ent, f.mailles[4], m) end
    end
    D.Maille = nil

    if dist < 4200 then Ecrire(ent, f, dist) end
    local st = F.Stand(ent:GetRang())
    if st and st.ouvert and dist < 2600 then
        render.SetMaterial(lueur)
        for i = 1, #f.ampoules do
            render.DrawSprite(f.ampoules[i], 9, 9, CHAUD)
            if dist < 900 then render.DrawSprite(f.ampoules[i], 3.4, 3.4, BLANC) end
        end
    end
end

