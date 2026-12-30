-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_k3_tranchantes.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON 3 — AILES TRANCHANTES (rendu client).
--
-- K3_LANCE porte deux sortes de départ :
--   * largeur 0 : les ailes du lanceur s'ouvrent et balaient vers l'avant, une
--     fois par croissant (le champ « portée » porte alors l'écart entre les deux) ;
--   * sinon : un croissant part de p0 dans la direction dir. Chaque client le fait
--     avancer lui-même au même rythme que le serveur (vitesse, portée) : un seul
--     message par croissant. Un mur l'éteint (le serveur ne frappe pas à travers).
-- Le croissant : deux rangs de plumes alignées sur un arc bombé vers l'avant, une
-- lame de lumière sur le bord d'attaque, des plumes qui se détachent derrière.

local FX, K, A = ARK_KOMYO_FX, ARK_KOMYO, ARK_KOMYO_PLUMES
local sin, cos, min, abs, sqrt = math.sin, math.cos, math.min, math.abs, math.sqrt
local Lisse = function(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local CULL = 4500
local DEPART = 0.25          -- le premier croissant part 0,25 s après le geste (komyoton_kit.lua)
local pa, pb = Vector(), Vector()
local trMur = { start = Vector(), endpos = nil, mask = MASK_SOLID_BRUSHONLY }

-- ── les ailes qui balaient ──────────────────────────────────────────────────
local Ailes = {}
Ailes.__index = Ailes

function Ailes:Maj(t, dt)
    local ply = self.ply
    if not IsValid(ply) or not ply:Alive() then return false end
    local a = t - self.t0
    local fin = DEPART + self.ecart + 0.9
    if a > fin + 0.6 then return false end
    FX.Repere(ply, self.F, self.R)
    self.ok = FX.Os(ply, "ValveBiped.Bip01_Spine4", self.dos) ~= nil
    if not self.ok then return end
    local d = self.dos
    d.x, d.y, d.z = d.x - self.F.x * 9, d.y - self.F.y * 9, d.z + 2
    local ouv = Lisse(a / 0.2) * (1 - Lisse((a - fin) / 0.5))
    local balai = 0
    for i = 1, 2 do
        local tc = DEPART + (i == 2 and self.ecart or 0)
        local k = (a - (tc - 0.15)) / 0.35
        if k >= 0 and k < 1 then balai = math.max(balai, sin(k * math.pi)) end
    end
    local va = (a - DEPART) / 0.45
    for c = 1, 2 do
        local st = self.st[c]
        local cs = st.cote * 5
        st.o.x, st.o.y, st.o.z = d.x + self.R.x * cs, d.y + self.R.y * cs, d.z
        st.ouv, st.intens = ouv, ouv
        st.recul, st.incl, st.bat = 20 - 70 * balai, 16 + 10 * balai, -0.6 * balai
        st.vague = (va >= 0 and va < 1.3) and va * 1.3 or -1
    end
    self.ouv = ouv
end

function Ailes:Dessiner()
    if not self.ok or (self.ouv or 0) < 0.02 or FX.Loin(self.dos, CULL) then return end
    local ply = self.ply
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    A.Aile(self.st[1]) A.Aile(self.st[2])
end

local function NouvellesAiles(ply, ecart)
    local sc = setmetatable({ ply = ply, ecart = ecart, t0 = CurTime(), F = Vector(), R = Vector(), dos = Vector(), st = {} }, Ailes)
    for c = 1, 2 do
        sc.st[c] = { o = Vector(), F = sc.F, R = sc.R, cote = c == 1 and 1 or -1, E = 150, ouv = 0, bat = 0, intens = 0, recul = 20, incl = 16 }
    end
    return sc
end

-- ── le croissant ────────────────────────────────────────────────────────────
local Croissant = {}
Croissant.__index = Croissant

-- point de l'arc (th en radians, 0 = milieu) écrit dans out
local function PointArc(c, th, out)
    local Rr = c.larg * 0.6
    local avant = Rr * cos(th) - Rr
    local lat = Rr * sin(th)
    local d, r = c.dir, c.droite
    out.x = c.p.x + d.x * avant + r.x * lat
    out.y = c.p.y + d.y * avant + r.y * lat
    out.z = c.p.z + lat * c.roulis
    return out
end

function Croissant:Maj(t, dt)
    local fait = math.min(self.portee, (t - self.t0) * self.vit)
    local px, py, pz = self.p.x, self.p.y, self.p.z
    self.p.x, self.p.y, self.p.z = self.p0.x + self.dir.x * fait, self.p0.y + self.dir.y * fait, self.p0.z + self.dir.z * fait
    -- un mur l'éteint
    if not self.mur and fait > 1 then
        local q = trMur.start
        q.x, q.y, q.z = px, py, pz
        trMur.endpos = self.p
        if util.TraceLine(trMur).Hit then self.mur = t end
    end
    local al = 1 - Lisse((fait - (self.portee - 300)) / 300)
    if self.mur then al = al * math.max(0, 1 - (t - self.mur) / 0.15) end
    self.al = al
    if al <= 0.02 then return false end
    if FX.Loin(self.p, CULL) then return end
    local C, O = K.CREME, K.OR
    for _ = 1, FX.Cadence(self, "sillage", dt, 40) do
        PointArc(self, math.Rand(-1, 1), pb)
        K.Emettre("trait", pb.x, pb.y, pb.z, -self.dir.x * 300, -self.dir.y * 300, math.Rand(-20, 60), 0.3, 26, 6, math.random() < 0.5 and C or O, 230, 3)
        if math.random() < 0.2 then
            A.Lacher(pb.x, pb.y, pb.z, -self.dir.x * 120 + math.Rand(-40, 40), -self.dir.y * 120 + math.Rand(-40, 40), math.Rand(-20, 40), math.Rand(16, 24), 1.6)
        end
    end
    K.Lumiere(5500 + self.n, self.p, 255, 210, 130, 2.5 * al, 500)
end

function Croissant:Dessiner()
    local al = self.al or 0
    if al <= 0.02 or FX.Loin(self.p, CULL) then return end
    local C, O = K.CREME, K.OR
    local d0, r0 = self.dir, self.droite
    A.Debut()
    for i = -12, 12 do
        local th = i / 12
        local s, c = sin(th), cos(th)
        PointArc(self, th, pa)
        -- la plume pointe vers l'avant ; sa largeur se dresse (lame verticale)
        local dx, dy, dz = d0.x + r0.x * s * 0.6, d0.y + r0.y * s * 0.6, d0.z + r0.z * s * 0.6
        local l = sqrt(dx * dx + dy * dy + dz * dz)
        dx, dy, dz = dx / l, dy / l, dz / l
        local wx, wy, wz = r0.x * c * 0.5, r0.y * c * 0.5, 0.85 + r0.z * c * 0.5
        l = sqrt(wx * wx + wy * wy + wz * wz)
        wx, wy, wz = wx / l, wy / l, wz / l
        local bord = 1 - abs(i) / 12 * 0.5
        for rang = 0, 1 do
            local L = (rang == 0 and 190 or 140) * bord
            local bz = pa.z + (rang == 0 and 0 or 38)
            A.Plume(1, pa.x - dx * L * 0.75, pa.y - dy * L * 0.75, bz - dz * L * 0.75, dx, dy, dz, wx, wy, wz, L, L * 0.45,
                0.55 + 0.35 * (1 - abs(i) / 12), al)
        end
    end
    A.Fin()
    -- lame de lumière sur le bord d'attaque
    for i = -12, 11 do
        PointArc(self, i / 12, pa) PointArc(self, (i + 1) / 12, pb)
        pa.z, pb.z = pa.z + 20, pb.z + 20
        local k = 1 - abs(i + 0.5) / 12
        K.Faisceau(pa, pb, 60 * k * al, "plasma", C[1], C[2], C[3], 220 * al, 0, 0, 1, i)
        K.Faisceau(pa, pb, 18 * k * al, "rayon", 255, 255, 255, 255 * al, 0, 0, 1, i + 30)
    end
    for i = -2, 2 do
        PointArc(self, i / 3, pa) pa.z = pa.z + 20
        K.Lueur(pa, 120, O[1], O[2], O[3], 150 * al)
    end
end

local compte = 0
FX.Recepteurs[FX.OP.K3_LANCE] = function()
    local ply = net.ReadEntity()
    local p0 = net.ReadVector()
    local dir = net.ReadNormal()
    local gauche = net.ReadBool()
    local larg, portee, vit = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    if FX.Loin(p0, CULL) then return end
    if larg <= 0 then
        if IsValid(ply) then FX.Ajouter(NouvellesAiles(ply, math.Clamp(portee, 0, 1))) end
        return
    end
    compte = compte % 8 + 1
    local droite = dir:Cross(Vector(0, 0, 1))
    droite:Normalize()
    FX.Ajouter(setmetatable({ n = compte, p0 = p0, p = Vector(p0), dir = dir, droite = droite, larg = larg, portee = portee,
        vit = math.max(1, vit), roulis = gauche and 0.22 or -0.22, t0 = CurTime(), al = 1 }, Croissant))
end

-- ── un croissant frappe ou soigne ───────────────────────────────────────────
FX.Recepteurs[FX.OP.K3_TOUCHE] = function()
    local p = net.ReadVector()
    local d = net.ReadNormal()
    local allie = net.ReadBool()
    if FX.Loin(p, CULL) then return end
    local C, O, Pa = K.CREME, K.OR, K.PALE
    if allie then
        for _ = 1, 18 do K.Emettre("etoile", p.x + math.Rand(-16, 16), p.y + math.Rand(-16, 16), p.z + math.Rand(-40, 30), 0, 0, math.Rand(50, 110), 0.9, 7, 2, Pa, 255) end
        return
    end
    K.Emettre("eclat", p.x, p.y, p.z, 0, 0, 0, 0.25, 30, 90, C, 255)
    for _ = 1, 14 do
        local dx, dy, dz = d.x + math.Rand(-0.7, 0.7), d.y + math.Rand(-0.7, 0.7), abs(d.z + math.Rand(-0.7, 0.7))
        K.Emettre("trait", p.x, p.y, p.z, dx * 600, dy * 600, dz * 600, 0.25, 26, 6, math.random() < 0.5 and C or O, 255, 4)
    end
end

