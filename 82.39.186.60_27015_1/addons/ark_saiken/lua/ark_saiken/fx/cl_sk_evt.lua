-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/fx/cl_sk_evt.lua
-- ark_saiken/fx/cl_sk_evt.lua (25/11/2026) : effets de la forme de Saiken (evenements du serveur : E.SkEvt). Bulle, queues, crachat, flaque, onde, gaz, saut, atterrissage.
if SERVER then return end
local E = ARK_SAIKEN
local K = E.K
local L, H = K.L, K.H
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
local BLANC = { 255, 255, 255 }
K.EVT = {}
local EVT = K.EVT

-- evenements a l'echelle de la creature : val en unites monde -> ramenee a l'echelle de reglage
local ECH = { bulle = true, crachat = true, flaque = true, aspire = true, onde = true, gaz = true, fin = true }
function K.Jouer(nom, e, pos, dir, v, v2)
    if not EVT[nom] then return end
    local k = ECH[nom] and K.Ke() or (nom == "coup" and 1.35 or 1)
    if ECH[nom] then
        if nom == "crachat" then dir = dir / k
        elseif nom == "gaz" then v, v2 = v / k, v2 / k
        elseif nom ~= "aspire" and nom ~= "queue" and nom ~= "saut" then v = v / k end
    end
    K.CUR = { k = k, o = pos }
    local ok, err = pcall(EVT[nom], e, pos, dir, v, v2)
    K.CUR = nil
    if not ok then print("[ark_saiken] evt " .. nom .. " " .. tostring(err)) end
    if K.PPEvt then K.PPEvt(nom, pos, v) end
end
net.Receive("ArkSaiken_Evt", function()
    local nom, e, pos, dir, v, v2 = net.ReadString(), net.ReadEntity(), net.ReadVector(), Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()), net.ReadFloat(), net.ReadFloat()
    K.Jouer(nom, e, pos, dir, v, v2)
end)

local function Mel(a, b, k) return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k } end
-- position d'un os du modele de la forme
local function Os(ply, nom)
    local cs = E.FormeModele and IsValid(ply) and E.FormeModele(ply)
    if not IsValid(cs) then return nil end
    local b = cs:LookupBone(nom)
    local m = b and cs:GetBoneMatrix(b)
    if m then return K.Loc(m:GetTranslation()), cs end
end
local function Bouche(ply, pos, dir)
    local p = Os(ply, "kuti_up") or Os(ply, "head")
    return p or (pos + dir * 300 + Z * 330)
end

-- arc de vague (bave) devant : centre c, direction, demi-angle, rayon, hauteur
local function Vague(c, z, f, da, r, h, ep, col, a, t, g)
    if a <= 0.01 or h < 2 then return end
    local ns, nv = 56, 8
    local a0 = math.atan2(f.y, f.x)
    render.SetMaterial(K.M("sk_bave"))
    -- 08/12 (optimisation) : vague entiere hors de la pyramide de vue -> rien (cl_sk.lua, VueMaj ; actif seulement dans le hook
    -- ArkSaiken_FX, vue principale). Boule englobante de l'anneau complet : rayon |r| + 1,3 |ep|, hauteur z..z + 1,14 h.
    if K.VueActive and K.VueActive() and K.VueBoule(c.x, c.y, z + h * 0.57, abs(r) + 1.3 * abs(ep) + 0.57 * abs(h) + 1) == 2 then return end
    -- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
    local c1, c2 = col[1], col[2]
    local function S(k, i)
        local u, v = k / ns, i / nv
        local an = a0 + (u * 2 - 1) * da
        local bord = max(sin(pi * u), 0) ^ 0.45
        local cr = 0.78 + 0.22 * sin(an * 9 + g + t * 5) + 0.14 * sin(an * 17 - t * 9 + g * 2)
        local hh = h * bord * cr
        -- profil : monte derriere, crete qui se penche vers l'avant
        local q = v * pi * 0.80
        local x = -ep * cos(q) * 0.9 + ep * 0.55 * v ^ 3
        local zz = z + hh * sin(min(q, pi * 0.5)) * (v < 0.62 and 1 or (1 - 0.35 * ((v - 0.62) / 0.38) ^ 2))
        local rr = r + x
        mesh.Position(c.x + cos(an) * rr, c.y + sin(an) * rr, zz)
        mesh.TexCoord(0, u * 4 + t * 0.15, v * 1.2 - t * 0.9)
        local e = v ^ 1.6
        mesh.Color(c2[1] + (c1[1] - c2[1]) * e, c2[2] + (c1[2] - c2[2]) * e, c2[3] + (c1[3] - c2[3]) * e, 255 * a * L(0, 0.12, u) * L(1, 0.88, u) * (0.35 + 0.65 * L(0, 0.3, v)))
        mesh.AdvanceVertex()
    end
    mesh.Begin(MATERIAL_QUADS, ns * nv)
    for k = 0, ns - 1 do for i = 0, nv - 1 do S(k, i) S(k + 1, i) S(k + 1, i + 1) S(k, i + 1) end end
    mesh.End()
end

-- nuee de volutes autour d'un point (poussiere / vapeur)
local function Nuee(c, n, g, o)
    local P = {}
    for k = 1, n do
        local an = H(g, k) * 2 * pi
        P[k] = { an, (o.r0 or 60) + (o.dr or 120) * H(g, k + 40), (o.v or 260) * (0.5 + 0.8 * H(g, k + 80)), (o.s or 70) * (0.6 + 0.8 * H(g, k + 120)), H(g, k + 160), (o.dur or 1.2) * (0.7 + 0.5 * H(g, k + 200)), (o.h or 30) * H(g, k + 240), k % 2 == 0 }
    end
    return function(t, cam)
        local V = {}
        for k, q in ipairs(P) do
            local u = t / q[6]
            if u < 1 then
                local r = q[2] + q[3] * (1 - (1 - u) ^ 2.4) * 0.75
                V[#V + 1] = { c.x + cos(q[1]) * r, c.y + sin(q[1]) * r, c.z + q[7] + q[4] * 0.45 + (o.mz or 50) * u, q[4] * (0.55 + 1.0 * u ^ 0.6), (q[5] - 0.5) * 1.6 + t * (q[5] - 0.5) * 0.8, Mel(o.c1 or { 250, 249, 255 }, o.c2 or { 222, 219, 240 }, q[5]), (o.a or 0.5) * L(0, 0.08, u) * L(1, 0.45, u), 1 + 14 * u ^ 1.2, mir = q[8] }
            end
        end
        K.Volutes(V, cam)
    end
end

-- ================================================================== ENTREE (v2) : le sol bout, la bulle geante se gonfle, se REMPLIT de bave, tremble, et creve en tsunami
local T_POP = 2.15
-- surface de bave dans la bulle : disque a hauteur h (ondule) + corps de bave sous la surface (bas de la sphere)
local function Remplissage(c, rr, h, sol, t, a, cam, g)
    -- corps : calotte basse de la sphere jusqu'a h
    -- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
    local ch = math.Clamp((h - c.z) / rr, -0.98, 0.98)
    local phs = math.acos(ch)                                  -- angle (depuis le sommet) de la surface
    local nt, np = 14, 48
    local c1, c2 = K.BAVE[1], { 150, 146, 190 }
    render.SetMaterial(K.M("sk_bave"))
    -- 08/12 (optimisation) : bulle entiere hors de la pyramide de vue -> rien (voir Vague). Boule : rayon 1,1 rr (ondes de surface
    -- comprises), plus l'ecart du plan de surface h et du sol releve.
    if K.VueActive and K.VueActive() and K.VueBoule(c.x, c.y, c.z, abs(rr) * 1.1 + abs(h - c.z) + max(0, sol + 1 - c.z) + 1) == 2 then return end
    mesh.Begin(MATERIAL_QUADS, nt * np)
    local function S(i, j)
        local ph = phs + (math.pi - phs) * i / nt
        local an = 2 * pi * j / np
        local sp = sin(ph) * 0.985
        local x, y, z = c.x + cos(an) * sp * rr, c.y + sin(an) * sp * rr, max(c.z + cos(ph) * rr * 0.985, sol + 1)
        if i == 0 then z = z + rr * 0.018 * (sin(an * 5 + t * 7) + sin(an * 3 - t * 5)) end
        local vx, vy, vz = cam.x - x, cam.y - y, cam.z - z
        local l = sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
        local f = 1 - abs((cos(an) * sin(ph) * vx + sin(an) * sin(ph) * vy + cos(ph) * vz) / l)
        local e = min(0.25 + 0.75 * (i / nt) + 0.25 * f, 1)
        mesh.Position(x, y, z)
        mesh.TexCoord(0, j / np * 5 + t * 0.10, i / nt * 1.4 - t * 0.30)
        mesh.Color(c1[1] + (c2[1] - c1[1]) * e, c1[2] + (c2[2] - c1[2]) * e, c1[3] + (c2[3] - c1[3]) * e, 255 * a * 0.93)
        mesh.AdvanceVertex()
    end
    for i = 0, nt - 1 do for j = 0, np - 1 do S(i, j) S(i + 1, j) S(i + 1, j + 1) S(i, j + 1) end end
    mesh.End()
    -- surface
    local rs = rr * sin(phs) * 0.985
    local nr = 8
    mesh.Begin(MATERIAL_QUADS, nr * np)
    local function D(i, j)
        local q = i / nr
        local an = 2 * pi * j / np
        local x, y = c.x + cos(an) * rs * q, c.y + sin(an) * rs * q
        local z = h + rr * 0.018 * (sin(an * 5 + t * 7) + sin(an * 3 - t * 5)) * q + rr * 0.02 * sin(q * 14 - t * 9) * (1 - q)
        mesh.Position(x, y, z)
        mesh.TexCoord(0, (x - c.x) / rr * 1.5 + t * 0.2, (y - c.y) / rr * 1.5)
        local m = 0.75 + 0.25 * sin(q * 14 - t * 9)
        mesh.Color(250 * m, 249 * m, 255, 255 * a * 0.9)
        mesh.AdvanceVertex()
    end
    for i = 0, nr - 1 do for j = 0, np - 1 do D(i, j) D(i + 1, j) D(i + 1, j + 1) D(i, j + 1) end end
    mesh.End()
end
-- eclair de chakra (zigzag lumineux) entre deux points
local function Eclair(p, q, g, t, cam, w, col, a)
    local pts = {}
    local n = math.floor(t * 18)
    for i = 0, 10 do
        local u = i / 10
        local d = sin(pi * u) * 46
        pts[#pts + 1] = { p.x + (q.x - p.x) * u + (H(g + n, i) - 0.5) * 2 * d, p.y + (q.y - p.y) * u + (H(g + n, i + 20) - 0.5) * 2 * d, p.z + (q.z - p.z) * u + (H(g + n, i + 40) - 0.5) * 2 * d, w * (0.4 + 0.6 * sin(pi * u)), L(0, 0.1, u) * L(1, 0.9, u) }
    end
    K.Tube(pts, cam, { c = { { 255, 255, 255 }, col }, a = a, mat = "sk_blanc", ns = 6 })
end
EVT.bulle = function(ply, pos, dir, R)
    K.BULLE_T = K.BULLE_T or {}
    if IsValid(ply) then K.BULLE_T[ply] = CurTime() end
    local g = 3.7
    local sol = pos.z
    local GO = K.GouttesPrep(pos + Z * 360, 130, 11, { v = 1050, el = 1.2, r = 24, sol = sol, R = R * 0.85 })
    local PL = {}                                                  -- pluie de bave apres l'eclatement
    for k = 1, 90 do PL[k] = { H(g, k + 700) * 6.283, R * 2.3 * sqrt(H(g, k + 720)), 0.1 + 1.5 * H(g, k + 740), 8 + 15 * H(g, k + 760) ^ 2, 900 + 500 * H(g, k + 780) } end
    local BO = {}                                                  -- bulles qui s'envolent
    for k = 1, 46 do BO[k] = { H(g, k + 800) * 6.283, 0.2 + 1.2 * H(g, k + 820), 260 + 520 * H(g, k + 840), 16 + 52 * H(g, k + 860) ^ 2, 1.6 + 1.6 * H(g, k + 880) } end
    local NU = Nuee(Vector(pos.x, pos.y, sol), 40, 5, { r0 = 300, dr = 300, v = 900, s = 130, dur = 1.7, h = 70, a = 0.42 })
    local GR = K.DisquePrep(pos, R * 1.75, 12)
    local GB = K.DisquePrep(pos, 470, 8)
    K.Ajouter({ dur = 6.4, dessin = function(t, cam)
        local base = pos
        -- ---------------------------------------- 1. le sol bout
        if t < T_POP then
            local b = L(0.05, 0.75, t)
            K.Disque(GB, 0.15 + 0.85 * b, 0.7 + t * 0.05, { 255, 255, 255 }, 0.92 * L(0, 0.2, t), "sk_flaque_b", 2.5)
            local li = {}
            for k2 = 1, 34 do
                local u = (t * (0.9 + 0.7 * H(g, k2)) + H(g, k2 + 30)) % 1
                local an, r2 = H(g, k2 + 60 + floor(t * 1.3 + H(g, k2)) * 5) * 6.283, 430 * b * sqrt(H(g, k2 + 90))
                li[#li + 1] = { base.x + cos(an) * r2, base.y + sin(an) * r2, sol + 4 + 10 * u, (8 + 30 * H(g, k2 + 120)) * L(0, 0.7, u) * b, 0, 240, 238, 255, 225 * L(0, 0.1, u) * L(1, 0.90, u) }
            end
            -- bulles qui montent en spirale autour
            for k2 = 1, 60 do
                local u = (t * 0.55 + H(g, k2 + 200)) % 1
                local an, r2 = H(g, k2 + 230) * 6.283 + t * 1.2, (260 + 520 * H(g, k2 + 260)) * (1 - 0.35 * u)
                li[#li + 1] = { base.x + cos(an) * r2, base.y + sin(an) * r2, sol + 10 + 820 * u, 7 + 20 * H(g, k2 + 290) ^ 2, 0, 236, 240, 255, 210 * L(0.1, 0.5, t) * L(0, 0.1, u) * L(1, 0.85, u) }
            end
            K.Sprites(li, "sk_goutte")
            -- filets de bave qui montent du sol vers la bulle
            for k2 = 1, 20 do
                local an = k2 * 2.39996
                local r0 = 420 * b * (0.5 + 0.5 * H(g, k2 + 320))
                local ph = L(0.15 + 0.03 * k2, 0.8 + 0.04 * k2, t)
                local pts = {}
                for i = 0, 12 do
                    local u = i / 12 * ph
                    local aa = an + 1.6 * u + t * 0.8
                    local r = r0 * (1 - 0.55 * u ^ 1.6)
                    pts[#pts + 1] = { base.x + cos(aa) * r, base.y + sin(aa) * r, sol + 6 + 560 * u ^ 1.5, 15 * max(sin(pi * (0.15 + 0.85 * i / 12)), 0.03) ^ 0.8, L(0, 0.1, i / 12) }
                end
                K.Tube(pts, cam, { c = K.BAVE, a = 0.9 * L(0, 0.2, t) * (1 - L(1.2, 1.7, t)), ns = 8, ou = -t * 1.5 + k2 })
            end
            -- ---------------------------------------- 2. la bulle gonfle (ressort), tremble avant de crever
            local kg = L(0.22, 1.55, t)
            local res = 1 + 0.07 * sin(t * 11) * exp(-2.2 * max(t - 0.4, 0)) - 0.05 * L(1.95, T_POP, t)
            local rr = max(R * (0.10 + 0.90 * kg ^ 0.75) * res, 8)
            local c = base + Z * (rr * (0.62 + 0.12 * kg))
            local trem = 0.016 + 0.05 * L(1.7, T_POP, t)
            local function fn(x, y, z) return 1 + trem * (sin(x * 4 + t * 7 + g) * cos(y * 3.4 - t * 6) + 0.7 * sin(z * 5 - t * 9)) end
            local aB = L(0.2, 0.4, t)
            -- refraction : le decor se deforme a travers la bulle
            if render.UpdateRefractTexture and aB > 0.05 then
                local m = K.M("sk_onde")
                render.UpdateRefractTexture()
                m:SetFloat("$refractamount", 0.022 * aB)
                K.Sphere(c, rr * 0.995, cam, { mat = "sk_onde", a0 = 1, a1 = 0, eu = 3, ev = 2, fn = fn, zmin = sol + 1, nt = 16, np = 28 })
            end
            -- la bulle se remplit de bave : le niveau monte et cache Saiken qui grandit dedans
            local niv = L(0.95, 2.05, t)
            if niv > 0.01 then Remplissage(c, rr * 0.985, sol + 4 + (c.z + rr * 0.80 - sol) * niv, sol, t, L(0.95, 1.1, t), cam, g) end
            -- film arriere, film avant, lisere
            K.Sphere(c, rr, cam, { mat = "sk_film", a0 = 0.10, a1 = 0.95, p = 1.3, eu = 2, ev = 1, ou = t * 0.07, ov = t * 0.16, fn = fn, zmin = sol + 1, a = 0.75 * aB, nt = 28, np = 48 })
            K.Sphere(c, rr * 1.002, cam, { mat = "sk_film", a0 = 0.02, a1 = 0.8, p = 2.6, eu = 3, ev = 2, ou = -t * 0.12, ov = t * 0.05, fn = fn, zmin = sol + 1, a = 0.7 * aB, nt = 28, np = 48 })
            K.Sphere(c, rr * 1.004, cam, { mat = "sk_blanc", a0 = 0.0, a1 = 0.95, p = 6.5, col = { 252, 251, 255 }, fn = fn, zmin = sol + 1, a = aB, nt = 28, np = 48 })
            -- reflets de fenetre (4 carreaux courbes) + petit reflet oppose
            local v = cam - c
            v:Normalize()
            local R1 = Vector(v.y, -v.x, 0)
            R1:Normalize()
            local U1 = R1:Cross(v)
            U1:Normalize()
            -- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
            render.SetMaterial(K.M("sk_blanc"))
            mesh.Begin(MATERIAL_QUADS, 4 * 36 + 16)
            local function Pq(ax, ay, al)
                local ro2 = min(ax * ax + ay * ay, 0.98)
                local d = R1 * ax + U1 * ay + v * sqrt(1 - ro2)
                mesh.Position(c.x + d.x * rr * 1.012, c.y + d.y * rr * 1.012, max(c.z + d.z * rr * 1.012, sol + 1))
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(255, 255, 255, al)
                mesh.AdvanceVertex()
            end
            for q = 0, 3 do
                local x0, y0 = -0.66 + (q % 2) * 0.175, 0.40 + floor(q / 2) * 0.185
                for i = 0, 5 do
                    for j = 0, 5 do
                        local function P2(a, b2)
                            local fx2, fy = a / 6, b2 / 6
                            Pq(x0 + fx2 * 0.155 + 0.02 * fy, y0 + fy * 0.165 - 0.03 * fx2, 255 * aB * (0.25 + 0.55 * fy) * (0.75 + 0.25 * sin(t * 2)))
                        end
                        P2(i, j) P2(i + 1, j) P2(i + 1, j + 1) P2(i, j + 1)
                    end
                end
            end
            for i = 0, 15 do
                local function P3(a, b2)
                    local an = -0.95 + 0.55 * a / 16
                    local ro = 0.83 + 0.06 * b2
                    Pq(cos(an) * ro, sin(an) * ro, 200 * aB * sin(pi * a / 16))
                end
                P3(i, 0) P3(i + 1, 0) P3(i + 1, 1) P3(i, 1)
            end
            mesh.End()
            -- chakra violet qui crepite dedans
            if t > 1.15 then
                for k2 = 1, 7 do
                    local a1, a2 = H(g, k2 + floor(t * 9)) * 6.283, H(g, k2 + 40 + floor(t * 9)) * 6.283
                    local p1 = c + Vector(cos(a1), sin(a1), 0.6 * sin(a1 * 3)) * (rr * 0.75)
                    local p2 = c + Vector(cos(a2), sin(a2), 0.8 * cos(a2 * 2)) * (rr * 0.30)
                    Eclair(p1, p2, k2 * 11, t, cam, 5, { 190, 150, 255 }, 0.85 * L(1.15, 1.5, t))
                end
                K.Lueur(c, rr * 0.95, { 170, 140, 255 }, 0.35 * L(1.2, 2.1, t) * (0.7 + 0.3 * sin(t * 26)))
            end
            return
        end
        -- ---------------------------------------- 3. elle creve : TSUNAMI de bave
        local tp = t - T_POP
        local c = base + Z * (R * 0.74)
        if not GO.sec then GO.sec = true K.Secouer(30, 1.1) end
        K.Lueur(c, R * 1.9, { 150, 136, 255 }, 0.8 * (1 - L(0.02, 0.22, tp)))
        K.Lueur(c, R * 1.0, { 255, 255, 255 }, 0.8 * (1 - L(0.01, 0.12, tp)))
        K.Disque(GR, 0.35 + 0.65 * L(0, 0.6, tp) ^ 0.6, 1.4, { 255, 255, 255 }, 0.9 * L(0, 0.08, tp) * (1 - L(2.8, 4.1, tp)), "sk_flaque_b", 3)
        if tp < 0.26 then
            K.Sphere(c, R * (1 + 0.65 * L(0, 0.24, tp)), cam, { mat = "sk_film", a0 = 0.0, a1 = 1.0, p = 1.8, a = 1 - L(0.04, 0.26, tp), ou = t, zmin = sol + 1 })
        end
        -- vague : 3 couronnes epaisses, la premiere tres haute
        for q = 1, 4 do
            local u = L(0.03 * (q - 1), 0.85 + 0.16 * q, tp) ^ 0.75
            local r0 = R * 0.72 + R * (1.75 + 0.25 * q) * u
            local hh = (q == 1 and 420 or 260) * (1 - u) ^ 0.75 * L(0, 0.05, tp)
            K.Couronne(base, sol + 2, r0, r0 + 110 + 90 * u, hh, K.BAVE, (q == 1 and 0.97 or 0.85) * (1 - L(0.62, 1.0, u)), t, q * 2.3, 9 + 4 * q)
        end
        K.Gouttes(GO, tp, cam, { 242, 240, 255 }, 1 - L(1.6, 2.4, tp), 900)
        NU(tp, cam)
        -- lambeaux de film
        for k = 1, 22 do
            local an, el = k * 0.2856 + H(g, k), 0.1 + 1.3 * H(g, k + 20)
            local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
            local o = R * (0.95 + 0.95 * L(0, 0.7, tp))
            local s = Vector(-sin(an), cos(an), 0)
            local pts = {}
            for i = 0, 10 do
                local u = i / 10
                local q = c + d * o + s * ((u - 0.5) * 330) - Z * (420 * tp * tp) + d * (-90 * (u - 0.5) ^ 2 * 4 + 14 * sin(tp * 20 + k))
                pts[#pts + 1] = { q.x, q.y, q.z, 46 * max(sin(pi * u), 0.03) ^ 0.7 * (1 - L(0.25, 0.9, tp)) + 0.2, L(0, 0.2, u) * L(1, 0.8, u) }
            end
            K.Tube(pts, cam, { c = { { 252, 251, 255 }, { 205, 215, 250 } }, a = 0.75 * (1 - L(0.25, 0.85, tp)), mat = "sk_voile", apl = 0.2, ns = 8, ou = t })
        end
        -- bulles qui s'envolent
        local li = {}
        for k, q in ipairs(BO) do
            if tp < q[5] then
                local r2 = R * 0.6 + q[3] * tp * 1.2
                li[#li + 1] = { base.x + cos(q[1]) * cos(q[2]) * r2 + 20 * sin(tp * 3 + k), base.y + sin(q[1]) * cos(q[2]) * r2, sol + 120 + sin(q[2]) * r2 * 1.1 + 90 * tp, q[4], 0, 240, 243, 255, 190 * L(q[5], q[5] - 0.25, tp) * L(0, 0.1, tp) }
            end
        end
        K.Sprites(li, "sk_goutte")
        -- pluie de bave
        li = {}
        for k, q in ipairs(PL) do
            local tt = tp - q[3]
            if tt > 0 then
                local z = sol + q[5] - 480 * tt * tt - 60 * tt
                local x, y = base.x + cos(q[1]) * q[2], base.y + sin(q[1]) * q[2]
                if z > sol then
                    li[#li + 1] = { x, y, z, q[4], 0, 242, 240, 255, 235 }
                    li[#li + 1] = { x, y, z + 18 + 26 * tt, q[4] * 0.6, 0, 242, 240, 255, 120 }
                else
                    local ti = tt - sqrt(q[5] / 480)
                    if ti < 0.4 then li[#li + 1] = { x, y, sol + 5, q[4] * (1 + 2.5 * ti), 0, 242, 240, 255, 220 * (1 - ti / 0.4), nil, nil, nil, nil, 1.6 } end
                end
            end
        end
        K.Sprites(li, "sk_goutte")
    end })
end

-- ================================================================== POST-PROCESS propre a Saiken (en plus du profil commun « demon »)
local PP = { }
K.PPEvt = function(nom, pos, v)
    if nom == "bulle" or nom == "atterri" or nom == "gaz" or nom == "onde" or nom == "fin" or nom == "tete" or nom == "tsunami" or nom == "orbe_charge" or nom == "orbe_impact" then PP[nom] = { t = CurTime(), pos = pos, v = v } end
end
local function Force(q, r0, r1)
    if not q then return 0 end
    return 1 - L(r0, r1, (EyePos() - q.pos):Length())
end
hook.Add("RenderScreenspaceEffects", "ArkSaiken_PP", function()
    local now = CurTime()
    local br, co, sa, ar, ag, ab, blo, nb = 0, 1, 1, 0, 0, 0, 0, false
    local q = PP.bulle
    if q and now - q.t < 4.5 then
        local t, f = now - q.t, Force(q, 3500, 7500)
        local ch = L(0.1, 1.9, t) * (t < T_POP and 1 or 0)
        br = br - 0.10 * ch * f
        co = co + 0.16 * ch * f
        sa = sa - 0.55 * ch * f
        ab = ab + 0.02 * ch * f
        local tp = t - T_POP
        if tp >= 0 then
            if tp < 0.06 and f > 0.1 then nb = true end
            local e = exp(-tp * 6.0) * f
            br = br + 0.10 * e
            ab = ab + 0.04 * e
            ar = ar + 0.02 * e
            blo = blo + 0.45 * e + 0.06 * f * (1 - L(0.8, 2.0, tp))
            co = co + 0.10 * f * (1 - L(0.6, 2.0, tp))
        end
    end
    q = PP.atterri
    if q and now - q.t < 1.6 then
        local t, f = now - q.t, Force(q, 2600, 6000)
        local e = exp(-t * 5) * f
        if t < 0.045 and f > 0.2 then nb = true end
        br, blo, co = br + 0.07 * e, blo + 0.30 * e, co + 0.12 * e
    end
    q = PP.onde
    if q and now - q.t < 1.2 then
        local e = exp(-(now - q.t) * 5) * Force(q, 2600, 6000)
        br, blo = br + 0.05 * e, blo + 0.25 * e
    end
    q = PP.tete
    if q and now - q.t < 0.8 then
        local e = exp(-(now - q.t) * 7) * Force(q, 3000, 6500)
        br, co = br + 0.05 * e, co + 0.12 * e
    end
    q = PP.orbe_charge
    if q and now - q.t < 1.8 then
        local t, f = now - q.t, Force(q, 5000, 9000)
        local k = L(0, 1.2, t) * (1 - L(1.5, 1.75, t)) * f
        br, co, sa, ab = br - 0.13 * k, co + 0.16 * k, sa - 0.45 * k, ab + 0.03 * k
    end
    q = PP.orbe_impact
    if q and now - q.t < 3.0 then
        local t, f = now - q.t, Force(q, 6000, 11000)
        if t < 0.07 and f > 0.1 then nb = true end
        local e = exp(-t * 3.5) * f
        br, co, blo, ab = br + 0.14 * e, co + 0.14 * e, blo + 0.35 * e, ab + 0.04 * e
        sa = sa - 0.25 * f * (1 - L(0.8, 2.6, t))
    end
    q = PP.gaz
    if q and now - q.t < 6.5 then
        local t, f = now - q.t, Force(q, 3600, 8000)
        local k = L(0, 0.35, t) * (1 - L(3.8, 6.2, t)) * f
        ag, ar = ag + 0.030 * k, ar + 0.012 * k
        sa = sa - 0.18 * k
        co = co + 0.10 * k
        blo = blo + 0.15 * k + 0.35 * exp(-t * 5) * f
        br = br + 0.05 * exp(-t * 6) * f - 0.02 * k
    end
    local moi = LocalPlayer()
    if IsValid(moi) and moi:GetNWFloat("ArkSaikenGaz", 0) > now then ag, sa, br = ag + 0.05, sa - 0.25, br - 0.04 end
    if br == 0 and co == 1 and sa == 1 and blo < 0.01 and not nb then return end
    DrawColorModify({ ["$pp_colour_addr"] = ar, ["$pp_colour_addg"] = ag, ["$pp_colour_addb"] = ab, ["$pp_colour_brightness"] = nb and -0.10 or br,
        ["$pp_colour_contrast"] = nb and 2.2 or co, ["$pp_colour_colour"] = nb and 0 or math.max(sa, 0), ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 })
    if blo > 0.02 and DrawBloom then DrawBloom(0.86, math.min(blo, 1), 8, 8, 1, 1, 0.80, 0.76, 1) end
end)

-- ================================================================== QUEUES (balayage)
local POINTES = { "r tail04", "r tail14", "r tail24", "l tail04", "l tail14", "l tail024" }
EVT.queue = function(ply, pos, dir)
    local HI = {}
    local g = (pos.x + pos.y) % 97
    local pous = Nuee(Vector(pos.x, pos.y, pos.z) + dir * 300, 16, g, { r0 = 60, dr = 260, v = 260, s = 80, dur = 1.0, h = 20 })
    K.Secouer(5, 0.35)
    K.Ajouter({ dur = 1.1, dessin = function(t, cam)
        if t < 0.34 then
            local s = { t = t }
            for i, n in ipairs(POINTES) do s[i] = Os(ply, n) end
            HI[#HI + 1] = s
        end
        local a = 1 - L(0.30, 0.70, t)
        for i = 1, #POINTES do
            local pts = {}
            local n = #HI
            for j = max(1, n - 22), n do
                local p = HI[j][i]
                if p then
                    local u = (j - max(1, n - 22)) / max(min(n - 1, 22), 1)
                    pts[#pts + 1] = { p.x, p.y, p.z, 54 * u ^ 0.8 * (1 - L(0.25, 0.7, t)) + 0.3, u ^ 1.2 }
                end
            end
            if #pts >= 3 and n > 1 then
                local d = (Vector(pts[#pts][1], pts[#pts][2], pts[#pts][3]) - Vector(pts[1][1], pts[1][2], pts[1][3])):Length()
                if d > 120 then
                    K.Tube(pts, cam, { c = K.BAVE, a = 0.75 * a, ns = 10, apl = 0.35, ou = -t * 3 + i, mat = "sk_voile" })
                    -- gouttes arrachees
                    local li = {}
                    for q = 1, 8 do
                        local p = pts[max(1, #pts - q * 2)]
                        li[#li + 1] = { p[1] + (H(g, q + i * 9) - 0.5) * 90, p[2] + (H(g, q + i * 11) - 0.5) * 90, p[3] - 60 * t + (H(g, q + i * 13) - 0.5) * 80, 5 + 9 * H(g, q + i), 0, 240, 238, 255, 230 * a }
                    end
                    K.Sprites(li, "sk_goutte")
                end
            end
        end
        if t > 0.05 then pous(t - 0.05, cam) end
        local c = pos + dir * 120
        if t > 0.02 and t < 0.75 then
            Vague(c, pos.z + 2, dir, 1.35, 250 + 330 * L(0, 0.4, t), 60 * (1 - L(0.2, 0.7, t)), 40, K.BAVE, 0.75 * (1 - L(0.3, 0.75, t)), t, g)
        end
    end })
end

-- ================================================================== TOUCHE
EVT.coup = function(e, pos, dir, k)
    local g = (pos.x * 0.7 + pos.y) % 89
    local GO = K.GouttesPrep(pos, 20, g, { v = 420 * k, el = 1.2, r = 10 })
    local c = Vector(pos.x, pos.y, pos.z)
    K.Secouer(3.5, 0.2)
    K.Ajouter({ dur = 0.9, dessin = function(t, cam)
        K.Lueur(c, 150 * k * (0.5 + 0.5 * L(0, 0.06, t)), { 225, 220, 255 }, 0.8 * (1 - L(0.02, 0.2, t)))
        K.Gouttes(GO, t, cam, { 242, 240, 255 }, 1 - L(0.3, 0.85, t), 800)
        local pts = {}
        for q = 1, 9 do
            local an = q * 0.698 + g
            local d = Vector(cos(an) * 0.8, sin(an) * 0.8, 0.45 * sin(q * 2.4))
            local o = 20 + 130 * k * L(0, 0.25, t) ^ 0.6
            local P = {}
            for i = 0, 7 do
                local u = i / 7
                local p = c + d * (o * (0.25 + 0.75 * u))
                P[#P + 1] = { p.x, p.y, p.z - 120 * t * t * u, 13 * k * max(sin(pi * u ^ 1.5), 0.02) ^ 0.8 * (1 - L(0.15, 0.4, t)) + 0.2, 1 }
            end
            K.Tube(P, cam, { c = K.BAVE, a = 1 - L(0.2, 0.42, t), ns = 7, ou = -t })
        end
    end })
end

-- ================================================================== CRACHAT D'ACIDE + FLAQUE
EVT.crachat = function(ply, p, v, T, k)
    local g = (p.x + p.y * 1.3) % 83
    K.Secouer(3, 0.2)
    K.Ajouter({ dur = T + 0.05, dessin = function(t, cam)
        local function Pos(x) return p.x + v.x * x, p.y + v.y * x, p.z + v.z * x - 750 * x * x end
        local pts = {}
        for i = 0, 16 do
            local u = i / 16
            local tx = t - 0.16 * (1 - u)
            if tx > -0.02 then
                local x, y, z = Pos(max(tx, 0))
                local pr = u < 0.8 and (u / 0.8) ^ 1.6 or sqrt(max(1 - ((u - 0.8) / 0.2) ^ 2, 0.0))
                pts[#pts + 1] = { x, y, z, (3 + 44 * k * pr) * (1 + 0.10 * sin(u * 14 - t * 30 + g)), L(0, 0.2, u) }
            end
        end
        K.Tube(pts, cam, { c = K.ACIDE, a = 0.96, ns = 12, eu = 160, ou = -t * 3 })
        local li = {}
        for q = 1, 16 do
            local tx = t - 0.02 - 0.17 * H(g, q)
            if tx > 0 then
                local x, y, z = Pos(tx)
                li[#li + 1] = { x + (H(g, q + 20) - 0.5) * 110 * k, y + (H(g, q + 40) - 0.5) * 110 * k, z + (H(g, q + 60) - 0.5) * 100 * k, 4 + 12 * H(g, q + 80) ^ 2 * k, 0, 226, 246, 150, 240 }
            end
        end
        K.Sprites(li, "sk_goutte")
    end })
end
EVT.flaque = function(ply, pos, dir, R)
    local g = (pos.x * 1.1 + pos.y) % 79
    local GR = K.DisquePrep(pos, R * 1.25, 8)
    local GO = K.GouttesPrep(pos + Z * 12, 28, g, { v = 520, el = 1.15, r = 13, sol = pos.z })
    local rot = H(g, 1) * 6.28
    K.Secouer(4, 0.25)
    local NU = Nuee(pos, 9, g, { r0 = 20, dr = 90, v = 160, s = 55, dur = 1.0, h = 20, a = 0.6, c1 = { 238, 248, 200 }, c2 = K.GAZ_BAS })
    K.Ajouter({ dur = 5.0, dessin = function(t, cam)
        K.Disque(GR, 0.35 + 0.65 * L(0, 0.22, t) ^ 0.6, rot, { 255, 255, 255 }, (1 - L(3.9, 4.9, t)) * L(0, 0.05, t), "sk_flaque", 3)
        if t < 0.75 then
            K.Couronne(pos, pos.z + 2, 20 + R * 0.75 * L(0, 0.45, t) ^ 0.7, 40 + R * 1.0 * L(0, 0.45, t) ^ 0.7, 170 * sin(pi * min(t / 0.7, 1)) * (1 - 0.3 * L(0.3, 0.7, t)), K.ACIDE, 0.95 * (1 - L(0.4, 0.75, t)), t, g, 7)
            K.Lueur(pos + Z * 40, R * 1.1, { 200, 240, 110 }, 0.4 * (1 - L(0, 0.25, t)))
        end
        K.Gouttes(GO, t, cam, { 228, 248, 150 }, 1 - L(0.9, 1.6, t), 900)
        NU(t, cam)
        -- bulles + vapeurs tant qu'elle ronge
        local li, V = {}, {}
        local af = 1 - L(3.8, 4.8, t)
        for q = 1, 16 do
            local u = (t * (0.8 + 0.5 * H(g, q)) + H(g, q + 20)) % 1
            local an, r = H(g, q + 40 + floor(t * 0.8) * 7) * 6.283, R * 0.75 * sqrt(H(g, q + 60 + floor(t * 0.8) * 3))
            li[#li + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 5, (4 + 12 * H(g, q + 80)) * L(0, 0.8, u), 0, 236, 252, 170, 230 * af * L(1, 0.92, u) * L(0.1, 0.4, t) }
        end
        K.Sprites(li, "sk_goutte")
        for q = 1, 10 do
            local u = (t * 0.45 + H(g, q + 100)) % 1
            local an, r = H(g, q + 120) * 6.283, R * 0.6 * sqrt(H(g, q + 140))
            V[#V + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 20 + 150 * u, 34 + 70 * u, 0.6 * sin(q) + t * 0.2, Mel(K.GAZ_BAS, K.GAZ_HAUT, u), 0.42 * af * L(0, 0.2, u) * L(1, 0.5, u) * L(0.2, 0.6, t), 3 + 11 * u, mir = q % 2 == 0 }
        end
        K.Volutes(V, cam)
    end })
end
EVT.ronge = function(e, pos, dir, k)
    local g = (pos.x + pos.y) % 71 + CurTime() % 7
    K.Ajouter({ dur = 0.9, dessin = function(t, cam)
        local p = IsValid(e) and e:GetPos() or pos
        local V = {}
        for q = 1, 6 do
            local u = min(t / 0.9 + 0.15 * H(g, q), 1)
            V[#V + 1] = { p.x + (H(g, q + 10) - 0.5) * 40, p.y + (H(g, q + 20) - 0.5) * 40, p.z + 14 + 50 * H(g, q + 30) + 60 * u, 10 + 24 * u, q + t, K.GAZ_BAS, 0.55 * L(0, 0.15, u) * L(1, 0.5, u), 2 + 12 * u, mir = q % 2 == 0 }
        end
        K.Volutes(V, cam)
    end })
end

-- ================================================================== INSPIRATION (avant souffle)
EVT.aspire = function(ply, pos, dir, dur)
    local g = 5.3
    K.Ajouter({ dur = dur + 0.1, dessin = function(t, cam)
        local b = Bouche(ply, pos, dir)
        local a = L(0, 0.15, t) * (1 - L(dur - 0.05, dur + 0.08, t))
        for q = 1, 22 do
            local ph = (t * 1.9 + H(g, q)) % 1
            local an, el = q * 2.4, (H(g, q + 20) - 0.5) * 1.8
            local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el)) + dir * 0.7
            d:Normalize()
            local r1 = 360 + 380 * H(g, q + 40)
            local pts = {}
            for i = 0, 10 do
                local u = min(max(ph * 1.35 - 0.35 * (1 - i / 10), 0), 1)
                local r = r1 * (1 - u) ^ 1.2
                local p = b + d * r + Vector(cos(an + u * 3), sin(an + u * 3), 0) * (60 * u * (1 - u))
                pts[#pts + 1] = { p.x, p.y, p.z, 9 * max(sin(pi * i / 10), 0.02) ^ 0.8, L(0, 0.1, u) * L(1, 0.9, u) }
            end
            K.Tube(pts, cam, { c = { { 250, 250, 255 }, { 214, 236, 170 } }, a = 0.6 * a, ns = 6, mat = "sk_voile", ou = -t * 2 })
        end
        K.Lueur(b, 150 + 120 * t / dur, { 190, 225, 120 }, 0.5 * a)
    end })
end

-- ================================================================== ONDE DE BAVE (4e coup)
EVT.onde = function(ply, pos, dir, R)
    local g = 8.1
    local GO = K.GouttesPrep(pos + dir * 330 + Z * 60, 46, 17, { v = 880, el = 0.75, r = 17, sol = pos.z, an = math.atan2(dir.y, dir.x), ouv = 2.2 })
    local NU = Nuee(pos + dir * 520, 16, 9, { r0 = 40, dr = 240, v = 520, s = 80, dur = 1.2, h = 30, a = 0.4 })
    K.Secouer(13, 0.6)
    K.Ajouter({ dur = 1.8, dessin = function(t, cam)
        for q = 1, 3 do
            local u = L(0, 0.62 + 0.10 * q, t)
            local r = 190 + (R - 150) * u - 70 * (q - 1)
            Vague(pos, pos.z + 2, dir, 1.05 - 0.12 * (q - 1), r, (q == 1 and 250 or 170) * sin(pi * min(0.16 + 0.84 * u, 1)) ^ 0.8, 95, K.BAVE, 0.95 * (1 - L(0.55, 0.95, t)), t + q, g + q * 2)
        end
        local b = Bouche(ply, pos, dir)
        K.Lueur(b, 420, { 225, 222, 255 }, 0.7 * (1 - L(0, 0.2, t)))
        K.Gouttes(GO, t, cam, { 242, 240, 255 }, 1 - L(1.0, 1.7, t), 900)
        NU(t, cam)
    end })
end

-- ================================================================== SPECIAL : SOUFFLE CORROSIF
EVT.gaz = function(ply, o, f, LEN, VIT)
    local r = Vector(f.y, -f.x, 0)
    local g = 2.9
    local N = 170
    local function W(x) return 150 + 500 * min(max(x / LEN, 0), 1) ^ 0.8 end
    local P = {}
    for k = 1, N do
        local q = ((k - 0.5) / N) ^ 0.85
        local x = LEN * q * (0.94 + 0.10 * H(g, k))
        local y = (H(g, k + 200) * 2 - 1) * W(x) * 0.88
        local p = o + f * x + r * y
        P[k] = { x = x, p = p, b = x / VIT + 0.16 * H(g, k + 400), vie = 3.1 + 1.5 * H(g, k + 600), h = 14 + H(g, k + 800) ^ 1.8 * (110 + 230 * q), s = (95 + 150 * q) * (0.65 + 0.7 * H(g, k + 1000)), h2 = H(g, k + 1200), rot = H(g, k + 1400) * 6.28, y = y }
    end
    local FL = {}
    for k = 1, 8 do
        local x = LEN * (k - 0.5) / 8
        local c = o + f * x + r * ((H(g, k + 2000) - 0.5) * W(x) * 1.1)
        c.z = K.SolZ(c.x, c.y, c.z)
        FL[k] = { G = K.DisquePrep(c, 150 + 190 * k / 8, 6), b = x / VIT + 0.1, rot = k * 1.7 }
    end
    for k = 1, N do P[k].sol = (k % 6 == 1) and K.SolZ(P[k].p.x, P[k].p.y, P[k].p.z) or (P[k - 1] and P[k - 1].sol) or o.z end
    K.Secouer(10, 1.1)
    K.Ajouter({ dur = 6.6, dessin = function(t, cam)
        -- sol ronge
        for k, q in ipairs(FL) do
            local tt = t - q.b
            if tt > 0 then K.Disque(q.G, 0.4 + 0.6 * L(0, 0.6, tt), q.rot, { 235, 245, 215 }, 0.75 * L(0, 0.2, tt) * (1 - L(3.4, 4.6, tt)), "sk_flaque", 2 + 0.1 * k) end
        end
        local V = {}
        local ft = VIT * t
        -- le jet, de la bouche au sol
        local b = Bouche(ply, o, f)
        if t < 0.75 then
            local but = o + f * 520 + Z * 40
            for q = 1, 34 do
                local u = (t * 2.6 + H(g, q + 3000)) % 1
                local bi = t - u / 2.6
                if bi > -0.02 and bi < 0.50 then
                    local p = b + (but - b) * u ^ 0.9
                    local dv = 120 * u
                    V[#V + 1] = { p.x + (H(g, q + 3100) - 0.5) * dv * 2, p.y + (H(g, q + 3200) - 0.5) * dv * 2, p.z + (H(g, q + 3300) - 0.5) * dv * 1.4, 46 + 130 * u, 0.6 * sin(q + t * 3), Mel(K.GAZ_BAS, K.GAZ_HAUT, 0.3 + 0.5 * H(g, q)), 0.9 * L(0, 0.06, u) * L(1, 0.8, u), 1 + 3 * u, mir = q % 2 == 0 }
                end
            end
            K.Lueur(b, 260, { 215, 240, 150 }, 0.7 * L(0, 0.05, t) * (1 - L(0.45, 0.7, t)))
        end
        -- la masse qui rampe
        for k, q in ipairs(P) do
            local age = t - q.b
            if age > 0 and age < q.vie then
                local u = age / q.vie
                local gon = 0.45 + 0.55 * L(0, 0.35, age) + 0.55 * u
                local av = 190 * (1 - exp(-age * 2.2))
                local ht = q.h * (0.5 + 0.5 * L(0, 0.5, age)) + 34 * age
                local x, y = q.p.x + f.x * av + r.x * q.y * 0.18 * u, q.p.y + f.y * av + r.y * q.y * 0.18 * u
                local m = min(max((ht - 20) / 260, 0), 1)
                V[#V + 1] = { x, y, q.sol + q.s * 0.42 * gon + ht * 0.8, q.s * gon, (q.h2 - 0.5) * 1.2 + age * (q.h2 - 0.5) * 0.5, Mel(K.GAZ_BAS, K.GAZ_HAUT, 0.12 + 0.88 * m), 0.66 * L(0, 0.22, age) * L(1, 0.5, u), 1 + 13.5 * u ^ 1.5, mir = k % 2 == 0 }
            end
        end
        -- le front : gros rouleaux
        if ft < LEN * 1.05 then
            local w = W(ft)
            for q = 1, 18 do
                local y = (q / 18 * 2 - 1.05) * w
                local p = o + f * (ft + 40 - 0.00045 * y * y + 30 * sin(q * 2 + t * 9)) + r * y
                V[#V + 1] = { p.x, p.y, o.z + 70 + 70 * H(g, q + 4000) + 40 * sin(t * 11 + q), (105 + 90 * ft / LEN) * (0.8 + 0.5 * H(g, q + 4100)), 0.5 * sin(t * 5 + q), Mel(K.GAZ_BAS, K.GAZ_HAUT, 0.45 + 0.45 * H(g, q + 4200)), 0.72 * L(0, 0.1, t) * L(LEN * 1.05, LEN * 0.92, ft), 2 + 2 * H(g, q), mir = q % 2 == 0 }
            end
        end
        K.Volutes(V, cam)
        -- filets de souffle au-dessus du nuage
        if t < 2.2 then
            for q = 1, 14 do
                local y = (H(g, q + 5000) * 2 - 1)
                local lg = 420 + 300 * H(g, q + 5100)
                local xt = ft * (0.75 + 0.3 * H(g, q + 5200))
                local pts = {}
                for i = 0, 14 do
                    local u = i / 14
                    local x = xt - lg * (1 - u)
                    if x > 0 and x < LEN then
                        local p = o + f * x + r * (y * W(x) * 0.8 + 26 * sin(u * 6 - t * 8 + q))
                        pts[#pts + 1] = { p.x, p.y, o.z + 60 + 170 * H(g, q + 5300) + 20 * sin(u * 5 + q), 11 * max(sin(pi * u), 0.02) ^ 0.8, L(0, 0.3, u) * L(1, 0.85, u) }
                    end
                end
                K.Tube(pts, cam, { c = { { 255, 255, 255 }, { 220, 238, 180 } }, a = 0.55 * (1 - L(1.4, 2.1, t)) * L(0, 0.2, t), ns = 6, mat = "sk_voile", ou = -t * 3 })
            end
        end
    end })
end

-- ================================================================== SAUT / ATTERRISSAGE / FIN
EVT.saut = function(ply, pos)
    local GO = K.GouttesPrep(pos + Z * 20, 30, 23, { v = 620, el = 1.0, r = 14, sol = pos.z, R = 120 })
    local NU = Nuee(pos, 20, 29, { r0 = 120, dr = 160, v = 380, s = 95, dur = 1.2, h = 20 })
    K.Secouer(8, 0.4)
    K.Ajouter({ dur = 1.7, dessin = function(t, cam)
        local u = L(0, 0.6, t) ^ 0.7
        K.Couronne(pos, pos.z + 2, 150 + 320 * u, 190 + 400 * u, 190 * sin(pi * min(t / 0.75, 1)), K.BAVE, 0.95 * (1 - L(0.4, 0.8, t)), t, 2, 11)
        K.Gouttes(GO, t, cam, { 242, 240, 255 }, 1 - L(1.0, 1.6, t), 900)
        NU(t, cam)
    end })
end
EVT.atterri = function(ply, pos, dir, R)
    local GO = K.GouttesPrep(pos + Z * 20, 60, 31, { v = 900, el = 1.0, r = 19, sol = pos.z, R = 180 })
    local NU = Nuee(pos, 34, 37, { r0 = 160, dr = 260, v = 640, s = 130, dur = 1.6, h = 40 })
    local GR = K.DisquePrep(pos, R * 1.1, 10)
    K.Secouer(22, 0.9)
    K.Ajouter({ dur = 4.2, dessin = function(t, cam)
        K.Disque(GR, 0.4 + 0.6 * L(0, 0.3, t) ^ 0.6, 1.1, { 255, 255, 255 }, 0.9 * L(0, 0.05, t) * (1 - L(2.6, 4.0, t)), "sk_flaque_b", 3)
        for q = 1, 3 do
            local u = L(0.03 * q, 0.62 + 0.12 * q, t) ^ 0.7
            K.Couronne(pos, pos.z + 2, 170 + (R + 180 * q - 170) * u, 230 + (R * 1.15 + 190 * q - 170) * u, (q == 1 and 300 or 170) * sin(pi * min(t / (0.75 + 0.15 * q), 1)), K.BAVE, 0.95 * (1 - L(0.5, 0.95 + 0.1 * q, t)), t, q * 3, 9 + 4 * q)
        end
        K.Lueur(pos + Z * 80, 620, { 225, 222, 255 }, 0.6 * (1 - L(0, 0.25, t)))
        K.Gouttes(GO, t, cam, { 242, 240, 255 }, 1 - L(1.1, 1.8, t), 950)
        NU(t, cam)
    end })
end
EVT.fin = function(ply, pos, dir, R)
    local GO = K.GouttesPrep(pos + Z * 220, 50, 41, { v = 620, el = 1.1, r = 16, sol = pos.z, R = 160 })
    local NU = Nuee(pos, 26, 43, { r0 = 60, dr = 240, v = 320, s = 130, dur = 1.5, h = 220 })
    K.Secouer(6, 0.4)
    K.Ajouter({ dur = 2.2, dessin = function(t, cam)
        K.Gouttes(GO, t, cam, { 242, 240, 255 }, 1 - L(1.1, 1.9, t), 900)
        NU(t, cam)
        local u = L(0, 0.7, t)
        K.Couronne(pos, pos.z + 2, 120 + 420 * u, 160 + 500 * u, 150 * (1 - u), K.BAVE, 0.9 * (1 - L(0.3, 0.9, t)), t, 4, 11)
    end })
end

-- ================================================================== AMBIANCE : la bave coule du corps (gouttes, coulures qui pendent), trainee au sol
local GT = {}
local OSB = { "r tail04", "l tail04", "r tail14", "l tail14", "spine", "spine1", "head", "l hand", "r hand", "kuti_down" }
-- points d'ou pend la bave (surface du modele, repere os, echelle 1 ; outils/coque_bave.py)
local ANC = {
    { "l tail04", Vector(0.26, -8.42, 55.18), Vector(0.03, -0.36, 0.93) },
    { "l tail14", Vector(0.59, -6.57, 63.43), Vector(-0.01, -0.27, 0.96) },
    { "l tail024", Vector(1.24, -4.82, 51.87), Vector(0.01, -0.21, 0.98) },
    { "r tail24", Vector(-1.24, 4.81, -51.87), Vector(-0.01, 0.21, -0.98) },
    { "r tail14", Vector(-0.58, 6.58, -63.43), Vector(0.01, 0.27, -0.96) },
    { "r tail04", Vector(-0.26, 8.42, -55.18), Vector(-0.03, 0.36, -0.93) },
    { "kuti_down", Vector(0.00, -46.79, -7.99), Vector(0.00, -0.85, -0.52) },
    { "l tail022", Vector(-6.06, -18.25, 10.42), Vector(-0.36, -0.90, -0.26) },
    { "r tail22", Vector(16.20, 4.32, -21.58), Vector(0.99, -0.01, 0.14) },
    { "r calf", Vector(33.97, -27.36, -8.17), Vector(0.16, -0.78, -0.61) },
    { "l tail02", Vector(11.45, -18.95, 58.91), Vector(0.81, -0.57, 0.09) },
    { "r tail13", Vector(14.28, -10.24, -37.40), Vector(0.91, -0.40, -0.08) },
    { "l tail023", Vector(6.04, 17.87, 31.20), Vector(0.41, 0.90, 0.14) },
    { "l calf", Vector(2.30, 22.84, 4.10), Vector(0.50, 0.74, 0.45) },
    { "3skn00t0", Vector(-5.89, 36.86, -28.28), Vector(0.18, 0.79, -0.59) },
    { "r forearm", Vector(0.52, 2.56, -7.77), Vector(-0.05, 0.99, -0.09) },
    { "l upperarm", Vector(2.42, -2.39, 13.96), Vector(0.46, -0.88, 0.12) },
    { "r tail23", Vector(5.72, 17.37, -26.22), Vector(0.30, 0.95, -0.04) },
}
local BAVE_C = { { 240, 240, 246 }, { 178, 179, 196 } }
local function PosAncre(cs, a, ms)
    local b = a.id
    if b == nil then
        b = cs:LookupBone(a[1]) or false
        a.id = b
    end
    if not b then return end
    local m = cs:GetBoneMatrix(b)
    if not m then return end
    if not m.GetAngles then return m:GetTranslation() end
    local an, t0 = m:GetAngles(), m:GetTranslation()
    local n = LocalToWorld(a[3], angle_zero, Vector(), an)
    return (LocalToWorld(a[2] * ms, angle_zero, t0, an)), n
end
-- une coulure : cycle u 0..1 -> longueur, col (amincissement au milieu), lachee
local function Cycle(u)
    if u < 0.60 then local q = u / 0.60 return q * q * (3 - 2 * q) * (0.35 + 0.65 * q), 0, false end
    if u < 0.72 then local q = (u - 0.60) / 0.12 return 1 + 0.22 * q, q, false end
    local q = (u - 0.72) / 0.28
    return max(0.10 + 0.55 * exp(-q * 5) * (0.5 + 0.5 * math.cos(q * 22)), 0.06), 0, true
end
local function Coulures(ply, cs, s, ms, k, now, cam, sol)
    s.sv, s.cy, s.spl = s.sv or {}, s.cy or {}, s.spl or {}
    local ft = math.Clamp(FrameTime and FrameTime() or 0.016, 0.004, 0.05)
    for i = 1, #ANC do
        local p, nrm = PosAncre(cs, ANC[i], ms)
        local bas = nrm and L(-0.05, -0.45, nrm.z) or 1                 -- seulement si la surface regarde vers le bas
        if p and bas > 0.02 then
            p = p - (nrm or Z * -1) * (5 * k)
            local sv = s.sv[i] or { p = p, o = Vector() }
            s.sv[i] = sv
            local dv = p - sv.p
            sv.p = p
            if dv:LengthSqr() > 90000 then dv = Vector() end
            sv.o = (sv.o - dv * 0.85) * math.max(1 - 6 * ft, 0)
            if sv.o:LengthSqr() > (260 * k) ^ 2 then sv.o = sv.o:GetNormalized() * (260 * k) end
            local per = 4.5 + 3.5 * H(i, 3)
            local cyc = now / per + H(i, 5)
            local n = floor(cyc)
            local u = cyc - n
            local long, col, lache = Cycle(u)
            local Lm = (70 + 150 * H(i, n % 17 + 20)) * k * bas
            local w = (6.5 + 8.5 * H(i, 8)) * k * (0.75 + 0.5 * H(i, n % 13 + 40)) * (0.4 + 0.6 * bas)
            local lg = min(Lm * long, max(p.z - sol - 6, 4))
            -- la goutte part
            if lache and bas > 0.4 and s.cy[i] ~= n then
                if s.cy[i] ~= nil or u < 0.9 then
                    local q = p + sv.o * 0.9 - Z * (lg + Lm * 0.75)
                    s.d[#s.d + 1] = { x = q.x, y = q.y, z = max(q.z, sol + 4), t = now, s = w * 1.15, sol = sol, g = i * 7 + n }
                    if #s.d > 70 then table.remove(s.d, 1) end
                end
                s.cy[i] = n
            end
            local pts = {}
            for q = 0, 13 do
                local f = q / 13
                local pr
                if lache then pr = 0.85 * (1 - f) ^ 1.2 + 0.30 * math.sqrt(max(1 - f, 0))
                else pr = 0.75 * (1 - f) ^ 3 + 0.44 - 0.16 * col * math.exp(-((f - 0.55) / 0.22) ^ 2) * 2.2 + 0.85 * math.exp(-((f - 0.88) / 0.11) ^ 2) * L(0.25, 0.8, long) end
                pr = max(pr, 0.05) * math.sqrt(math.Clamp((1 - f) / 0.10, 0, 1))
                local ond = 0.05 * lg * sin(now * 2.1 + i + f * 3.2) * f
                pts[#pts + 1] = { p.x + sv.o.x * f * f + ond * sin(i * 2.4), p.y + sv.o.y * f * f + ond * math.cos(i * 2.4), p.z + 3 * k - (lg + 3 * k) * f + sv.o.z * 0.35 * f * f, w * pr + 0.2, 1 }
            end
            K.Tube(pts, cam, { c = BAVE_C, a = 0.96, ns = 8, ou = -now * 0.5 + i })
        end
    end
    -- eclaboussures au sol
    if #s.spl > 0 then
        render.SetMaterial(K.M("sk_flaque_b"))
        -- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
        mesh.Begin(MATERIAL_QUADS, #s.spl)
        for _, q in ipairs(s.spl) do
            local age = now - q.t
            local r = q.s * (2.0 + 3.6 * L(0, 0.22, age) ^ 0.5) * (1 - 0.25 * L(0, 0.22, age) * 0)
            local ca, sa = math.cos(q.r) * r, sin(q.r) * r
            for v = 1, 4 do
                local sx, sy = (v == 1 or v == 4) and -1 or 1, v < 3 and 1 or -1
                mesh.Position(q.x + ca * sx - sa * sy, q.y + sa * sx + ca * sy, q.z + 2 + q.r * 0.2)
                mesh.TexCoord(0, sx * 0.5 + 0.5, 0.5 - sy * 0.5)
                mesh.Color(240, 240, 248, 235 * L(0, 0.05, age) * (1 - L(1.6, 2.8, age)))
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
        for i = #s.spl, 1, -1 do if now - s.spl[i].t > 2.8 then table.remove(s.spl, i) end end
    end
end
-- 06/12/2026 : coulures, gouttes et traces seulement pour les formes a moins de 6000 u de la camera. Sans cette
-- limite, tout le serveur payait ~10 ms par image (profils de 12 joueurs, mediane 12 FPS) pour une forme qu'il
-- ne voyait pas. Meme limite que le correctif pose a chaud le meme soir.
local AMB_DIST2 = 6000 * 6000
-- 19/12/2026 : sans forme affichee (E.FORMES_CL, la table que lit E.FormeModele) ni etat d'ambiance (GT), la boucle ne
-- faisait rien pour aucun joueur, mais copiait la liste des joueurs a chaque image chez chaque client. Iterator : meme ordre.
K.Ambiance = function(cam)
    local FE = E.FORMES_CL
    if FE and next(FE) == nil and next(GT) == nil then return end
    local now = CurTime()
    for _, ply in player.Iterator() do
        -- 07/12 : la forme d'abord (simple lecture de table), la position seulement si le joueur en a une : avant, un
        -- Vector par joueur et par image chez tous les clients, meme sans aucun Saiken en jeu (a-coups du GC). Meme image.
        local cs = E.FormeModele and E.FormeModele(ply)
        if IsValid(cs) and ply:GetPos():DistToSqr(cam) >= AMB_DIST2 then cs = nil end
        if IsValid(cs) then
            local ms = cs:GetModelScale()
            local k = ms / 4.5
            local s = GT[ply] or { d = {}, tr = {}, n = 0, t = 0, v = {} }
            GT[ply] = s
            local plein = ms > 0.9 * 4.5 * K.Ke()
            if plein then Coulures(ply, cs, s, ms, k, now, cam, ply:GetPos().z) end
            if now > s.t and plein then
                s.t = now + 0.30
                s.n = s.n + 1
                local p = Os(ply, OSB[1 + (s.n * 7) % #OSB])
                if p then s.d[#s.d + 1] = { x = p.x + (H(s.n, 1) - 0.5) * 120 * k, y = p.y + (H(s.n, 2) - 0.5) * 120 * k, z = p.z - 20 * k, t = now, s = (7 + 13 * H(s.n, 3) ^ 2) * k, sol = ply:GetPos().z } end
                if #s.d > 44 then table.remove(s.d, 1) end
            end
            local b = ply:GetPos()
            if ply:IsOnGround() and (not s.der or (b - s.der):Length2D() > 170 * k) and plein then
                s.der = b
                s.tr[#s.tr + 1] = { G = K.DisquePrep(b, 210 * k, 6), t = now, rot = H(s.n, 9) * 6.28 }
                if #s.tr > 12 then table.remove(s.tr, 1) end
            end
            for i = #s.tr, 1, -1 do
                local q = s.tr[i]
                local age = now - q.t
                if age > 5 then table.remove(s.tr, i) else K.Disque(q.G, 0.7 + 0.3 * L(0, 0.5, age), q.rot, { 255, 255, 255 }, 0.65 * L(0, 0.2, age) * (1 - L(3.4, 5, age)), "sk_flaque_b", 1.5 + i * 0.12) end
            end
            local li = {}
            for i = #s.d, 1, -1 do
                local q = s.d[i]
                local age = now - q.t
                local z = q.z - 450 * k * age * age
                if z < q.sol or age > 2.4 then if z < q.sol + 60 * k then s.spl = s.spl or {} s.spl[#s.spl + 1] = { x = q.x, y = q.y, z = q.sol, t = now, s = q.s, r = (q.g or q.x) % 6.28 } if #s.spl > 60 then table.remove(s.spl, 1) end end table.remove(s.d, i) else li[#li + 1] = { q.x, q.y, z, q.s, 0, 240, 240, 248, 245 * L(0, 0.05, age) } li[#li + 1] = { q.x, q.y, z + q.s * (0.9 + 1.4 * age), q.s * 0.55, 0, 240, 240, 248, 200 * L(0, 0.05, age) } end
            end
            K.Sprites(li, "sk_goutte")
        elseif GT[ply] then GT[ply] = nil end
    end
end

K.Vague, K.Nuee, K.Os, K.Eclair = Vague, Nuee, Os, Eclair
include("ark_saiken/fx/cl_sk_coups.lua")

