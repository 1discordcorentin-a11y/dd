-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/cl_dessin.lua
-- cl_dessin.lua (10/12/2026, optimisation du kit) : dessin commun des rangs D, C, B, A (client) : MEMES triangles qu'avant, calcules en nombres
-- (plus de Vector par sommet), listes reutilisees d'une image a l'autre, rien hors du champ de la camera ; modeles et matieres prets des l'entree
-- en jeu, une petite etape par image ; aucun hook ne reste hors d'un sort. Preuve : outils\optim_kit\equivalence_kit.lua.
local B = ARK_BUKIJUTSU
local G = {}
B.DES = G
-- LuaJIT recompile sans fin les grandes boucles pleines d'appels au moteur (pics de 6 a 14 ms mesures sur le rang S) : interprete = regulier
if jit and jit.off then jit.off(true, true) end
local sin, cos, floor, max, min, pi, sqrt, abs = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.sqrt, math.abs
local TC, CO, AV = mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local PO, M_Debut, M_Fin, SetMat = mesh.Position, mesh.Begin, mesh.End, render.SetMaterial
local QUADS = MATERIAL_QUADS

-- ------------------------------------------------------------------------------------------------ camera
local CX, CY, CZ = 0, 0, 0
local FX, FY, FZ, RX, RY, RZ, UX, UY, UZ = 1, 0, 0, 0, -1, 0, 0, 0, 1
local cH, sH, cV, sV = 0, 1, 0, 1
local tri = true
G.TRI_CHAMP = true                                                            -- false : tout dessiner (essais)
function G.Camera(c)                                                           -- a appeler au debut de chaque dessin (position de l'oeil)
    CX, CY, CZ = c.x, c.y, c.z
    local a = EyeAngles()
    local f, r, u = a:Forward(), a:Right(), a:Up()
    FX, FY, FZ, RX, RY, RZ, UX, UY, UZ = f.x, f.y, f.z, r.x, r.y, r.z, u.x, u.y, u.z
    local v = G.TRI_CHAMP and render.GetViewSetup and render.GetViewSetup()
    tri = v and v.fov and v.width and v.height and v.width > 0 and v.height > 0 and v.fov > 1 and v.fov < 175 or false
    if tri then                                                                 -- fov = angle horizontal reel ; marge de 6 %
        local as = v.width / v.height
        local tH = math.tan(math.rad(max(v.fov, v.fov_unscaled or v.fov)) / 2) * 1.06
        local tV = tH / min(as, v.aspect and v.aspect > 0 and v.aspect or as)
        cH = 1 / sqrt(1 + tH * tH)
        sH = tH * cH
        cV = 1 / sqrt(1 + tV * tV)
        sV = tV * cV
    end
    return CX, CY, CZ
end
-- la boule (x y z, rayon r) touche-t-elle le champ de la camera ?
local function Vu(x, y, z, r)
    if not tri then return true end
    x, y, z = x - CX, y - CY, z - CZ
    local p = x * FX + y * FY + z * FZ
    if p < -r then return false end
    local q = x * RX + y * RY + z * RZ
    if q < 0 then q = -q end
    if q * cH - p * sH > r then return false end
    q = x * UX + y * UY + z * UZ
    if q < 0 then q = -q end
    return q * cV - p * sV <= r
end
G.Vu = Vu
-- un nuage de n boules (x, y, z, r a la suite dans L) peut-il toucher le champ ? faux seulement si un bord de l'ecran (ou l'arriere) les rejette TOUTES
function G.VuNuage(L, n)
    if not tri then return true end
    local d, g, h, b, a = true, true, true, true, true
    for i = 1, n * 4, 4 do
        local x, y, z, r = L[i] - CX, L[i + 1] - CY, L[i + 2] - CZ, L[i + 3]
        local p, q, k = x * FX + y * FY + z * FZ, x * RX + y * RY + z * RZ, x * UX + y * UY + z * UZ
        if p >= -r then a = false end
        if q * cH - p * sH <= r then d = false end
        if -q * cH - p * sH <= r then g = false end
        if k * cV - p * sV <= r then h = false end
        if -k * cV - p * sV <= r then b = false end
    end
    return not (a or d or g or h or b)
end
-- axes d'une image face a la camera : droite (dx dy 0), haut (hx hy hz), avant (fx fy fz)
local function Axes(x, y, z)
    local fx, fy, fz = x - CX, y - CY, z - CZ
    local l = sqrt(fx * fx + fy * fy + fz * fz)
    if l > 0 then fx, fy, fz = fx / l, fy / l, fz / l end
    local dx, dy = fy, -fx
    l = dx * dx + dy * dy
    if l < 1e-4 then dx, dy = 1, 0 else l = sqrt(l) dx, dy = dx / l, dy / l end
    return dx, dy, dy * fz, -dx * fz, dx * fy - dy * fx, fx, fy, fz
end
G.Axes = Axes

-- ------------------------------------------------------------------------------------------------ liste plate de carres (20 nombres par carre)
local L, n = {}, 0
for i = 1, 8000 do L[i] = 0 end
G.L = L
-- envoie la liste d'un coup avec une matiere, puis la vide (ordre garde)
local function Emettre(mat)
    if n == 0 then return end
    SetMat(mat)
    local d = 0
    while d < n do
        local lot = min(n - d, 2000)
        M_Debut(QUADS, lot)
        for i = d * 20, (d + lot - 1) * 20, 20 do
            local u0, v0, u1, v1, r, g, b, a = L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17], L[i + 18], L[i + 19], L[i + 20]
            PO(L[i + 1], L[i + 2], L[i + 3]) TC(0, u0, v0) CO(r, g, b, a) AV()
            PO(L[i + 4], L[i + 5], L[i + 6]) TC(0, u1, v0) CO(r, g, b, a) AV()
            PO(L[i + 7], L[i + 8], L[i + 9]) TC(0, u1, v1) CO(r, g, b, a) AV()
            PO(L[i + 10], L[i + 11], L[i + 12]) TC(0, u0, v1) CO(r, g, b, a) AV()
        end
        M_Fin()
        d = d + lot
    end
    n = 0
end
G.Emettre = Emettre
-- un carre par ses 4 coins
local function Coins(ax, ay, az, bx, by, bz, cx, cy, cz, dx, dy, dz, u0, v0, u1, v1, r, g, b, a)
    local i = n * 20
    n = n + 1
    L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6], L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12] = ax, ay, az, bx, by, bz, cx, cy, cz, dx, dy, dz
    L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17], L[i + 18], L[i + 19], L[i + 20] = u0, v0, u1, v1, r, g, b, a
end
G.Coins = Coins
-- image face a la camera, demi-taille S, tournee de rot
local function Sprite(x, y, z, S, rot, u0, v0, u1, v1, r, g, b, a)
    if a <= 0 and r + g + b <= 0 or not Vu(x, y, z, abs(S) * 1.4143) then return end
    local dx, dy, hx, hy, hz = Axes(x, y, z)
    local dz = 0
    if rot ~= 0 then
        local ca, sa = cos(rot), sin(rot)
        dx, dy, dz, hx, hy, hz = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa, hx * ca - dx * sa, hy * ca - dy * sa, hz * ca
    end
    dx, dy, dz, hx, hy, hz = dx * S, dy * S, dz * S, hx * S, hy * S, hz * S
    Coins(x - dx + hx, y - dy + hy, z - dz + hz, x + dx + hx, y + dy + hy, z + dz + hz, x + dx - hx, y + dy - hy, z + dz - hz, x - dx - hx, y - dy - hy, z - dz - hz, u0, v0, u1, v1, r, g, b, a)
end
G.Sprite = Sprite
-- fumee cel de Storm (planches 8 x 8 lues colonne par colonne) : x = 0..1 sur la vie de la bouffee
function G.Fumee(x, y, z, u, S, rot, deux, r, g, b, a)
    if u < 0 or u >= 1 then return end
    local N = deux and 63 or 64
    local k = min(N - 1, floor(u * N))
    local u0, v0 = floor(k / 8) * 0.125, (k % 8) * 0.125
    Sprite(x, y, z, S, rot, u0, v0, u0 + 0.125, v0 + 0.125, r, g, b, a)
end
-- disque texture a plat
function G.Disque(x, y, z, rayon, rot, a, r, g, b)
    if not Vu(x, y, z, rayon * 1.4143) then return end
    local cx, cy = cos(rot) * rayon, sin(rot) * rayon
    Coins(x - cx - cy, y - cy + cx, z, x + cx - cy, y + cy + cx, z, x + cx + cy, y + cy - cx, z, x - cx + cy, y - cy - cx, z, 0, 0, 1, 1, r, g, b, a)
end
-- couronne de n carres (anneau au sol, gerbe) : bord haut (r1, z1), bord bas (r0, z0) ; u par carre : k / n * ku, ou 0..1 sur chaque carre (ku nul)
function G.Couronne(mat, x, y, z, r1, z1, r0, z0, nb, tour, ku, r, g, b, a)
    local R = max(abs(r0), abs(r1))
    if not Vu(x, y, z + (z0 + z1) * 0.5, sqrt(R * R + (z1 - z0) * (z1 - z0) * 0.25)) then return end
    SetMat(mat)
    M_Debut(QUADS, nb)
    local c0, s0 = cos(tour), sin(tour)
    for k = 0, nb - 1 do
        local a1 = (k + 1) / nb * 2 * pi + tour
        local c1, s1 = cos(a1), sin(a1)
        local u0, u1 = 0, 1
        if ku then u0, u1 = k / nb * ku, (k + 1) / nb * ku end
        PO(x + c0 * r1, y + s0 * r1, z + z1) TC(0, u0, 0) CO(r, g, b, a) AV()
        PO(x + c1 * r1, y + s1 * r1, z + z1) TC(0, u1, 0) CO(r, g, b, a) AV()
        PO(x + c1 * r0, y + s1 * r0, z + z0) TC(0, u1, 1) CO(r, g, b, a) AV()
        PO(x + c0 * r0, y + s0 * r0, z + z0) TC(0, u0, 1) CO(r, g, b, a) AV()
        c0, s0 = c1, s1
    end
    M_Fin()
end

-- ------------------------------------------------------------------------------------------------ « pof » d'invocation du jeu
local M_POINTE = Material("ark_bukijutsu/fx/bk_pointe")
local M_POF = Material("ark_bukijutsu/fx/bk_pof")
local H = B.H or function(i, g) local x = sin(i * 12.9898 + (g or 0) * 78.233) * 43758.5453 return x - floor(x) end
G.H = H
function G.Pof(x, y, z, age, R, g)
    if age < 0 or age >= 0.40 or not Vu(x, y, z, R * 2.4) then return end
    local dx, dy, hx, hy, hz, fx, fy, fz = Axes(x, y, z)
    if age < 0.30 then
        local q = age / 0.30
        local s = q < 0.26 and (q / 0.26) or (1 - (q - 0.26) / 0.74)
        s = s ^ 0.6
        local al = 255 * min(1, (1 - q) * 2.5)
        for k = 1, 8 do
            local a = (k - 1) / 8 * 2 * pi + (H(k, g) - 0.5) * 0.55
            local ca, sa = cos(a), sin(a)
            local ex, ey, ez = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa
            local Lg = R * (0.85 + 0.5 * H(k + 10, g)) * s
            local W = Lg * 0.5
            local tx, ty, tz = (hx * ca - dx * sa) * W, (hy * ca - dy * sa) * W, hz * ca * W
            local bx, by, bz = x + ex * R * 0.18, y + ey * R * 0.18, z + ez * R * 0.18
            local px, py, pz = bx + ex * Lg, by + ey * Lg, bz + ez * Lg
            Coins(px - tx, py - ty, pz - tz, px + tx, py + ty, pz + tz, bx + tx, by + ty, bz + tz, bx - tx, by - ty, bz - tz, 0, 0, 1, 1, 255, 255, 255, al)
        end
        Emettre(M_POINTE)
    end
    local im = min(11, floor(age / 0.40 * 12))
    local u0, v0 = (im % 4) * 0.25, floor(im / 4) * 0.25
    local S = R * (0.95 + 0.35 * age / 0.40)
    local ox, oy, oz = x + (dx - hx) * 0.07 * S + fx * 1.5, y + (dy - hy) * 0.07 * S + fy * 1.5, z - hz * 0.07 * S + fz * 1.5
    local S1 = S * 1.04
    Coins(ox + (hx - dx) * S1, oy + (hy - dy) * S1, oz + hz * S1, ox + (dx + hx) * S1, oy + (dy + hy) * S1, oz + hz * S1,
        ox + (dx - hx) * S1, oy + (dy - hy) * S1, oz - hz * S1, ox - (dx + hx) * S1, oy - (dy + hy) * S1, oz - hz * S1, u0, v0, u0 + 0.25, v0 + 0.25, 168, 176, 190, 255)   -- ombre cel
    Coins(x + (hx - dx) * S, y + (hy - dy) * S, z + hz * S, x + (dx + hx) * S, y + (dy + hy) * S, z + hz * S,
        x + (dx - hx) * S, y + (dy - hy) * S, z - hz * S, x - (dx + hx) * S, y - (dy + hy) * S, z - hz * S, u0, v0, u0 + 0.25, v0 + 0.25, 255, 255, 255, 255)
    Emettre(M_POF)
end
-- meme fonction avec des Vector (M1, anciens appels) : la camera est relue
function G.PofV(c, age, R, cam, g)
    G.Camera(cam)
    G.Pof(c.x, c.y, c.z, age, R, g)
end

-- ------------------------------------------------------------------------------------------------ modeles partages
-- un seul ClientsideModel par arme, redessine autant de fois qu'il faut (avant : un par projectile et par lancer, crees au tir)
local UN = {}                                                                 -- [modele][echelle]
function G.Arme(mdl, ech)
    local T = UN[mdl]
    if not T then T = {} UN[mdl] = T end
    local m = T[ech or 1]
    if IsValid(m) then return m end
    m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    if ech then m:SetModelScale(ech, 0) end
    for i, nom in ipairs(m:GetMaterials()) do                                 -- armes v3 (materials/ark_bukijutsu/v3)
        if not string.find(nom, "contour", 1, true) then
            local v = "ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom)
            if not Material(v):IsError() then m:SetSubMaterial(i - 1, v) end
        end
    end
    T[ech or 1] = m
    return m
end
-- modeles d'un lancer (rouleau, spirale, boule) : rendus a la fin du sort et repris par le suivant ; 2 gardes au plus de chaque
local LIBRES = {}
function G.Prendre(cle, creer)
    local T = LIBRES[cle]
    while T and #T > 0 do
        local m = table.remove(T)
        if IsValid(m) then return m end
    end
    return creer()
end
function G.Rendre(cle, m)
    if not IsValid(m) then return end
    local T = LIBRES[cle] or {}
    LIBRES[cle] = T
    if #T < 2 then T[#T + 1] = m else m:Remove() end
end

-- ------------------------------------------------------------------------------------------------ preparation a l'entree en jeu
-- une etape par image, puis le hook disparait : au premier lancer il n'y a plus rien a construire
local ETAPES, etape = {}, 0
function G.Etape(f) ETAPES[#ETAPES + 1] = f end
local function Avancer()
    etape = etape + 1
    local f = ETAPES[etape]
    if f then f() end
    if etape >= #ETAPES then hook.Remove("Think", "ArkBukijutsu_Precharge") end
end
function G.ToutPreparer() while etape < #ETAPES do Avancer() end end
local anims = false
local function Partir()
    if not anims then                                                           -- modeles d'anims du kit (lanceur et victimes)
        anims = true
        for seq in pairs(B.ANIMS or {}) do                                     -- 12/12 : inutile quand le proxy est coupe
            G.Etape(function() if B.ProxyInfoSeq and not (B.ProxyCoupe and B.ProxyCoupe()) then B.ProxyInfoSeq(seq) end end)
        end
    end
    if etape < #ETAPES then hook.Add("Think", "ArkBukijutsu_Precharge", Avancer) end
end
hook.Add("InitPostEntity", "ArkBukijutsu_Precharge", function() timer.Simple(1.5, Partir) end)
timer.Simple(0, function() if IsValid(LocalPlayer()) then Partir() end end)      -- (fichier recharge en cours de jeu)
function G.Sons(T) for _, s in ipairs(T) do G.Etape(function() util.PrecacheSound(B.SONS .. s) end) end end
-- sens de la colonne « droite » des matrices, lu dans le jeu
do
    local m = Matrix()
    m:SetRight(Vector(0, -1, 0))
    local _, _, _, _, _, e22 = m:Unpack()
    G.SIGNE_Y = e22 and e22 < 0 and -1 or 1
end
if jit and jit.on then for _, f in ipairs({ Vu, Axes, Coins, G.VuNuage }) do jit.on(f) end end      -- petits calculs sans appel au moteur : compiles

