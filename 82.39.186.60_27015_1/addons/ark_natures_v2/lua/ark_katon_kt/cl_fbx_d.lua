-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_fbx_d.lua
-- cl_fbx_d.lua (26/11/2026, Toshi : « test le nouveau katon sur tout ») : primitives « Fire Ball » du Katon D « Fil du dragon » (sorts/d.lua).
-- Elles dessinent dans le CHAMP HDR de cl_fireball.lua (meme encodage emissif / K, memes textures fbx_*, meme halo et meme tonemapper
-- d'Unreal) SANS modifier cl_fireball.lua : FB.Rendu est enveloppe ; nos dessins passent juste apres l'effacement du champ (dessous des
-- systemes FB : comete, impact) ou juste avant sa capture (dessus). Hors jeu : ARK_MOCK_FBX (outils/fbx/mock_fbx.lua) est enveloppe pareil.
-- API (client) : local X = ARK_KATON_KT.FBXD
--   X.Dessous(fn) / X.Dessus(fn) : fn() appelee dans le champ pendant l'image en cours (a redemander a chaque image)
--   dans fn : X.Sprite, X.SpriteAxe, X.Ruban (trainee T_Trail_Fire du pack, corps vivant), X.Tete (maillage 3D en emissif HDR), X.Plein()
--   X.Case8(k) (planche 8 x 8), X.C = FB.COURBES (courbes du pack), X.Cle() (image en cours)
local S = ARK_KATON_KT
local FB = S and S.FBX
if not FB then return end
local X = S.FBXD or {}
S.FBXD = X
local sqrt, cos, sin, floor, ceil, min, max, abs, exp = math.sqrt, math.cos, math.sin, math.floor, math.ceil, math.min, math.max, math.abs, math.exp
local G22 = 1 / 2.2
local ITMS, BCOV = 1, 255
local CX, CY, CZ = 0, 0, 0
local V1 = Vector()
local PO, TC, CO, AV
X.C = FB.COURBES

local MAT = {}
local function M(n)
    local m = MAT[n]
    if not m then m = Material("slayn/arkaia/arkaia_katon/fbx/" .. n) MAT[n] = m end
    return m
end
-- couleur HDR -> sommet (comme cl_fireball.lua) : emissif / K, encode gamma 2.2, echelle tonemap du jeu retiree
local function Enc(v) v = v * ITMS if v <= 0 then return 0 end if v >= 1 then return 255 end return 255 * v ^ G22 end
X.Enc = Enc
local function Teinte(er, eg)
    local r, g = er / FB.K, eg / FB.KG
    local m = max(r, g)
    if m <= 1 then return Enc(r), Enc(g), 0, 0, 0 end
    r, g = r / m, g / m
    local reste = m - 1
    local nx = min(12, ceil(reste - 1e-6))
    local f = min(reste, nx) / nx
    return Enc(r), Enc(g), nx, Enc(r * f), Enc(g * f)
end

-- ------------------------------------------------------------------ tampons de quads (une couche = un materiau ; « _add » = energie > K)
local Q, NQ, QA, NQA = {}, 0, {}, 0
local CUR
local function Vider(B, N)
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local i0 = 0
    while i0 < N do
        local nb = min(6000, N - i0)
        mesh.Begin(MATERIAL_QUADS, nb)
        for q = i0, i0 + nb - 1 do
            local b = q * 24
            local r, g, bl, a = B[b + 21], B[b + 22], B[b + 23], B[b + 24]
            for k = 0, 3 do
                local o = b + k * 5
                V1:SetUnpacked(B[o + 1], B[o + 2], B[o + 3]) PO(V1) TC(0, B[o + 4], B[o + 5]) CO(r, g, bl, a) AV()
            end
        end
        mesh.End()
        i0 = i0 + nb
    end
end
local function Plein()
    if NQ > 0 and CUR then render.SetMaterial(M(CUR)) Vider(Q, NQ) end
    if NQA > 0 and CUR then render.SetMaterial(M(CUR .. "_add")) Vider(QA, NQA) end
    NQ, NQA = 0, 0
end
X.Plein = Plein
local function Couche(n) if CUR ~= n then Plein() CUR = n end end
X.Couche = Couche
local function QuadB(B, n, px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, r, g, b, a)
    local b0 = n * 24
    local xa, xb, ya, yb = -pu * w, (1 - pu) * w, pv * h, (pv - 1) * h
    B[b0 + 1], B[b0 + 2], B[b0 + 3], B[b0 + 4], B[b0 + 5] = px + rx * xa + ux * ya, py + ry * xa + uy * ya, pz + rz * xa + uz * ya, u0, v0
    B[b0 + 6], B[b0 + 7], B[b0 + 8], B[b0 + 9], B[b0 + 10] = px + rx * xb + ux * ya, py + ry * xb + uy * ya, pz + rz * xb + uz * ya, u1, v0
    B[b0 + 11], B[b0 + 12], B[b0 + 13], B[b0 + 14], B[b0 + 15] = px + rx * xb + ux * yb, py + ry * xb + uy * yb, pz + rz * xb + uz * yb, u1, v1
    B[b0 + 16], B[b0 + 17], B[b0 + 18], B[b0 + 19], B[b0 + 20] = px + rx * xa + ux * yb, py + ry * xa + uy * yb, pz + rz * xa + uz * yb, u0, v1
    B[b0 + 21], B[b0 + 22], B[b0 + 23], B[b0 + 24] = r, g, b, a
end
local function Base(px, py, pz, rot)
    local fx, fy, fz = px - CX, py - CY, pz - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    if rot and rot ~= 0 then
        local c, s = cos(rot), sin(rot)
        return rx * c + ux * s, ry * c + uy * s, uz * s, ux * c - rx * s, uy * c - ry * s, uz * c
    end
    return rx, ry, 0, ux, uy, uz
end
local function BaseAxe(px, py, pz, ax, ay, az)
    local fx, fy, fz = px - CX, py - CY, pz - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local d = ax * fx + ay * fy + az * fz
    local ux, uy, uz = ax - fx * d, ay - fy * d, az - fz * d
    l = sqrt(ux * ux + uy * uy + uz * uz)
    if l < 1e-4 then return Base(px, py, pz) end
    ux, uy, uz = ux / l, uy / l, uz / l
    return fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux, ux, uy, uz
end
local function Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, er, eg, al)
    local r, g, nx, ra, ga = Teinte(er, eg)
    local n = ceil(al - 1e-6)
    if n > 5 then n = 5 end
    local a = 255 * min(1, al / n)
    for _ = 1, n do QuadB(Q, NQ, px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, r, g, BCOV, a) NQ = NQ + 1 end
    local aa = 255 * min(1, al)
    for _ = 1, nx do QuadB(QA, NQA, px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, ra, ga, 0, aa) NQA = NQA + 1 end
end
-- sprite face camera : position, largeur, hauteur, rotation, case de texture, emissif HDR (er, eg), alpha (jusqu'a 5 comme le pack)
function X.Sprite(px, py, pz, w, h, rot, u0, v0, u1, v1, er, eg, al)
    if al <= 0.002 or w <= 0 or h <= 0 then return end
    local rx, ry, rz, ux, uy, uz = Base(px, py, pz, rot)
    Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, 0.5, 0.5, u0, v0, u1, v1, er, eg, al)
end
-- sprite aligne sur l'axe A (haut de la texture = A), pivot (pu, pv)
function X.SpriteAxe(px, py, pz, ax, ay, az, w, h, pu, pv, u0, v0, u1, v1, er, eg, al)
    if al <= 0.002 or w <= 0 or h <= 0 then return end
    local rx, ry, rz, ux, uy, uz = BaseAxe(px, py, pz, ax, ay, az)
    Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, er, eg, al)
end
function X.Case8(k)
    k = max(0, min(63, floor(k)))
    local u0, v0 = (k % 8) / 8, floor(k / 8) / 8
    return u0, v0, u0 + 0.125, v0 + 0.125
end

-- ------------------------------------------------------------------ ruban T_Trail_Fire du pack (2 plans croises, 6 bandes, 16 images de 1/16 s)
-- pts : { x, y, z, demi-largeur, u (0 = neuf .. 1 = dissous), alpha } ; o : ch (emissif / K), vert, cov (couverture), plans, dec (decalage)
function X.Ruban(pts, o)
    local n = #pts
    if n < 2 then return end
    o = o or {}
    Couche("fbx_trainee")
    local ch = o.ch or 1
    local cr, cg = Enc(ch), Enc(ch * (o.vert or 0.0361) * FB.K / FB.KG)
    local cb = BCOV * (o.cov or 0.25)
    local ph = ((CurTime() + (o.dec or 0)) % 1) * 16
    local f0 = floor(ph)
    local fr = ph - f0
    local U = {}
    for k = 1, n do U[k] = 0.5 / 512 + min(max(pts[k][5], 0), 1) * (1 - 1 / 512) end
    for plan = 1, o.plans or 2 do
        local NX, NY, NZ = {}, {}, {}
        local ox, oy, oz
        for k = 1, n do
            local a, b = pts[max(k - 1, 1)], pts[min(k + 1, n)]
            local p = pts[k]
            local tx, ty, tz = a[1] - b[1], a[2] - b[2], a[3] - b[3]
            local vx, vy, vz = CX - p[1], CY - p[2], CZ - p[3]
            local qx, qy, qz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
            if plan == 2 then qx, qy, qz = ty * qz - tz * qy, tz * qx - tx * qz, tx * qy - ty * qx end
            local l = sqrt(qx * qx + qy * qy + qz * qz)
            if l < 1e-6 then qx, qy, qz = ox or 0, oy or 0, oz or 1 else qx, qy, qz = qx / l, qy / l, qz / l end
            if ox and qx * ox + qy * oy + qz * oz < 0 then qx, qy, qz = -qx, -qy, -qz end
            ox, oy, oz = qx, qy, qz
            local w = p[4] * (plan == 2 and (o.l2 or 1) or 1)
            NX[k], NY[k], NZ[k] = qx * w, qy * w, qz * w
        end
        local cbp = plan == 2 and cb * 0.5 or cb
        for c = 0, 1 do
            local im, al = (f0 + c) % 16, c == 0 and 1 or fr
            if al > 0.01 then
                local v0, v1 = im / 16 + 0.5 / 2048, (im + 1) / 16 - 0.5 / 2048
                for k = 1, n - 1 do
                    local A, B = pts[k], pts[k + 1]
                    local a = 255 * al * 0.5 * ((A[6] or 1) + (B[6] or 1))
                    if a > 1 and (A[4] > 0 or B[4] > 0) then
                        for j = 0, 5 do
                            local s0, s1 = j / 6 * 2 - 1, (j + 1) / 6 * 2 - 1
                            local va, vb = v1 + (v0 - v1) * j / 6, v1 + (v0 - v1) * (j + 1) / 6
                            local b0 = NQ * 24
                            Q[b0 + 1], Q[b0 + 2], Q[b0 + 3], Q[b0 + 4], Q[b0 + 5] = A[1] + NX[k] * s0, A[2] + NY[k] * s0, A[3] + NZ[k] * s0, U[k], va
                            Q[b0 + 6], Q[b0 + 7], Q[b0 + 8], Q[b0 + 9], Q[b0 + 10] = A[1] + NX[k] * s1, A[2] + NY[k] * s1, A[3] + NZ[k] * s1, U[k], vb
                            Q[b0 + 11], Q[b0 + 12], Q[b0 + 13], Q[b0 + 14], Q[b0 + 15] = B[1] + NX[k + 1] * s1, B[2] + NY[k + 1] * s1, B[3] + NZ[k + 1] * s1, U[k + 1], vb
                            Q[b0 + 16], Q[b0 + 17], Q[b0 + 18], Q[b0 + 19], Q[b0 + 20] = B[1] + NX[k + 1] * s0, B[2] + NY[k + 1] * s0, B[3] + NZ[k + 1] * s0, U[k + 1], va
                            Q[b0 + 21], Q[b0 + 22], Q[b0 + 23], Q[b0 + 24] = cr, cg, cbp, a
                            NQ = NQ + 1
                        end
                    end
                end
            end
        end
    end
    Plein()
end

-- ------------------------------------------------------------------ tete de dragon 3D en EMISSIF HDR (donnees_dragon.lua) : coeur creme face a la
-- camera, orange puis rouge sur les flancs, bords doux ; profondeur ecrite d'abord (les sprites FB derriere la tete sont caches)
local TPX, TPY, TPZ, TR, TG, TA, TM = {}, {}, {}, {}, {}, {}, {}
function X.Tete(DR, c, f, r, u, k, t, gueule, force)
    local NV = #DR.v / 3
    force = force or 1
    local mx = 0
    local K, KG = FB.K, FB.KG
    for i = 1, NV do
        local x, y, z = DR.v[i * 3 - 2], DR.v[i * 3 - 1], DR.v[i * 3]
        local nx, ny, nz = DR.n[i * 3 - 2], DR.n[i * 3 - 1], DR.n[i * 3]
        if z < 6 and x > 4 then z = z - gueule * (x - 4) * 0.34 elseif x > 8 then z = z + gueule * (x - 8) * 0.10 end
        if x < -2 then local q = (-2 - x) / 30 z = z + 3.5 * q * sin(t * 9 + y * 0.2) y = y * (1 + 0.12 * q * sin(t * 7)) end
        local PX, PY, PZ = c.x + (f.x * x + r.x * y + u.x * z) * k, c.y + (f.y * x + r.y * y + u.y * z) * k, c.z + (f.z * x + r.z * y + u.z * z) * k
        TPX[i], TPY[i], TPZ[i] = PX, PY, PZ
        local gx, gy, gz = f.x * nx + r.x * ny + u.x * nz, f.y * nx + r.y * ny + u.y * nz, f.z * nx + r.z * ny + u.z * nz
        local vx, vy, vz = CX - PX, CY - PY, CZ - PZ
        local l = 1 / sqrt(vx * vx + vy * vy + vz * vz + 1e-6)
        local fa = min(abs(gx * vx + gy * vy + gz * vz) * l, 1)           -- 1 = face a la camera, 0 = bord
        local lu = max(0.5 + 0.5 * gz, 0)
        local ga = exp(-((x - 16) ^ 2 * 0.8 + y * y * 1.4 + (z + 1) ^ 2 * 1.6) / 150)    -- gueule
        local ec = 0.5 + 0.5 * sin(x * 0.55 + y * 0.8 + sin(z * 0.5) * 2 - t * 7)       -- ecailles qui ondulent comme des flammes
        local ch = 0.10 + 0.30 * lu ^ 1.2 * (0.55 + 0.45 * ec) + 0.42 * fa ^ 1.6 + 1.1 * ga + 0.10 * (x > 30 and 1 or 0) * fa
        if x < -4 then ch = ch * 0.72 end                              -- cornes et criniere moins chaudes
        local er = (0.04 + 1.6 * ch ^ 3) * force
        local eg = er * 0.012
        local rr, gg = er / K, eg / KG
        local m = max(rr, gg, 1e-6)
        TM[i] = m
        if m > mx then mx = m end
        TR[i], TG[i] = rr, gg
        TA[i] = min(1, 0.30 + 0.85 * fa ^ 0.7)
    end
    local T = DR.t
    local o = {}
    for q = 1, #T, 4 do
        local a, b, d = T[q], T[q + 1], T[q + 2]
        o[#o + 1] = { q, ((TPX[a] + TPX[b] + TPX[d]) / 3 - CX) ^ 2 + ((TPY[a] + TPY[b] + TPY[d]) / 3 - CY) ^ 2 + ((TPZ[a] + TPZ[b] + TPZ[d]) / 3 - CZ) ^ 2 }
    end
    table.sort(o, function(a, b) return a[2] > b[2] end)
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local nx = min(6, ceil(mx - 1 - 1e-6))
    local OEIL = 18 * force
    local function Passe(mode)
        mesh.Begin(MATERIAL_TRIANGLES, #o)
        for _, w in ipairs(o) do
            local q = w[1]
            local oeil = T[q + 3] == 1
            for j = 0, 2 do
                local i = T[q + j]
                V1:SetUnpacked(TPX[i], TPY[i], TPZ[i])
                PO(V1)
                TC(0, 0.5, 0.5)
                local rr, gg, m, al = TR[i], TG[i], TM[i], TA[i]
                if oeil then rr, gg, al = OEIL / K, OEIL * 0.25 / KG, 1 m = max(rr, gg) end
                if mode == 0 then CO(255, 255, 255, 255)
                elseif mode == 1 then
                    if m > 1 then rr, gg = rr / m, gg / m end
                    CO(Enc(rr), Enc(gg), BCOV * al, 255 * al)
                else
                    local f = m > 1 and min(m - 1, nx) / nx / m or 0
                    CO(Enc(rr * f), Enc(gg * f), 0, 255 * al)
                end
                AV()
            end
        end
        mesh.End()
    end
    Plein()
    render.SetMaterial(M("fbx_glow"))
    if render.OverrideColorWriteEnable then
        render.OverrideColorWriteEnable(true, false)
        render.OverrideDepthEnable(true, true)
        Passe(0)
        render.OverrideColorWriteEnable(false, false)
        render.OverrideDepthEnable(false, false)
    end
    Passe(1)
    if nx > 0 then
        render.SetMaterial(M("fbx_glow_add"))
        for _ = 1, nx do Passe(2) end
    end
end

-- ------------------------------------------------------------------ DRAGON de la reference (D28Dragon, donnees_dragon_zk.lua) le long d'un chemin, en
-- EMISSIF HDR : flammes peintes du jeu (planche fbx_zkd_drag, 32 images, 2,5 s) recolorees par le tonemapper du Fire Ball (creme / orange /
-- rouge) ; Fresnel par sommet (coeur chaud face a la camera, bords plus rouges) ; profondeur ecrite d'abord (corps opaque).
-- o : Chemin(d) -> x, y, z (d = abscisse le long du fil), tete (abscisse du museau), k (echelle), kl (echelle en largeur), lg (fin du fil),
--     t (temps), E (emissif max), a (alpha) ; couches : mat (materiau), prof (profondeur ecrite), fo (decalage d'image), dd (decalage le
--     long du fil : parallaxe), f0 / fp (Fresnel : plancher, puissance), cov (couverture)
local ZX, ZY, ZZ, ZR, ZG, ZA, ZM, ZU, ZV = {}, {}, {}, {}, {}, {}, {}, {}, {}
local CHX, CHY, CHZ, CTX, CTY, CTZ = {}, {}, {}, {}, {}, {}
function X.DragonZk(DZ, o)
    local k, kl, tete, lg = o.k, o.kl or o.k, o.tete, o.lg
    local L0 = (DZ.ymax - DZ.ymin) * k
    local d0 = tete - L0 - 20
    local PAS = 6
    local nc = ceil((L0 + 40) / PAS)
    for j = 0, nc do
        local d = d0 + j * PAS
        CHX[j], CHY[j], CHZ[j] = o.Chemin(min(max(d, 0), lg + 60))
    end
    for j = 0, nc do
        local a, b = max(j - 1, 0), min(j + 1, nc)
        local tx, ty, tz = CHX[b] - CHX[a], CHY[b] - CHY[a], CHZ[b] - CHZ[a]
        local l = sqrt(tx * tx + ty * ty + tz * tz)
        if l < 1e-4 then tx, ty, tz = o.fx, o.fy, o.fz else tx, ty, tz = tx / l, ty / l, tz / l end
        CTX[j], CTY[j], CTZ[j] = tx, ty, tz
    end
    local K, KG = FB.K, FB.KG
    local E, aa, ymin = o.E or 4, o.a or 1, DZ.ymin
    local Vv, Nn, UV = DZ.v, DZ.n, DZ.uv
    local NV = #Vv / 3
    local fr = floor(((o.t or CurTime()) * 12.8 + (o.fo or 0)) % 32)
    local cu, cv = (fr % 8) / 8, floor(fr / 8) / 4
    local mx = 0
    for i = 1, NV do
        local x, y, z = Vv[i * 3 - 2], Vv[i * 3 - 1], Vv[i * 3]
        local d = tete - (y - ymin) * k - (o.dd or 0)
        local q = (d - d0) / PAS
        if q < 0 then q = 0 elseif q > nc - 1e-3 then q = nc - 1e-3 end
        local j = floor(q)
        local f = q - j
        local px, py, pz = CHX[j] + (CHX[j + 1] - CHX[j]) * f, CHY[j] + (CHY[j + 1] - CHY[j]) * f, CHZ[j] + (CHZ[j + 1] - CHZ[j]) * f
        local tx, ty, tz = CTX[j] + (CTX[j + 1] - CTX[j]) * f, CTY[j] + (CTY[j + 1] - CTY[j]) * f, CTZ[j] + (CTZ[j + 1] - CTZ[j]) * f
        -- repere : avant T, droite R = T x Z, haut U = R x T (le D28 regarde vers -Y, droite = -X, haut = +Z)
        local rx, ry, rz = ty, -tx, 0
        local l = sqrt(rx * rx + ry * ry)
        if l < 1e-4 then rx, ry, l = 1, 0, 1 end
        rx, ry = rx / l, ry / l
        local ux, uy, uz = ry * tz - rz * ty, rz * tx - rx * tz, rx * ty - ry * tx
        local al = aa * o.Alpha(d)
        local X1, Y1, Z1 = px, py, pz                       -- partie cachee (pas encore sortie, ou deja entree dans la cible) : ecrasee sur le fil
        if al > 0.01 then X1, Y1, Z1 = px - rx * x * kl + ux * z * kl, py - ry * x * kl + uy * z * kl, pz - rz * x * kl + uz * z * kl end
        ZX[i], ZY[i], ZZ[i] = X1, Y1, Z1
        local nx, ny, nz = Nn[i * 3 - 2], Nn[i * 3 - 1], Nn[i * 3]
        local gx, gy, gz = -rx * nx + ux * nz - tx * ny, -ry * nx + uy * nz - ty * ny, -rz * nx + uz * nz - tz * ny
        local vx, vy, vz = CX - X1, CY - Y1, CZ - Z1
        local lv = 1 / sqrt(vx * vx + vy * vy + vz * vz + 1e-6)
        local fa = min(abs(gx * vx + gy * vy + gz * vz) * lv, 1)
        local f0 = o.f0 or 0.28
        local er = E * (f0 + (1 - f0) * fa ^ (o.fp or 0.9))
        local rr, gg = er / K, er * 0.012 / KG
        local m = max(rr, gg, 1e-6)
        if m > mx then mx = m end
        ZR[i], ZG[i], ZM[i] = rr, gg, m
        ZA[i] = al
        ZU[i], ZV[i] = cu + (0.004 + 0.992 * UV[i * 2 - 1]) / 8, cv + (0.004 + 0.992 * UV[i * 2]) / 4
    end
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local T = DZ.t
    local nt = #T / 3
    local nx = min(6, ceil(mx - 1 - 1e-6))
    local function Passe(mode)
        local t0 = 0
        while t0 < nt do
            local nb = min(10000, nt - t0)
            mesh.Begin(MATERIAL_TRIANGLES, nb)
            for q = t0, t0 + nb - 1 do
                for j = 1, 3 do
                    local i = T[q * 3 + j]
                    V1:SetUnpacked(ZX[i], ZY[i], ZZ[i])
                    PO(V1)
                    TC(0, ZU[i], ZV[i])
                    local rr, gg, m, al = ZR[i], ZG[i], ZM[i], ZA[i]
                    if mode == 0 then CO(255, 255, 255, 255)
                    elseif mode == 1 then
                        if m > 1 then rr, gg = rr / m, gg / m end
                        CO(Enc(rr), Enc(gg), BCOV * al * (o.cov or 1), 255 * al)
                    else
                        local fq = m > 1 and min(m - 1, nx) / nx / m or 0
                        CO(Enc(rr * fq), Enc(gg * fq), 0, 255 * al)
                    end
                    AV()
                end
            end
            mesh.End()
            t0 = t0 + nb
        end
    end
    Plein()
    local mat = o.mat or "fbx_zkd_drag"
    render.SetMaterial(M(mat))
    if render.OverrideColorWriteEnable and o.prof ~= false then
        render.OverrideColorWriteEnable(true, false)
        render.OverrideDepthEnable(true, true)
        Passe(0)
        render.OverrideColorWriteEnable(false, false)
        render.OverrideDepthEnable(false, false)
    end
    Passe(1)
    if nx > 0 then
        render.SetMaterial(M(mat .. "_add"))
        for _ = 1, nx do Passe(2) end
    end
end

-- ------------------------------------------------------------------ branchement sur la chaine de rendu de cl_fireball.lua
X.AV, X.AP = X.AV or {}, X.AP or {}
local function Cle() return FrameNumber and FrameNumber() or CurTime() end
X.Cle = Cle
local function Ajout(L, fn)
    local c = Cle()
    if X.cle ~= c then X.cle, X.AV, X.AP = c, {}, {} end
    local l = L == 1 and X.AV or X.AP
    l[#l + 1] = fn
end
function X.Dessous(fn) Ajout(1, fn) end
function X.Dessus(fn) Ajout(2, fn) end
local function Passer(L)
    if X.cle ~= Cle() or #L == 0 then return end
    local e = EyePos()
    CX, CY, CZ = e.x, e.y, e.z
    ITMS = 1 / (FB.TMS or 1)
    BCOV = 255 * min(1, ITMS) ^ G22
    CUR, NQ, NQA = nil, 0, 0
    for _, fn in ipairs(L) do
        local ok, err = pcall(fn)
        if not ok and not X.ERR then X.ERR = true print("[ark_katon] fbx_d " .. tostring(err)) end
    end
    local ok = pcall(Plein)
    CUR, NQ, NQA = nil, 0, 0
    if render.OverrideColorWriteEnable then render.OverrideColorWriteEnable(false, false) render.OverrideDepthEnable(false, false) end
end
local function Actif() return X.cle == Cle() and (#X.AV > 0 or #X.AP > 0) end
function X.Brancher()
    if FB.Rendu and FB.Rendu ~= X.RenduW then
        local vieux = FB.Rendu
        X.RenduW = function(...)
            if not Actif() then return vieux(...) end
            local RC, RU = render.Clear, render.UpdateScreenEffectTexture
            local f1, f2 = false, false
            render.Clear = function(...)
                RC(...)
                if not f1 then f1 = true Passer(X.AV) end
            end
            render.UpdateScreenEffectTexture = function(i, ...)
                if i == 1 and f1 and not f2 then f2 = true Passer(X.AP) end
                return RU(i, ...)
            end
            local ok, err = pcall(vieux, ...)
            render.Clear, render.UpdateScreenEffectTexture = RC, RU
            if not ok then error(err, 0) end
        end
        FB.Rendu = X.RenduW
    end
    if ARK_MOCK_FBX and ARK_MOCK_FBX ~= X.MockW then
        local vm = ARK_MOCK_FBX
        X.MockW = function(fn, fb) return vm(function() Passer(X.AV) fn() Passer(X.AP) end, fb) end
        ARK_MOCK_FBX = X.MockW
    end
end
X.Brancher()

