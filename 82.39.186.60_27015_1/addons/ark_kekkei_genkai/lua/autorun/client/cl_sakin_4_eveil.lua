-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_4_eveil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : L'EVEIL DE L'OR (client). Pendant les mudras, la jarre s'ouvre, une couche de sable
-- s'etale sous le lanceur et deux rubans montent en spirale autour de lui. Commun au kit.

if SERVER then return end

local OR = SAKIN_OR
local Lisse, Sortie, Acc = OR.Lisse, OR.Sortie, OR.Acc
local Grille, Rendre = OR.Grille, OR.Rendre
local GrainMat, Paillette, Bouffee = OR.GrainMat, OR.Paillette, OR.BouffeeDoree
local CurTime, IsValid, EyePos, pairs, next = CurTime, IsValid, EyePos, pairs, next
local sin, cos, Rand = math.sin, math.cos, math.Rand
local TAU = math.pi * 2

local NI, NJ = 22, 5
local RAYON = 125                    -- couche de sable sous le lanceur (u)
local FIN = 0.7                      -- retombee (s)
local HAUT, E1, E2 = Vector(0, 0, 1), Vector(1, 0, 0), Vector(0, 1, 0)
local pT, vT, V0 = Vector(), Vector(), Vector()
local OPT = { matiere = OR.M.orVif, contour = 0.8, lisere = 0.6, contraste = 1.8, defil = 0, t = 0 }
local EVEILS = {}                    -- [lanceur] = eveil en cours

local function Fermer(ply, e)
    EVEILS[ply] = nil
    OR.LacherJarre(e)
    OR.RendreNappe(e.nappe)
    Rendre(e.g1) Rendre(e.g2)
    if e.em then e.em:Finish() end
end

local function Maj(ply, e, now, dt, ex, ey, ez)
    if not IsValid(ply) or not ply:Alive() then return false end
    local t = now - e.t0
    if not e.fin and t >= e.duree + 0.1 then e.fin = now end
    local reste = e.fin and 1 - Lisse((now - e.fin) / FIN) or 1
    if reste <= 0 then return false end
    local p = ply:GetPos()
    local dx, dy, dz = p.x - ex, p.y - ey, p.z - ez
    e.d2 = dx * dx + dy * dy + dz * dz
    e.vu = e.d2 < OR.DIST_MAX2 and not ply:IsDormant()
    if not e.vu then return true end
    local k = math.min(1, t / e.duree)
    if IsValid(e.jarre) then SAKIN_JARRE.Intensite(e.jarre, (0.2 + 0.6 * k) * reste) end
    OR.MajNappe(e.nappe, RAYON * Sortie(t / (e.duree * 0.9)), reste)
    -- deux rubans opposes qui montent et se resserrent
    e.reste, e.k = reste, k
    local pousse = Lisse(t / (e.duree * 0.45)) * reste
    e.rub, e.pousse = pousse > 0.12, pousse
    if e.rub then
        local rad, z = 62 - 22 * k, p.z + 8 + 26 * k
        local arc, a0 = TAU * (0.25 + 0.5 * k), t * (3.2 + 2.6 * k)
        OR.Ruban(e.g1, NI, NJ, p.x, p.y, z, HAUT, E1, E2, rad, arc, a0, 5 * pousse, 2 * pousse, t, 22 + 26 * k)
        OR.Ruban(e.g2, NI, NJ, p.x, p.y, z - 6, HAUT, E1, E2, rad + 8, arc, a0 + math.pi, 4.2 * pousse, 1.8 * pousse, t, 14 + 22 * k)
    end
    if e.fin then return true end
    local dens = (e.d2 < OR.DIST_DET2 and 1 or 0.4) * (0.35 + 0.65 * k)
    OR.SolPoussiere(p.z)
    for _ = 1, Acc(e, "b", 15 * dens, dt) do
        local a, r = Rand(0, TAU), Rand(45, 95)
        local ca, sa = cos(a), sin(a)
        Bouffee(p.x + ca * r, p.y + sa * r, p.z + Rand(6, 16), -sa * 110 - ca * 30, ca * 110 - sa * 30, Rand(8, 34),
            Rand(0.7, 1.2), Rand(12, 20), Rand(34, 60), Rand(0.8, 1), Rand(110, 160), 1.8, 8)
    end
    for _ = 1, Acc(e, "g", 95 * dens, dt) do
        local a, r = Rand(0, TAU), Rand(25, 80)
        pT:SetUnpacked(p.x + cos(a) * r, p.y + sin(a) * r, p.z + Rand(2, 8))
        vT:SetUnpacked(-sin(a) * 90, cos(a) * 90, Rand(70, 200))
        GrainMat(e.em, pT, vT, Rand(0.5, 1), Rand(1.4, 3), Rand(0.4, 0.9))
    end
    for _ = 1, Acc(e, "p", 9 * dens, dt) do
        local a, r = Rand(0, TAU), Rand(30, 70)
        pT:SetUnpacked(p.x + cos(a) * r, p.y + sin(a) * r, p.z + Rand(8, 70))
        Paillette(e.em, pT, V0, Rand(0.2, 0.45), Rand(7, 13))
    end
    return true
end

OR.Module("eveil", {
    maj = function(now, dt, ex, ey, ez)
        for ply, e in pairs(EVEILS) do
            if not Maj(ply, e, now, dt, ex, ey, ez) then Fermer(ply, e) end
        end
        return next(EVEILS) ~= nil
    end,
    opaque = function(now)
        for _, e in pairs(EVEILS) do
            if e.vu then
                local det = OR.Detail(e.d2)
                OR.DessinerNappe(e.nappe, det)
                if e.rub then
                    -- le contour s'affine avec le ruban : sinon il finit en fil noir
                    OPT.t, OPT.contour = CurTime(), 0.8 * e.pousse * e.pousse
                    OR.Dessiner(e.g1, OPT, det)
                    OR.Dessiner(e.g2, OPT, det)
                end
            end
        end
    end,
})

net.Receive("Ark_Sakin_Eveil", function()
    local ply, duree = net.ReadEntity(), net.ReadFloat()
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local e = EVEILS[ply]
    if duree <= 0 then
        if e and not e.fin then e.fin = CurTime() end
        return
    end
    local pos = ply:GetPos()
    if pos:DistToSqr(EyePos()) > OR.DIST_MAX2 then return end
    if e then Fermer(ply, e) end
    e = { lanc = ply, t0 = CurTime(), duree = duree, acc = {}, d2 = 0, vu = true,
        nappe = OR.NappeDoree(pos, RAYON), g1 = Grille(NI, NJ), g2 = Grille(NI, NJ), em = ParticleEmitter(pos, false) }
    EVEILS[ply] = e
    OR.PrendreJarre(e)
    OR.Son("eveil", pos)
    OR.Reveiller()
end)

