-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_k1_plume.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON 1 — PLUME MESSAGÈRE (rendu client).
--
-- La plume-fléchette elle-même est l'entité ent_komyoton_projectile (cl_init).
-- Ici : la plume qui se plante (K1_IMPACT), la marque de lumière sur l'ennemi
-- (plume plantée qui brûle ; silhouette dorée à travers les murs pour le lanceur
-- et son escouade), le bouclier des plumes gardiennes (anneaux + plume sur
-- l'épaule), sa brisure, et l'éclatement de la marque.
-- États tenus en tables locales avec leur fin : rien ne survit à sa durée.

local FX, K, A = ARK_KOMYO_FX, ARK_KOMYO, ARK_KOMYO_PLUMES
local sin, cos, min, sqrt = math.sin, math.cos, math.min, math.sqrt
local CULL = 3500
local CULL_REVELE = 6000
local LP = 72

local marques = {}      -- [ent] = { fin, revele, t0 }
local gardes = {}       -- [ent] = { fin, t0 }
local pa, pb, n0 = Vector(), Vector(), Vector()
local F, R = Vector(), Vector()

local mHalo = CreateMaterial("ArkKomyoMarqueHalo", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = "1" })

local function MajActif() FX.Activer("k1", next(marques) ~= nil or next(gardes) ~= nil) end
-- un joueur invisible ne porte aucune marque ni bouclier visible (il réapparaît s'il redevient visible)
local function Cache(ent) return ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(ent) end

-- poitrine d'un joueur (os Spine4, sinon centre) écrite dans out
local function Poitrine(ply, out)
    if not FX.Os(ply, "ValveBiped.Bip01_Spine4", out) then
        local c = ply:WorldSpaceCenter()
        out.x, out.y, out.z = c.x, c.y, c.z + 10
    end
    return out
end

-- plume face à la caméra : base, axe d unitaire
local function PlumeVue(bx, by, bz, dx, dy, dz, L, chaud, f)
    local e = K.Oeil()
    local ex, ey, ez = bx - e.x, by - e.y, bz - e.z
    local wx, wy, wz = dy * ez - dz * ey, dz * ex - dx * ez, dx * ey - dy * ex
    local l = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
    A.Plume(1, bx, by, bz, dx, dy, dz, wx / l, wy / l, wz / l, L, L * 0.42, chaud, f)
end

-- ── mise à jour : brûlure de la marque, expirations ─────────────────────────
local function Maj(t, dt)
    local C, O = K.CREME, K.OR
    for ent, m in pairs(marques) do
        if not IsValid(ent) or t > m.fin or (ent:IsPlayer() and not ent:Alive()) then
            marques[ent] = nil
        elseif not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) then
            Poitrine(ent, pa)
            for _ = 1, FX.Cadence(m, "brule", dt, 22) do
                K.Emettre("trait", pa.x + math.Rand(-14, 14), pa.y + math.Rand(-14, 14), pa.z + math.Rand(-40, 16), 0, 0, math.Rand(100, 200),
                    0.4, 14, 4, math.random() < 0.5 and C or O, 230)
            end
        end
    end
    for ent, g in pairs(gardes) do
        if not IsValid(ent) or t > g.fin or (ent:IsPlayer() and not ent:Alive()) then
            gardes[ent] = nil
        elseif not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) then
            local c = ent:WorldSpaceCenter()
            for _ = 1, FX.Cadence(g, "monte", dt, 8) do
                local a = math.Rand(0, math.pi * 2)
                K.Emettre("etoile", c.x + cos(a) * 30, c.y + sin(a) * 30, c.z + math.Rand(-30, 20), 0, 0, math.Rand(30, 70), 0.8, 6, 1, K.PALE, 230)
            end
        end
    end
    MajActif()
end

-- ── dessin ──────────────────────────────────────────────────────────────────
local function Dessiner(t)
    local C, O = K.CREME, K.OR
    local lp = LocalPlayer()
    -- silhouettes révélées (à travers les murs)
    for ent, m in pairs(marques) do
        if m.revele and IsValid(ent) and ent ~= lp and not Cache(ent) and not ent:IsDormant() and not FX.Loin(ent:GetPos(), CULL_REVELE) then
            local k = min(1, (t - m.t0) / 0.25) * min(1, (m.fin - t) / 0.4)
            local pul = (0.45 + 0.2 * sin(t * 8)) * k
            cam.IgnoreZ(true)
            render.SuppressEngineLighting(true)
            render.MaterialOverride(mHalo)
            render.SetColorModulation(pul, pul * 0.75, pul * 0.35)
            ent:DrawModel()
            local tete = ent.ARKHead
            if IsValid(tete) and not tete:GetNoDraw() then tete:DrawModel() end
            render.SetColorModulation(1, 1, 1)
            render.MaterialOverride()
            render.SuppressEngineLighting(false)
            cam.IgnoreZ(false)
        end
    end
    -- plumes plantées (marque) et plumes posées sur l'épaule (gardiennes)
    A.Debut()
    for ent, m in pairs(marques) do
        if IsValid(ent) and not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) then
            FX.Repere(ent, F, R)
            Poitrine(ent, pa)
            local k = min(1, (m.fin - t) / 0.3)
            local pul = 0.75 + 0.25 * sin(t * 10)
            -- plantée dans le dos, inclinée vers le haut et l'extérieur
            local dx, dy, dz = -F.x * 0.55 + R.x * 0.35, -F.y * 0.55 + R.y * 0.35, 0.76
            PlumeVue(pa.x - F.x * 4, pa.y - F.y * 4, pa.z - 6, dx, dy, dz, LP * 0.8, 0.85, k * pul)
        end
    end
    for ent, g in pairs(gardes) do
        if IsValid(ent) and not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) and not (ent == lp and not ent:ShouldDrawLocalPlayer()) then
            FX.Repere(ent, F, R)
            Poitrine(ent, pa)
            local k = min(1, (t - g.t0) / 0.3) * min(1, (g.fin - t) / 0.4)
            local dx, dy, dz = -F.x * 0.3 + R.x * 0.25, -F.y * 0.3 + R.y * 0.25, 0.92
            PlumeVue(pa.x + R.x * 9, pa.y + R.y * 9, pa.z + 4, dx, dy, dz, LP * 0.55, 0.5, k)
        end
    end
    A.Fin()
    for ent, m in pairs(marques) do
        if IsValid(ent) and not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) then
            Poitrine(ent, pa)
            K.Lueur(pa, 50, O[1], O[2], O[3], 120 * min(1, (m.fin - t) / 0.3))
        end
    end
    -- bouclier : trois anneaux qui tournent autour de l'allié
    for ent, g in pairs(gardes) do
        if IsValid(ent) and not Cache(ent) and not FX.Loin(ent:GetPos(), CULL) and not (ent == lp and not ent:ShouldDrawLocalPlayer()) then
            local c = ent:WorldSpaceCenter()
            local k = min(1, (t - g.t0) / 0.3) * min(1, (g.fin - t) / 0.4)
            for i = 1, 3 do
                local a = i * 1.05 + t
                n0.x, n0.y, n0.z = cos(a), sin(a), 0.6
                n0:Normalize()
                K.Anneau(c, n0, 44, C[1], C[2], C[3], 120 * k, t * (1 + i * 0.3))
            end
            K.Lueur(c, 80, O[1], O[2], O[3], 70 * k)
        end
    end
end

FX.Persistant("k1", Maj, Dessiner)

-- ── la plume se plante (décor, ennemi, allié) ───────────────────────────────
local Impact = {}
Impact.__index = Impact
function Impact:Maj(t) return t - self.t0 < 0.55 end
function Impact:Dessiner(t)
    if FX.Loin(self.p, CULL) then return end
    local a = (t - self.t0) / 0.5
    if a >= 1 then return end
    local al = (1 - a) ^ 1.4
    local C, O = K.CREME, K.OR
    local p, d = self.p, self.d
    if self.genre ~= 2 then
        A.Debut()
        PlumeVue(p.x - d.x * LP * 0.65, p.y - d.y * LP * 0.65, p.z - d.z * LP * 0.65, d.x, d.y, d.z, LP, 0.7, al)
        A.Fin()
        K.Anneau(p, d, 16 + 90 * (1 - (1 - min(1, a * 1.4)) ^ 2), C[1], C[2], C[3], 255 * al, a)
    end
    K.Lueur(p, 100 * al, O[1], O[2], O[3], 200 * al)
end

FX.Recepteurs[FX.OP.K1_IMPACT] = function()
    local p = net.ReadVector()
    local d = net.ReadNormal()
    local genre = net.ReadUInt(2)
    if FX.Loin(p, CULL) then return end
    local C, O, Pa = K.CREME, K.OR, K.PALE
    if genre == 2 then
        for _ = 1, 16 do K.Emettre("etoile", p.x + math.Rand(-16, 16), p.y + math.Rand(-16, 16), p.z + math.Rand(-30, 20), 0, 0, math.Rand(50, 110), 0.9, 7, 2, Pa, 255) end
        for _ = 1, 6 do K.Emettre("trait", p.x + math.Rand(-12, 12), p.y + math.Rand(-12, 12), p.z - 30, 0, 0, math.Rand(150, 250), 0.45, 18, 8, C, 230) end
    else
        K.Emettre("eclat", p.x, p.y, p.z, 0, 0, 0, 0.22, 24, 80, C, 255)
        for _ = 1, genre == 1 and 18 or 8 do
            local rx, ry, rz = d.x + math.Rand(-0.9, 0.9), d.y + math.Rand(-0.9, 0.9), d.z + math.Rand(-0.9, 0.9)
            local sp = math.Rand(300, 650)
            K.Emettre("trait", p.x, p.y, p.z, rx * sp, ry * sp, rz * sp + 60, math.Rand(0.15, 0.3), math.Rand(16, 28), 6,
                math.random() < 0.5 and C or O, 255, 4)
        end
        if genre == 1 then
            for _ = 1, 3 do A.Lacher(p.x, p.y, p.z, math.Rand(-120, 120), math.Rand(-120, 120), math.Rand(40, 160), math.Rand(14, 22), 1.8) end
        end
    end
    FX.Ajouter(setmetatable({ t0 = CurTime(), p = p, d = d, genre = genre }, Impact))
end

-- ── marque posée ────────────────────────────────────────────────────────────
FX.Recepteurs[FX.OP.K1_MARQUE] = function()
    local ent = net.ReadEntity()
    local duree = net.ReadFloat()
    local revele = net.ReadBool()
    if not IsValid(ent) then return end
    local t = CurTime()
    marques[ent] = { fin = t + math.Clamp(duree, 0.5, 30), revele = revele, t0 = t }
    MajActif()
end

-- ── bouclier posé / brisé ───────────────────────────────────────────────────
FX.Recepteurs[FX.OP.K1_GARDE] = function()
    local ent = net.ReadEntity()
    local duree = net.ReadFloat()
    if not IsValid(ent) then return end
    local t = CurTime()
    local g = gardes[ent]
    if g then g.fin = t + math.Clamp(duree, 0.5, 30) else gardes[ent] = { fin = t + math.Clamp(duree, 0.5, 30), t0 = t } end
    MajActif()
    if FX.Loin(ent:GetPos(), CULL) then return end
    local c = ent:WorldSpaceCenter()
    local C = K.CREME
    for _ = 1, 20 do K.Emettre("etoile", c.x + math.Rand(-16, 16), c.y + math.Rand(-16, 16), c.z + math.Rand(-30, 30), 0, 0, math.Rand(50, 110), 0.9, 7, 2, K.PALE, 255) end
    for _ = 1, 8 do K.Emettre("trait", c.x + math.Rand(-12, 12), c.y + math.Rand(-12, 12), c.z - 30, 0, 0, math.Rand(150, 250), 0.45, 18, 8, C, 230) end
end

FX.Recepteurs[FX.OP.K1_BRISE] = function()
    local ent = net.ReadEntity()
    local p = net.ReadVector()
    if IsValid(ent) then gardes[ent] = nil end
    MajActif()
    if FX.Loin(p, CULL) then return end
    local C, O = K.CREME, K.OR
    K.Emettre("eclat", p.x, p.y, p.z, 0, 0, 0, 0.25, 30, 110, C, 255)
    for _ = 1, 22 do
        local a, b = math.Rand(0, math.pi * 2), math.Rand(-0.6, 0.8)
        local sp = math.Rand(250, 520)
        K.Emettre("trait", p.x, p.y, p.z, cos(a) * sp, sin(a) * sp, b * sp, math.Rand(0.18, 0.32), math.Rand(14, 24), 5, math.random() < 0.5 and C or O, 255, 4)
    end
    for _ = 1, 4 do A.Lacher(p.x, p.y, p.z + 10, math.Rand(-140, 140), math.Rand(-140, 140), math.Rand(60, 180), math.Rand(14, 20), 1.6) end
end

-- ── la marque éclate ────────────────────────────────────────────────────────
local Eclat = {}
Eclat.__index = Eclat
function Eclat:Maj(t) return t - self.t0 < 0.55 end
function Eclat:Dessiner(t)
    if FX.Loin(self.p, CULL) then return end
    local a = (t - self.t0) / 0.5
    if a >= 1 then return end
    local C = K.CREME
    local p = self.p
    K.Lueur(p, 60 + 220 * a, 255, 255, 255, 255 * (1 - a) ^ 2, "etoile", 0.4)
    local e = K.Oeil()
    n0.x, n0.y, n0.z = e.x - p.x, e.y - p.y, e.z - p.z
    n0:Normalize()
    K.Anneau(p, n0, 20 + 160 * a, C[1], C[2], C[3], 255 * (1 - a) ^ 1.5, a)
end

FX.Recepteurs[FX.OP.K1_ECLAT] = function()
    local ent = net.ReadEntity()
    local p = net.ReadVector()
    if IsValid(ent) then marques[ent] = nil end
    MajActif()
    if FX.Loin(p, CULL) then return end
    local C, O = K.CREME, K.OR
    for _ = 1, 24 do
        local dx, dy, dz = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1)
        local sp = math.Rand(150, 400)
        A.Lacher(p.x + dx * 10, p.y + dy * 10, p.z + dz * 10, dx * sp, dy * sp, dz * sp + 100, math.Rand(16, 26), 2.0)
    end
    for _ = 1, 36 do
        local dx, dy, dz = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1)
        K.Emettre("trait", p.x, p.y, p.z, dx * 600, dy * 600, dz * 600, 0.3, 30, 8, math.random() < 0.5 and C or O, 255, 3)
    end
    K.Lumiere(5300, p, 255, 215, 140, 4, 420)
    FX.Ajouter(setmetatable({ t0 = CurTime(), p = p }, Eclat))
end

-- accès pour les bancs de rendu (labo)
FX.K1 = { marques = marques, gardes = gardes }

