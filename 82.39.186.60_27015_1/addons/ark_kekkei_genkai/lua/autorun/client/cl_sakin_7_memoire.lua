-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_7_memoire.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, passif : Memoire du Sable (rendu, chez le porteur seulement).
--
--   Une onde d'or court au sol ; des silhouettes sortent du sable, refont leur chemin et y rentrent.
--   Une seule forme pour tous : un voyageur au manteau et a la capuche.

if not CLIENT then return end

local OR = SAKIN_OR
if not OR or not SAKIN_PHALANGE or not SAKIN_PHALANGE.Formes then return end
local O, F = SAKIN_PYRAMIDE.Outils, SAKIN_PHALANGE.Formes
local M = OR.M
local Lisse, Sortie, Acc, GrainMat, Bouffee, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.GrainMat, OR.Bouffee, OR.Une
local sin, cos, floor, min, max, abs = math.sin, math.cos, math.floor, math.min, math.max, math.abs
local Rand = math.Rand
local TAU = math.pi * 2
local ME = SAKIN.MEMOIRE
local ALLURE, HAUT = 170, 74                -- vitesse de la marche rejouee (u/s), taille de la silhouette
SAKIN_MEMOIRE = SAKIN_MEMOIRE or {}

local MAILLES
local FORME = OR.Forme("memoire", function()
    local m = {}
    m.corps = O.Morceau(function()
        -- manteau a plis, epaules, capuche, visage dans l'ombre
        O.Drap(16, 26, function(u, w)
            local a = w * TAU
            local r = (17 - 5 * u ^ 1.4) * (1 + 0.07 * sin(a * 9) * (1 - u))
            if u > 0.86 then r = r * (1 - ((u - 0.86) / 0.14) ^ 2 * 0.62) end
            return cos(a) * r * 0.82 - 1.5 * (1 - u), sin(a) * r * 1.05, 12 + 47 * u
        end, 1, 0, 1)
        F.Tour(0.6, 0, 0, { { 6.4, 54 }, { 7.2, 57 }, { 7.1, 62 }, { 6.3, 67 }, { 4, 71 }, { 0.4, HAUT } }, 18, 1.08, 1.05, 0.95)
        F.Membre(6.4, 0, 59, 6.6, 0, 67, 3.6, 3.6, 0.2, 10)
    end)
    m.jambe = O.Morceau(function() F.Membre(0, 0, 2, 0, 0, -22, 3.8, 2.6, 0.9, 8) F.Membre(-2, 0, -22.6, 6, 0, -23, 2.4, 2, 1, 8) end)
    MAILLES = m
end)
local function Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end
SAKIN_MEMOIRE.Mailles = Mailles

local LEC = nil                             -- la lecture en cours
local pT, vT, HAUTZ, COL = Vector(), Vector(), Vector(0, 0, 1), Color(255, 200, 110, 255)
local MAT, ANG = Matrix(), Angle()

local function Fermer()
    if not LEC then return end
    OR.RendreNappe(LEC.nappe)
    if LEC.em then LEC.em:Finish() end
    LEC = nil
end

--- `chemins` : { age = 0..3, Vector, Vector, ... }, du plus recent au plus ancien.
function SAKIN_MEMOIRE.Lire(pos, chemins)
    Fermer()
    local now = CurTime()
    LEC = { t0 = now, pos = Vector(pos), x = pos.x, y = pos.y, z = pos.z, l = {}, acc = {}, faits = {}, nappe = OR.NappeDoree(pos, 190, 16, 4), em = ParticleEmitter(pos, false), fin = now + 2.6 }
    for i, c in ipairs(chemins) do
        local s = { p = c, d = { 0 }, age = c.age, t0 = now + 0.55 + 0.22 * (i - 1), acc = {}, k = 0, yaw = 0 }
        for k = 2, #c do s.d[k] = s.d[k - 1] + c[k]:Distance(c[k - 1]) end
        s.long = s.d[#c]
        s.marche = math.Clamp(s.long / ALLURE, 1.4, 7)
        s.fin = s.t0 + 0.6 + s.marche + 0.9
        s.pas = 1
        LEC.fin = max(LEC.fin, s.fin + 0.8)
        LEC.l[i] = s
    end
    OR.Son("memoire_lit", pos)
    OR.Reveiller()
end

net.Receive("Ark_Sakin_Memoire", function()
    local o, l = net.ReadVector(), {}
    for i = 1, net.ReadUInt(4) do
        local c = { age = net.ReadUInt(2) }
        for k = 1, net.ReadUInt(7) do c[k] = Vector(o.x + net.ReadInt(9) * 8, o.y + net.ReadInt(9) * 8, o.z + net.ReadInt(9) * 4) end
        l[i] = c
    end
    SAKIN_MEMOIRE.Lire(o, l)
end)

local function Suivre(s, now, dt)
    local t = now - s.t0
    s.vu = t > 0 and now < s.fin
    if not s.vu then return end
    local d = s.long * math.Clamp((t - 0.6) / s.marche, 0, 1)
    while s.pas < #s.p - 1 and s.d[s.pas + 1] < d do s.pas = s.pas + 1 end
    local a, b = s.p[s.pas], s.p[s.pas + 1]
    local w = (d - s.d[s.pas]) / max(1, s.d[s.pas + 1] - s.d[s.pas])
    s.dd, s.x, s.y, s.z = d, a.x + (b.x - a.x) * w, a.y + (b.y - a.y) * w, a.z + (b.z - a.z) * w
    local but = math.deg(math.atan2(b.y - a.y, b.x - a.x))
    s.yaw = t < 0.1 and but or s.yaw + math.AngleDifference(but, s.yaw) * min(1, dt * 7)
    s.k = Sortie(t / 0.6) * (1 - Lisse((now - s.fin + 0.9) / 0.9))
    for _ = 1, Acc(s, "g", 34, dt) do
        local q, r = Rand(0, TAU), Rand(3, 12)
        pT:SetUnpacked(s.x + cos(q) * r, s.y + sin(q) * r, s.z + Rand(4, 66) * s.k)
        vT:SetUnpacked(Rand(-16, 16), Rand(-16, 16), Rand(-26, 14))
        GrainMat(LEC.em, pT, vT, Rand(0.6, 1.2), Rand(1, 2.4), Rand(0.35, 0.95))
    end
    if s.k < 0.95 then
        for _ = 1, Acc(s, "b", 9, dt) do
            local q = Rand(0, TAU)
            Bouffee(s.x + cos(q) * 10, s.y + sin(q) * 10, s.z + 6, cos(q) * 34, sin(q) * 34, Rand(6, 24), Rand(0.7, 1.2), Rand(12, 20), Rand(34, 60), 1.05, Rand(90, 130), 1.4, 4)
        end
    end
end

local function DessinerUn(s, cle, m)
    MAT:Identity()
    pT:SetUnpacked(s.x, s.y, s.z - (1 - s.k) * (HAUT + 4) + 1.2 * abs(sin(s.dd / 26)))
    MAT:Translate(pT)
    ANG:SetUnpacked(4, s.yaw, 0)
    MAT:Rotate(ANG)
    render.PushCustomClipPlane(HAUTZ, s.z - 1)
    cam.PushModelMatrix(MAT) m.corps[cle]:Draw() cam.PopModelMatrix()
    for c = -1, 1, 2 do
        MAT:Identity()
        pT:SetUnpacked(s.x, s.y, s.z - (1 - s.k) * (HAUT + 4))
        MAT:Translate(pT)
        ANG:SetUnpacked(0, s.yaw, 0)
        MAT:Rotate(ANG)
        pT:SetUnpacked(0, c * 4.6, 25)
        MAT:Translate(pT)
        ANG:SetUnpacked(c * 30 * sin(s.dd / 26), 0, 0)
        MAT:Rotate(ANG)
        cam.PushModelMatrix(MAT) m.jambe[cle]:Draw() cam.PopModelMatrix()
    end
    render.PopCustomClipPlane()
end

OR.Module("memoire", {
    maj = function(now, dt)
        if not LEC then return false end
        if now > LEC.fin then Fermer() return false end
        local t = now - LEC.t0
        OR.SolPoussiere(LEC.z)
        OR.MajNappe(LEC.nappe, 190 * Sortie(t / 0.7), 1 - Lisse((now - LEC.fin + 1.2) / 1.2))
        if #LEC.l > 0 and t > 0.5 and Une(LEC, "s1") then OR.Son("memoire_trouve", LEC.pos) end
        for i = 1, #LEC.l do Suivre(LEC.l[i], now, dt) end
        return true
    end,
    opaque = function()
        if not LEC then return end
        OR.DessinerNappe(LEC.nappe)
        if #LEC.l == 0 then return end
        local m = Mailles()
        local avant = render.EnableClipping(true)
        for n = 1, 2 do
            local cle = n == 1 and "rampe" or "grain"
            if M[cle] then
                render.SetMaterial(M[cle])
                for i = 1, #LEC.l do if LEC.l[i].vu then DessinerUn(LEC.l[i], cle, m) end end
            end
        end
        render.EnableClipping(avant)
    end,
    translucide = function(now)
        if not LEC then return end
        render.SetMaterial(OR.matLueur)
        -- l'onde qui part de la main
        local q = (now - LEC.t0) / 1.3
        if q < 1 then
            local r, a = ME.rayon * Sortie(q), 210 * (1 - q)
            render.StartBeam(49)
            for i = 0, 48 do
                local th = i / 48 * TAU
                pT:SetUnpacked(LEC.x + cos(th) * r, LEC.y + sin(th) * r, LEC.z + 8)
                COL:SetUnpacked(255, 190, 90, a)
                render.AddBeam(pT, 16, 0.5, COL)
            end
            render.EndBeam()
        end
        -- les pas deja faits brillent ; un passage ancien brille moins
        for i = 1, #LEC.l do
            local s = LEC.l[i]
            if s.vu and s.pas >= 1 and s.dd > 4 then
                local a = (230 - 45 * s.age) * s.k
                render.StartBeam(s.pas + 1)
                for k = 1, s.pas do
                    pT:SetUnpacked(s.p[k].x, s.p[k].y, s.p[k].z + 4)
                    COL:SetUnpacked(255, 185, 85, a * min(1, k / s.pas + 0.25))
                    render.AddBeam(pT, 9, 0.5, COL)
                end
                pT:SetUnpacked(s.x, s.y, s.z + 4)
                COL:SetUnpacked(255, 205, 120, a)
                render.AddBeam(pT, 9, 0.5, COL)
                render.EndBeam()
            end
        end
    end,
})

