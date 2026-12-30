-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_k4_pluie.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON 4 — PLUIE DE PLUMES (rendu client).
--
-- Chaque vague (K4_VAGUE, une par tick_interval) porte la zone entière : id,
-- centre au sol, rayon, temps restant. Le client crée la zone à la première vague
-- qu'il reçoit (celui qui arrive en cours de pluie la voit aussi) et la fait
-- vivre jusqu'à sa fin : cercle doré dans le ciel, voile de lumière, plumes qui
-- tombent en vrille et se plantent (elles restent un moment : la zone se lit),
-- une onde au sol à chaque vague. Réserves fixes : aucune allocation au dessin.

local FX, K, A = ARK_KOMYO_FX, ARK_KOMYO, ARK_KOMYO_PLUMES
local sin, cos, min, sqrt = math.sin, math.cos, math.min, math.sqrt
local Lisse = function(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local CULL = 4500
local HCIEL = 620
local MAXG, MAXP = 40, 90
local RAYONS = { 0.3, 0.55, 0.78, 1.0, 1.12 }
local HAUT = Vector(0, 0, 1)
local pa, pb = Vector(), Vector()
local trSol = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY }

local zones = {}        -- [id] = scène

local Zone = {}
Zone.__index = Zone

local function NouvelleZone(id, p, rayon, fin, ouverte)
    local z = setmetatable({ id = id, p = p, rayon = rayon, fin = fin, t0 = CurTime() - (ouverte and 0.7 or 0), ondes = { -9, -9, -9 }, io = 0,
        g = {}, pl = {}, ip = 0, ciel = Vector(p), lum = p + HAUT * 120 }, Zone)
    for i = 1, MAXG do z.g[i] = { mort = true } end
    for i = 1, MAXP do z.pl[i] = { t0 = -99 } end
    -- le ciel de la zone : sous un plafond s'il y en a un
    trSol.start:Set(p) trSol.start.z = p.z + 20
    trSol.endpos:Set(p) trSol.endpos.z = p.z + HCIEL
    local tr = util.TraceLine(trSol)
    z.ciel.z = tr.Hit and (tr.HitPos.z - 30) or (p.z + HCIEL)
    return z
end

local function Goutte(z)
    for i = 1, MAXG do
        local g = z.g[i]
        if g.mort then
            local a, r = math.Rand(0, math.pi * 2), z.rayon * sqrt(math.random())
            local x, y = z.p.x + cos(a) * r, z.p.y + sin(a) * r
            local lx, ly = math.Rand(-120, 120), math.Rand(-120, 120)
            g.mort = false
            g.x, g.y, g.z = x - lx * 0.6, y - ly * 0.6, z.ciel.z - 20
            g.vx, g.vy, g.vz = lx, ly, -1150
            trSol.start.x, trSol.start.y, trSol.start.z = x, y, z.ciel.z
            trSol.endpos.x, trSol.endpos.y, trSol.endpos.z = x, y, z.p.z - 300
            local tr = util.TraceLine(trSol)
            g.sol = (tr.Hit and tr.HitPos.z or z.p.z) + 24
            return
        end
    end
end

function Zone:Maj(t, dt)
    if t > self.fin + 2.4 then zones[self.id] = nil return false end
    if FX.Loin(self.p, CULL) then return end
    local C = K.CREME
    if t < self.fin then
        for _ = 1, FX.Cadence(self, "pluie", dt, 26) do Goutte(self) end
        K.Lumiere(5600 + self.id % 8, self.lum, 255, 210, 130, 1.6, 700)
    end
    for i = 1, MAXG do
        local g = self.g[i]
        if not g.mort then
            g.x, g.y, g.z = g.x + g.vx * dt, g.y + g.vy * dt, g.z + g.vz * dt
            if g.z <= g.sol then
                g.mort = true
                -- la plume se plante
                self.ip = self.ip % MAXP + 1
                local q = self.pl[self.ip]
                local l = sqrt(g.vx * g.vx + g.vy * g.vy + g.vz * g.vz)
                q.x, q.y, q.z = g.x, g.y, g.sol
                q.dx, q.dy, q.dz = g.vx / l, g.vy / l, g.vz / l
                local wl = sqrt(q.dy * q.dy + q.dx * q.dx) + 1e-6
                q.wx, q.wy = q.dy / wl, -q.dx / wl
                q.t0 = t
                for _ = 1, 3 do K.Emettre("trait", g.x, g.y, g.sol - 18, math.Rand(-200, 200), math.Rand(-200, 200), math.Rand(40, 160), 0.25, 16, 4, C, 230, 4) end
                K.Emettre("etoile", g.x, g.y, g.sol - 14, 0, 0, 40, 0.5, 8, 2, C, 255)
            end
        end
    end
end

function Zone:Dessiner(t)
    if FX.Loin(self.p, CULL) then return end
    local O, C = K.OR, K.CREME
    local ouv = Lisse((t - self.t0) / 0.6) * (1 - Lisse((t - self.fin) / 0.8))
    local R = self.rayon
    if ouv > 0.01 then
        local s = self.ciel
        for j = 1, 5 do
            local c = (j % 2 == 0) and C or O
            K.Anneau(s, HAUT, R * RAYONS[j] * (0.5 + 0.5 * ouv), c[1], c[2], c[3], (j == 4 and 255 or 170) * ouv, t * (0.2 + 0.1 * j) * (j % 2 == 0 and -1 or 1))
        end
        K.Lueur(s, R * 1.4 * ouv, O[1], O[2], O[3], 120 * ouv)
        K.Lueur(s, R * 0.5 * ouv, 255, 255, 255, 200 * ouv, "etoile", t * 0.2)
        pb:Set(self.p) pb.z = pb.z + 4
        K.Faisceau(s, pb, R * 2 * ouv, "plasma", C[1], C[2], C[3], 14 * ouv, 0.4, 0, 8, 2)
        K.Anneau(pb, HAUT, R, O[1], O[2], O[3], 200 * ouv, t * 0.3)
        K.Anneau(pb, HAUT, R * 1.08, C[1], C[2], C[3], 110 * ouv, -t * 0.2, "lueur")
    end
    local e = K.Oeil()
    A.Debut()
    for i = 1, MAXG do
        local g = self.g[i]
        if not g.mort then
            local l = sqrt(g.vx * g.vx + g.vy * g.vy + g.vz * g.vz)
            local dx, dy, dz = g.vx / l, g.vy / l, g.vz / l
            local ex, ey, ez = g.x - e.x, g.y - e.y, g.z - e.z
            local wx, wy, wz = dy * ez - dz * ey, dz * ex - dx * ez, dx * ey - dy * ex
            local wl = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
            A.Plume(1, g.x - dx * 60, g.y - dy * 60, g.z - dz * 60, dx, dy, dz, wx / wl, wy / wl, wz / wl, 60, 25, 0.7, 1)
        end
    end
    for i = 1, MAXP do
        local q = self.pl[i]
        local a = (t - q.t0) / 2.2
        if a < 1 then
            A.Plume(1, q.x - q.dx * 40, q.y - q.dy * 40, q.z - q.dz * 40, q.dx, q.dy, q.dz, q.wx, q.wy, 0, 60, 25, 0.7, min(1, (1 - a) * 2))
        end
    end
    A.Fin()
    for i = 1, MAXG do
        local g = self.g[i]
        if not g.mort then
            pa.x, pa.y, pa.z = g.x, g.y, g.z
            K.Lueur(pa, 22, O[1], O[2], O[3], 200)
        end
    end
    for i = 1, 3 do
        local a = (t - self.ondes[i]) / 0.7
        if a >= 0 and a < 1 then
            pa:Set(self.p) pa.z = pa.z + 4
            K.Anneau(pa, HAUT, 30 + R * (1 - (1 - a) ^ 3), 255, 255, 255, 230 * (1 - a) ^ 1.5, a)
        end
    end
end

FX.Recepteurs[FX.OP.K4_VAGUE] = function()
    local id = net.ReadUInt(16)
    local p = net.ReadVector()
    local rayon = net.ReadFloat()
    local restant = net.ReadFloat()
    local premier = net.ReadBool()
    if FX.Loin(p, CULL) then return end
    local t = CurTime()
    local z = zones[id]
    if not z then
        z = NouvelleZone(id, p, math.Clamp(rayon, 20, 3000), t + math.Clamp(restant, 0, 30), not premier)
        zones[id] = z
        FX.Ajouter(z)
    else
        z.fin = t + math.Clamp(restant, 0, 30)
    end
    z.io = z.io % 3 + 1
    z.ondes[z.io] = t
end

