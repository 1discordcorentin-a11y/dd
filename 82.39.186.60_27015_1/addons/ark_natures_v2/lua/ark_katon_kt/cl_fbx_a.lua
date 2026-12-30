-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_fbx_a.lua
-- cl_fbx_a.lua (26/11/2026) : outils « Fire Ball » du Katon A « Tsunami de flammes » (sorts/a.lua), poses PAR-DESSUS l'API publique
-- de cl_fireball.lua (jamais modifiee ici) : FB.Projectile / FB.Placer / FB.Fin (cometes pilotees) et FB.Impact.
--   A.Suivre(cle, maj, fin) : simulation pilotee une fois par image (hook Think, et depuis Dessiner : le banc hors jeu n'a pas de Think) ;
--                             maj(now) rend false (ou plante) -> fin() : toutes les cometes sont rendues (rien ne reste fige hors champ).
--   A.Comete(pos, dir, ech, graine, lum) : comete pilotee ; lum = numero de lumiere partage (une seule lumiere pour toute une vague).
--   A.Ech(p, ech) : taille vivante (la vague grossit : tete, ruban, filaments et etincelles suivent) ; ech ~ 0 = comete eteinte en douceur.
--   A.Etincelle(p, ...) / A.Filament(p, ...) : etincelles (curl noise du pack) et flammes 8x8 semees a la main dans une comete
--                             (crete de la vague) : memes listes que les emetteurs Particle / Flipbook de NS_Projectile_3.
--   A.Volutes(pos, ech, graine, age) : explosion du pack (planche 8x8 en volutes, etincelles, fumee) sans flash ni etoile (age >= 0,3 s).
local S = ARK_KATON_KT
local A = S.FBXA or {}
S.FBXA = A
local max = math.max

A.SUIVIS = A.SUIVIS or {}
function A.Suivre(cle, maj, fin)
    if not A.SUIVIS[cle] then A.SUIVIS[cle] = { maj = maj, fin = fin, der = -1 } end
end
function A.Suivi(cle) return A.SUIVIS[cle] ~= nil end
function A.Pas(cle)
    local s = A.SUIVIS[cle]
    if not s then return end
    local now = CurTime()
    if s.der == now then return end
    s.der = now
    local ok, r = pcall(s.maj, now)
    if not ok and not A.ERR then A.ERR = true print("[ark_katon] fbx_a " .. tostring(r)) end
    if not ok or r == false then
        A.SUIVIS[cle] = nil
        if s.fin then pcall(s.fin) end
    end
end
if hook and hook.Add then
    hook.Add("Think", "ArkKatonFBXA", function() for k in pairs(A.SUIVIS) do A.Pas(k) end end)
end

function A.Comete(pos, dir, ech, graine, lum)
    local FB = S.FBX
    if not FB or not FB.Projectile then return nil end
    local p = FB.Projectile({ pos = pos, dir = dir, ech = max(ech or FB.ECH, 1e-3), graine = graine })
    if p and lum then p.lum = lum end
    return p
end
function A.Ech(p, ech) if p then p.ech = max(ech, 1e-3) end end
function A.Placer(p, pos, dir) local FB = S.FBX if p and FB and FB.Placer then FB.Placer(p, pos, dir) end end
function A.Fin(p) local FB = S.FBX if p and FB and FB.Fin then FB.Fin(p) end end
-- etincelle : position, vitesse (u/s), vie (s), taille 1-6 (x ech de la comete, comme le pack)
function A.Etincelle(p, x, y, z, vx, vy, vz, vie, taille)
    local L = p and p.vivant and p.et
    if type(L) ~= "table" then return end
    L[#L + 1] = { x, y, z, vx, vy, vz, 0, vie, taille }
end
-- flamme 8x8 jouee une fois en 0,3 s, immobile ; taille en uu (x ech) ; sombre = Flipbook001 (plus rouge, plus sombre)
function A.Filament(p, x, y, z, taille, rot, sombre)
    local L = p and p.vivant and (sombre and p.fb1 or p.fb)
    if type(L) ~= "table" then return end
    L[#L + 1] = { x, y, z, 0, taille, rot }
end
-- ruban allege (cout) : ne garde qu'un point sur k des rubans Trail / Trail001 (80 points /s) ; les points gardes sont marques
function A.Alleger(p, k)
    local L = p and p.ruban
    if type(L) ~= "table" then return end
    local j, n = 0, p.alleger or 0
    for i = 1, #L do
        local q = L[i]
        local garde = q.g
        if garde == nil then
            n = n + 1
            garde = n % k == 0
            q.g = garde
        end
        if garde then j = j + 1 L[j] = q end
    end
    for i = #L, j + 1, -1 do L[i] = nil end
    p.alleger = n
end
-- 26/11 (Toshi sur le Katon C : « trop realiste ») : impact STYLISE, sans les ajouts realistes de la bibliotheque : pas de fumee
-- sombre (im.fu), pas de marque brulee au sol (FB.MARQUES) ; la lueur orange a plat sous le choc (1,2 s) est gardee
local function Stylise(im)
    local FB = S.FBX
    if type(im) ~= "table" then return im end
    if type(im.fu) == "table" then im.fu = {} end
    local M = FB and FB.MARQUES
    if im.sol and type(M) == "table" then
        for i = #M, 1, -1 do if type(M[i]) == "table" and M[i][1] == im.sol then table.remove(M, i) end end
    end
    return im
end
A.Stylise = Stylise
function A.Volutes(pos, ech, graine, age)
    local FB = S.FBX
    if FB and FB.Impact then return Stylise(FB.Impact(pos, { ech = ech, graine = graine, age = age or 0.32 })) end
end
function A.Impact(pos, ech, graine)
    local FB = S.FBX
    if FB and FB.Impact then return Stylise(FB.Impact(pos, { ech = ech, graine = graine })) end
end

-- =====================================================================================================================================
-- 26/11 DA de reference x COULEURS UE5 (Toshi : « melange-la avec les couleurs du Katon de UE5 ») : NAPPES MAILLEES couvertes de la matiere
-- du Katon de reference (K07 tornade / K05 brasier : bruit coupe en paliers nets, contours, trous), recoloree creme -> orange -> rouge
-- (outils/fbx/gen_tex_zka.py -> materials/slayn/arkaia/arkaia_katon/zka/).
local MZ = {}
function A.Mat(n)
    if not MZ[n] then MZ[n] = Material("slayn/arkaia/arkaia_katon/zka/" .. n) end
    return MZ[n]
end
local VZ = Vector()
-- grille (ni + 1) x (nj + 1) sommets (tableaux plats, indice i * (nj + 1) + j + 1) : X Y Z, U V, R G B (0..255), AL (0..1)
function A.Grille(mat, ni, nj, X, Y, Zz, U, V, R, G, B, AL)
    local W = nj + 1
    local Q, nq = A.QG or {}, 0
    A.QG = Q
    for i = 0, ni - 1 do
        for j = 0, nj - 1 do
            local k = i * W + j + 1
            if AL[k] + AL[k + 1] + AL[k + W] + AL[k + W + 1] > 0.01 then nq = nq + 1 Q[nq] = k end
        end
    end
    if nq == 0 then return end
    render.SetMaterial(mat)
    local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local q0 = 1
    while q0 <= nq do
        local q1 = math.min(nq, q0 + 7000)
        mesh.Begin(MATERIAL_QUADS, q1 - q0 + 1)
        for q = q0, q1 do
            local k = Q[q]
            for c = 1, 4 do
                local id = (c == 1 and k) or (c == 2 and k + W) or (c == 3 and k + W + 1) or (k + 1)
                VZ:SetUnpacked(X[id], Y[id], Zz[id])
                PO(VZ)
                TC(0, U[id], V[id])
                CO(R[id], G[id], B[id], 255 * math.min(math.max(AL[id], 0), 1))
                AV()
            end
        end
        mesh.End()
        q0 = q1 + 1
    end
end
-- LOT de sprites face camera (haut = haut du monde projete), tries du plus loin au plus proche, dessines par paquets de meme materiau.
-- element : { mat, x, y, z, w, h, rot, u0, v0, u1, v1, r, g, b, a }  (a 0..1 ; u0 > u1 = miroir)
local function TriLoin(p, q) return p[16] > q[16] end
function A.Lot(L, cam)
    local n = #L
    if n == 0 then return end
    local cx, cy, cz = cam.x, cam.y, cam.z
    for i = 1, n do
        local s = L[i]
        local dx, dy, dz = s[2] - cx, s[3] - cy, s[4] - cz
        s[16] = dx * dx + dy * dy + dz * dz
    end
    table.sort(L, TriLoin)
    local sqrt, cos, sin = math.sqrt, math.cos, math.sin
    local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local i = 1
    while i <= n do
        local m = L[i][1]
        local j = i
        while j < n and L[j + 1][1] == m do j = j + 1 end
        render.SetMaterial(m)
        mesh.Begin(MATERIAL_QUADS, j - i + 1)
        for k = i, j do
            local s = L[k]
            local px, py, pz = s[2], s[3], s[4]
            local fx, fy, fz = px - cx, py - cy, pz - cz
            local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
            fx, fy, fz = fx * l, fy * l, fz * l
            local rx, ry = fy, -fx
            l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
            rx, ry = rx * l, ry * l
            local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
            local c, sn = cos(s[7]), sin(s[7])
            local ax, ay, az = (rx * c + ux * sn) * s[5] * 0.5, (ry * c + uy * sn) * s[5] * 0.5, uz * sn * s[5] * 0.5
            local bx, by, bz = (ux * c - rx * sn) * s[6] * 0.5, (uy * c - ry * sn) * s[6] * 0.5, uz * c * s[6] * 0.5
            local r, g, b, a = s[12], s[13], s[14], 255 * math.min(math.max(s[15], 0), 1)
            VZ:SetUnpacked(px - ax + bx, py - ay + by, pz - az + bz) PO(VZ) TC(0, s[8], s[9]) CO(r, g, b, a) AV()
            VZ:SetUnpacked(px + ax + bx, py + ay + by, pz + az + bz) PO(VZ) TC(0, s[10], s[9]) CO(r, g, b, a) AV()
            VZ:SetUnpacked(px + ax - bx, py + ay - by, pz + az - bz) PO(VZ) TC(0, s[10], s[11]) CO(r, g, b, a) AV()
            VZ:SetUnpacked(px - ax - bx, py - ay - by, pz - az - bz) PO(VZ) TC(0, s[8], s[11]) CO(r, g, b, a) AV()
        end
        mesh.End()
        i = j + 1
    end
end
-- angle a l'ecran d'une direction monde (repere du sprite en p) : pour orienter une flamme le long d'un mouvement
function A.AngleEcran(px, py, pz, dx, dy, dz, cam)
    local fx, fy, fz = px - cam.x, py - cam.y, pz - cam.z
    local l = 1 / (math.sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (math.sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    return math.atan2(dx * ux + dy * uy + dz * uz, dx * rx + dy * ry)
end
-- sprite face camera (halo additif)
function A.Sprite(mat, px, py, pz, w, r, g, b, a, cam)
    if a <= 0.004 or w <= 0 then return end
    local fx, fy, fz = px - cam.x, py - cam.y, pz - cam.z
    local l = 1 / (math.sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (math.sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l * w * 0.5, ry * l * w * 0.5
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    render.SetMaterial(mat)
    local al = 255 * math.min(a, 1)
    mesh.Begin(MATERIAL_QUADS, 1)
    VZ:SetUnpacked(px - rx + ux, py - ry + uy, pz + uz) mesh.Position(VZ) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, al) mesh.AdvanceVertex()
    VZ:SetUnpacked(px + rx + ux, py + ry + uy, pz + uz) mesh.Position(VZ) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, al) mesh.AdvanceVertex()
    VZ:SetUnpacked(px + rx - ux, py + ry - uy, pz - uz) mesh.Position(VZ) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, al) mesh.AdvanceVertex()
    VZ:SetUnpacked(px - rx - ux, py - ry - uy, pz - uz) mesh.Position(VZ) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, al) mesh.AdvanceVertex()
    mesh.End()
end

-- =====================================================================================================================================
-- 26/11 soir (Toshi : « ça fait plat / cheap », « les couleurs ») : les elements de reference sont dessines DANS LE CHAMP HDR de cl_fireball.lua
-- (emissif / K, halo, exposition et tonemapper d'Unreal : coeur creme, orange sature, bord rouge profond, vrai bloom), SANS modifier
-- cl_fireball.lua : FB.Rendu est enveloppe (meme methode que cl_fbx_d.lua, les deux enveloppes s'enchainent) ; nos dessins passent juste
-- apres l'effacement du champ. Sans systeme FB vivant, le hook de la bibliotheque ne rend rien : notre hook appelle alors FB.Rendu.
--   A.DansChamp(fn) : fn() appelee dans le champ pendant l'image en cours (a redemander a chaque image)
--   dans fn : A.ChGrille(mat, ni, nj, X, Y, Z, U, V, AL, er, eg) (nappe, emissif uniforme), A.ChSprites(L) (lot trie), A.ChPlein()
local FBm = S.FBX
local G22 = 1 / 2.2
local ITMS, BCOV = 1, 255
local AVF, cleAV = {}, nil
local function Cle() return FrameNumber and FrameNumber() or CurTime() end
function A.DansChamp(fn)
    local c = Cle()
    if cleAV ~= c then cleAV = c for i = #AVF, 1, -1 do AVF[i] = nil end end
    AVF[#AVF + 1] = fn
end
local function Actif() return cleAV == Cle() and #AVF > 0 end
local function Enc(v) v = v * ITMS if v <= 0 then return 0 end if v >= 1 then return 255 end return 255 * v ^ G22 end
local function Teinte(er, eg)
    local r, g = er / FBm.K, eg / FBm.KG
    local m = math.max(r, g)
    if m <= 1 then return Enc(r), Enc(g), 0, 0, 0 end
    r, g = r / m, g / m
    local reste = m - 1
    local nx = math.min(12, math.ceil(reste - 1e-6))
    local f = math.min(reste, nx) / nx
    return Enc(r), Enc(g), nx, Enc(r * f), Enc(g * f)
end
-- tampons : quads « over » (couverture BCOV) et quads additifs (energie au-dela de K), par materiau
local QB, NQB, QAB, NQAB, CURM = {}, 0, {}, 0, nil
local function ViderB(B, N)
    local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local i0 = 0
    while i0 < N do
        local nb = math.min(6000, N - i0)
        mesh.Begin(MATERIAL_QUADS, nb)
        for q = i0, i0 + nb - 1 do
            local b = q * 24
            local r, g, bl, a = B[b + 21], B[b + 22], B[b + 23], B[b + 24]
            for k = 0, 3 do
                local o = b + k * 5
                VZ:SetUnpacked(B[o + 1], B[o + 2], B[o + 3]) PO(VZ) TC(0, B[o + 4], B[o + 5]) CO(r, g, bl, a) AV()
            end
        end
        mesh.End()
        i0 = i0 + nb
    end
end
function A.ChPlein()
    if CURM and NQB > 0 then render.SetMaterial(A.Mat(CURM)) ViderB(QB, NQB) end
    if CURM and NQAB > 0 then render.SetMaterial(A.Mat(CURM .. "_add")) ViderB(QAB, NQAB) end
    NQB, NQAB = 0, 0
end
local function Couche(n) if CURM ~= n then A.ChPlein() CURM = n end end
local function Q4(B, n, x1, y1, z1, u1, v1, x2, y2, z2, u2, v2, x3, y3, z3, u3, v3, x4, y4, z4, u4, v4, r, g, b, a)
    local o = n * 24
    B[o + 1], B[o + 2], B[o + 3], B[o + 4], B[o + 5] = x1, y1, z1, u1, v1
    B[o + 6], B[o + 7], B[o + 8], B[o + 9], B[o + 10] = x2, y2, z2, u2, v2
    B[o + 11], B[o + 12], B[o + 13], B[o + 14], B[o + 15] = x3, y3, z3, u3, v3
    B[o + 16], B[o + 17], B[o + 18], B[o + 19], B[o + 20] = x4, y4, z4, u4, v4
    B[o + 21], B[o + 22], B[o + 23], B[o + 24] = r, g, b, a
end
local function Poser4(x1, y1, z1, u1, v1, x2, y2, z2, u2, v2, x3, y3, z3, u3, v3, x4, y4, z4, u4, v4, er, eg, al)
    if al <= 0.003 then return end
    local r, g, nx, ra, ga = Teinte(er, eg)
    local n = math.min(5, math.ceil(al - 1e-6))
    local a = 255 * math.min(1, al / n)
    for _ = 1, n do Q4(QB, NQB, x1, y1, z1, u1, v1, x2, y2, z2, u2, v2, x3, y3, z3, u3, v3, x4, y4, z4, u4, v4, r, g, BCOV, a) NQB = NQB + 1 end
    local aa = 255 * math.min(1, al)
    for _ = 1, nx do Q4(QAB, NQAB, x1, y1, z1, u1, v1, x2, y2, z2, u2, v2, x3, y3, z3, u3, v3, x4, y4, z4, u4, v4, ra, ga, 0, aa) NQAB = NQAB + 1 end
end
-- nappe maillee dans le champ : emissif uniforme (er, eg), alpha par quad (moyenne des 4 sommets)
function A.ChGrille(mat, ni, nj, X, Y, Zz, U, V, AL, er, eg)
    Couche(mat)
    local W = nj + 1
    for i = 0, ni - 1 do
        for j = 0, nj - 1 do
            local k = i * W + j + 1
            local a = (AL[k] + AL[k + 1] + AL[k + W] + AL[k + W + 1]) * 0.25
            if a > 0.004 then
                local k2, k3, k4 = k + W, k + W + 1, k + 1
                Poser4(X[k], Y[k], Zz[k], U[k], V[k], X[k2], Y[k2], Zz[k2], U[k2], V[k2], X[k3], Y[k3], Zz[k3], U[k3], V[k3], X[k4], Y[k4], Zz[k4], U[k4], V[k4], er, eg, a)
            end
        end
    end
end
-- lot de sprites dans le champ : { mat, x, y, z, w, h, rot, u0, v0, u1, v1, er, eg, al } tries du plus loin au plus proche
local function TriLoin2(p, q) return p[16] > q[16] end
function A.ChSprites(L)
    local n = #L
    if n == 0 then return end
    local cam = EyePos()
    local cx, cy, cz = cam.x, cam.y, cam.z
    for i = 1, n do
        local s = L[i]
        local dx, dy, dz = s[2] - cx, s[3] - cy, s[4] - cz
        s[16] = dx * dx + dy * dy + dz * dz
    end
    table.sort(L, TriLoin2)
    local sqrt, cos, sin = math.sqrt, math.cos, math.sin
    for k = 1, n do
        local s = L[k]
        Couche(s[1])
        local px, py, pz = s[2], s[3], s[4]
        local fx, fy, fz = px - cx, py - cy, pz - cz
        local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
        fx, fy, fz = fx * l, fy * l, fz * l
        local rx, ry = fy, -fx
        l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
        rx, ry = rx * l, ry * l
        local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
        local c, sn = cos(s[7]), sin(s[7])
        local ax, ay, az = (rx * c + ux * sn) * s[5] * 0.5, (ry * c + uy * sn) * s[5] * 0.5, uz * sn * s[5] * 0.5
        local bx, by, bz = (ux * c - rx * sn) * s[6] * 0.5, (uy * c - ry * sn) * s[6] * 0.5, uz * c * s[6] * 0.5
        Poser4(px - ax + bx, py - ay + by, pz - az + bz, s[8], s[9], px + ax + bx, py + ay + by, pz + az + bz, s[10], s[9],
            px + ax - bx, py + ay - by, pz + az - bz, s[10], s[11], px - ax - bx, py - ay - by, pz - az - bz, s[8], s[11], s[12], s[13], s[14])
    end
end
local function Passer()
    if not Actif() then return end
    ITMS = 1 / (FBm.TMS or 1)
    BCOV = 255 * math.min(1, ITMS) ^ G22
    CURM, NQB, NQAB = nil, 0, 0
    for _, fn in ipairs(AVF) do
        local ok, err = pcall(fn)
        if not ok and not A.ERRC then A.ERRC = true print("[ark_katon] fbx_a champ " .. tostring(err)) end
    end
    pcall(A.ChPlein)
    CURM, NQB, NQAB = nil, 0, 0
end
function A.Brancher()
    if not FBm then return end
    if FBm.Rendu and FBm.Rendu ~= A.RenduW then
        local vieux = FBm.Rendu
        A.RenduW = function(...)
            if not Actif() then return vieux(...) end
            local RC = render.Clear
            local f1 = false
            render.Clear = function(...)
                RC(...)
                if not f1 then f1 = true Passer() end
            end
            local ok, err = pcall(vieux, ...)
            render.Clear = RC
            if not ok then error(err, 0) end
        end
        FBm.Rendu = A.RenduW
    end
    if ARK_MOCK_FBX and ARK_MOCK_FBX ~= A.MockW then
        local vm = ARK_MOCK_FBX
        A.MockW = function(fn, fb) return vm(function() Passer() fn() end, fb) end
        ARK_MOCK_FBX = A.MockW
    end
end
A.Brancher()
-- sans systeme FB vivant, le hook de la bibliotheque sort avant FB.Rendu : on le lance nous-memes (une fois par image)
if hook and hook.Add and FBm then
    hook.Add("PostDrawTranslucentRenderables", "ArkKatonFBXA_Champ", function(prof, ciel, ciel3d)
        if prof or ciel or ciel3d then return end
        if not Actif() or #FBm.SYS > 0 then return end
        A.Brancher()
        if ARK_MOCK_FBX then ARK_MOCK_FBX(function() end, FBm) return end
        FBm.Rendu()
    end)
end

