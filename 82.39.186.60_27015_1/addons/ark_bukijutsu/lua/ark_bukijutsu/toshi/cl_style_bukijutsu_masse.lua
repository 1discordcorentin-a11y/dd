-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/toshi/cl_style_bukijutsu_masse.lua
-- ark_bukijutsu/toshi/cl_style_bukijutsu_masse.lua (08/12/2026, M1 V6p) : impact au sol du finisher « coup de masse » du M1
-- Bukijutsu (Toshi : « une mase qui tape en piquée ??? » ; demande : « écrasement au sol devant elle, avec une petite onde ou de
-- la poussière au sol »). Petite version de l'impact du rang B (planches d'origine de Storm deja dans l'addon) : onde au sol
-- (1efc_ring00), fissures (1efc_rock00), traits de poussiere au ras du sol (1efc_smk04), poussiere cel (1efc_smk18) basse pour
-- ne pas cacher les victimes. Rien ne reste au sol apres 1,1 s. Appele par le theme (cl_style_bukijutsu.lua) : T.ImpactMasse(pos).
local B = ARK_BUKIJUTSU
local T = B and B.TOSHI
if not T then return end
local Z = Vector(0, 0, 1)
local cos, sin, pi, min, max, floor = math.cos, math.sin, math.pi, math.min, math.max, math.floor
local M_FUMEE2 = Material("ark_bukijutsu/fx/bk_b_fumee2")
local M_ANNEAU = Material("ark_bukijutsu/fx/bk_b_anneau")
local M_TRAITS = Material("ark_bukijutsu/fx/bk_b_traits")
local M_FISSURES = Material("ark_bukijutsu/fx/bk_b_fissures")
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local R, R_ONDE = 16, 78                 -- rayon du point d'impact et de l'onde (u) : un coup de masse, pas le rang B (boule geante)
local DUREE = 1.1
local impacts = {}

local function H(k, g) return (math.sin(k * 12.9898 + g * 78.233) * 43758.5453) % 1 end
local function Quad(a, b, c, d, u0, v0, u1, v1, r, g, bl, al)
    mesh.Begin(MATERIAL_QUADS, 1)
    PO(a) TC(0, u0, v0) CO(r, g, bl, al) AV()
    PO(b) TC(0, u1, v0) CO(r, g, bl, al) AV()
    PO(c) TC(0, u1, v1) CO(r, g, bl, al) AV()
    PO(d) TC(0, u0, v1) CO(r, g, bl, al) AV()
    mesh.End()
end
local function Axes(c, cam, rot)
    local fw = c - cam
    fw:Normalize()
    local dr = fw:Cross(Z)
    if dr:LengthSqr() < 1e-4 then dr = Vector(1, 0, 0) end
    dr:Normalize()
    local up = dr:Cross(fw)
    if rot and rot ~= 0 then
        local ca, sa = cos(rot), sin(rot)
        dr, up = dr * ca + up * sa, up * ca - dr * sa
    end
    return dr, up
end
-- fumee cel de Storm jouee image par image (planche 8 x 8, 63 images utiles)
local function Fumee(c, x, S, cam, rot, r, g, b, al)
    if x < 0 or x >= 1 then return end
    local k = min(62, floor(x * 63))
    local u0, v0 = floor(k / 8) * 0.125, (k % 8) * 0.125
    local dr, up = Axes(c, cam, rot)
    Quad(c - dr * S + up * S, c + dr * S + up * S, c + dr * S - up * S, c - dr * S - up * S, u0, v0, u0 + 0.125, v0 + 0.125, r, g, b, al)
end
local function Anneau(c, r0, r1, al, rr, gg, bb)
    local n = 32
    mesh.Begin(MATERIAL_QUADS, n)
    for k = 0, n - 1 do
        local a0, a1 = k / n * 2 * pi, (k + 1) / n * 2 * pi
        local d0, d1 = Vector(cos(a0), sin(a0), 0), Vector(cos(a1), sin(a1), 0)
        PO(c + d0 * r1) TC(0, k / n, 0) CO(rr, gg, bb, al) AV()
        PO(c + d1 * r1) TC(0, (k + 1) / n, 0) CO(rr, gg, bb, al) AV()
        PO(c + d1 * r0) TC(0, (k + 1) / n, 1) CO(rr, gg, bb, al) AV()
        PO(c + d0 * r0) TC(0, k / n, 1) CO(rr, gg, bb, al) AV()
    end
    mesh.End()
end
local function Disque(c, rayon, rot, al, r, g, b)
    local d1 = Vector(cos(rot), sin(rot), 0) * rayon
    local d2 = Vector(-sin(rot), cos(rot), 0) * rayon
    Quad(c - d1 + d2, c + d1 + d2, c + d1 - d2, c - d1 - d2, 0, 0, 1, 1, r, g, b, al)
end

function T.ImpactMasse(pos)
    impacts[#impacts + 1] = { T = pos, t0 = CurTime(), g = math.random(1, 997) }
end

local function Dessiner(Im, a, cam)
    local P, g = Im.T, Im.g
    -- fissures : s'ouvrent en 0,05 s, s'effacent de 0,5 a 1,1 s
    local ouv = min(1, a / 0.05)
    local fond = a < 0.5 and 1 or max(0, 1 - (a - 0.5) / 0.6)
    if fond > 0 then
        render.SetMaterial(M_FISSURES)
        Disque(P + Z * 0.6, R * 2.4 * (0.75 + 0.25 * ouv), H(3, g) * 6, 220 * fond, 70, 55, 45)
    end
    -- onde au sol
    render.SetMaterial(M_ANNEAU)
    if a < 0.28 then
        local x = a / 0.28
        local r = R * 0.8 + (R_ONDE - R * 0.8) * (1 - (1 - x) ^ 2.4)
        Anneau(P + Z * 1.5, max(0, r - 16 - 18 * x), r, 255 * (1 - x) ^ 1.1, 255, 255, 255)
    end
    -- traits de poussiere au ras du sol
    if a < 0.45 then
        render.SetMaterial(M_TRAITS)
        local x = a / 0.45
        for k = 1, 10 do
            local ang = (k + H(k, g) * 0.6) / 10 * 2 * pi
            local d = Vector(cos(ang), sin(ang), 0)
            local tg = Vector(-d.y, d.x, 0)
            local r0 = R * 0.8 + R_ONDE * 0.7 * (1 - (1 - x) ^ 2) * (0.75 + 0.4 * H(k + 5, g))
            local L = (38 + 26 * H(k + 9, g)) * (1 - x * 0.5)
            local W = 4 + 4 * H(k + 13, g)
            local v0 = (k % 8) / 8
            local p0 = P + d * r0 + Z * (2 + 3 * H(k + 17, g))
            Quad(p0 - tg * W, p0 + tg * W, p0 + d * L + tg * W, p0 + d * L - tg * W, 1, v0, 0, v0 + 0.125, 225, 214, 196, 220 * (1 - x))
        end
    end
    -- poussiere cel (teinte terre), couronne basse
    render.SetMaterial(M_FUMEE2)
    for k = 1, 9 do
        local x = (a - 0.015 * (k % 3)) / 0.95
        if x >= 0 and x < 1 then
            local ang = (k + H(k + 30, g) * 0.8) / 9 * 2 * pi
            local d = Vector(cos(ang), sin(ang), 0)
            local r = R * 0.7 + (R_ONDE * 0.55) * (1 - (1 - x) ^ 2.2) * (0.8 + 0.3 * H(k + 40, g))
            Fumee(P + d * r + Z * (6 + 12 * x), x, 13 + 17 * x + 4 * H(k + 50, g), cam, H(k + 60, g) * 6, 196, 190, 178, 185)       -- bkm8d : moins orange
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkBukijutsuMasse", function(depth, ciel)
    if depth or ciel or #impacts == 0 then return end
    local now, cam = CurTime(), EyePos()
    for i = #impacts, 1, -1 do
        local Im = impacts[i]
        local a = now - Im.t0
        if a > DUREE then table.remove(impacts, i)
        elseif a >= 0 then Dessiner(Im, a, cam) end
    end
end)

