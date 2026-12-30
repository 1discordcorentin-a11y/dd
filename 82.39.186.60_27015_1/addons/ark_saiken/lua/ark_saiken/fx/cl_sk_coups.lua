-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/fx/cl_sk_coups.lua
-- ark_saiken/fx/cl_sk_coups.lua (25/11/2026, « au nivaux des m1 et le saut et l orbre démoniaque a travaillée ») : effets en unites monde (creature de ~1 000 u) :
-- M1 (balayage, coup de tete, boule d'acide, raz de maree), saut et ecrasement, corps gelatineux, orbe demoniaque.
if SERVER then return end
local E = ARK_SAIKEN
local K = E.K
local L, H = K.L, K.H
local EVT = K.EVT
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
local Vague, Nuee, Os, Eclair = K.Vague, K.Nuee, K.Os, K.Eclair
local BL = { { 250, 250, 255 }, { 196, 198, 216 } }
local POUS = { c1 = { 236, 236, 240 }, c2 = { 200, 200, 208 } }
local function Pous(c, n, g, o) o.c1, o.c2 = POUS.c1, POUS.c2 return Nuee(c, n, g, o) end

-- ================================================================== CORPS GELATINEUX : ressort d'ecrasement / etirement du modele entier
local GEL = {}
function K.GeleeImp(ply, v) local s = IsValid(ply) and GEL[ply] if s then s.v = s.v + v end end
function K.Gelee(ply, m, cs)
    local s = GEL[ply] or { x = 0, v = 0, vz = 0, sol = true }
    GEL[ply] = s
    local ft = math.Clamp(FrameTime(), 0.002, 0.04)
    local vz, sol = ply:GetVelocity().z, ply:IsOnGround()
    if sol and not s.sol then s.v = s.v - 7.5 * min(abs(s.vz) / 2200, 1)
    elseif s.sol and not sol and vz > 200 then s.v = s.v + 3.6 end
    s.vz, s.sol = vz, sol
    local rest = 0.010 * sin(CurTime() * 1.7)
    if not sol then rest = rest + 0.15 * min(abs(vz) / 2400, 1) end
    if m.seq == "saut_dep" and sol then rest = rest - 0.20 end
    for _ = 1, 2 do
        local h = ft * 0.5
        s.v = s.v + (-150 * (s.x - rest) - 8.5 * s.v) * h
        s.x = math.Clamp(s.x + s.v * h, -0.34, 0.30)
    end
    local M = Matrix()
    M:Scale(Vector(1 - s.x * 0.5, 1 - s.x * 0.5, 1 + s.x))
    cs:EnableMatrix("RenderMultiply", M)
end

-- fissures au sol, qui s'effacent
local function Fissure(G, t, rot, d0, d1) K.Disque(G, 0.35 + 0.65 * L(0, 0.16, t) ^ 0.6, rot, { 255, 255, 255 }, 0.95 * L(0, 0.04, t) * (1 - L(d0, d1, t)), "sk_fissure", 4) end
-- anneau d'onde au sol (bave), r0 -> r1
local function Onde(c, r, ep, h, a, t, g, col) if r > ep * 0.4 then K.Couronne(c, c.z + 2, r - ep * 0.4, r + ep, h, col or BL, a, t, g, 21) end end

-- ================================================================== M1-1 : BALAYAGE DES QUEUES
local POINTES = { "r tail04", "r tail14", "r tail24", "l tail04", "l tail14", "l tail024" }
EVT.queue = function(ply, pos, dir)
    local HI = {}
    local g = (pos.x + pos.y) % 97
    local PO = Pous(pos + dir * 760, 34, g, { r0 = 120, dr = 620, v = 520, s = 190, dur = 1.2, h = 30, a = 0.5 })
    local GO = K.GouttesPrep(pos + dir * 820 + Z * 60, 70, 19, { v = 1500, el = 0.9, r = 30, sol = pos.z, an = math.atan2(dir.y, dir.x), ouv = 2.6 })
    K.Secouer(13, 0.5)
    K.GeleeImp(ply, 1.2)
    K.Ajouter({ dur = 1.5, dessin = function(t, cam)
        if t < 0.36 then
            local s = { t = t }
            for i, n in ipairs(POINTES) do s[i] = Os(ply, n) end
            HI[#HI + 1] = s
        end
        local a = 1 - L(0.34, 0.75, t)
        local n = #HI
        for i = 1, #POINTES do
            for q = 1, 2 do
                local pts = {}
                for j = max(1, n - 26), n do
                    local p = HI[j][i]
                    if p then
                        local u = (j - max(1, n - 26)) / max(min(n - 1, 26), 1)
                        pts[#pts + 1] = { p.x, p.y, p.z + (q - 1) * 34, (q == 1 and 120 or 40) * u ^ 0.8 * (1 - L(0.3, 0.75, t)) + 0.3, u ^ 1.1 }
                    end
                end
                if #pts >= 3 and n > 1 then
                    local d = (Vector(pts[#pts][1], pts[#pts][2], pts[#pts][3]) - Vector(pts[1][1], pts[1][2], pts[1][3])):Length()
                    if d > 240 then K.Tube(pts, cam, { c = q == 1 and { { 255, 255, 255 }, { 205, 212, 232 } } or BL, a = (q == 1 and 0.80 or 1) * a, ns = 12, apl = 0.30, ou = -t * 4 + i, eu = 420, mat = q == 1 and "sk_voile" or "sk_bave" }) end
                end
            end
        end
        -- grande lame de bave poussee par les queues, qui file devant
        for q = 1, 3 do
            local u = L(0.02 + 0.03 * q, 0.75 + 0.06 * q, t)
            if u > 0 and u < 1 then Vague(pos, pos.z + 2, dir, 1.25 - 0.1 * q, 620 + (1250 - 130 * q) * u, (330 - 70 * q) * sin(pi * (0.18 + 0.82 * u)) ^ 0.8, 150, BL, 0.95 * (1 - L(0.6, 1, u)), t + q, g + q * 2) end
        end
        if t > 0.08 then PO(t - 0.08, cam) K.Gouttes(GO, t - 0.08, cam, { 244, 245, 252 }, 1 - L(0.9, 1.4, t), 1500) end
    end })
end

-- ================================================================== TOUCHE (gros eclat)
EVT.coup = function(e, pos, dir, k)
    local g = (pos.x * 0.7 + pos.y) % 89
    local GO = K.GouttesPrep(pos, 34, g, { v = 1100 * k, el = 1.2, r = 24 })
    local c = Vector(pos.x, pos.y, pos.z)
    K.Secouer(7, 0.28)
    K.Ajouter({ dur = 0.9, dessin = function(t, cam)
        K.Lueur(c, 380 * k * (0.5 + 0.5 * L(0, 0.06, t)), { 220, 228, 255 }, 0.9 * (1 - L(0.02, 0.18, t)))
        K.Gouttes(GO, t, cam, { 244, 245, 252 }, 1 - L(0.3, 0.85, t), 1500)
        for q = 1, 13 do
            local an = q * 0.483 + g
            local d = Vector(cos(an) * 0.85, sin(an) * 0.85, 0.5 * sin(q * 2.4))
            local o = 50 + 420 * k * L(0, 0.22, t) ^ 0.6
            local P = {}
            for i = 0, 8 do
                local u = i / 8
                local p = c + d * (o * (0.20 + 0.80 * u))
                P[#P + 1] = { p.x, p.y, p.z - 300 * t * t * u, 34 * k * max(sin(pi * u ^ 1.5), 0.02) ^ 0.8 * (1 - L(0.14, 0.38, t)) + 0.2, 1 }
            end
            K.Tube(P, cam, { c = BL, a = 1 - L(0.2, 0.42, t), ns = 8, ou = -t })
        end
    end })
end

-- ================================================================== M1-2 : COUP DE TETE qui ecrase le sol
EVT.tete = function(ply, pos, dir, R)
    local GR, GF = K.DisquePrep(pos, R * 1.25, 10), K.DisquePrep(pos, R * 0.95, 10)
    local GO = K.GouttesPrep(pos + Z * 30, 90, 23, { v = 2000, el = 1.15, r = 36, sol = pos.z, R = R * 0.35 })
    local P1, P2 = Pous(pos, 40, 31, { r0 = R * 0.3, dr = R * 0.3, v = R * 1.1, s = 230, dur = 1.3, h = 40, a = 0.42 }), Pous(pos, 16, 37, { r0 = 60, dr = 160, v = 160, s = 230, dur = 1.3, h = 120, mz = 420, a = 0.34 })
    K.Secouer(24, 0.8)
    K.GeleeImp(ply, -2.4)
    K.Ajouter({ dur = 4.6, dessin = function(t, cam)
        Fissure(GF, t, 0.8, 2.8, 4.4)
        K.Disque(GR, 0.3 + 0.7 * L(0, 0.35, t) ^ 0.6, 2.1, { 255, 255, 255 }, 0.85 * L(0, 0.05, t) * (1 - L(2.2, 3.6, t)), "sk_flaque_b", 6)
        K.Lueur(pos + Z * 120, R * 1.8, { 225, 232, 255 }, 0.95 * (1 - L(0.01, 0.16, t)))
        for q = 1, 3 do
            local u = L(0.02 * q, 0.55 + 0.12 * q, t) ^ 0.65
            K.Couronne(pos, pos.z + 2, R * 0.25 + R * (0.95 + 0.25 * q) * u, R * 0.35 + R * (1.15 + 0.3 * q) * u, (q == 1 and 620 or 330) * sin(pi * min(t / (0.62 + 0.16 * q), 1)), BL, 0.96 * (1 - L(0.45, 0.9 + 0.1 * q, t)), t, q * 3, 11 + 5 * q)
        end
        -- colonnes de bave qui giclent vers le haut
        if t < 1.0 then
            for q = 1, 12 do
                local an, h = q * 0.5236 + 0.3 * H(q, 3), (520 + 620 * H(q, 5)) * sin(pi * min(t / (0.62 + 0.25 * H(q, 7)), 1))
                local r0 = R * (0.28 + 0.25 * H(q, 9))
                local pts = {}
                for i = 0, 10 do
                    local u = i / 10
                    pts[#pts + 1] = { pos.x + cos(an) * (r0 + 260 * u * L(0, 0.6, t)), pos.y + sin(an) * (r0 + 260 * u * L(0, 0.6, t)), pos.z + 4 + h * u, (64 * (1 - u) ^ 0.7 + 26 * exp(-((u - 0.94) / 0.06) ^ 2)) * (1 - L(0.6, 1, t)) + 0.3, 1 }
                end
                if h > 20 then K.Tube(pts, cam, { c = BL, a = 0.95, ns = 9, ou = -t * 2 + q, eu = 360 }) end
            end
        end
        K.Gouttes(GO, t, cam, { 244, 245, 252 }, 1 - L(1.4, 2.2, t), 2100)
        P1(t, cam) P2(t, cam)
    end })
end

-- ================================================================== M1-4 : RAZ DE MAREE (front de bave geant qui avance)
EVT.tsunami = function(ply, pos, dir, LEN, VIT)
    local g = 8.1
    local GO = K.GouttesPrep(pos + dir * 500 + Z * 200, 90, 17, { v = 1900, el = 0.8, r = 34, sol = pos.z, an = math.atan2(dir.y, dir.x), ouv = 1.8 })
    local side = Vector(dir.y, -dir.x, 0)
    local GD = {}
    for k = 1, 5 do GD[k] = { G = K.DisquePrep(pos + dir * (LEN * (0.14 + 0.18 * k)) + side * ((k % 2) * 2 - 1) * 120, 620, 6), t = (LEN * (0.14 + 0.18 * k)) / VIT } end
    K.Secouer(20, 0.9)
    K.GeleeImp(ply, 1.8)
    K.Ajouter({ dur = LEN / VIT + 2.6, dessin = function(t, cam)
        local x = 380 + VIT * t
        local fin = 1 - L(0.86, 1.10, x / LEN)
        local nai = L(0, 0.25, t)
        if fin > 0.01 then
            for q = 1, 4 do
                local r = x - 170 * (q - 1) - 40 * sin(t * 5 + q)
                if r > 200 then Vague(pos, pos.z + 2, dir, 0.72 - 0.06 * q, r, (q == 1 and 760 or 560 - 90 * q) * nai * fin, 260 - 20 * q, BL, (q == 1 and 0.97 or 0.8) * fin, t * 1.2 + q, g + q * 2) end
            end
            -- embruns sur la crete
            local li = {}
            for q = 1, 60 do
                local ph = (t * 1.5 + H(q, 1)) % 1
                local an = math.atan2(dir.y, dir.x) + (H(q, 2) * 2 - 1) * 0.66
                local r = x + 120 + 260 * ph
                li[#li + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 620 * fin * (0.7 + 0.4 * H(q, 3)) + 260 * ph - 420 * ph * ph, 12 + 26 * H(q, 4) ^ 2, 0, 246, 247, 254, 235 * fin * nai * sin(pi * ph) }
            end
            K.Sprites(li, "sk_goutte")
            local V = {}
            for q = 1, 22 do
                local ph = (t * 0.9 + H(q, 11)) % 1
                local an = math.atan2(dir.y, dir.x) + (H(q, 12) * 2 - 1) * 0.70
                local r = x - 200 - 420 * ph
                if r > 120 then V[#V + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 80 + 160 * ph, 190 * (0.6 + 0.8 * ph), H(q, 13) * 6, { 240, 241, 246 }, 0.42 * fin * sin(pi * ph), 1 + 13 * ph } end
            end
            K.Volutes(V, cam)
        end
        for _, q in ipairs(GD) do local tt = t - q.t if tt > 0 then K.Disque(q.G, 0.6 + 0.4 * L(0, 0.4, tt), q.t * 7, { 255, 255, 255 }, 0.75 * L(0, 0.15, tt) * (1 - L(1.4, 2.4, tt)), "sk_flaque_b", 3) end end
        K.Gouttes(GO, t, cam, { 244, 245, 252 }, 1 - L(1.0, 1.7, t), 1900)
    end })
end

-- ================================================================== SAUT : fils de bave qui s'etirent entre le corps et le sol, cratere, colonne
EVT.saut = function(ply, pos)
    local R = 620
    local GF, GR = K.DisquePrep(pos, 900, 10), K.DisquePrep(pos, 1150, 10)
    local GO = K.GouttesPrep(pos + Z * 30, 80, 23, { v = 1900, el = 1.2, r = 34, sol = pos.z, R = 420 })
    local P1 = Pous(pos, 44, 29, { r0 = 320, dr = 260, v = 900, s = 240, dur = 1.6, h = 40, a = 0.6 })
    K.Secouer(20, 0.7)
    K.Ajouter({ dur = 4.2, dessin = function(t, cam)
        Fissure(GF, t, 2.2, 2.4, 4.0)
        K.Disque(GR, 0.4 + 0.6 * L(0, 0.35, t) ^ 0.6, 0.4, { 255, 255, 255 }, 0.85 * L(0, 0.05, t) * (1 - L(2.0, 3.4, t)), "sk_flaque_b", 6)
        K.Lueur(pos + Z * 100, 1100, { 225, 232, 255 }, 0.8 * (1 - L(0.01, 0.16, t)))
        for q = 1, 3 do
            local u = L(0.02 * q, 0.6 + 0.12 * q, t) ^ 0.65
            K.Couronne(pos, pos.z + 2, 300 + 900 * u, 380 + (1050 + 160 * q) * u, (q == 1 and 560 or 300) * sin(pi * min(t / (0.65 + 0.15 * q), 1)), BL, 0.95 * (1 - L(0.45, 0.9 + 0.1 * q, t)), t, q * 2, 10 + 5 * q)
        end
        -- fils elastiques
        local b = IsValid(ply) and ply:GetPos() or pos
        local dz = b.z - pos.z
        local casse = L(0.42, 0.50, t)
        for q = 1, 14 do
            local an, r0 = q * 2.39996, 160 + 320 * H(q, 3)
            local px, py = pos.x + cos(an) * r0, pos.y + sin(an) * r0
            local top = Vector(b.x + cos(an) * r0 * 0.75, b.y + sin(an) * r0 * 0.75, b.z + 60)
            if t < 0.95 and dz > 40 then
                local lg = casse > 0 and (1 - 0.72 * L(0.46, 0.8, t)) or 1
                for part = 1, (casse > 0 and 2 or 1) do
                    local pts = {}
                    for i = 0, 12 do
                        local u = i / 12
                        local w = casse > 0 and (part == 1 and u * 0.5 * lg or 1 - u * 0.5 * lg) or u
                        local fin = casse > 0 and max(1 - u, 0.04) ^ 0.6 or 1
                        local mince = 1 - 0.80 * sin(pi * w) * min(dz / 900, 1)
                        local ond = 26 * sin(t * 14 + q + w * 8) * casse
                        pts[#pts + 1] = { px + (top.x - px) * w + ond, py + (top.y - py) * w - ond, pos.z + 6 + (top.z - pos.z - 6) * w, (34 + 26 * H(q, 5)) * mince * fin + 0.4, 1 }
                    end
                    K.Tube(pts, cam, { c = BL, a = 0.95 * (1 - L(0.7, 0.95, t)), ns = 8, ou = -t + q, eu = 380 })
                end
            end
        end
        K.Gouttes(GO, t, cam, { 244, 245, 252 }, 1 - L(1.3, 2.0, t), 2000)
        P1(t, cam)
        -- gouttes qui tombent du corps en l'air
        if t > 0.2 and t < 2.4 and IsValid(ply) and not ply:IsOnGround() then
            local li = {}
            for q = 1, 26 do
                local ph = (t * 1.6 + H(q, 21)) % 1
                local an = q * 2.39996
                li[#li + 1] = { b.x + cos(an) * 260, b.y + sin(an) * 260, b.z + 120 - 700 * ph * ph, 10 + 24 * H(q, 22) ^ 2, 0, 244, 245, 252, 230 * (1 - ph) }
            end
            K.Sprites(li, "sk_goutte")
        end
    end })
end

-- ================================================================== ECRASEMENT
EVT.atterri = function(ply, pos, dir, R)
    R = 1150
    local GF, GR = K.DisquePrep(pos, 1500, 12), K.DisquePrep(pos, 1700, 12)
    local GO = K.GouttesPrep(pos + Z * 40, 130, 31, { v = 2600, el = 1.1, r = 44, sol = pos.z, R = 520 })
    local P1 = Pous(pos, 54, 37, { r0 = 420, dr = 320, v = 1500, s = 320, dur = 1.7, h = 60, a = 0.45 })
    local P2 = Pous(pos, 26, 41, { r0 = 1200, dr = 500, v = 700, s = 260, dur = 1.6, h = 30, a = 0.45 })
    K.Secouer(38, 1.2)
    K.Ajouter({ dur = 5.6, dessin = function(t, cam)
        Fissure(GF, t, 1.1, 3.6, 5.4)
        K.Disque(GR, 0.4 + 0.6 * L(0, 0.35, t) ^ 0.6, 1.9, { 255, 255, 255 }, 0.9 * L(0, 0.05, t) * (1 - L(3.0, 4.6, t)), "sk_flaque_b", 7)
        K.Lueur(pos + Z * 160, 2300, { 228, 234, 255 }, 1.0 * (1 - L(0.02, 0.24, t)))
        for q = 1, 4 do
            local u = L(0.025 * (q - 1), 0.7 + 0.16 * q, t) ^ 0.68
            K.Couronne(pos, pos.z + 2, 420 + (1500 + 260 * q) * u, 520 + (1750 + 300 * q) * u, (q == 1 and 900 or 520 - 60 * q) * sin(pi * min(t / (0.8 + 0.2 * q), 1)), BL, 0.97 * (1 - L(0.6, 1.05 + 0.15 * q, t)), t, q * 3, 13 + 6 * q)
        end
        if t < 1.2 then
            for q = 1, 16 do
                local an, h = q * 0.3927 + 0.2 * H(q, 3), (700 + 900 * H(q, 5)) * sin(pi * min(t / (0.8 + 0.3 * H(q, 7)), 1))
                local r0 = 520 + 260 * H(q, 9)
                local pts = {}
                for i = 0, 10 do
                    local u = i / 10
                    local r = r0 + 520 * u * L(0, 0.8, t)
                    pts[#pts + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 4 + h * u, (90 * (1 - u) ^ 0.7 + 36 * exp(-((u - 0.94) / 0.06) ^ 2)) * (1 - L(0.75, 1.2, t)) + 0.3, 1 }
                end
                if h > 20 then K.Tube(pts, cam, { c = BL, a = 0.95, ns = 9, ou = -t * 2 + q, eu = 420 }) end
            end
        end
        K.Gouttes(GO, t, cam, { 244, 245, 252 }, 1 - L(1.6, 2.6, t), 2400)
        P1(t, cam)
        if t > 0.15 then P2(t - 0.15, cam) end
    end })
end

-- ================================================================== ORBE DEMONIAQUE
local VIO = { { 206, 198, 255 }, { 58, 40, 150 } }
local function Boule(C, R, t, a, cam, bulle)
    K.Lueur(C, R * 4.2, { 70, 52, 210 }, 0.75 * a)
    K.Lueur(C, R * 2.0, { 150, 138, 255 }, 0.55 * a)
    if render.UpdateRefractTexture then
        local m = K.M("sk_onde")
        render.UpdateRefractTexture()
        m:SetFloat("$refractamount", 0.05 * a)
        K.Sphere(C, R * 1.75, cam, { mat = "sk_onde", a0 = 1, a1 = 1, eu = 3, ev = 2, ou = t * 0.4, nt = 14, np = 24, face = true })
    end
    K.Sphere(C, R * 0.985, cam, { mat = "sk_blanc", face = true, a0 = 1, a1 = 1, col = { 8, 5, 22 }, a = a, nt = 20, np = 32 })
    K.Sphere(C, R, cam, { mat = "sk_orbe", face = true, a0 = 1, a1 = 1, eu = 2, ev = 1, ou = t * 0.9, ov = -t * 0.25, tors = 1.2, a = a, nt = 26, np = 44 })
    K.Sphere(C, R * 1.01, cam, { mat = "sk_orbe", face = true, a0 = 0.45, a1 = 0.45, eu = 3, ev = 2, ou = -t * 1.4, ov = t * 0.3, tors = -1.6, a = a, nt = 26, np = 44 })
    K.Sphere(C, R * 1.03, cam, { mat = "sk_blanc", face = true, a0 = 0, a1 = 0.95, p = 3.0, col = { 168, 156, 255 }, a = a, nt = 22, np = 36 })
    K.Sphere(C, R * 1.05, cam, { mat = "sk_blanc", face = true, a0 = 0, a1 = 0.9, p = 6.5, col = { 244, 242, 255 }, a = a, nt = 22, np = 36 })
    -- anneaux de chakra couches, qui tournent vite
    for q = 1, 4 do
        local ax = Vector(sin(q * 2.1 + t * 1.6), cos(q * 1.4 - t * 2.1), 0.8 * sin(q * 3 + t))
        ax:Normalize()
        local b1 = ax:Cross(Z)
        if b1:LengthSqr() < 0.01 then b1 = Vector(1, 0, 0) end
        b1:Normalize()
        local b2 = ax:Cross(b1)
        local pts = {}
        for i = 0, 22 do
            local u = i / 22
            local an = t * (9 + q) + q * 1.7 + u * 4.2
            local p = C + b1 * (cos(an) * R * (1.14 + 0.08 * q)) + b2 * (sin(an) * R * (1.14 + 0.08 * q))
            pts[#pts + 1] = { p.x, p.y, p.z, R * 0.045 * max(sin(pi * u ^ 1.5), 0.02) ^ 0.8, L(0, 0.2, u) }
        end
        K.Tube(pts, cam, { c = q % 2 == 0 and VIO or { { 255, 255, 255 }, { 190, 184, 255 } }, a = 0.95 * a, ns = 7, mat = "sk_voile", ou = -t * 3 })
    end
    for q = 1, 5 do
        local n = floor(t * 14) + q * 7
        local a1, a2 = H(n, 1) * 6.283, H(n, 2) * 6.283
        local p = C + Vector(cos(a1) * cos(H(n, 3) * 2 - 1), sin(a1) * cos(H(n, 3) * 2 - 1), sin(H(n, 3) * 2 - 1)) * R * 1.02
        local p2 = p + Vector(cos(a2), sin(a2), H(n, 4) * 2 - 1) * R * 0.75
        Eclair(p, p2, n, t, cam, R * 0.035, { 214, 208, 255 }, 0.9 * a)
    end
    if bulle and bulle > 0.02 then K.Sphere(C, R * 1.38, cam, { mat = "sk_film", a0 = 0.06, a1 = 0.95, p = 1.6, eu = 2, ev = 1, ou = t * 0.15, ov = t * 0.2, a = 0.8 * bulle * a, nt = 24, np = 40 }) end
end

EVT.orbe_charge = function(ply, pos, dir, dur)
    local GF = K.DisquePrep(pos, 1200, 10)
    K.Secouer(6, dur + 0.2)
    for k = 1, 3 do timer.Simple(dur * 0.3 * k, function() K.Secouer(5 + 4 * k, 0.4) end) end
    local fx
    fx = K.Ajouter({ dur = dur + 0.06, dessin = function(t, cam)
        local tete = Os(ply, "kuti_up") or (pos + dir * 420 + Z * 900)
        local C = tete + dir * 300 + Z * (190 + 40 * L(0, dur, t))
        fx.C = C
        local u = L(0, dur * 0.88, t)
        local R = 250 * (0.08 + 0.92 * u) * (1 + 0.04 * sin(t * 31) * u) * (1 - 0.34 * L(dur * 0.90, dur, t))
        Fissure(GF, t * 0.25, 0.3, 9, 10)
        -- perles de chakra (blanches et noires) arrachees au sol et aux queues, qui s'enroulent vers la boule
        local li, li2 = {}, {}
        for q = 1, 90 do
            local ph = (t * (0.75 + 0.5 * H(q, 1)) + H(q, 2)) % 1
            local an = q * 2.39996 + ph * 5.5
            local r = (1500 + 900 * H(q, 3)) * (1 - ph) ^ 1.5 + R * 0.9
            local z0 = -(C.z - pos.z) * 0.95 * (1 - H(q, 4) ^ 2) + 500 * H(q, 5)
            local x, y, z = C.x + cos(an) * r, C.y + sin(an) * r, C.z + z0 * (1 - ph) ^ 1.2
            local s = (14 + 34 * H(q, 6) ^ 2) * (1 - 0.6 * ph)
            local al = 250 * L(0, 0.12, ph) * L(1, 0.94, ph) * L(0, 0.2, t)
            if q % 2 == 0 then li[#li + 1] = { x, y, z, s, 0, 224, 226, 255, al } else li2[#li2 + 1] = { x, y, z, s * 1.1, 0, 26, 16, 60, al } end
        end
        K.Sprites(li2, "sk_goutte") K.Sprites(li, "sk_goutte")
        -- filets aspires
        for q = 1, 26 do
            local ph = (t * 1.25 + H(q, 11)) % 1
            local an = q * 2.39996
            local r1 = 1300 + 1200 * H(q, 12)
            local pts = {}
            for i = 0, 12 do
                local w = min(max(ph * 1.35 - 0.35 * (1 - i / 12), 0), 1)
                local r = r1 * (1 - w) ^ 1.3 + R
                local aa = an + 3.6 * w
                pts[#pts + 1] = { C.x + cos(aa) * r, C.y + sin(aa) * r, C.z + (H(q, 13) * 1.5 - 1.1) * 700 * (1 - w) ^ 1.1, 16 * max(sin(pi * i / 12), 0.02) ^ 0.8, L(0, 0.12, w) * L(1, 0.9, w) }
            end
            K.Tube(pts, cam, { c = q % 2 == 0 and VIO or { { 255, 255, 255 }, { 190, 184, 255 } }, a = 0.85 * L(0, 0.25, t), ns = 6, mat = "sk_voile", ou = -t * 3 })
        end
        -- poussiere du sol aspiree
        local V = {}
        for q = 1, 26 do
            local ph = (t * 0.8 + H(q, 21)) % 1
            local an = q * 2.39996 + ph * 2.2
            local r = 1500 * (1 - ph) + 200
            V[#V + 1] = { pos.x + cos(an) * r, pos.y + sin(an) * r, pos.z + 50 + 240 * ph, 170 * (1.1 - 0.5 * ph), q + ph * 3, { 214, 212, 222 }, 0.34 * sin(pi * ph) * L(0, 0.3, t), 1 + 12 * ph }
        end
        K.Volutes(V, cam)
        Boule(C, R, t, L(0, 0.15, t), cam, L(0.3, 0.8, t) * (1 - L(dur * 0.86, dur * 0.92, t)))
        -- eclat juste avant le tir
        K.Lueur(C, R * 6, { 190, 184, 255 }, 0.9 * L(dur * 0.90, dur, t))
    end })
end

EVT.orbe_vol = function(ply, p0, vel, T)
    local dir = Vector(vel.x, vel.y, vel.z)
    local V = dir:Length()
    dir:Normalize()
    local b1 = dir:Cross(Z)
    b1:Normalize()
    local b2 = dir:Cross(b1)
    K.Secouer(22, 0.5)
    K.GeleeImp(ply, -2.0)
    K.Ajouter({ dur = T, dessin = function(t, cam)
        local C = p0 + dir * (V * t)
        local R = 190
        -- anneaux de choc au depart
        if t < 0.5 then
            for q = 1, 3 do
                local r = 200 + (900 + 260 * q) * L(0, 0.45, t) ^ 0.6
                local pts = {}
                for i = 0, 40 do local an = i / 40 * 2 * pi local p = p0 + dir * (120 * q) + b1 * (cos(an) * r) + b2 * (sin(an) * r) pts[#pts + 1] = { p.x, p.y, p.z, 46 * (1 - L(0, 0.5, t)) + 0.4, 1 } end
                K.Tube(pts, cam, { c = q == 2 and VIO or { { 255, 255, 255 }, { 200, 194, 255 } }, a = 1 - L(0.15, 0.48, t), ns = 8, mat = "sk_voile" })
            end
            K.Lueur(p0, 1500, { 170, 160, 255 }, 1 - L(0.02, 0.25, t))
        end
        -- trainee : coeur blanc, gaine violette, helices
        local lg = min(2600, V * t)
        if lg > 80 then
            for q = 1, 2 do
                local pts = {}
                for i = 0, 16 do local u = i / 16 local p = C - dir * (lg * (1 - u)) pts[#pts + 1] = { p.x, p.y, p.z, (q == 1 and R * 0.85 or R * 0.40) * u ^ 0.8 + 1, u ^ 1.3 } end
                K.Tube(pts, cam, { c = q == 1 and VIO or { { 255, 255, 255 }, { 214, 208, 255 } }, a = q == 1 and 0.75 or 0.95, ns = 12, mat = "sk_voile", ou = -t * 6, eu = 500 })
            end
            for q = 1, 6 do
                local pts = {}
                for i = 0, 22 do
                    local u = i / 22
                    local an = q * 1.047 + t * 16 - (1 - u) * lg * 0.0045
                    local r = R * (1.25 + 0.5 * (1 - u))
                    local p = C - dir * (lg * 0.8 * (1 - u)) + b1 * (cos(an) * r) + b2 * (sin(an) * r)
                    pts[#pts + 1] = { p.x, p.y, p.z, 22 * max(sin(pi * u ^ 1.4), 0.02) ^ 0.8, L(0, 0.4, u) }
                end
                K.Tube(pts, cam, { c = q % 2 == 0 and VIO or { { 255, 255, 255 }, { 190, 184, 255 } }, a = 0.9, ns = 6, mat = "sk_voile", ou = -t * 4 })
            end
        end
        Boule(C, R, t, 1, cam, 0)
    end })
end

EVT.orbe_impact = function(ply, pos, dir, R)
    local GF, GR = K.DisquePrep(pos, R * 1.05, 14), K.DisquePrep(pos, R * 1.5, 12)
    local P1 = Pous(pos, 60, 37, { r0 = R * 0.5, dr = R * 0.3, v = R * 1.5, s = 420, dur = 2.0, h = 60, a = 0.42 })
    local P2 = Nuee(pos, 34, 43, { r0 = 60, dr = R * 0.35, v = R * 0.25, s = 520, dur = 3.4, h = 200, mz = 1500, a = 0.6, c1 = { 120, 112, 160 }, c2 = { 52, 46, 84 } })
    local GO = K.GouttesPrep(pos + Z * 80, 120, 31, { v = 3400, el = 1.2, r = 40, sol = pos.z, R = R * 0.3 })
    local cc = pos + Z * 40
    K.Secouer(60, 1.8)
    timer.Simple(0.5, function() K.Secouer(26, 1.4) end)
    K.Ajouter({ dur = 7.0, dessin = function(t, cam)
        Fissure(GF, t, 0.6, 5.0, 6.8)
        K.Lueur(cc + Z * 200, R * 2.6, { 255, 255, 255 }, 1.0 * (1 - L(0.04, 0.30, t)))
        K.Lueur(cc + Z * 200, R * 3.4, { 110, 92, 240 }, 0.9 * (1 - L(0.10, 0.9, t)))
        -- dome : gonfle, tient, se dechire
        local kr = L(0, 0.55, t) ^ 0.45
        local RD = R * kr * (1 + 0.015 * sin(t * 19)) * (1 + 0.10 * L(1.5, 2.3, t))
        local ad = L(0, 0.05, t) * (1 - L(1.55, 2.25, t))
        local dehors = L(RD * 0.98, RD * 1.15, (cam - cc):Length())
        if ad > 0.02 then
            local z0 = pos.z + 1
            K.Sphere(cc, RD * 0.985, cam, { mat = "sk_dome", face = dehors > 0.5, a0 = 0.96, a1 = 1, eu = 2, ev = 1, ou = t * 0.55, ov = -t * 0.5, tors = 0.9, a = ad * (0.35 + 0.65 * dehors), zmin = z0, nt = 30, np = 60 })
            K.Sphere(cc, RD, cam, { mat = "sk_dome", face = dehors > 0.5, a0 = 0.40, a1 = 0.30, eu = 3, ev = 2, ou = -t * 0.9, ov = -t * 0.9, tors = -1.4, a = ad * dehors, zmin = z0, nt = 30, np = 60 })
            K.Sphere(cc, RD * 1.015, cam, { mat = "sk_blanc", face = true, a0 = 0, a1 = 0.95, p = 4.2, col = { 196, 188, 255 }, a = ad, zmin = z0, nt = 26, np = 52 })
            for q = 0, 1 do
                local ph = (t * 0.6 + q * 0.5) % 1
                K.Sphere(cc, RD * (1.03 + 0.30 * ph), cam, { mat = "sk_blanc", face = true, a0 = 0, a1 = 0.65, p = 3.6, col = { 120, 104, 240 }, a = ad * (1 - ph) ^ 1.5, zmin = z0, nt = 20, np = 44 })
            end
            for q = 1, 12 do
                local n = floor(t * 12) + q * 5
                local an, el = H(n, 1) * 6.283, 0.15 + 1.2 * H(n, 2)
                local p = cc + Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el)) * RD * 1.02
                Eclair(p, p + Vector(H(n, 3) - 0.5, H(n, 4) - 0.5, H(n, 5) - 0.3) * RD * 0.9, n, t, cam, 22, { 226, 220, 255 }, 0.9 * ad)
            end
        end
        -- colonne de lumiere
        local ac = L(0.05, 0.2, t) * (1 - L(0.9, 1.7, t))
        if ac > 0.02 then
            for q = 1, 3 do
                local pts = {}
                for i = 0, 14 do local u = i / 14 pts[#pts + 1] = { pos.x, pos.y, pos.z + 5200 * u * L(0, 0.25, t), R * (q == 1 and 0.34 or q == 2 and 0.22 or 0.10) * (1 - 0.25 * u) * (1 - 0.6 * L(0.7, 1.7, t)) + 1, (1 - u) ^ 0.5 } end
                K.Tube(pts, cam, { c = q == 1 and VIO or { { 255, 255, 255 }, { 214, 208, 255 } }, a = (q == 1 and 0.6 or 0.85) * ac, ns = 18, mat = "sk_voile", ou = -t * 5, eu = 900 })
            end
        end
        -- ondes au sol
        for q = 1, 4 do
            local u = L(0.04 * (q - 1), 0.9 + 0.22 * q, t) ^ 0.62
            local r = R * 0.5 + R * (1.7 + 0.35 * q) * u
            K.Couronne(pos, pos.z + 2, r, r + 200 + 160 * u, (q == 1 and 620 or 380) * (1 - u) ^ 0.7 * L(0, 0.05, t), { { 252, 251, 255 }, { 176, 170, 214 } }, 0.92 * (1 - L(0.55, 1.0, u)), t, q * 2.3, 15 + 6 * q)
        end
        K.Gouttes(GO, t, cam, { 236, 236, 250 }, 1 - L(1.6, 2.6, t), 2300)
        P1(t, cam)
        if t > 0.5 then P2(t - 0.5, cam) end
    end })
end

