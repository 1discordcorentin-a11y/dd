-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_k5_phenix.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON 5 — PHÉNIX (rendu client).
--
-- Le lanceur devient le phénix : son corps est caché (PrePlayerDraw -> true,
-- inscrit au catalogue cl_ark_dessin_joueur.lua en priorité FORME ; la tête et
-- les pièces attachées sont cachées ici même) et l'oiseau de lumière est dessiné
-- sur sa position interpolée, orienté par sa vitesse, penché dans les virages.
-- On ne passe PAS par SetNoDraw : un joueur EF_NODRAW n'est plus interpolé.
--
-- Actifs : ARK_FxScan sur la NWBool Ark_Komyoton5_Channeling. Événements : une
-- onde sous l'oiseau à chaque battement (K5_ONDE), l'explosion du piqué (K5_PIQUE).

local FX, K, A = ARK_KOMYO_FX, ARK_KOMYO, ARK_KOMYO_PLUMES
local sin, cos, min, exp, sqrt, atan2 = math.sin, math.cos, math.min, math.exp, math.sqrt, math.atan2
local Lisse = function(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local CULL = 6000
local NW_ACTIF = "Ark_Komyoton5_Channeling"
local TAILLE = 1.3
local HAUT = Vector(0, 0, 1)

local actifs = {}       -- [ply] = true (tenu par ARK_FxScan)
local etats = {}        -- [ply] = état du phénix
local tmp, pa, pb = Vector(), Vector(), Vector()

-- ── pièces cachées (accessoires, arme) ──────────────────────────────────────
local caches = {}       -- [ent] = { proprio, noDraw }
local function Cacher(ply)
    for _, ent in ipairs(ply:GetChildren()) do
        if IsValid(ent) and not ent:IsPlayer() and ent ~= ply.ARKHead and not caches[ent] then
            caches[ent] = { proprio = ply, noDraw = ent:GetNoDraw() }
            ent:SetNoDraw(true)
        end
    end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and not caches[w] then
        caches[w] = { proprio = ply, noDraw = w:GetNoDraw() }
        w:SetNoDraw(true)
    end
end
local function Rendre(ply)
    for ent, rec in pairs(caches) do
        if not IsValid(ent) then caches[ent] = nil
        elseif rec.proprio == ply or not IsValid(rec.proprio) or not actifs[rec.proprio] then
            ent:SetNoDraw(rec.noDraw == true)
            caches[ent] = nil
        end
    end
    local h = IsValid(ply) and ply.ARKHead
    if IsValid(h) then h:SetNoDraw(ply:GetNoDraw() or ply:GetNWBool("Ark_HideHead", false)) end
end

local function Ajout(ply)
    if etats[ply] and not etats[ply].fin then return end
    local o = A.NouveauPhenix(TAILLE)
    local e = { o = o, dir = Vector(1, 0, 0), yaw = nil, roulis = 0, t0 = CurTime(), haut = false, tv = -9, depuisCache = 0 }
    FX.Repere(ply, e.dir, tmp)
    etats[ply] = e
    Cacher(ply)
    FX.Activer("k5", true)
    if FX.Loin(ply:GetPos(), CULL) then return end
    -- naissance : éclat, traits, plumes
    local p = ply:WorldSpaceCenter()
    local C, O = K.CREME, K.OR
    K.Emettre("eclat", p.x, p.y, p.z, 0, 0, 0, 0.35, 60, 220, C, 255)
    for _ = 1, 40 do
        local dx, dy, dz = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(0, 1)
        K.Emettre("trait", p.x, p.y, p.z, dx * 600, dy * 600, dz * 600, 0.35, 26, 6, math.random() < 0.5 and C or O, 255, 3)
    end
    for _ = 1, 12 do A.Lacher(p.x, p.y, p.z, math.Rand(-200, 200), math.Rand(-200, 200), math.Rand(50, 250), math.Rand(18, 28), 2.2) end
end

local function Retrait(ply)
    Rendre(ply)
    local e = etats[ply]
    if not e or e.fin then return end
    e.fin = CurTime()
    if e.explose or not IsValid(ply) or FX.Loin(ply:GetPos(), CULL) then return end
    -- il se pose : la lumière se défait en plumes
    local p = ply:WorldSpaceCenter()
    K.Emettre("eclat", p.x, p.y, p.z, 0, 0, 0, 0.35, 40, 140, K.CREME, 255)
    for _ = 1, 24 do A.Lacher(p.x, p.y, p.z + 20, math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(40, 200), math.Rand(18, 28), math.Rand(2, 3)) end
end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool(NW_ACTIF, actifs, Ajout, Retrait)
end

-- ── le corps est caché : seul le phénix se voit ─────────────────────────────
hook.Add("PrePlayerDraw", "Ark_Komyoton5_FormePhenix", function(ply)
    if not actifs[ply] then return end
    if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end
    return true
end)

-- ── mise à jour ─────────────────────────────────────────────────────────────
local function Maj(t, dt)
    local C, O = K.CREME, K.OR
    for ply, e in pairs(etats) do
        if not IsValid(ply) or (e.fin and t - e.fin > 0.45) then
            etats[ply] = nil
        elseif not e.fin and (not ply:Alive() or not ply:GetNWBool(NW_ACTIF, false)) then
            actifs[ply] = nil
            Retrait(ply)
        else
            local o = e.o
            if not e.fin then
                e.depuisCache = e.depuisCache + dt
                if e.depuisCache > 0.5 then e.depuisCache = 0 Cacher(ply) end
            end
            -- orientation : la vitesse, ou le regard quand il fait du surplace
            local vel = ply:GetVelocity()
            local v2 = vel:LengthSqr()
            local vx, vy, vz
            if v2 > 6400 then
                local l = sqrt(v2)
                vx, vy, vz = vel.x / l, vel.y / l, vel.z / l
            else
                FX.Repere(ply, tmp, pa)
                vx, vy, vz = tmp.x, tmp.y, 0
            end
            local k = 1 - exp(-dt * 6)
            local d = e.dir
            d.x, d.y, d.z = d.x + (vx - d.x) * k, d.y + (vy - d.y) * k, d.z + (vz - d.z) * k
            d:Normalize()
            -- roulis : penché dans les virages (vitesse de rotation du cap)
            local yaw = atan2(d.y, d.x)
            if e.yaw and dt > 0 then
                local dy = math.NormalizeAngle(math.deg(yaw - e.yaw))
                e.roulis = e.roulis + (math.Clamp(-dy / dt * 0.006, -0.9, 0.9) - e.roulis) * (1 - exp(-dt * 4))
            end
            e.yaw = yaw
            local pique = vel.z < -1000
            o.freq = pique and 0.5 or (vel.z > 250 and 2.2 or 1.4)
            local ouvBut = pique and 0.55 or 1
            o.ouv = o.ouv + (ouvBut - o.ouv) * (1 - exp(-dt * 5))
            local I = Lisse((t - e.t0) / 0.35) * (e.fin and math.max(0, 1 - (t - e.fin) / 0.4) or 1)
            o.intens = I
            -- onde de lumière sur les ailes à chaque battement
            local haut = cos(o.ph) > 0.95
            if haut and not e.haut then e.tv = t end
            e.haut = haut
            local va = (t - e.tv) / 0.5
            o.vague = (va >= 0 and va < 1.3) and va * 1.3 or -1
            local c = ply:GetPos()
            c.z = c.z + 40
            A.PoserPhenix(o, c.x, c.y, c.z, d.x, d.y, d.z, e.roulis, dt)
            if I > 0.05 and not FX.Loin(c, CULL) then
                for _ = 1, FX.Cadence(e, "sillage", dt, 50) do
                    local r = math.Rand(0, 60)
                    K.Emettre("etoile", c.x - d.x * r + math.Rand(-20, 20), c.y - d.y * r + math.Rand(-20, 20), c.z - d.z * r + math.Rand(-20, 20),
                        0, 0, -20, math.Rand(0.6, 1.1), math.Rand(5, 9), 1, C, 255)
                end
                for cote = 1, 2 do
                    A.BoutAile(o, cote, pb)
                    for _ = 1, FX.Cadence(e, cote, dt, 26) do
                        K.Emettre("trait", pb.x, pb.y, pb.z, -d.x * 300, -d.y * 300, -d.z * 300, 0.3, 30, 6, cote == 1 and C or O, 220, 4)
                    end
                    if math.random() < dt * 2.5 then A.Lacher(pb.x, pb.y, pb.z, -d.x * 80 + math.Rand(-40, 40), -d.y * 80 + math.Rand(-40, 40), math.Rand(-40, 40), math.Rand(18, 26), 2.2) end
                end
                K.Lumiere(5700 + ply:EntIndex(), c, 255, 215, 140, 4 * I, 600)
            end
        end
    end
    if not next(etats) then FX.Activer("k5", false) end
end

local function Dessiner(t)
    for ply, e in pairs(etats) do
        if IsValid(ply) and e.o.intens > 0.01 and not FX.Loin(e.o.p, CULL) then A.DessinerPhenix(e.o) end
    end
end

FX.Persistant("k5", Maj, Dessiner)
FX.K5 = { actifs = actifs, etats = etats, Ajout = Ajout, Retrait = Retrait }

-- ── scènes ponctuelles : ondes, colonne, fleur ──────────────────────────────
local Onde = {}
Onde.__index = Onde
function Onde:Maj(t) return t - self.t0 < self.d end
function Onde:Dessiner(t)
    local a = (t - self.t0) / self.d
    if a < 0 or a >= 1 or FX.Loin(self.p, CULL) then return end
    local C = K.CREME
    K.Anneau(self.p, HAUT, 20 + self.r * (1 - (1 - a) ^ 3), C[1], C[2], C[3], 255 * (1 - a) ^ 1.5, a)
end
local function NouvelleOnde(p, r, d, retard)
    FX.Ajouter(setmetatable({ p = p, r = r, d = d, t0 = CurTime() + (retard or 0) }, Onde))
end

-- rayon de lumière entre l'oiseau et le sol, le temps d'un battement
local Rayon = {}
Rayon.__index = Rayon
function Rayon:Maj(t) return t - self.t0 < 0.45 and IsValid(self.ply) end
function Rayon:Dessiner(t)
    local e = etats[self.ply]
    if not e or FX.Loin(self.sol, CULL) then return end
    local a = (t - self.t0) / 0.45
    local al = (1 - a) ^ 1.5
    local C = K.CREME
    K.Faisceau(e.o.p, self.sol, 70 * al, "plasma", C[1], C[2], C[3], 120 * al, 2, 0, 4, 7)
    K.Faisceau(e.o.p, self.sol, 16 * al, "rayon", 255, 255, 255, 200 * al, 3, 0, 4, 8)
end

FX.Recepteurs[FX.OP.K5_ONDE] = function()
    local ply = net.ReadEntity()
    local sol = net.ReadVector()
    local rayon = net.ReadFloat()
    if FX.Loin(sol, CULL) then return end
    sol.z = sol.z + 4
    NouvelleOnde(sol, rayon, 0.8)
    NouvelleOnde(Vector(sol), rayon * 0.7, 0.7, 0.08)
    if IsValid(ply) then FX.Ajouter(setmetatable({ ply = ply, sol = sol, t0 = CurTime() }, Rayon)) end
    local C, Pa = K.CREME, K.PALE
    for _ = 1, 22 do
        local a, r = math.Rand(0, math.pi * 2), rayon * sqrt(math.random())
        K.Emettre("etoile", sol.x + cos(a) * r, sol.y + sin(a) * r, sol.z + math.Rand(0, 30), 0, 0, math.Rand(40, 120), 0.8, 7, 2, math.random() < 0.5 and C or Pa, 255)
    end
end

local Pique = {}
Pique.__index = Pique
function Pique:Maj(t) return t - self.t0 < 1.8 end
function Pique:Dessiner(t)
    local p = self.p
    if FX.Loin(p, CULL) then return end
    local a = (t - self.t0) / 1.8
    A.Fleur(p.x, p.y, p.z + 2, a, self.r * 0.66, 22, t * 0.15)
    local b = (t - self.t0) / 1.4
    if b < 1 then
        local al = (1 - b) ^ 1.6
        local C, O = K.CREME, K.OR
        pa:Set(p) pa.z = pa.z + 900 * Lisse(b / 0.2)
        K.Faisceau(p, pa, 160 * al, "plasma", C[1], C[2], C[3], 200 * al, 2, 0, 6, 3)
        K.Faisceau(p, pa, 50 * al, "rayon", 255, 255, 255, 255 * al, 3, 0, 6, 4)
        pb:Set(p) pb.z = pb.z + 40
        K.Lueur(pb, 300 * al, O[1], O[2], O[3], 200 * al)
        K.Lumiere(5790, pb, 255, 215, 140, 8 * al, 1300)
    end
end

FX.Recepteurs[FX.OP.K5_PIQUE] = function()
    local lanceur = net.ReadEntity()
    local p = net.ReadVector()
    local rayon = net.ReadFloat()
    -- l'oiseau qui vient d'exploser ne se défait pas en plumes en plus
    local e = IsValid(lanceur) and etats[lanceur]
    if e then
        e.explose = true
        if not e.fin then e.fin = CurTime() - 0.3 end
    end
    if FX.Loin(p, CULL) then return end
    local C, O = K.CREME, K.OR
    NouvelleOnde(p + HAUT * 4, rayon * 1.5, 1.0)
    NouvelleOnde(p + HAUT * 4, rayon, 0.9, 0.08)
    FX.Ajouter(setmetatable({ p = p, r = rayon, t0 = CurTime() }, Pique))
    for _ = 1, 80 do
        local dx, dy, dz = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(0.1, 1)
        local s = math.Rand(200, 650)
        A.Lacher(p.x + dx * 20, p.y + dy * 20, p.z + 40 + dz * 20, dx * s, dy * s, dz * s, math.Rand(20, 38), math.Rand(2.2, 3.6))
    end
    for _ = 1, 80 do
        local a = math.Rand(0, math.pi * 2)
        local v = math.Rand(700, 1400)
        K.Emettre("trait", p.x, p.y, p.z + 20, cos(a) * v, sin(a) * v, math.Rand(40, 500), math.Rand(0.3, 0.55), math.Rand(40, 70), 10,
            math.random() < 0.5 and C or O, 255, 2.6, 0)
    end
    for _ = 1, 3 do K.Emettre("eclat", p.x + math.Rand(-30, 30), p.y + math.Rand(-30, 30), p.z + math.Rand(20, 60), 0, 0, 0, 0.35, 60, 220, C, 255) end
end

