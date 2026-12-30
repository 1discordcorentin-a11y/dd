-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/fx/cl_sk.lua
-- ark_saiken/fx/cl_sk.lua (25/11/2026) : briques de rendu de Saiken (bave, acide, gaz, bulle), maillages Lua (mesh.Begin), tout est deterministe.
-- Couleurs : bave = blanc lavande (modele Storm 3skneffect01), acide = jaune-vert pale (3skneff1_liq00), gaz = lavande a coeur acide.
if SERVER then return end
local E = ARK_SAIKEN
local K = {}
E.K = K
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local DOS = "slayn/arkaia/arkaia_saiken/fx/"
local MATS = {}
function K.M(n)
    if not MATS[n] then MATS[n] = Material(DOS .. n) end
    return MATS[n]
end
function K.L(a, b, x)
    local t = (x - a) / (b - a)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return t * t * (3 - 2 * t)
end
local L = K.L
function K.H(i, k)
    local x = sin(i * 12.9898 + (k or 0) * 78.233) * 43758.5453
    return x - floor(x)
end
local H = K.H
K.BAVE = { { 246, 245, 255 }, { 196, 193, 224 } }
K.ACIDE = { { 246, 255, 205 }, { 150, 190, 70 } }
K.GAZ_HAUT, K.GAZ_BAS = { 236, 232, 250 }, { 214, 236, 150 }

-- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
local function Sommet(x, y, z, u, v, r, g, b, a)
    mesh.Position(x, y, z)
    mesh.TexCoord(0, u, v)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end

-- 08/12 (optimisation) : REJET HORS CHAMP. Seulement pendant le hook ArkSaiken_FX (plus bas) et dans la vue principale (aucune
-- cible de rendu). Les briques sautent alors :
--   - une brique entiere dont la boule englobante est hors de la pyramide de vue ;
--   - sinon, chaque quad dont les 4 sommets sont du mauvais cote d'un MEME plan de cette pyramide.
-- La pyramide est ELARGIE de 15 %, sommet a l'oeil : champ reel quand vs.fov et vs.fov_unscaled le confirment, sinon fov lu des
-- deux facons comme dans ark_futon_yu/cl_rendu.lua (voir VueMaj).
-- Ce qui est saute est donc hors de l'ecran, et l'image ne change pas.
-- Hors de ce hook (cl_partiel, cl_fuinjutsu...), dans une autre cible de rendu (eau, camera), ou avec ARK_SAIKEN_REJET = false :
-- aucun rejet, flux identique a avant.
local band = bit.band
local VC, VD = false, false                         -- rejet actif ; vue a calculer (le hook la demande, la 1re brique la calcule :
                                                    -- rien n'est alloue chez les clients sans effet Saiken)
local VEX, VEY, VEZ, VFX, VFY, VFZ, VRX, VRY, VRZ, VUX, VUY, VUZ, VTX, VTY, VKX, VKY = 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1
local function VueMaj()
    VC, VD = false, false
    if ARK_SAIKEN_REJET == false or render.GetRenderTarget() ~= nil then return end
    local okv, vs = pcall(render.GetViewSetup)
    local fov = 90
    if okv and type(vs) == "table" and tonumber(vs.fov) and vs.fov > 1 and vs.fov < 179 then fov = vs.fov end
    local th = math.tan(math.rad(fov) * 0.5)
    local W, Hh = ScrW(), ScrH()
    if not (W and Hh and W > 0 and Hh > 0) then W, Hh = 1280, 720 end
    local asp = W / Hh
    local an = EyeAngles()
    local f, r, u = an:Forward(), an:Right(), an:Up()
    VFX, VFY, VFZ, VRX, VRY, VRZ, VUX, VUY, VUZ = f.x, f.y, f.z, r.x, r.y, r.z, u.x, u.y, u.z
    -- 08/12 (conversation FPS) : vs.fov est deja le fov HORIZONTAL reel (vs.fov_unscaled = celui du 4:3, mis a l'echelle de la
    -- largeur par le moteur) ; si les deux le confirment a 1 degre pres, pyramide du champ reel + 15 % ; sinon (ou avec
    -- ARK_SAIKEN_PYR = false) l'ancienne lecture large (fov lu des deux facons)
    local fu = okv and type(vs) == "table" and tonumber(vs.fov_unscaled)
    if ARK_SAIKEN_PYR ~= false and fu and fu > 1 and fu < 179 and fov == vs.fov
        and abs(math.deg(2 * math.atan(math.tan(math.rad(fu) * 0.5) * asp * 0.75)) - fov) <= 1 then
        VTX, VTY = th * 1.15, th / asp * 1.15
    else
        VTX, VTY = th * max(1, 0.75 * asp) * 1.15, th * max(1 / asp, 0.75) * 1.15
    end
    VKX, VKY = sqrt(1 + VTX * VTX), sqrt(1 + VTY * VTY)
    VC = true
end
local function Oeil(p) VEX, VEY, VEZ = p.x, p.y, p.z end
-- code d'un sommet : un bit par plan dont il est du mauvais cote (1 droite, 2 gauche, 4 haut, 8 bas, 16 derriere l'oeil)
local function Code(x, y, z)
    local dx, dy, dz = x - VEX, y - VEY, z - VEZ
    local fw = dx * VFX + dy * VFY + dz * VFZ
    local rt = dx * VRX + dy * VRY + dz * VRZ
    local up = dx * VUX + dy * VUY + dz * VUZ
    local c, lx, ly = 0, VTX * fw, VTY * fw
    if rt > lx then c = 1 end
    if -rt > lx then c = c + 2 end
    if up > ly then c = c + 4 end
    if -up > ly then c = c + 8 end
    if fw < 0 then c = c + 16 end
    return c
end
-- boule (centre, rayon) : 0 toute dans la pyramide, 1 a cheval, 2 toute dehors
local function Boule(x, y, z, rad)
    local dx, dy, dz = x - VEX, y - VEY, z - VEZ
    local fw = dx * VFX + dy * VFY + dz * VFZ
    local rt = dx * VRX + dy * VRY + dz * VRZ
    local up = dx * VUX + dy * VUY + dz * VUZ
    local mx, my, lx, ly = rad * VKX, rad * VKY, VTX * fw, VTY * fw
    local a1, a2, a3, a4 = rt - lx, -rt - lx, up - ly, -up - ly
    if a1 > mx or a2 > mx or a3 > my or a4 > my or fw < -rad then return 2 end
    if a1 < -mx and a2 < -mx and a3 < -my and a4 < -my and fw > rad then return 0 end
    return 1
end
K.VueCode, K.VueBoule = Code, Boule
function K.VueActive() if VD then VueMaj() end return VC end
local OC, QA, QB = {}, {}, {}                       -- codes des sommets, quads gardes (2 indices)

-- TUBE : pts = { {x, y, z, rayon, alpha} ... } ; o = { mat, c = {clair, bord}, a, ns, eu (longueur d'une repetition), ou (defilement), apl (aplatissement) }
local PX, PY, PZ, NX, NY, NZ = {}, {}, {}, {}, {}, {}
local TCR, TCG, TCB, TCA = {}, {}, {}, {}           -- K.Tube : couleur et alpha par point (06/12)
local TBC, TBS = {}, {}                             -- K.Tube : cos / sin de l'anneau (08/12)
function K.Tube(pts, cam, o)
    local n, ns = #pts, o.ns or 10
    local a = o.a or 1
    if n < 3 or a <= 0.01 then return end
    local c1, c2 = o.c[1], o.c[2]
    local apl = o.apl or 1
    local cul = 0                                   -- 08/12 : rejet hors champ (0 rien, 1 par quad)
    if VD then VueMaj() end
    if VC then
        local x0, y0, z0, x1, y1, z1, rm = 1e30, 1e30, 1e30, -1e30, -1e30, -1e30, 0
        for i = 1, n do
            local p = pts[i]
            local x, y, z, r = p[1], p[2], p[3], abs(p[4])
            if x < x0 then x0 = x end
            if x > x1 then x1 = x end
            if y < y0 then y0 = y end
            if y > y1 then y1 = y end
            if z < z0 then z0 = z end
            if z > z1 then z1 = z end
            if r > rm then rm = r end
        end
        local hx, hy, hz = (x1 - x0) * 0.5, (y1 - y0) * 0.5, (z1 - z0) * 0.5
        cul = Boule(x0 + hx, y0 + hy, z0 + hz, sqrt(hx * hx + hy * hy + hz * hz) + rm * max(1, abs(apl)) + 1)
        if cul == 2 then render.SetMaterial(K.M(o.mat or "sk_bave")) return end
    end
    -- repere transporte
    local ux, uy, uz
    local id = 0
    local s, S = 0, {}
    -- 08/12 (optimisation) : cos/sin de l'anneau calcules une fois par appel (avant : une fois par point), memes formules
    for k = 0, ns do
        local an = k / ns * 2 * pi
        TBC[k], TBS[k] = cos(an), sin(an) * apl
    end
    for i = 1, n do
        local p, q0, q1 = pts[i], pts[max(i - 1, 1)], pts[min(i + 1, n)]
        local tx, ty, tz = q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3]
        local l = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / l, ty / l, tz / l
        if not ux then
            if abs(tz) < 0.9 then ux, uy, uz = ty, -tx, 0 else ux, uy, uz = 1, 0, 0 end
        end
        local d = ux * tx + uy * ty + uz * tz
        ux, uy, uz = ux - tx * d, uy - ty * d, uz - tz * d
        l = sqrt(ux * ux + uy * uy + uz * uz) + 1e-6
        ux, uy, uz = ux / l, uy / l, uz / l
        local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
        if i > 1 then s = s + sqrt((p[1] - q0[1]) ^ 2 + (p[2] - q0[2]) ^ 2 + (p[3] - q0[3]) ^ 2) end
        S[i] = s
        for k = 0, ns do
            id = id + 1
            local ca, sa = TBC[k], TBS[k]
            local nx, ny, nz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
            PX[id], PY[id], PZ[id] = p[1] + nx * p[4], p[2] + ny * p[4], p[3] + nz * p[4]
            NX[id], NY[id], NZ[id] = nx, ny, nz
            if cul == 1 then OC[id] = Code(PX[id], PY[id], PZ[id]) end
        end
    end
    local eu, ou = o.eu or 260, o.ou or 0
    render.SetMaterial(K.M(o.mat or "sk_bave"))
    local N = (n - 1) * ns
    local cx, cy, cz = cam.x, cam.y, cam.z
    -- 06/12 (optimisation) : couleur et alpha de chaque point calcules une fois (avant : 4 fois, un par quad), memes formules
    for i = 1, n do
        local ai = 255 * a * (pts[i][5] or 1)
        for k = 0, ns do
            local j = (i - 1) * (ns + 1) + k + 1
            local x, y, z = PX[j], PY[j], PZ[j]
            local vx, vy, vz = cx - x, cy - y, cz - z
            local l = sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
            local f = 1 - abs((NX[j] * vx + NY[j] * vy + NZ[j] * vz) / l)
            local e = L(0.30, 0.92, f)
            local ha = 1 + 0.14 * max(NZ[j], 0) - 0.16 * max(-NZ[j], 0)
            local r, g, b = (c1[1] + (c2[1] - c1[1]) * e) * ha, (c1[2] + (c2[2] - c1[2]) * e) * ha, (c1[3] + (c2[3] - c1[3]) * e) * ha
            TCR[j], TCG[j], TCB[j], TCA[j] = min(r, 255), min(g, 255), min(b, 255), ai
        end
    end
    local function Pt(i, k)
        local j = (i - 1) * (ns + 1) + k + 1
        Sommet(PX[j], PY[j], PZ[j], S[i] / eu + ou, k / ns, TCR[j], TCG[j], TCB[j], TCA[j])
    end
    if cul == 1 then                                -- seulement les quads dont un sommet au moins n'est pas hors du meme plan
        local ns1, nq = ns + 1, 0
        for i = 1, n - 1 do
            for k = 0, ns - 1 do
                local j = (i - 1) * ns1 + k + 1
                if band(OC[j], OC[j + ns1], OC[j + ns1 + 1], OC[j + 1]) == 0 then nq = nq + 1 QA[nq], QB[nq] = i, k end
            end
        end
        if nq == 0 then return end
        mesh.Begin(MATERIAL_QUADS, nq)
        for q = 1, nq do
            local i, k = QA[q], QB[q]
            Pt(i, k) Pt(i + 1, k) Pt(i + 1, k + 1) Pt(i, k + 1)
        end
        mesh.End()
        return
    end
    mesh.Begin(MATERIAL_QUADS, N)
    for i = 1, n - 1 do
        for k = 0, ns - 1 do
            Pt(i, k) Pt(i + 1, k) Pt(i + 1, k + 1) Pt(i, k + 1)
        end
    end
    mesh.End()
end

-- SPHERE (bulle) : rayon fn(theta, phi) ; alpha = centre -> bord ; o = { mat, a0, a1, col, eu, ou, ov }
-- 06/12 (optimisation) : tableaux plats (avant : une table par point), texture et alpha calcules une fois par point
local SX, SY, SZ, SU, SV, SA = {}, {}, {}, {}, {}, {}
local SPC, SPS, SPQ = {}, {}, {}                    -- K.Sphere : cos, sin, u de chaque meridien (08/12)
function K.Sphere(c, R, cam, o)
    local nt, np = o.nt or 22, o.np or 36
    local fn = o.fn
    local col, a0, a1, p = o.col or { 255, 255, 255 }, o.a0 or 0.05, o.a1 or 0.9, o.p or 2.2
    local cul = 0                                   -- 08/12 : rejet hors champ (rayon inconnu avec fn : par quad seulement)
    if VD then VueMaj() end
    if VC then
        if fn then cul = 1 else
            cul = Boule(c.x, c.y, c.z, abs(R) + max(0, (o.zmin or -1e9) - c.z) + 1)
            if cul == 2 then render.SetMaterial(K.M(o.mat or "sk_film")) return end
        end
    end
    -- 08/12 (optimisation) : ce qui ne depend que du meridien (cos, sin, u) ou de o calcule une fois par appel, memes formules
    for j = 0, np do
        local ph = 2 * pi * j / np
        SPC[j], SPS[j], SPQ[j] = cos(ph), sin(ph), ph / (2 * pi)
    end
    local face, oa = o.face, (o.a or 1)
    local eu, ou, tors, ev, ov = (o.eu or 2), (o.ou or 0), (o.tors or 0), (o.ev or 1), (o.ov or 0)
    local cx, cy, cz, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z
    for i = 0, nt do
        local th = pi * i / nt
        local st, ct = sin(th), cos(th)
        local q7 = i / nt
        for j = 0, np do
            local nx, ny, nz = st * SPC[j], st * SPS[j], ct
            local r = R * (fn and fn(nx, ny, nz) or 1)
            local x, y, z = cx + nx * r, cy + ny * r, cz + nz * r
            local vx, vy, vz = kx - x, ky - y, kz - z
            local l = sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
            local f = 1 - abs((nx * vx + ny * vy + nz * vz) / l)
            local av = face and L(-0.10, 0.0, (nx * vx + ny * vy + nz * vz) / l) or 1
            local id, q6 = i * (np + 1) + j + 1, SPQ[j]
            SX[id], SY[id], SZ[id] = x, y, z
            SU[id], SV[id] = q6 * eu + ou + tors * q7, q7 * ev + ov
            SA[id] = 255 * oa * av * min(a0 + (a1 - a0) * f ^ p, 1)
        end
    end
    render.SetMaterial(K.M(o.mat or "sk_film"))
    local zmin = o.zmin or -1e9
    local function S(i, j)
        local id = i * (np + 1) + j + 1
        if SZ[id] < zmin then SZ[id] = o.zmin end
        Sommet(SX[id], SY[id], SZ[id], SU[id], SV[id], col[1], col[2], col[3], SA[id])
    end
    if cul == 1 then                                -- codes sur la hauteur deja ramenee a zmin, comme a l'emission
        local np1, nq = np + 1, 0
        for id = 1, (nt + 1) * np1 do
            local z = SZ[id]
            if z < zmin then z = o.zmin end
            OC[id] = Code(SX[id], SY[id], z)
        end
        for i = 0, nt - 1 do
            for j = 0, np - 1 do
                local id = i * np1 + j + 1
                if band(OC[id], OC[id + np1], OC[id + np1 + 1], OC[id + 1]) == 0 then nq = nq + 1 QA[nq], QB[nq] = i, j end
            end
        end
        if nq == 0 then return end
        mesh.Begin(MATERIAL_QUADS, nq)
        for q = 1, nq do
            local i, j = QA[q], QB[q]
            S(i, j) S(i + 1, j) S(i + 1, j + 1) S(i, j + 1)
        end
        mesh.End()
        return
    end
    mesh.Begin(MATERIAL_QUADS, nt * np)
    for i = 0, nt - 1 do
        for j = 0, np - 1 do S(i, j) S(i + 1, j) S(i + 1, j + 1) S(i, j + 1) end
    end
    mesh.End()
end

-- SPRITES face camera : liste { x, y, z, demi-taille, rotation, r, g, b, a (0..255), u0, v0, u1, v1, etirement(dx, dy, dz) }
function K.Sprites(li, mat)
    local n = #li
    if n == 0 then return end
    local ang = EyeAngles()
    local R, U = ang:Right(), ang:Up()
    render.SetMaterial(K.M(mat))
    if VD then VueMaj() end
    if VC then                                      -- 08/12 : rejet hors champ, sprite par sprite (boule : coins compris)
        local nv = 0
        for i = 1, n do
            local q = li[i]
            if Boule(q[1], q[2], q[3], abs(q[4]) * (abs(q[14] or 1) + 1) + 1) ~= 2 then nv = nv + 1 QA[nv] = i end
        end
        if nv < n then
            local w0 = 1
            while w0 <= nv do
                local nb = min(nv - w0 + 1, 4000)
                mesh.Begin(MATERIAL_QUADS, nb)
                for w = w0, w0 + nb - 1 do
                    local q = li[QA[w]]
                    local ca, sa = cos(q[5]) * q[4], sin(q[5]) * q[4]
                    local ex = q[14] or 1
                    local ax, ay, az = (R.x * ca + U.x * sa) * ex, (R.y * ca + U.y * sa) * ex, (R.z * ca + U.z * sa) * ex
                    local bx, by, bz = U.x * ca - R.x * sa, U.y * ca - R.y * sa, U.z * ca - R.z * sa
                    local u0, v0, u1, v1 = q[10] or 0, q[11] or 0, q[12] or 1, q[13] or 1
                    Sommet(q[1] - ax + bx, q[2] - ay + by, q[3] - az + bz, u0, v0, q[6], q[7], q[8], q[9])
                    Sommet(q[1] + ax + bx, q[2] + ay + by, q[3] + az + bz, u1, v0, q[6], q[7], q[8], q[9])
                    Sommet(q[1] + ax - bx, q[2] + ay - by, q[3] + az - bz, u1, v1, q[6], q[7], q[8], q[9])
                    Sommet(q[1] - ax - bx, q[2] - ay - by, q[3] - az - bz, u0, v1, q[6], q[7], q[8], q[9])
                end
                mesh.End()
                w0 = w0 + nb
            end
            return
        end
    end
    local i0 = 1
    while i0 <= n do
        local nb = min(n - i0 + 1, 4000)
        mesh.Begin(MATERIAL_QUADS, nb)
        for i = i0, i0 + nb - 1 do
            local q = li[i]
            local ca, sa = cos(q[5]) * q[4], sin(q[5]) * q[4]
            local ex = q[14] or 1
            local ax, ay, az = (R.x * ca + U.x * sa) * ex, (R.y * ca + U.y * sa) * ex, (R.z * ca + U.z * sa) * ex
            local bx, by, bz = U.x * ca - R.x * sa, U.y * ca - R.y * sa, U.z * ca - R.z * sa
            local u0, v0, u1, v1 = q[10] or 0, q[11] or 0, q[12] or 1, q[13] or 1
            Sommet(q[1] - ax + bx, q[2] - ay + by, q[3] - az + bz, u0, v0, q[6], q[7], q[8], q[9])
            Sommet(q[1] + ax + bx, q[2] + ay + by, q[3] + az + bz, u1, v0, q[6], q[7], q[8], q[9])
            Sommet(q[1] + ax - bx, q[2] + ay - by, q[3] + az - bz, u1, v1, q[6], q[7], q[8], q[9])
            Sommet(q[1] - ax - bx, q[2] - ay - by, q[3] - az - bz, u0, v1, q[6], q[7], q[8], q[9])
        end
        mesh.End()
        i0 = i0 + nb
    end
end
-- image f (0..15) de l'atlas de gaz (4 x 4), avec une petite marge
function K.UV(f)
    f = min(max(floor(f), 0), 15)
    local c, l = f % 4, floor(f / 4)
    return c * 0.25 + 0.004, l * 0.25 + 0.004, c * 0.25 + 0.246, l * 0.25 + 0.246
end
-- volutes : trie loin -> pres ; p = { x, y, z, taille, rot, col, a, image }
function K.Volutes(P, cam)
    for _, q in ipairs(P) do q.d = (q[1] - cam.x) ^ 2 + (q[2] - cam.y) ^ 2 + (q[3] - cam.z) ^ 2 end
    table.sort(P, function(a, b) return a.d > b.d end)
    local li = {}
    for _, q in ipairs(P) do
        local u0, v0, u1, v1 = K.UV(q[8])
        if q.mir then u0, u1 = u1, u0 end
        local c = q[6]
        -- fondu pres de la camera (pas d'ecran bouche)
        local k = L(q[4] * 0.35, q[4] * 1.3, sqrt(q.d))
        li[#li + 1] = { q[1], q[2], q[3], q[4], q[5], c[1], c[2], c[3], 255 * q[7] * k, u0, v0, u1, v1 }
    end
    K.Sprites(li, "sk_gaz")
end
function K.Lueur(p, r, c, a)
    K.Sprites({ { p.x, p.y, p.z, r, 0, c[1] * a, c[2] * a, c[3] * a, 255 } }, "sk_lueur")
end

-- ECHELLE : les effets sont dessines autour de leur origine o avec une matrice (k) ; K.CUR = { k, o } pendant l'evenement, K.TR pendant le dessin
function K.Ke() local D = E.FORMES and E.FORMES.saiken return (D and D.echelle or 4.5) / 4.5 end
function K.Loc(p)                                  -- monde -> local de l'effet en cours
    local c = K.TR or K.CUR
    if not c or c.k == 1 then return p end
    return c.o + (p - c.o) / c.k
end
-- SOL : hauteur du sol sous un point (memoire par case de 24 u)
function K.SolZ(x, y, z)
    local c = K.CUR
    if c and c.k ~= 1 then
        local wx, wy, wz = c.o.x + (x - c.o.x) * c.k, c.o.y + (y - c.o.y) * c.k, c.o.z + (z - c.o.z) * c.k
        local tr = util.TraceLine({ start = Vector(wx, wy, wz + 300), endpos = Vector(wx, wy, wz - 1200), mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and (c.o.z + (tr.HitPos.z - c.o.z) / c.k) or z
    end
    local tr = util.TraceLine({ start = Vector(x, y, z + 260), endpos = Vector(x, y, z - 900), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos.z or z
end
-- DISQUE pose au sol (flaque) : grille qui suit le relief ; G = grille preparee une fois
function K.DisquePrep(c, R, n)
    n = n or 8
    local G = { n = n, R = R, c = c, z = {} }
    for i = 0, n do
        for j = 0, n do
            local x, y = c.x + (i / n * 2 - 1) * R, c.y + (j / n * 2 - 1) * R
            G.z[i * (n + 1) + j + 1] = K.SolZ(x, y, c.z)
        end
    end
    return G
end
function K.Disque(G, k, rot, col, a, mat, dz)
    if a <= 0.01 then return end
    local n, R, c = G.n, G.R * k, G.c
    local ca, sa = cos(rot), sin(rot)
    render.SetMaterial(K.M(mat))
    if VD then VueMaj() end
    if VC then                                      -- 08/12 : rejet hors champ du disque entier (coins + relief de la grille)
        if not G.zb then
            local lo, hi = 1e30, -1e30
            for q = 1, (n + 1) * (n + 1) do local z = G.z[q] if z < lo then lo = z end if z > hi then hi = z end end
            G.zlo, G.zhi, G.zb = lo, hi, true
        end
        if Boule(c.x, c.y, (G.zlo + G.zhi) * 0.5 + (dz or 2), abs(R) * 1.4143 + (G.zhi - G.zlo) * 0.5 + 1) == 2 then return end
    end
    local function S(i, j)
        local px, py = i / n * 2 - 1, j / n * 2 - 1
        local u, v = (px * ca - py * sa) * 0.5 + 0.5, (px * sa + py * ca) * 0.5 + 0.5
        Sommet(c.x + px * R, c.y + py * R, G.z[i * (n + 1) + j + 1] + (dz or 2), u, v, col[1], col[2], col[3], 255 * a)
    end
    mesh.Begin(MATERIAL_QUADS, n * n)
    for i = 0, n - 1 do for j = 0, n - 1 do S(i, j) S(i + 1, j) S(i + 1, j + 1) S(i, j + 1) end end
    mesh.End()
end

-- COURONNE d'eclaboussure : rayon bas r0, haut r1, hauteur h (dentelee), epaisse (2 faces)
-- 06/12 (optimisation) : chaque point (k, i) calcule une fois (avant : 4 fois, un par quad qui le partage), memes formules
local KX, KY, KZ, KU, KV, KR, KG, KB, KA = {}, {}, {}, {}, {}, {}, {}, {}, {}
-- 08/12 (optimisation) : ce qui ne depend que de la hauteur v (nv = 8, fixe) calcule une fois au chargement, et ce qui ne
-- depend que de l'angle une fois par colonne (avant : pour chacun des 9 points de la colonne). Memes formules, memes doubles.
local CV, CV11, CSN, CLZ, CF13, CL0, CL1 = {}, {}, {}, {}, {}, {}, {}
for i = 0, 8 do
    local v = i / 8
    CV[i], CV11[i], CSN[i], CLZ[i] = v, v ^ 1.1, sin(min(v * 1.15, 1) * pi * 0.5), (1 - 0.18 * L(0.8, 1, v))
    CF13[i], CL0[i], CL1[i] = v ^ 1.3, L(0, 0.12, v), L(0.72, 1, v)
end
function K.Couronne(c, z, r0, r1, h, col, a, t, g, dent, mat)
    if a <= 0.01 or h < 2 then return end
    local ns, nv = math.Clamp(dent * 16, 128, 420), 8
    render.SetMaterial(K.M(mat or "sk_bave"))
    local cul = 0                                   -- 08/12 : rejet hors champ (rayon <= max(|r0|,|r1|) + |r1-r0|/4, hauteur z..z+h)
    if VD then VueMaj() end
    if VC then
        cul = Boule(c.x, c.y, z + h * 0.5, max(abs(r0), abs(r1)) + 0.25 * abs(r1 - r0) + h * 0.5 + 1)
        if cul == 2 then return end
    end
    local c1, c2 = col[1], col[2]
    local nv1 = nv + 1
    local cx, cy = c.x, c.y
    for k = 0, ns do
        local u = k / ns
        local an = u * 2 * pi
        -- doigts ronds : lobes larges + petits, jamais de pointes
        local lo = 0.5 + 0.5 * sin(an * dent + g + 0.6 * sin(an * 3 + g))
        local d = 0.50 + 0.38 * lo * lo * (3 - 2 * lo) + 0.12 * sin(an * (dent * 2 + 1) + g * 2 + t * 2)
        local ca, sa, kv = cos(an), sin(an), u * 9
        for i = 0, nv do
            local v = CV[i]
            local r = r0 + (r1 - r0) * CV11[i] + (1 - lo) * (r1 - r0) * 0.25 * v
            local zz = z + h * d * CSN[i] * CLZ[i]
            local f = CF13[i]
            local al = a * CL0[i] * (1 - CL1[i] * (0.35 + 0.5 * (1 - lo)))
            local id = k * nv1 + i + 1
            KX[id], KY[id], KZ[id], KU[id], KV[id] = cx + ca * r, cy + sa * r, zz, v * 0.55 - t * 0.55, kv
            KR[id], KG[id], KB[id], KA[id] = c2[1] + (c1[1] - c2[1]) * f, c2[2] + (c1[2] - c2[2]) * f, c2[3] + (c1[3] - c2[3]) * f, 255 * al
            if cul == 1 then OC[id] = Code(KX[id], KY[id], zz) end
        end
    end
    local function S(k, i)
        local id = k * nv1 + i + 1
        Sommet(KX[id], KY[id], KZ[id], KU[id], KV[id], KR[id], KG[id], KB[id], KA[id])
    end
    if cul == 1 then
        local nq = 0
        for k = 0, ns - 1 do
            for i = 0, nv - 1 do
                local id = k * nv1 + i + 1
                if band(OC[id], OC[id + nv1], OC[id + nv1 + 1], OC[id + 1]) == 0 then nq = nq + 1 QA[nq], QB[nq] = k, i end
            end
        end
        if nq == 0 then return end
        mesh.Begin(MATERIAL_QUADS, nq)
        for q = 1, nq do
            local k, i = QA[q], QB[q]
            S(k, i) S(k + 1, i) S(k + 1, i + 1) S(k, i + 1)
        end
        mesh.End()
        return
    end
    mesh.Begin(MATERIAL_QUADS, ns * nv)
    for k = 0, ns - 1 do for i = 0, nv - 1 do S(k, i) S(k + 1, i) S(k + 1, i + 1) S(k, i + 1) end end
    mesh.End()
end

-- GOUTTES balistiques : prepare n gouttes depuis p
function K.GouttesPrep(p, n, g, o)
    local T = { p = p, sol = o.sol, t = {} }
    for k = 1, n do
        local an = o.an and (o.an + (H(g, k) - 0.5) * (o.ouv or 1.4)) or H(g, k) * 2 * pi
        local v = (o.v or 400) * (0.45 + 0.75 * H(g, k + 100))
        local el = (o.el or 0.9) * (0.45 + 0.75 * H(g, k + 200))
        local R = o.R or 0
        T.t[k] = { cos(an) * cos(el) * v, sin(an) * cos(el) * v, sin(el) * v, (o.r or 9) * (0.4 + 0.9 * H(g, k + 300) ^ 2), H(g, k + 400), cos(an) * cos(el) * R, sin(an) * cos(el) * R, sin(el) * R * 0.5 }
    end
    return T
end
function K.Gouttes(T, t, cam, col, a, grav)
    local li = {}
    grav = grav or 700
    for k, q in ipairs(T.t) do
        local x, y, z = T.p.x + q[6] + q[1] * t, T.p.y + q[7] + q[2] * t, T.p.z + q[8] + q[3] * t - 0.5 * grav * t * t
        local vz = q[3] - grav * t
        local s = q[4]
        if T.sol and z < T.sol + 3 then
            -- posee au sol : petite tache qui s'efface
            local tt = (q[3] + sqrt(max(q[3] * q[3] + 2 * grav * (T.p.z + q[8] - T.sol), 0))) / grav
            local al = 1 - L(0.1, 0.7, t - tt)
            if al > 0.02 then li[#li + 1] = { T.p.x + q[6] + q[1] * tt, T.p.y + q[7] + q[2] * tt, T.sol + 4, s * 0.8, 0, col[1], col[2], col[3], 255 * a * al * 0.8, nil, nil, nil, nil, 1.5 } end
        else
            li[#li + 1] = { x, y, z, s, 0, col[1], col[2], col[3], 255 * a }
        end
    end
    K.Sprites(li, "sk_goutte")
end

-- EFFETS ponctuels
K.FX = K.FX or {}
function K.Ajouter(fx)
    fx.t0 = fx.t0 or CurTime()
    fx.tech = fx.tech or K.TECH                     -- 08/12 : technique de l'effet (surveillance FPS, sonde plus bas)
    if K.CUR then fx.k, fx.o, fx.vit = K.CUR.k, K.CUR.o, K.CUR.vit end
    K.FX[#K.FX + 1] = fx
    return fx
end
K.SEC = K.SEC or {}
function K.Secouer(amp, dur) K.SEC[#K.SEC + 1] = { t0 = CurTime(), amp = amp, dur = dur } end
function K.Secousse()
    local o = Vector()
    local t = CurTime()
    for i = #K.SEC, 1, -1 do
        local s = K.SEC[i]
        local u = (t - s.t0) / s.dur
        if u >= 1 then table.remove(K.SEC, i) elseif u >= 0 then
            local a = s.amp * (1 - u) ^ 2
            o = o + Vector(sin(t * 61 + i) * a, cos(t * 53 + i * 2) * a, sin(t * 71 + i * 3) * a)
        end
    end
    return o
end
hook.Add("PostDrawTranslucentRenderables", "ArkSaiken_FX", function(prof, ciel)
    if ciel or prof then return end
    local now, cam = CurTime(), EyePos()
    VC, VD = false, true                            -- 08/12 : rejet hors champ, vue calculee a la 1re brique (voir VueMaj)
    for i = #K.FX, 1, -1 do
        local fx = K.FX[i]
        local t = (now - fx.t0) * (fx.vit or 1)
        if t > fx.dur then table.remove(K.FX, i) elseif t >= 0 then
            local ok, err
            if fx.k and fx.k ~= 1 and _G.cam and _G.cam.PushModelMatrix then
                local M = Matrix()
                M:Translate(fx.o)
                M:Scale(Vector(fx.k, fx.k, fx.k))
                M:Translate(-fx.o)
                K.TR = { k = fx.k, o = fx.o }
                _G.cam.PushModelMatrix(M)
                local cl = fx.o + (cam - fx.o) / fx.k   -- oeil dans le repere de l'effet (echelle uniforme : memes angles)
                Oeil(cl)
                ok, err = pcall(fx.dessin, t, cl)
                _G.cam.PopModelMatrix()
                K.TR = nil
            else
                Oeil(cam)
                ok, err = pcall(fx.dessin, t, cam)
            end
            if not ok then print("[ark_saiken] FX " .. tostring(err)) table.remove(K.FX, i) end
        end
    end
    if K.Ambiance then
        Oeil(cam)
        local ok, err = pcall(K.Ambiance, cam)
        if not ok then print("[ark_saiken] ambiance " .. tostring(err)) K.Ambiance = nil end
    end
    VC, VD = false, false
end)

-- 08/12 (optimisation) : PRECHARGEMENT de Saiken avec celui de Natures V2 (ark_nv2/cl_prechauffe.lua, point d'entree prevu pour
-- les kits : ARK_NV2_PRECHAUFFE_FN ; arrivee en jeu, clients 64 bits, convars ark_nv2_prechargement et _perso). Avant, la
-- 1re creation des matieres (25 Mo de textures, dome et orbe 5,6 Mo chacun) et le 1er dessin du modele de la creature se
-- payaient en pleine image du 1er effet vu. Une matiere ou un modele par image, dessine une fois derriere un plan de coupe
-- qui ne laisse rien passer : rien a l'ecran, le rendu des effets ne change pas.
local PRE_MATS = { "sk_goutte", "sk_blanc", "sk_voile", "sk_flaque_b", "sk_bave", "sk_film", "sk_onde", "sk_flaque", "sk_orbe",
                   "sk_fissure", "sk_dome", "sk_lueur", "sk_gaz", "sk_degr", "sk_chst", "sk_chrb", "sk_bruit", "sk_liq_peau" }
local PRE_MDLS = { "models/slayn/arkaia/arkaia_saiken/saiken/arkaia_saiken_saiken.mdl",
                   "models/slayn/arkaia/arkaia_saiken/partiel/arkaia_saiken_queue.mdl" }
local PRE_A = {}
local function PreDessin(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local c = table.remove(PRE_A, 1)
    if c == nil then hook.Remove("PostDrawOpaqueRenderables", "ArkSaiken_Prechauffe") return end
    local av = render.EnableClipping(true)
    render.PushCustomClipPlane(Vector(0, 0, 1), 1e7)
    local pos, ang = EyePos(), EyeAngles()
    if isentity(c) then
        if IsValid(c) then c:SetPos(pos) c:DrawModel() c:Remove() end
    elseif not c:IsError() then
        render.SetMaterial(c)
        render.DrawQuadEasy(pos + ang:Forward() * 32, -ang:Forward(), 4, 4, color_white, 0)
    end
    render.PopCustomClipPlane()
    render.EnableClipping(av)
end
ARK_NV2_PRECHAUFFE_FN = ARK_NV2_PRECHAUFFE_FN or {}
ARK_NV2_PRECHAUFFE_FN.saiken = function()
    return coroutine.create(function()
        for _, n in ipairs(PRE_MATS) do
            PRE_A[#PRE_A + 1] = K.M(n)
            hook.Add("PostDrawOpaqueRenderables", "ArkSaiken_Prechauffe", PreDessin)
            coroutine.yield()
        end
        for _, m in ipairs(PRE_MDLS) do
            util.PrecacheModel(m)
            local c = ClientsideModel(m, RENDERGROUP_OPAQUE)
            if IsValid(c) then
                c:SetNoDraw(true)
                PRE_A[#PRE_A + 1] = c
                hook.Add("PostDrawOpaqueRenderables", "ArkSaiken_Prechauffe", PreDessin)
            end
            coroutine.yield()
        end
    end)
end

-- 08/12 : surveillance FPS des techniques (ark_core/sh_ark_fps_surveillance.lua). K.AvecTech joue un evenement reseau d'une
-- technique en etiquetant ses effets (K.TECH) ; la sonde, appelee 4 fois par seconde (jamais par image), dit quelles
-- techniques Saiken ont un effet en cours chez ce client.
function K.AvecTech(tech, fn, ...)
    local av = K.TECH
    K.TECH = tech
    local ok, err = pcall(fn, ...)
    K.TECH = av
    if not ok then print("[ark_saiken] " .. tech .. " " .. tostring(err)) end
end
ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
ARK_FPSSURV_SONDES.saiken = function(Marquer)
    local fx = K.FX
    for i = 1, #fx do Marquer(fx[i].tech or "saiken:evt") end
    local G = E.GUEULE
    if G and G.ACT and #G.ACT > 0 then Marquer("saiken:gueule") end
    if E.FormeModele then
        for _, p in ipairs(player.GetAll()) do
            if IsValid(E.FormeModele(p)) then Marquer("saiken:forme") break end
        end
    end
end

