-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_8_main.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, rang E : Main du Desert (rendu).
--
--   Annonce : le sol s'ensable et se souleve sous la cible.
--   Montee  : cinq doigts crevent le sable. Allie : la paume le porte. Ennemi : ils l'entourent.
--   Apogee  : le lanceur voit le vol d'avance, anneau par anneau ; la main arme et lance. Ou elle se ferme.
--   Retombee: elle s'egrene des doigts au poignet.

if not CLIENT then return end

local OR = SAKIN_OR
if not OR or not SAKIN_PHALANGE or not SAKIN_PHALANGE.Formes then return end
local O, F = SAKIN_PYRAMIDE.Outils, SAKIN_PHALANGE.Formes
local M = OR.M
local Lisse, Sortie, Acc, GrainMat, Motte, Bouffee, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.GrainMat, OR.Motte, OR.BouffeeDoree, OR.Une
local sin, cos, floor, min, max, abs = math.sin, math.cos, math.floor, math.min, math.max, math.abs
local Rand = math.Rand
local TAU = math.pi * 2
local MA = SAKIN.MAIN
local TOUT = 150                            -- hauteur des doigts dresses au-dessus de la paume
SAKIN_MAIN = SAKIN_MAIN or {}               -- SAKIN_MAIN.Essai = true : au banc, montre aussi le vol d'un autre lanceur

-- ════════════════════════════════════════════════════════════════════════
--  LA MAIN : paume a z = 0, doigts vers +x, pouce vers +y
-- ════════════════════════════════════════════════════════════════════════
-- Taillee comme les gardiens : des pans plats, des aretes vives, des plaques qui se chevauchent.
local function Paume()
    local T = F.Taille
    -- la plaque de la paume, puis le poignet etrangle et l'avant-bras qui se rouvre
    T({ { 2, 0, -124, 46, 40 }, { 4, 0, -92, 56, 62 }, { 6, 0, -44, 82, 90 }, { 4, 0, -14, 84, 92 }, { 0, 0, -4, 70, 80 } }, "z", 0.98, 0.32)
    T({ { 0, 0, -216, 96, 88 }, { 0, 0, -180, 74, 68 }, { 0, 0, -140, 52, 48 }, { 2, 0, -108, 46, 42 } }, "z", 0.9, 0.3)
    -- bracelet
    T({ { 0, 0, -150, 62, 57 }, { 0, 0, -138, 66, 61 }, { 0, 0, -126, 60, 55 }, { 0, 0, -122, 52, 48 } }, "z", 1.08, 0.3)
    -- le creux de la paume : trois coussins
    T({ { -22, 34, -9, 26, 24 }, { -22, 34, 1, 22, 20 }, { -22, 34, 4, 14, 12 } }, "z", 1.1, 0.4)
    T({ { -22, -36, -9, 28, 26 }, { -22, -36, 2, 23, 21 }, { -22, -36, 5, 14, 12 } }, "z", 1.06, 0.4)
    -- une plaque par doigt, a la racine
    for _, d in ipairs({ { 58, 58 }, { 74, 20 }, { 74, -20 }, { 58, -58 } }) do
        T({ { d[1], d[2], -46, 13, 13 }, { d[1] + 2, d[2], -20, 21, 19 }, { d[1], d[2], -2, 20, 18 }, { d[1] - 3, d[2], 6, 13, 12 } }, "z", 1.14, 0.35)
    end
    -- la base du pouce
    T({ { -30, 56, -34, 30, 28 }, { -22, 82, -26, 27, 24 }, { -12, 104, -18, 22, 19 } }, "y", 1.02, 0.35)
end

-- Une phalange de longueur `l`, depuis l'articulation : elle monte. Au bout, un ongle de pierre.
local function Doigt(l, r0, r1, bout)
    local T = F.Taille
    T({ { 0, 0, -r0 * 0.7, r0 * 0.62, r0 * 0.66 }, { 0, 0, r0 * 0.1, r0 * 1.04, r0 * 1.1 }, { 0, 0, r0 * 0.75, r0 * 0.96, r0 * 1.02 }, { 0, 0, r0 * 0.95, r0 * 0.78, r0 * 0.84 } }, "z", 1.12, 0.34)
    if bout then
        T({ { 0, 0, r0 * 0.8, r0 * 0.76, r0 * 0.82 }, { 0, 0, l * 0.62, r1 * 1.08, r1 * 1.12 }, { -2, 0, l * 0.84, r1 * 0.86, r1 * 0.84 }, { -5, 0, l + 4, r1 * 0.22, r1 * 0.3 } }, "z", 0.96, 0.34)
    else
        T({ { 0, 0, r0 * 0.8, r0 * 0.76, r0 * 0.82 }, { 0, 0, l * 0.5, r1 * 0.9, r1 * 0.96 }, { 0, 0, l * 0.86, r1 * 0.82, r1 * 0.86 } }, "z", 0.94, 0.34)
    end
end

local MAILLES
local FORME = OR.Forme("main", function()
    MAILLES = { paume = O.Morceau(Paume), bas = O.Morceau(function() Doigt(88, 21, 19, false) end), haut = O.Morceau(function() Doigt(70, 19, 15, true) end) }
end)
local function Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end
SAKIN_MAIN.Mailles = Mailles

-- { x, y, z, lacet, taille } : quatre doigts, puis le pouce.
local DOIGTS = { { 58, 59, -14, 26, 1.1 }, { 74, 21, -12, 8, 1.22 }, { 74, -21, -12, -8, 1.16 }, { 58, -59, -14, -28, 1.0 }, { -12, 100, -24, 86, 1.12 } }
-- Sous un ennemi : en cercle autour de lui, le pouce en face des doigts, tous tournes vers le centre.
local PRISE = { { 58, 69, -10, 50, 0.98 }, { 88, 25, -10, 16, 1.1 }, { 88, -25, -10, -16, 1.06 }, { 58, -69, -10, -50, 0.9 }, { -90, 8, -14, 174, 1.12 } }

-- ════════════════════════════════════════════════════════════════════════
--  LES MAINS EN COURS
-- ════════════════════════════════════════════════════════════════════════
local MAINS = {}
local pT, vT, HAUTZ, BASZ, COL = Vector(), Vector(), Vector(0, 0, 1), Vector(0, 0, -1), Color(255, 200, 110, 255)

local function Fermer(id, m)
    MAINS[id] = nil
    OR.RendreNappe(m.nappe)
    if m.em then m.em:Finish() end
end

-- Le vol montre au lanceur : refait dix fois par seconde, jamais par image.
local function Prevoir(m, now)
    if now < (m.prevu or 0) then return end
    m.prevu = now + 0.1
    local ply, e = m.lanceur, m.cible
    m.pts, m.arrivee = nil, nil
    if not IsValid(e) or not IsValid(ply) then return end
    local but = MA.But(ply:GetShootPos(), ply:GetAimVector(), m.pos, m.portee)
    if not but then return end
    local a, g = e:GetPos() + Vector(0, 0, 4), physenv.GetGravity().z * -1
    local pts = {}
    local fin = MA.Vol(a, MA.Arc(a, but, g), g, pts)
    if fin and #pts > 3 then m.pts, m.arrivee = pts, fin end
end

local function Maj(m, now, dt, ex, ey, ez)
    local t = now - m.t0
    m.d2 = (m.x - ex) ^ 2 + (m.y - ey) ^ 2 + (m.z + 100 - ez) ^ 2
    m.vu = m.d2 < OR.DIST_MAX2 * 1.5
    if not m.fin and m.duree and t > m.duree + 0.7 then m.fin = now end          -- sa fin ne nous est pas parvenue
    m.f = m.fin and (now - m.fin) / MA.chute or 0
    if m.f > 1 and now - m.fin > MA.chute + 1.2 or t > 20 then return false end
    if not m.vu then return true end
    m.k = Lisse((t - 0.15) / (MA.leve - 0.15))
    m.sable = m.haut + TOUT * (1 - m.serre * 0.45)
    local serre = m.pris and 1 or 0
    m.serre = m.serre + (serre - m.serre) * min(1, dt * 16)
    m.pench = 0
    if m.lance then
        local q = now - m.lance
        m.pench = -16 * sin(math.Clamp(q / 0.05, 0, 1) * math.pi) + 34 * sin(math.Clamp(q / 0.75, 0, 1) ^ 0.45 * math.pi)
    end
    OR.SolPoussiere(m.z)
    OR.MajNappe(m.nappe, 250 * Sortie(t / 0.7), 1 - Lisse((m.f * MA.chute - 0.4) / 1.6))

    pT:SetUnpacked(m.x, m.y, m.z + 40)
    if Une(m, "s0") then
        OR.Son("main_sort", pT)
        util.ScreenShake(pT, 2.6, 10, 0.7, 560)
    end
    if m.lance and Une(m, "s1") then OR.Son("main_lance", pT) util.ScreenShake(pT, 3, 12, 0.3, 700) end
    if m.pris and Une(m, "s2") then OR.Son("main_saisie", pT) util.ScreenShake(pT, 4, 12, 0.35, 620) end
    if m.fin and Une(m, "s3") then OR.Son("main_tombe", pT) end
    if m.montre and not m.fin and m.k > 0.97 then Prevoir(m, now) else m.pts = nil end

    local dens = m.d2 < 1300 * 1300 and 1 or 0.5
    if m.k < 0.99 or m.fin then
        local h = m.fin and m.sable * (1 - Lisse(m.f)) or 10
        for _ = 1, Acc(m, "b", (m.f < 1 and 44 or 0) * dens, dt) do
            local a, r = Rand(0, TAU), Rand(30, 95)
            Bouffee(m.x + cos(a) * r, m.y + sin(a) * r, m.z + max(12, h * Rand(0.5, 1)), cos(a) * Rand(40, 150), sin(a) * Rand(40, 150), Rand(10, 70),
                Rand(0.8, 1.6), Rand(26, 42), Rand(90, 150), Rand(0.95, 1.1), Rand(130, 185), 1.6, 8)
        end
        for _ = 1, Acc(m, "g", (m.f < 1 and 150 or 0) * dens, dt) do
            local a, r = Rand(0, TAU), Rand(20, 95)
            pT:SetUnpacked(m.x + cos(a) * r, m.y + sin(a) * r, m.z + max(6, h + Rand(-16, 6)))
            vT:SetUnpacked(cos(a) * Rand(20, 210), sin(a) * Rand(20, 210), m.fin and Rand(-60, 60) or Rand(90, 330))
            if math.random() < 0.14 then Motte(m.em, pT, vT, Rand(0.6, 1.1), Rand(4, 12), Rand(0.4, 0.9))
            else GrainMat(m.em, pT, vT, Rand(0.6, 1.2), Rand(1.8, 5), Rand(0.4, 0.95)) end
        end
    elseif m.haut > 0 then
        -- le sable coule du bord de la paume
        for _ = 1, Acc(m, "c", 70 * dens, dt) do
            local a = floor(Rand(0, 11)) / 11 * TAU + Rand(-0.05, 0.05)
            pT:SetUnpacked(m.x + cos(a) * 88, m.y + sin(a) * 88, m.z + m.haut - 24)
            vT:SetUnpacked(cos(a) * 6, sin(a) * 6, Rand(-70, -20))
            GrainMat(m.em, pT, vT, Rand(0.5, 0.8), Rand(1.6, 3.6), Rand(0.45, 1))
        end
    end
    -- le sillage de l'allie lance
    if m.lance and now - m.lance < 2.4 and IsValid(m.cible) and m.cible:IsPlayer() and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(m.cible)) and not m.cible:OnGround() then
        local p, v = m.cible:GetPos(), m.cible:GetVelocity()
        for _ = 1, Acc(m, "v", 90 * dens, dt) do
            pT:SetUnpacked(p.x + Rand(-12, 12), p.y + Rand(-12, 12), p.z + Rand(4, 60))
            vT:SetUnpacked(v.x * 0.15 + Rand(-20, 20), v.y * 0.15 + Rand(-20, 20), v.z * 0.1 + Rand(-20, 20))
            GrainMat(m.em, pT, vT, Rand(0.5, 1), Rand(1.6, 4), Rand(0.5, 1))
        end
    end
    return true
end

function SAKIN_MAIN.Lever(id, pos, yaw, t0, haut, allie, lanceur, cible, portee, duree)
    if MAINS[id] then Fermer(id, MAINS[id]) end
    MAINS[id] = { pos = Vector(pos), x = pos.x, y = pos.y, z = pos.z, yaw = yaw, t0 = t0, haut = allie and haut or 0, allie = allie, lanceur = lanceur, cible = cible, portee = portee, duree = duree,
        montre = allie and IsValid(lanceur) and (lanceur == LocalPlayer() or SAKIN_MAIN.Essai == true), k = 0, serre = 0, pench = 0, sable = TOUT, f = 0, d2 = 0, acc = {}, faits = {}, nappe = OR.NappeDoree(pos, 250, 20, 5), em = ParticleEmitter(pos, false) }
    OR.Reveiller()
end
function SAKIN_MAIN.Serrer(id, pris) if MAINS[id] then MAINS[id].pris = pris end end
function SAKIN_MAIN.Lancer(id) if MAINS[id] then MAINS[id].lance = CurTime() end end
function SAKIN_MAIN.Finir(id)
    local m = MAINS[id]
    -- apres un lancer, elle finit son geste avant de se defaire
    if m and not m.fin then m.fin = CurTime() + (m.lance and 0.55 or 0) end
end

net.Receive("Ark_Sakin_Main", function()
    local ev, id = net.ReadUInt(2), net.ReadUInt(12)
    if ev == 0 then
        local pos, yaw, t0, haut, allie = net.ReadVector(), net.ReadUInt(9), net.ReadFloat(), net.ReadUInt(8), net.ReadBool()
        local lanceur, cible = net.ReadEntity(), net.ReadEntity()
        SAKIN_MAIN.Lever(id, pos, yaw, t0, haut, allie, lanceur, cible, net.ReadUInt(12), net.ReadUInt(8) / 10)
    elseif ev == 1 then SAKIN_MAIN.Serrer(id, net.ReadBool())
    elseif ev == 2 then SAKIN_MAIN.Lancer(id)
    else SAKIN_MAIN.Finir(id) end
end)

-- ════════════════════════════════════════════════════════════════════════
--  LE DESSIN
-- ════════════════════════════════════════════════════════════════════════
local BASE, MAT, ANG, ECH = Matrix(), Matrix(), Angle(), Vector()
local PASSES = { "rampe", "grain", "plaques2", "contour" }

--- Les cinq doigts, dans le repere de la paume. `serre` 0 ouverts, 1 fermes ; `eveil` 0..1 : ils s'ouvrent.
local function Doigts(base, g, cle, liste, serre, eveil, now, plus)
    for i = 1, 5 do
        local d = liste[i]
        local vie = 2.2 * sin(now * 2.1 + i * 1.3) * (1 - serre)
        local a1 = (34 - 22 * eveil + vie) * (1 - serre) - 8 * serre + plus
        local a2 = (4 - 26 * eveil + vie) * (1 - serre) - 76 * serre
        MAT:Set(base)
        pT:SetUnpacked(d[1], d[2], d[3])
        MAT:Translate(pT)
        ANG:SetUnpacked(0, d[4], 0) MAT:Rotate(ANG)
        ANG:SetUnpacked(a1, 0, 0) MAT:Rotate(ANG)
        ECH:SetUnpacked(d[5], d[5], d[5]) MAT:Scale(ECH)
        cam.PushModelMatrix(MAT) g.bas[cle]:Draw() cam.PopModelMatrix()
        pT:SetUnpacked(0, 0, 70)
        MAT:Translate(pT)
        ANG:SetUnpacked(a2, 0, 0) MAT:Rotate(ANG)
        cam.PushModelMatrix(MAT) g.haut[cle]:Draw() cam.PopModelMatrix()
    end
end

--- Une main au bout d'un bras (cl_sakin_3_pyramide.lua) : la paume regarde vers `dir`.
function SAKIN_MAIN.Dessiner(pos, dir, ech, serre, det, now)
    local g = Mailles()
    BASE:Identity()
    BASE:Translate(pos)
    BASE:Rotate(dir:Angle())
    ANG:SetUnpacked(90, 0, 0) BASE:Rotate(ANG)
    ECH:SetUnpacked(ech, ech, ech) BASE:Scale(ECH)
    for n = 1, 4 do
        local mat = n == 4 and OR.matContour or n == 1 and M.orFixe or M[PASSES[n]]
        if mat and (det == 1 or n == 1 or n == 4) then
            local cle = n == 3 and "grain" or PASSES[n]
            render.SetMaterial(mat)
            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CW) end
            cam.PushModelMatrix(BASE) g.paume[cle]:Draw() cam.PopModelMatrix()
            Doigts(BASE, g, cle, DOIGTS, serre, 1, now, 0)
            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CCW) end
        end
    end
end

local function DessinerUne(m, now, cle, g)
    render.PushCustomClipPlane(HAUTZ, m.z - 3)
    if m.f > 0 then render.PushCustomClipPlane(BASZ, -(m.z + m.sable * (1 - Lisse(m.f)))) end
    BASE:Identity()
    -- elle bascule depuis le sol, le poignet reste plante dans le sable
    pT:SetUnpacked(m.x, m.y, m.z - 20)
    BASE:Translate(pT)
    ANG:SetUnpacked(m.pench, m.yaw, 0)
    BASE:Rotate(ANG)
    -- sous un ennemi la paume reste sous le sable, seuls les doigts sortent
    pT:SetUnpacked(0, 0, 20 + (m.allie and m.haut or -12) - (1 - m.k) * (m.haut + TOUT + 10))
    BASE:Translate(pT)
    cam.PushModelMatrix(BASE) g.paume[cle]:Draw() cam.PopModelMatrix()
    -- ouverts en montant, un peu courbes quand elle porte, refermes sur l'ennemi
    local eveil = Lisse((now - m.t0 - 0.35) / 0.5)
    Doigts(BASE, g, cle, m.allie and DOIGTS or PRISE, m.serre, eveil, now, m.lance and 14 or 0)
    if m.f > 0 then render.PopCustomClipPlane() end
    render.PopCustomClipPlane()
end

local function Vol(m, now)
    local pts = m.pts
    local eye = EyePos()
    render.SetMaterial(OR.matLueur)
    -- un anneau tous les trois points, face au vol ; ils courent vers l'arrivee
    for i = 2, #pts - 1, 3 do
        local a, b = pts[i - 1], pts[i + 1]
        vT:SetUnpacked(b.x - a.x, b.y - a.y, b.z - a.z)
        ANG = vT:Angle()
        local r, u = ANG:Right(), ANG:Up()
        local lum = 130 + 100 * max(0, sin(i * 0.35 - now * 7))
        COL:SetUnpacked(255, 200, 110, lum * min(1, pts[i]:Distance(eye) / 160))
        render.StartBeam(17)
        for k = 0, 16 do
            local t = k / 16 * TAU
            local c, s = cos(t) * 19, sin(t) * 19
            pT:SetUnpacked(pts[i].x + r.x * c + u.x * s, pts[i].y + r.y * c + u.y * s, pts[i].z + 36 + r.z * c + u.z * s)
            render.AddBeam(pT, 5, 0.5, COL)
        end
        render.EndBeam()
    end
    local p = m.arrivee
    for n = 0, 1 do
        local rr = 34 + 20 * n + 4 * sin(now * 5)
        COL:SetUnpacked(255, 205, 120, 230 - 90 * n)
        render.StartBeam(33)
        for k = 0, 32 do
            local t = k / 32 * TAU
            pT:SetUnpacked(p.x + cos(t) * rr, p.y + sin(t) * rr, p.z + 4)
            render.AddBeam(pT, 8, 0.5, COL)
        end
        render.EndBeam()
    end
    ANG = Angle()
end

OR.Module("main", {
    maj = function(now, dt, ex, ey, ez)
        for id, m in pairs(MAINS) do
            if not Maj(m, now, dt, ex, ey, ez) then Fermer(id, m) end
        end
        return next(MAINS) ~= nil
    end,
    opaque = function()
        local now = CurTime()
        for _, m in pairs(MAINS) do
            if m.vu then
                OR.DessinerNappe(m.nappe)
                if m.k > 0.01 and m.f < 1 then
                    local g, det = Mailles(), OR.Detail(m.d2)
                    local avant = render.EnableClipping(true)
                    for n = 1, 4 do
                        local cle = PASSES[n]
                        local mat = cle == "contour" and OR.matContour or n == 1 and M.orFixe or M[cle]
                        if mat and (det == 1 or n == 1 or n == 4) then
                            render.SetMaterial(mat)
                            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CW) end
                            DessinerUne(m, now, n == 3 and "grain" or cle, g)
                            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CCW) end
                        end
                    end
                    render.EnableClipping(avant)
                end
            end
        end
    end,
    translucide = function(now)
        for _, m in pairs(MAINS) do
            if m.vu and m.pts then
                cam.IgnoreZ(true)              -- lui seul le voit : la main ne doit pas lui cacher l'arrivee
                Vol(m, now)
                cam.IgnoreZ(false)
            end
        end
    end,
})

