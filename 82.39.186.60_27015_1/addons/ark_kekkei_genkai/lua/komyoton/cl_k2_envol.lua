-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_k2_envol.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON 2 — ENVOL (rendu client).
--
-- Deux grandes ailes de lumière dans le dos tant que le joueur porte l'Envol
-- (NWBool Ark_KomyoAiles, lue par ARK_FxScan ; le premier battement, envoyé
-- au lancer, les ouvre sans attendre le balayage). Au sol elles restent mi-ouvertes,
-- en l'air elles s'ouvrent en grand et ondulent ; un battement les rabat d'un coup
-- (onde, plumes lâchées). La retombée : double onde au sol, fleur de plumes, éclats.
-- Le joueur reste dessiné normalement : seules les ailes s'ajoutent.

local FX, K, A = ARK_KOMYO_FX, ARK_KOMYO, ARK_KOMYO_PLUMES
local sin, min, exp = math.sin, math.min, math.exp
local Lisse = function(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local CULL = 3500
local NW_ACTIF = "Ark_KomyoAiles"
local E_AILE = 150

local actifs = {}       -- [ply] = true (tenu par ARK_FxScan)
local etats = {}        -- [ply] = état des ailes
local tmp, n0 = Vector(), Vector()

local function NouvelEtat()
    local e = { F = Vector(), R = Vector(), dos = Vector(), ouv = 0, ph = 0, tb = -9, t0 = CurTime(), fin = nil }
    e.st = {}
    for c = 1, 2 do e.st[c] = { o = Vector(), F = e.F, R = e.R, cote = c == 1 and 1 or -1, E = E_AILE, ouv = 0, bat = 0, intens = 0, recul = 24, incl = 16 } end
    return e
end

local function Ajout(ply)
    if etats[ply] then etats[ply].fin = nil return end
    etats[ply] = NouvelEtat()
    FX.Activer("k2", true)
    if FX.Loin(ply:GetPos(), CULL) then return end
    local p = ply:WorldSpaceCenter()
    K.Emettre("eclat", p.x, p.y, p.z + 10, 0, 0, 0, 0.3, 36, 120, K.CREME, 255)
end
-- les ailes se replient avant de disparaître
local function Retrait(ply)
    local e = etats[ply]
    if e and not e.fin then e.fin = CurTime() end
end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool(NW_ACTIF, actifs, Ajout, Retrait)
end

local function Maj(t, dt)
    local C, O = K.CREME, K.OR
    for ply, e in pairs(etats) do
        if not IsValid(ply) or not ply:Alive() or (e.fin and t - e.fin > 0.5) then
            etats[ply] = nil
        else
            if not e.fin and not ply:GetNWBool(NW_ACTIF, false) and t - e.t0 > 1 then e.fin = t end
            FX.Repere(ply, e.F, e.R)
            local enAir = not ply:IsOnGround()
            local ab = (t - e.tb) / 0.35
            local bat = (ab >= 0 and ab < 1) and sin(ab * math.pi) or 0
            local but = e.fin and 0 or (enAir and 1 or 0.7)
            e.ouv = e.ouv + (but - e.ouv) * (1 - exp(-dt * (e.fin and 7 or 9)))
            e.ph = e.ph + dt * (enAir and 1.2 or 0.8) * math.pi * 2
            local intens = min(1, (t - e.t0) / 0.25) * (e.fin and math.max(0, 1 - (t - e.fin) / 0.5) or 1)
            local va = (t - e.tb) / 0.45
            local vague = (va >= 0 and va < 1.3) and va * 1.3 or -1
            e.ok = FX.Os(ply, "ValveBiped.Bip01_Spine4", e.dos) ~= nil
            if e.ok then
                local d = e.dos
                d.x, d.y, d.z = d.x - e.F.x * 9, d.y - e.F.y * 9, d.z + 2
                for c = 1, 2 do
                    local st = e.st[c]
                    local cs = st.cote * 5
                    st.o.x, st.o.y, st.o.z = d.x + e.R.x * cs, d.y + e.R.y * cs, d.z
                    st.ouv, st.intens, st.vague = e.ouv, intens, vague
                    st.bat = enAir and (-bat + 0.15 * sin(e.ph) * (1 - bat)) or 0.2 * sin(e.ph)
                    st.recul = enAir and 30 or 22
                    st.incl = enAir and (30 - 20 * bat) or 16
                end
            end
            -- sillage en vol : traits des bouts d'ailes, plumes semées
            if enAir and e.ok and not e.fin and not FX.Loin(e.dos, CULL) then
                local vel = ply:GetVelocity()
                for c = 1, 2 do
                    A.Point(e.st[c], 4, tmp)
                    for _ = 1, FX.Cadence(e, c, dt, 18) do
                        K.Emettre("trait", tmp.x, tmp.y, tmp.z, -vel.x * 0.3, -vel.y * 0.3, -vel.z * 0.3 - 40, 0.3, 26, 6, c == 1 and C or O, 220, 4)
                    end
                end
                for _ = 1, FX.Cadence(e, "seme", dt, 5) do
                    A.PlumeAuHasard(e.st[math.random(1, 2)], tmp)
                    A.Lacher(tmp.x, tmp.y, tmp.z, math.Rand(-50, 50), math.Rand(-50, 50), math.Rand(-40, 20), math.Rand(16, 24), math.Rand(1.8, 2.6))
                end
                K.Lumiere(5400 + ply:EntIndex(), e.dos, 255, 210, 130, 2.5 * intens, 380)
            end
        end
    end
    if not next(etats) then FX.Activer("k2", false) end
end

local function Dessiner(t)
    for ply, e in pairs(etats) do
        if IsValid(ply) and e.ok and e.ouv > 0.02 and not FX.Loin(e.dos, CULL) then
            -- en vue à la première personne, les ailes passeraient devant la caméra
            if not (ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()) then
                A.Aile(e.st[1]) A.Aile(e.st[2])
            end
        end
    end
end

FX.Persistant("k2", Maj, Dessiner)
FX.K2 = { actifs = actifs, etats = etats, Ajout = Ajout, Retrait = Retrait }

-- ── un battement ────────────────────────────────────────────────────────────
local Onde = {}
Onde.__index = Onde
function Onde:Maj(t) return t - self.t0 < self.d end
function Onde:Dessiner(t)
    local a = (t - self.t0) / self.d
    if a < 0 or a >= 1 or FX.Loin(self.p, CULL) then return end
    local C = K.CREME
    K.Anneau(self.p, self.n, 20 + self.r * (1 - (1 - a) ^ 3), C[1], C[2], C[3], 255 * (1 - a) ^ 1.5, a)
end
local function NouvelleOnde(p, n, r, d, retard)
    FX.Ajouter(setmetatable({ p = p, n = n, r = r, d = d, t0 = CurTime() + (retard or 0) }, Onde))
end

FX.Recepteurs[FX.OP.K2_BATTEMENT] = function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    if not etats[ply] then Ajout(ply) end
    local e = etats[ply]
    e.tb = CurTime()
    if FX.Loin(ply:GetPos(), CULL) then return end
    FX.Repere(ply, e.F, e.R)
    local p = ply:GetPos() + Vector(0, 0, 50) - e.F * 20
    local n = Vector(0, 0, 0.7) - e.F * 0.7
    n:Normalize()
    NouvelleOnde(p, n, 200, 0.5)
    if e.ok then
        for c = 1, 2 do
            for _ = 1, 5 do
                A.PlumeAuHasard(e.st[c], tmp)
                A.Lacher(tmp.x, tmp.y, tmp.z, math.Rand(-60, 60) - e.F.x * 60, math.Rand(-60, 60) - e.F.y * 60, -math.Rand(60, 120), math.Rand(18, 28), math.Rand(2, 3))
            end
        end
    end
    local C, O = K.CREME, K.OR
    for _ = 1, 14 do
        K.Emettre("trait", p.x + math.Rand(-30, 30), p.y + math.Rand(-30, 30), p.z, math.Rand(-120, 120), math.Rand(-120, 120), -math.Rand(300, 500), 0.3, 26, 6,
            math.random() < 0.5 and C or O, 230, 4)
    end
end

-- ── la retombée ─────────────────────────────────────────────────────────────
local Fleur = {}
Fleur.__index = Fleur
function Fleur:Maj(t) return t - self.t0 < 1.8 end
function Fleur:Dessiner(t)
    if FX.Loin(self.p, CULL) then return end
    A.Fleur(self.p.x, self.p.y, self.p.z + 2, (t - self.t0) / 1.8, self.r, 20, t * 0.2)
end

FX.Recepteurs[FX.OP.K2_RETOMBEE] = function()
    local p = net.ReadVector()
    local rayon = net.ReadFloat()
    if FX.Loin(p, CULL) then return end
    local C, O = K.CREME, K.OR
    local haut = Vector(0, 0, 1)
    NouvelleOnde(p + Vector(0, 0, 4), haut, rayon * 1.4, 0.8)
    NouvelleOnde(p + Vector(0, 0, 4), haut, rayon, 0.7, 0.08)
    FX.Ajouter(setmetatable({ p = p, r = rayon * 0.85, t0 = CurTime() }, Fleur))
    for _ = 1, 60 do
        local a = math.Rand(0, math.pi * 2)
        K.Emettre("trait", p.x, p.y, p.z + 8, math.cos(a) * 700, math.sin(a) * 700, math.Rand(10, 120), 0.4, 34, 8, math.random() < 0.5 and C or O, 255, 3)
    end
    for _ = 1, 24 do
        local a = math.Rand(0, math.pi * 2)
        local s = math.Rand(200, 450)
        A.Lacher(p.x + math.cos(a) * 30, p.y + math.sin(a) * 30, p.z + math.Rand(30, 80), math.cos(a) * s, math.sin(a) * s, math.Rand(80, 220), math.Rand(20, 32), math.Rand(2.2, 3.2))
    end
    K.Emettre("eclat", p.x, p.y, p.z + 20, 0, 0, 0, 0.35, 50, 200, C, 255)
    K.Lumiere(5450, p + Vector(0, 0, 40), 255, 215, 140, 5, 700)
end

