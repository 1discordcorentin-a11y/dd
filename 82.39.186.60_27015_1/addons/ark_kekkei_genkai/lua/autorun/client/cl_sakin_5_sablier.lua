-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_5_sablier.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- Sablier d'Or : le rendu. Le serveur (sakin_sablier.lua) donne le lieu, les coups retenus et la fin.
--   Le sable du haut dit le temps qui reste. Chaque coup retenu part en filets d'or vers le verre,
--   et le sable du bas s'embrase a mesure que la dette monte.

if not SAKIN_OR then return end
local OR = SAKIN_OR
local O = SAKIN_PYRAMIDE.Outils
local M = OR.M
local Lisse, Sortie, Acc, Bouffee, GrainMat, Motte, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.Bouffee, OR.GrainMat, OR.Motte, OR.Une
local sin, cos, floor, min, max, abs = math.sin, math.cos, math.floor, math.min, math.max, math.abs
local Rand, clamp = math.Rand, math.Clamp
local TAU = math.pi * 2

local T = SAKIN.SABLIER
local H, MIL = T.haut, T.haut / 2
local EP = 36                               -- hauteur d'un socle
local ANNEAU = 72                           -- points du cercle au sol
SAKIN_SABLIER = SAKIN_SABLIER or {}

--- Rayon du verre a la hauteur z.
local function Verre(z)
    local u = min(1, abs(z - MIL) / (MIL - EP))
    return 6.4 + 82 * u ^ 0.75 * max(0, 1 - u ^ 7) ^ 0.5
end

-- ── les formes : une fois pour toutes ───────────────────────────────────────────────────────────
-- Profil { r, z } parcouru du bas vers le haut par le dehors, puis tourne autour de l'axe.
local function Tour(prof, nj, ton)
    local n = #prof - 1
    O.Drap(n, nj, function(u, w)
        local p, a = prof[floor(u * n + 0.5) + 1], w * TAU
        return p[1] * cos(a), p[1] * sin(a), p[2]
    end, 1, 0, ton)
end

local function Tube(cx, cy, z0, z1, amp, ph, tours, ray)
    O.Drap(44, 9, function(u, w)
        local a, b = u * TAU * tours + ph, w * TAU
        local r = ray * (1 + 0.28 * abs(u * 2 - 1) ^ 3)
        return cx + amp * cos(a) + r * cos(b), cy + amp * sin(a) + r * sin(b), z0 + (z1 - z0) * u
    end, 1, 0, 1)
end

local function Profil(z0, z1, n, k)
    local l = {}
    for i = 0, n do
        local z = z0 + (z1 - z0) * i / n
        l[#l + 1] = { Verre(z) * k, z }
    end
    return l
end

local MAILLES
local FORME = OR.Forme("sablier", function()
    local m = {
        cadre = O.Morceau(function()
            Tour({ { 0.5, 0 }, { 124, 0 }, { 132, 10 }, { 132, 13 }, { 122, 20 }, { 112, 28 }, { 108, EP }, { 0.5, EP } }, 48, 1)
            Tour({ { 0.5, H - EP }, { 108, H - EP }, { 112, H - 28 }, { 122, H - 20 }, { 132, H - 13 }, { 132, H - 10 }, { 124, H }, { 0.5, H } }, 48, 1.05)
            for q = 0, 3 do
                local a = (q + 0.5) / 4 * TAU
                for k = 0, 1 do Tube(104 * cos(a), 104 * sin(a), EP - 4, H - EP + 4, 5.4, k * TAU / 2 + q, 2.5, 6.4) end
            end
        end),
        haut = O.Morceau(function() Tour(Profil(MIL + 2, H - EP - 14, 26, 0.95), 40, 1) end),
        bas = O.Morceau(function() Tour(Profil(EP + 2, MIL - 4, 26, 0.95), 40, 1) end),
        -- dessus du sable, rayon 1 : un creux en haut, un tas en bas
        creux = O.Morceau(function() Tour({ { 1, 0 }, { 0.72, -0.05 }, { 0.42, -0.16 }, { 0.16, -0.32 }, { 0.01, -0.38 } }, 36, 1.12) end),
        tas = O.Morceau(function() Tour({ { 1, 0 }, { 0.72, 0.13 }, { 0.42, 0.30 }, { 0.16, 0.46 }, { 0.01, 0.52 } }, 36, 1.12) end),
    }
    -- le verre : presque rien, sauf des reflets verticaux et le bord des ampoules
    local t, NI, NJ = {}, 40, 48
    local function P(i, j)
        local z, a = EP + (H - 2 * EP) * i / NI, j / NJ * TAU
        local r = Verre(z)
        local reflet = max(0, cos(a * 2 + 0.7)) ^ 26 + 0.55 * max(0, cos(a * 3 - 1.1)) ^ 40
        local bord = max(0, abs(i / NI * 2 - 1) - 0.86) / 0.14
        return { pos = Vector(r * cos(a), r * sin(a), z), u = 0, v = 0, color = Color(255, 236, 190, clamp(22 + 150 * reflet + 70 * bord, 0, 215)) }
    end
    for i = 0, NI - 1 do
        OR.Souffler()
        for j = 0, NJ - 1 do
            local a, b, c, d = P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)
            for _, s in ipairs({ a, c, b, a, d, c }) do t[#t + 1] = s end
        end
    end
    local v = Mesh()
    v:BuildFromTriangles(t)
    m.verre = v
    MAILLES = m
end)
local function Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end
SAKIN_SABLIER.Mailles = Mailles

local matVerre = CreateMaterial("ArkSakinVerre", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})

-- ── les sabliers en cours ───────────────────────────────────────────────────────────────────────
local SABS = {}
local ONDE_V = 900                         -- vitesse de la vague, comme au serveur (sakin_sablier.lua)
local pT, vT, HAUTZ = Vector(), Vector(), Vector(0, 0, 1)
local BASZ = Vector(0, 0, -1)
local ECH, ANG, MAT = Vector(), Angle(), Matrix()
local COL = Color(255, 205, 110, 255)

local function Fermer(id, s)
    SABS[id] = nil
    OR.RendreNappe(s.nappe)
    if s.em then s.em:Finish() end
end

-- Part sortie du sol, et bascule (degres) quand l'ennemi le brise.
local function Pose(s, now)
    if not s.chute then return Sortie((now - s.t0) / T.monte), 0 end
    local q = (now - s.chute) / (s.brise and T.chute * 0.45 or T.chute)
    return s.k0 * (1 - Lisse(q) ^ 1.3), s.brise and 24 * Lisse(q) or 0
end

local function Sons(s, now, t)
    if t < 1 and Une(s, "s0") then
        OR.Son("sablier_leve", s.pos)
        util.ScreenShake(s.pos, 3, 9, T.monte, 900)
    end
    if t > T.monte and t < T.monte + 1 and Une(s, "s1") then OR.Son("sablier_tinte", s.pos) end
    -- le filet de sable coule tant qu'il tient : un son en fondu (4 s), relance avant sa fin
    if t > T.monte and not s.chute and now < s.fin and now >= (s.coule or 0) then
        s.coule = now + 3.3
        OR.Son("sablier_coule", s.pos + HAUTZ * MIL)
    end
    if s.chute and Une(s, "s2") then
        OR.Son(s.brise and "sablier_brise" or s.onde and "sablier_vague" or "sablier_fin", s.pos)
        if s.onde then util.ScreenShake(s.pos, 5, 12, 0.5, 900) end
        if s.brise then util.ScreenShake(s.pos, 7, 11, 0.5, 1100) end
    end
end

local function Maj(s, now, dt, ex, ey, ez)
    local x, y, z = s.x, s.y, s.z
    s.d2 = (x - ex) ^ 2 + (y - ey) ^ 2 + (z + MIL - ez) ^ 2
    s.vu = s.d2 < OR.DIST_MAX2 * 1.5
    local t = now - s.t0
    local fin = s.chute and now - s.chute - T.chute or 0
    if fin > 1.4 or (not s.chute and now > s.fin + 4) then return false end
    if not s.vu then return true end
    s.k, s.pench = Pose(s, now)
    Sons(s, now, t)
    OR.MajNappe(s.nappe, s.rayon * 1.12 * Sortie(t / 0.9), 1 - Lisse(fin / 1.3))
    s.dette = s.dette + (s.detteV - s.dette) * min(1, dt * 5)
    for i = #s.coups, 1, -1 do
        if now - s.coups[i].t > 0.95 or not IsValid(s.coups[i].ent) then table.remove(s.coups, i) end
    end
    local dens = s.d2 < 1400 * 1400 and 1 or 0.5
    local bouge = t < T.monte or (s.chute and fin < 0)
    OR.SolPoussiere(z)
    -- la vague de ce qui s'est efface : elle court du pied au bord du cercle
    local q = s.onde and (now - s.chute) * ONDE_V or nil
    if q and q < s.rayon + 60 then
        local w = min(1, (s.rayon + 60 - q) / 120)
        for _ = 1, Acc(s, "o", 330 * dens, dt) do
            local a = Rand(0, TAU)
            local r = max(90, q - Rand(0, 46))
            local px, py = x + cos(a) * r, y + sin(a) * r
            local pz = OR.SolNappe(s.nappe, px, py)
            Bouffee(px, py, pz + Rand(6, 44) * w, cos(a) * Rand(260, 520), sin(a) * Rand(260, 520), Rand(20, 120) * w,
                Rand(0.45, 0.9), Rand(24, 38), Rand(70, 120), Rand(1, 1.15), Rand(170, 225), 2.2, 10)
        end
        for _ = 1, Acc(s, "q", 420 * dens, dt) do
            local a, r = Rand(0, TAU), max(90, q)
            pT:SetUnpacked(x + cos(a) * r, y + sin(a) * r, OR.SolNappe(s.nappe, x + cos(a) * r, y + sin(a) * r) + Rand(4, 58) * w)
            vT:SetUnpacked(cos(a) * Rand(420, 860), sin(a) * Rand(420, 860), Rand(20, 200))
            GrainMat(s.em, pT, vT, Rand(0.4, 0.8), Rand(1.8, 5), Rand(0.5, 1))
        end
    end
    if bouge then
        local f = s.brise and 2.2 or 1
        for _ = 1, Acc(s, "b", 46 * f * dens, dt) do
            local a = Rand(0, TAU)
            local v = Rand(60, 190) * f
            Bouffee(x + cos(a) * 118, y + sin(a) * 118, z + Rand(10, s.brise and 260 * s.k + 30 or 40), cos(a) * v, sin(a) * v, Rand(20, 90),
                Rand(0.9, 1.7), Rand(34, 56), Rand(110, 190), Rand(0.95, 1.1), Rand(150, 205), 1.6, 8)
        end
        for _ = 1, Acc(s, "g", 90 * f * dens, dt) do
            local a = Rand(0, TAU)
            pT:SetUnpacked(x + cos(a) * 110, y + sin(a) * 110, z + Rand(4, s.brise and 330 * s.k + 10 or 20))
            vT:SetUnpacked(cos(a) * Rand(40, 260) * f, sin(a) * Rand(40, 260) * f, Rand(100, 340))
            if s.brise and math.random() < 0.3 then Motte(s.em, pT, vT, Rand(0.6, 1.2), Rand(6, 15), Rand(0.3, 0.8))
            else GrainMat(s.em, pT, vT, Rand(0.6, 1.2), Rand(2, 6), Rand(0.4, 0.95)) end
        end
    else
        -- il tient : un souffle de sable au pied
        for _ = 1, Acc(s, "p", 5 * dens, dt) do
            local a = Rand(0, TAU)
            Bouffee(x + cos(a) * 130, y + sin(a) * 130, z + 14, cos(a) * 34, sin(a) * 34, Rand(4, 16), Rand(1.2, 2), Rand(26, 40), Rand(80, 130), 1, Rand(70, 110), 1.2, 0)
        end
    end
    return true
end

--- Dresse un sablier, a l'heure et au lieu donnes par le serveur.
--- `yaw` : regard du lanceur, les colonnes laissent le verre degage de son cote.
function SAKIN_SABLIER.Lever(id, pos, t0, fin, rayon, yaw)
    if SABS[id] then
        if SABS[id].t0 == t0 then return end
        Fermer(id, SABS[id])
    end
    local n = OR.NappeDoree(pos, rayon * 1.3, 24, 7)
    local cercle = {}
    for i = 0, ANNEAU do
        local a = i / ANNEAU * TAU
        local px, py = pos.x + cos(a) * rayon, pos.y + sin(a) * rayon
        cercle[i + 1] = Vector(px, py, OR.SolNappe(n, px, py) + 9)
    end
    SABS[id] = { x = pos.x, y = pos.y, z = pos.z, yaw = yaw or 0, pos = Vector(pos), t0 = t0, fin = fin, rayon = rayon, k = 0, k0 = 1, pench = 0, d2 = 0,
        dette = 0, detteV = 0, coups = {}, cercle = cercle, acc = {}, faits = {}, nappe = n, em = ParticleEmitter(pos, false) }
    OR.Reveiller()
end

function SAKIN_SABLIER.Coup(id, ent, part)
    local s = SABS[id]
    if not s or s.chute then return end
    s.detteV = max(s.detteV, part)
    if not IsValid(ent) then return end
    if CurTime() >= (s.sonCoup or 0) then
        s.sonCoup = CurTime() + 0.3
        OR.Son("sablier_coup", ent:GetPos())
        if ent == LocalPlayer() then OR.Ecran("sakin_temps") end
    end
    if #s.coups >= 6 then table.remove(s.coups, 1) end
    s.coups[#s.coups + 1] = { ent = ent, t = CurTime(), g = Rand(0, TAU) }
end

function SAKIN_SABLIER.Finir(id, brise, onde)
    local s = SABS[id]
    if not s or s.chute then return end
    s.k0 = Pose(s, CurTime())
    s.chute, s.brise, s.onde = CurTime(), brise, onde
end

net.Receive("Ark_Sakin_Sablier", function()
    local ev, id = net.ReadUInt(2), net.ReadUInt(12)
    if ev == 1 then
        local pos = net.ReadVector()
        local t0, fin = net.ReadFloat(), net.ReadFloat()
        local rayon = net.ReadUInt(11)
        SAKIN_SABLIER.Lever(id, pos, t0, fin, rayon, net.ReadUInt(9))
    elseif ev == 2 then
        local ent = net.ReadEntity()
        SAKIN_SABLIER.Coup(id, ent, net.ReadUInt(8) / 255)
    elseif ev == 3 then
        local c = net.ReadUInt(2)
        SAKIN_SABLIER.Finir(id, c == 1, c == 3)
    end
end)

-- ── le dessin ───────────────────────────────────────────────────────────────────────────────────
local function Matiere(m, det)
    render.SetMaterial(M.orVif) m.rampe:Draw()
    if det == 1 then
        if M.grain then render.SetMaterial(M.grain) m.grain:Draw() end
        if M.plaques2 then render.SetMaterial(M.plaques2) m.grain:Draw() end
    end
end
local function Contour(m)
    render.SetMaterial(OR.matContour)
    render.CullMode(MATERIAL_CULLMODE_CW) m.contour:Draw() render.CullMode(MATERIAL_CULLMODE_CCW)
end

local function Placer(s, z, ech, ez)
    MAT:Identity()
    pT:SetUnpacked(s.x, s.y, s.z - (1 - s.k) * (H + 10))
    MAT:Translate(pT)
    ANG:SetUnpacked(s.pench, s.yaw, 0)
    MAT:Rotate(ANG)
    if z then
        pT:SetUnpacked(0, 0, z)
        MAT:Translate(pT)
        ECH:SetUnpacked(ech, ech, ez)
        MAT:Scale(ECH)
    end
    return MAT
end

-- Hauteurs des deux sables : le temps qui reste vide le haut et remplit le bas.
local function Niveaux(s, now)
    local k = clamp((s.fin - now) / max(0.1, s.fin - s.t0 - T.monte), 0, 1)
    if s.chute then k = s.kFin or k end
    if not s.chute then s.kFin = k end
    return MIL + 8 + (H - EP - 42 - MIL) * k ^ 0.6, EP + 10 + 108 * (1 - k) ^ 0.7
end

local function DessinerSolide(s, now)
    local m = Mailles()
    local det = s.d2 < 1700 * 1700 and 1 or 2
    local pied = s.z - (1 - s.k) * (H + 10)
    local zh, zb = Niveaux(s, now)
    -- le sol cache ce qui n'est pas encore monte, meme sur un pont
    local avant = render.EnableClipping(true)
    render.PushCustomClipPlane(HAUTZ, s.z - 3)
    cam.PushModelMatrix(Placer(s))
    Matiere(m.cadre, det) Contour(m.cadre)
    -- les deux sables, coupes a leur niveau, dans le repere du sablier
    local bas = BASZ
    if s.pench ~= 0 then ANG:SetUnpacked(s.pench, s.yaw, 0) bas = -ANG:Up() end
    pT:SetUnpacked(s.x, s.y, pied)
    local d0 = bas:Dot(pT)
    render.PushCustomClipPlane(bas, d0 - zh) Matiere(m.haut, det) render.PopCustomClipPlane()
    render.PushCustomClipPlane(bas, d0 - zb) Matiere(m.bas, det) render.PopCustomClipPlane()
    cam.PopModelMatrix()
    local r = Verre(zh) * 0.95
    cam.PushModelMatrix(Placer(s, zh, r, r)) Matiere(m.creux, det) cam.PopModelMatrix()
    r = Verre(zb) * 0.95
    cam.PushModelMatrix(Placer(s, zb, r, r)) Matiere(m.tas, det) cam.PopModelMatrix()
    render.PopCustomClipPlane()
    render.EnableClipping(avant)
end

local function Filets(s, now, oz)
    render.SetMaterial(OR.matLueur)
    for _, c in ipairs(s.coups) do
        local p = c.ent:GetPos()
        local x0, y0, z0 = p.x, p.y, p.z + 46
        local q = (now - c.t) / 0.95
        local tete, queue = Sortie(q * 1.7), Lisse(q * 1.5 - 0.5)
        for f = 0, 3 do
            local a = c.g + f * TAU / 4
            render.StartBeam(11)
            for i = 0, 10 do
                local w = queue + (tete - queue) * i / 10
                local b = sin(w * math.pi)
                pT:SetUnpacked(x0 + (s.x - x0) * w + cos(a) * 26 * b, y0 + (s.y - y0) * w + sin(a) * 26 * b, z0 + (oz - z0) * w + (62 + 12 * f) * b)
                COL:SetUnpacked(255, 214, 130, 255 * (1 - q * q))
                render.AddBeam(pT, 17 * (0.35 + 0.65 * sin(max(0.02, i / 10) * math.pi)), 0.5, COL)
            end
            render.EndBeam()
        end
    end
end

local function DessinerLumiere(s, now)
    local m = Mailles()
    local pied = s.z - (1 - s.k) * (H + 10)
    local zh, zb = Niveaux(s, now)
    -- le cercle : la limite exacte de la protection
    local t = now - s.t0
    local a = Sortie((t - 0.3) / 0.9) * (s.chute and 1 - Lisse((now - s.chute) / 0.7) or 1)
    if a > 0.02 then
        render.SetMaterial(OR.matLueur)
        render.StartBeam(ANNEAU + 1)
        for i = 1, ANNEAU + 1 do
            COL:SetUnpacked(255, 190, 90, 255 * a * (0.75 + 0.25 * sin(i * TAU / 12 + now * 2.2)))
            render.AddBeam(s.cercle[i], 20, 0.5, COL)
        end
        render.EndBeam()
    end
    if s.k < 0.02 then return end
    local avant = render.EnableClipping(true)
    render.PushCustomClipPlane(HAUTZ, s.z - 3)
    if s.k > 0.9 and not s.chute then
        -- le filet de sable, et la lueur de la dette
        render.SetMaterial(OR.matLueur)
        COL:SetUnpacked(255, 205, 110, 255)
        pT:SetUnpacked(s.x, s.y, pied + MIL + 6) vT:SetUnpacked(s.x, s.y, pied + zb + 22)
        render.DrawBeam(pT, vT, 15, 0.5, 0.5, COL)
        render.DrawBeam(pT, vT, 7, 0.5, 0.5, COL)
        local l = 0.25 + 0.75 * s.dette
        COL:SetUnpacked(255, 150, 50, 150 * l * (0.9 + 0.1 * sin(now * 5)))
        pT:SetUnpacked(s.x, s.y, pied + zb)
        render.DrawSprite(pT, 430 * l, 430 * l, COL)
        pT:SetUnpacked(s.x, s.y, pied + MIL)
        render.DrawSprite(pT, 110, 110, COL)
    end
    render.SetMaterial(matVerre)
    cam.PushModelMatrix(Placer(s)) m.verre:Draw() cam.PopModelMatrix()
    render.PopCustomClipPlane()
    render.EnableClipping(avant)
    if #s.coups > 0 then Filets(s, now, pied + MIL + 70) end
end

OR.Module("sablier", {
    maj = function(now, dt, ex, ey, ez)
        for id, s in pairs(SABS) do
            if not Maj(s, now, dt, ex, ey, ez) then Fermer(id, s) end
        end
        return next(SABS) ~= nil
    end,
    opaque = function()
        local now = CurTime()
        for _, s in pairs(SABS) do
            if s.vu then
                OR.DessinerNappe(s.nappe)
                if s.k > 0.002 then DessinerSolide(s, now) end
            end
        end
    end,
    translucide = function(now)
        for _, s in pairs(SABS) do
            if s.vu then DessinerLumiere(s, now) end
        end
    end,
})

