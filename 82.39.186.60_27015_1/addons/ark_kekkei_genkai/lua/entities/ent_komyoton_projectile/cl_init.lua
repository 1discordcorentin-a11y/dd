-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_komyoton_projectile/cl_init.lua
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

-- Plume de lumière (Barrage de plumes) : une plume-fléchette orientée sur sa
-- trajectoire, une lueur à la pointe et une traînée de lumière derrière elle.
-- Le moteur de rendu est dans komyoton/ (chargé par autorun/sh_komyoton_fx.lua).

include("shared.lua")

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

local LP = 64
local BORNES_MIN, BORNES_MAX = Vector(-320, -320, -320), Vector(320, 320, 320)

function ENT:Initialize()
    self:SetRenderBounds(BORNES_MIN, BORNES_MAX)
    local p = self:GetPos()
    self._p0 = Vector(p)
    self._prec = Vector(p)
    self._dir = self:GetForward()
    self._queue = Vector()
    self._base = Vector()
end

function ENT:Draw() end

function ENT:DrawTranslucent()
    local A, K = ARK_KOMYO_PLUMES, ARK_KOMYO
    if not A or not K then return end
    local p = self:GetPos()
    -- direction : déplacement depuis l'image précédente (le corps physique peut tourner)
    local d, pr = self._dir, self._prec
    local mx, my, mz = p.x - pr.x, p.y - pr.y, p.z - pr.z
    local m2 = mx * mx + my * my + mz * mz
    if m2 > 4 then
        local m = math.sqrt(m2)
        d.x, d.y, d.z = mx / m, my / m, mz / m
        pr:Set(p)
    end
    local e = K.Oeil()
    local ex, ey, ez = p.x - e.x, p.y - e.y, p.z - e.z
    local wx, wy, wz = d.y * ez - d.z * ey, d.z * ex - d.x * ez, d.x * ey - d.y * ex
    local l = math.sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
    A.Debut()
    A.Plume(1, p.x - d.x * LP, p.y - d.y * LP, p.z - d.z * LP, d.x, d.y, d.z, wx / l, wy / l, wz / l, LP, LP * 0.42, 0.75, 1)
    A.Fin()
    -- traînée : jusqu'à 260 u derrière la base de la plume
    local p0 = self._p0
    local dx, dy, dz = p.x - p0.x, p.y - p0.y, p.z - p0.z
    local parcours = math.sqrt(dx * dx + dy * dy + dz * dz)
    local lq = math.min(260, math.max(0, parcours - LP * 0.8))
    if lq > 4 then
        local b, q = self._base, self._queue
        b.x, b.y, b.z = p.x - d.x * LP * 0.8, p.y - d.y * LP * 0.8, p.z - d.z * LP * 0.8
        q.x, q.y, q.z = b.x - d.x * lq, b.y - d.y * lq, b.z - d.z * lq
        local C = K.CREME
        K.Faisceau(q, b, 14, "plasma", C[1], C[2], C[3], 200, 6, 0, 2, self:EntIndex())
        K.Faisceau(q, b, 4, "rayon", 255, 255, 255, 255, 8, 0, 2, self:EntIndex() + 20)
    end
    local O = K.OR
    K.Lueur(p, 30, O[1], O[2], O[3], 220)
    K.Lueur(p, 12, 255, 255, 255, 255)
end

