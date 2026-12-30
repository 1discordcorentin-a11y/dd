-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_6_phalange.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, rang C : Phalange d'Or (rendu).
--
--   Annonce : le sol s'ensable en cercle autour du lanceur.
--   Montee  : les six soldats sortent du sable, la ou le terrain et la menace les veulent.
--   Apogee  : garde, lance en travers du corps, anneau d'or aux pieds ; attaquant, lance baissee au fer rouge, anneau rouge.
--   Toujours : le sable coule de leurs epaules, de leurs coudes et de leur pagne.
--   Retombee: chacun plie les genoux et s'egrene du casque aux pieds.
--
-- Leur place et leur role viennent de l'entite ent_sakin_soldat ; leur corps et leurs gestes, de cl_sakin_5_gardien.lua.

if not CLIENT then return end

local OR = SAKIN_OR
if not OR or not SAKIN_GARDIEN then return end
local M = OR.M
local Lisse, Sortie, Acc, Bouffee, GrainMat, Motte, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.BouffeeDoree, OR.GrainMat, OR.Motte, OR.Une
local sin, cos, floor, min, max, abs, sqrt = math.sin, math.cos, math.floor, math.min, math.max, math.abs, math.sqrt
local Rand, clamp = math.Rand, math.Clamp
local TAU = math.pi * 2

local PH = SAKIN.PHALANGE
local HAUT = 190                            -- du sol a la pointe du casque
local FOULEE = 104                          -- chemin fait par pas (u)
SAKIN_PHALANGE = SAKIN_PHALANGE or {}

local Mailles = SAKIN_GARDIEN.Mailles

-- ════════════════════════════════════════════════════════════════════════
--  LES SOLDATS EN VUE : chacun suit son entite, lissee entre deux envois du serveur
-- ════════════════════════════════════════════════════════════════════════
local SOLDATS = {}                          -- [entite] = soldat a dessiner
local CERCLES = {}                          -- [lanceur] = le sable qui s'ouvre au lancer
local EM                                    -- un seul emetteur pour tous
local VISE                                  -- { genre, entite } : ce que E ferait (le lanceur seul)
local pT, vT, HAUTZ, BASZ = Vector(), Vector(), Vector(0, 0, 1), Vector(0, 0, -1)
local TOMBES, dernierPas = {}, 0
local MARCHE = 130                          -- a cette vitesse (u/s), le pas est entier

local function Emettre(pos)
    if not EM then EM = ParticleEmitter(pos, false) end
    return EM
end

local function Poussiere(s, dt, dens)
    local dx, dy = s.dx, s.dy
    local f = s.k < 0.99 and 1.5 or 1
    for _ = 1, Acc(s, "b", (s.k < 0.99 and 9 or 4) * dens, dt) do
        local a = Rand(0, TAU)
        Bouffee(s.x + cos(a) * 34, s.y + sin(a) * 34, s.z + Rand(6, 24), cos(a) * Rand(20, 80) * f, sin(a) * Rand(20, 80) * f, Rand(16, 60),
            Rand(0.8, 1.4), Rand(20, 32), Rand(64, 110), Rand(0.95, 1.1), Rand(110, 165), 1.6, 6)
    end
    local em = Emettre(pT)
    for _ = 1, Acc(s, "g", 18 * dens * f, dt) do
        local a = Rand(-36, 36)
        pT:SetUnpacked(s.x - dy * a + dx * 20, s.y + dx * a + dy * 20, s.z + 4)
        vT:SetUnpacked(Rand(-90, 90), Rand(-90, 90), Rand(70, 230))
        GrainMat(em, pT, vT, Rand(0.5, 1), Rand(1.6, 4.4), Rand(0.4, 0.95))
    end
end

-- Le sable qui coule de lui sans cesse : epaules et pagne.
local COULE = { { 0, 26, 118 }, { 0, -26, 118 }, { -13, 5, 50 }, { -13, -5, 50 }, { 12, 0, 54 } }
local function Couler(s, dt, dens)
    local em = Emettre(pT)
    for _ = 1, Acc(s, "c", 26 * dens, dt) do
        local q = COULE[math.random(1, #COULE)]
        local x, y = q[1] + Rand(-3, 3), q[2] + Rand(-3, 3)
        pT:SetUnpacked(s.x + s.dx * x - s.dy * y, s.y + s.dy * x + s.dx * y, s.z + q[3])
        vT:SetUnpacked(Rand(-8, 8), Rand(-8, 8), Rand(-50, -10))
        GrainMat(em, pT, vT, Rand(0.45, 0.8), Rand(1.4, 3.4), Rand(0.45, 1))
    end
end

-- Il s'egrene : les grains partent de la hauteur ou l'or se defait.
local function Egrener(s, dt, dens)
    local h, em = HAUT * (1 - Lisse(s.f)), Emettre(pT)
    for _ = 1, Acc(s, "e", 150 * dens, dt) do
        local a, r = Rand(0, TAU), Rand(4, 26)
        pT:SetUnpacked(s.x + cos(a) * r, s.y + sin(a) * r, s.z + max(4, h + Rand(-14, 6)))
        vT:SetUnpacked(cos(a) * Rand(10, 90), sin(a) * Rand(10, 90), Rand(-40, 70))
        if math.random() < 0.12 then Motte(em, pT, vT, Rand(0.7, 1.2), Rand(4, 10), Rand(0.35, 0.8))
        else GrainMat(em, pT, vT, Rand(0.7, 1.4), Rand(1.8, 5), Rand(0.4, 1)) end
    end
    for _ = 1, Acc(s, "f", 14 * dens, dt) do
        local a = Rand(0, TAU)
        Bouffee(s.x + cos(a) * 20, s.y + sin(a) * 20, s.z + max(10, h * Rand(0.4, 1)), cos(a) * Rand(20, 80), sin(a) * Rand(20, 80), Rand(-10, 30),
            Rand(0.8, 1.6), Rand(26, 40), Rand(80, 140), Rand(0.95, 1.1), Rand(130, 185), 1.5, 8)
    end
end

-- Celui que son estoc va toucher : le joueur le plus proche devant lui. Une recherche par coup, jamais par image.
local function Reperer(s, l)
    s.visq, s.visd, s.vish = nil, nil, nil
    local mieux = 170 * 170
    for _, q in ipairs(player.GetAll()) do
        if q ~= l and q:Alive() and not q:IsDormant() then
            local p = q:GetPos()
            local x, y = p.x - s.x, p.y - s.y
            local d = x * x + y * y
            if d < mieux and x * s.dx + y * s.dy > 0.7 * sqrt(d) and math.abs(p.z - s.z) < 130 then mieux, s.visq = d, q end
        end
    end
end

-- Il court encore quand il arme : la distance se suit jusqu'au contact.
local function Suivre(s)
    if not IsValid(s.visq) then s.visq = nil return end
    local p = s.visq:GetPos()
    local x, y = p.x - s.x, p.y - s.y
    s.visd, s.vish = sqrt(x * x + y * y), p.z - s.z
end

-- Rend faux quand il n'y a plus rien a montrer de lui.
local function MajSoldat(e, s, now, dt, ex, ey, ez)
    if s.chute then
        s.f = (now - s.chute) / PH.chute
        if s.f >= 1 then return false end
    else
        if not IsValid(e) then return false end
        s.dort = e:IsDormant()
        if s.dort then s.vu = false return true end
        local p, y = e:GetPos(), e:GetAngles().y
        local dessous, depuis = e:GetDessous(), e:GetDepuis()
        s.k = dessous and 1 - Lisse((now - depuis) / PH.plonge) or Sortie((now - depuis) / PH.sort)
        local mx, my = p.x - s.x, p.y - s.y
        if mx * mx + my * my > 250 * 250 or s.k <= 0 then
            s.x, s.y, s.z, s.yaw, s.vit = p.x, p.y, p.z, y, 0
        else
            local f = min(1, dt * 12)
            s.x, s.y, s.z = s.x + mx * f, s.y + my * f, s.z + (p.z - s.z) * f
            s.yaw = s.yaw + ((y - s.yaw + 180) % 360 - 180) * f
            local pas = sqrt(mx * mx + my * my) * f
            s.d = s.d + pas
            if dt > 0 then s.vit = s.vit + (pas / dt - s.vit) * min(1, dt * 8) end
        end
        s.al = s.al + (min(1, s.vit / MARCHE) - s.al) * min(1, dt * 8)
        local att = e:GetAttaque()
        if att ~= s.attaque then
            if s.attaque ~= nil and s.k > 0.5 then
                pT:SetUnpacked(s.x, s.y, s.z + 80)
                OR.Son("phalange_plante", pT, att and 116 or 96)
            end
            s.attaque = att
        end
        s.att = s.att + ((att and 1 or 0) - s.att) * min(1, dt * 7)
        local arme = e:GetArme()
        if arme ~= s.coup then                  -- un estoc ; ou, en garde royale, un balayage
            s.coup = arme
            if att then s.arme, s.fauche = arme, nil Reperer(s, e:GetLanceur()) elseif arme > 0 then s.arme, s.fauche = nil, arme end
        end
        if s.visq and s.arme and now < s.arme then Suivre(s) end
        if arme > 0 and now >= arme and now - arme < 0.5 and s.frappe ~= arme then
            s.frappe = arme
            pT:SetUnpacked(s.x + s.dx * (s.visd or 95), s.y + s.dy * (s.visd or 95), s.z + (s.vish or 0) + 46)
            OR.Son("phalange_pare", pT, 124)
        end
    end
    local a = math.rad(s.yaw)
    s.dx, s.dy = cos(a), sin(a)
    s.d2 = (s.x - ex) ^ 2 + (s.y - ey) ^ 2 + (s.z + 80 - ez) ^ 2
    s.vu = s.d2 < OR.DIST_MAX2 * 1.5
    if not s.vu then return true end
    local dens = s.d2 < 1300 * 1300 and 1 or 0.5
    OR.SolPoussiere(s.z)
    if s.chute then if s.k > 0.5 and now >= s.chute then Egrener(s, dt, dens) end
    elseif s.k > 0.02 and (s.k < 0.99 or s.al > 0.5) then Poussiere(s, dt, dens) end
    if not s.chute and s.k > 0.9 and s.voile ~= 0 and s.d2 < 1800 * 1800 then Couler(s, dt, dens) end
    return true
end

local function MajCercle(c, now)
    local t = now - c.t0
    if t > 6 then return false end
    OR.MajNappe(c.nappe, PH.nappe * Sortie(t / 0.8), 1 - Lisse((t - 3.5) / 2.2))
    return true
end

local function Maj(now, dt, ex, ey, ez)
    local n, marche, proche = #TOMBES, nil, 700 * 700
    if n > 0 then
        -- la fin d'un coup : un seul son pour tous
        pT:Set(TOMBES[1])
        pT.z = pT.z + 60
        if n >= 3 then OR.Son("phalange_fin", pT) else OR.Son("phalange_tombe", pT) end
        for i = n, 1, -1 do TOMBES[i] = nil end
    end
    for e, s in pairs(SOLDATS) do
        if not MajSoldat(e, s, now, dt, ex, ey, ez) then SOLDATS[e] = nil
        elseif s.vu and not s.chute and s.al > 0.6 and s.d2 < proche then marche, proche = s, s.d2 end
    end
    -- le pas du plus proche, pour toute la troupe
    if marche and now - dernierPas > 0.3 then
        dernierPas = now
        pT:SetUnpacked(marche.x, marche.y, marche.z + 20)
        OR.Son("phalange_pas", pT, Rand(95, 105))
    end
    for l, c in pairs(CERCLES) do
        if not MajCercle(c, now) then OR.RendreNappe(c.nappe) CERCLES[l] = nil end
    end
    if VISE and not IsValid(VISE.e) then VISE = nil end
    if next(SOLDATS) or next(CERCLES) then return true end
    if EM then EM:Finish() EM = nil end
    VISE = nil
    return false
end

-- ── ce que disent les entites et le serveur ─────────────────────────────────────────────────────
function SAKIN_PHALANGE.Naitre(e)
    local p, now = e:GetPos(), CurTime()
    SOLDATS[e] = { x = p.x, y = p.y, z = p.z, yaw = e:GetAngles().y, dx = 1, dy = 0, d = Rand(0, FOULEE), vit = 0, al = 0, att = 0, k = 0, f = 0, d2 = 0, grain = Rand(0, 9), acc = {} }
    OR.Reveiller()
    local l = e:GetLanceur()
    if not IsValid(l) or CERCLES[l] or now - e:GetDepuis() > 1 or e:GetDessous() then return end
    local c = l:GetPos()
    CERCLES[l] = { t0 = now, nappe = OR.NappeDoree(c, PH.nappe, 30, 9) }
    OR.Son("phalange_leve", c)
    util.ScreenShake(c, 2.4, 9, 0.7, 800)
end

function SAKIN_PHALANGE.Tomber(e)
    local s = SOLDATS[e]
    if not s or s.chute then return end
    if s.dort or not s.vu or s.k < 0.02 then SOLDATS[e] = nil return end
    s.chute = CurTime()
    TOMBES[#TOMBES + 1] = Vector(s.x, s.y, s.z)
end

-- Le coup visait `c`, le lanceur : une lame de sable se dresse entre lui et l'attaquant, du cote du garde qui l'a pris.
local function Lame(c, a)
    local q = c:GetPos()
    local dx, dy = a.x - q.x, a.y - q.y
    local l = sqrt(dx * dx + dy * dy)
    if l < 1 then dx, dy = 1, 0 else dx, dy = dx / l, dy / l end
    local em = Emettre(q)
    OR.SolPoussiere(q.z)
    for i = -5, 5 do
        local w = i / 5 * 0.95
        local ca, sa = cos(w), sin(w)
        local nx, ny = dx * ca - dy * sa, dx * sa + dy * ca
        local x, y = q.x + nx * 62, q.y + ny * 62
        for _ = 1, 3 do
            pT:SetUnpacked(x + Rand(-6, 6), y + Rand(-6, 6), q.z + Rand(0, 70))
            vT:SetUnpacked(nx * Rand(10, 70), ny * Rand(10, 70), Rand(120, 330))
            GrainMat(em, pT, vT, Rand(0.4, 0.8), Rand(3, 7), Rand(0.6, 1))
        end
        if i % 2 == 0 then Bouffee(x, y, q.z + 24, nx * 40, ny * 40, Rand(130, 220), Rand(0.5, 0.8), Rand(26, 36), Rand(70, 110), Rand(0.95, 1.1), Rand(150, 200), 1.4, 8) end
    end
end

-- Un coup s'ecrase sur sa garde.
function SAKIN_PHALANGE.Pare(e, c, a)
    if IsValid(c) and a and c ~= e and not c:IsDormant() then Lame(c, a) end
    local s = SOLDATS[e]
    if not s or s.chute or not s.vu then return end
    local dx, dy, em = s.dx, s.dy, Emettre(pT)
    s.choc = CurTime()
    pT:SetUnpacked(s.x + dx * 46, s.y + dy * 46, s.z + 84)
    OR.Son("phalange_pare", pT)
    -- des plaques arrachees
    for _ = 1, s.d2 < 1300 * 1300 and 6 or 2 do
        local l = Rand(-30, 30)
        pT:SetUnpacked(s.x + dx * 50 - dy * l, s.y + dy * 50 + dx * l, s.z + Rand(40, 130))
        vT:SetUnpacked(dx * Rand(60, 200) - dy * l * 4, dy * Rand(60, 200) + dx * l * 4, Rand(40, 220))
        Motte(em, pT, vT, Rand(0.7, 1.1), Rand(8, 17), Rand(0.5, 0.95))
    end
    for _ = 1, s.d2 < 1300 * 1300 and 34 or 14 do
        local l, v = Rand(-34, 34), Rand(90, 330)
        pT:SetUnpacked(s.x + dx * 46 - dy * l, s.y + dy * 46 + dx * l, s.z + Rand(20, 150))
        vT:SetUnpacked(dx * v - dy * l * 5, dy * v + dx * l * 5, Rand(-40, 220))
        GrainMat(em, pT, vT, Rand(0.4, 0.9), Rand(1.8, 5), Rand(0.5, 1))
    end
end

--- E donnerait-il un ordre maintenant ?
function SAKIN_PHALANGE.Commande() return VISE ~= nil and IsValid(VISE.e) end
function SAKIN_PHALANGE.Viser(genre, e) VISE = genre > 0 and { genre = genre, e = e } or nil end

net.Receive("Ark_Sakin_Phalange", function()
    if net.ReadUInt(1) == 0 then
        local e, c = net.ReadEntity(), net.ReadEntity()
        SAKIN_PHALANGE.Pare(e, c, net.ReadVector())
        return
    end
    local genre = net.ReadUInt(2)
    SAKIN_PHALANGE.Viser(genre, genre > 0 and net.ReadEntity() or nil)
end)

-- ════════════════════════════════════════════════════════════════════════
--  LE DESSIN
-- ════════════════════════════════════════════════════════════════════════
local COL = Color(255, 255, 255)
-- le fer d'un attaquant, chauffe au rouge
local matRouge = M.rampe and M.rampe.GetTexture and CreateMaterial("ArkSakinLanceRouge", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_sakin/arkaia_sakin_or_rampe2", ["$color"] = "[1 0.42 0.24]" }) or M.rampe

local matOeil = CreateMaterial("ArkSakinOeil", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$color"] = "[1 0.66 0.10]" })

-- Une matiere a la fois pour toute la troupe : quelques changements de materiau, pas cent.
local PASSES = { "rampe", "grain", "plaques2", "contour" }

-- Un soldat entre l'oeil et le joueur qui regarde ne lui bouche pas la vue : il s'efface jusqu'aux genoux.
local function Voiler(s, eye, px, py)
    local vx, vy = px - eye.x, py - eye.y
    local l2 = vx * vx + vy * vy
    if l2 > 600 * 600 then s.voile = 1 return end
    local k = l2 > 1 and clamp(((s.x - eye.x) * vx + (s.y - eye.y) * vy) / l2, 0, 1) or 0
    s.voile = Lisse((sqrt((s.x - eye.x - vx * k) ^ 2 + (s.y - eye.y - vy * k) ^ 2) - 48) / 40)
end

local function Couper(s)
    render.PushCustomClipPlane(HAUTZ, s.z - 3)
    s.coupe = s.f > 0 or s.voile < 1
    if s.coupe then render.PushCustomClipPlane(BASZ, -(s.z + (HAUT + 90) * min(1 - Lisse(s.f), 0.14 + 0.86 * s.voile))) end
end

-- Une passe de tout son corps ; sans le fer si `rouge` (il se dessine a part).
local OS = SAKIN_GARDIEN.OS
local function DessinerSoldat(s, cle, m, rouge)
    Couper(s)
    local g = s.g
    for i = 1, #OS - (rouge and 1 or 0) do
        cam.PushModelMatrix(g[OS[i][1]])
        m[OS[i][2]][cle]:Draw()
        cam.PopModelMatrix()
    end
    if s.coupe then render.PopCustomClipPlane() end
    render.PopCustomClipPlane()
end
local function DessinerPiece(s, os, piece)
    Couper(s)
    cam.PushModelMatrix(s.g[os])
    piece:Draw()
    cam.PopModelMatrix()
    if s.coupe then render.PopCustomClipPlane() end
    render.PopCustomClipPlane()
end

local function Anneau(x, y, z, r, larg, n)
    render.StartBeam(n + 1)
    for k = 0, n do
        local t = k / n * TAU
        pT:SetUnpacked(x + cos(t) * r, y + sin(t) * r, z)
        render.AddBeam(pT, larg, 0.5, COL)
    end
    render.EndBeam()
end

-- Le sable qui s'echappe de lui, de pres seulement : deux filets a chaque epaule et a chaque coude, qui s'effacent
-- avec la distance. Leur depart suit les bras.
local PRES = 900
local function Filets(s, now)
    local fondu = min(1, (1 - sqrt(s.d2) / PRES) * 3) * clamp(s.k * 10 - 9, 0, 1)
    if fondu <= 0.02 then return end
    local cr, cv, cb = OR.CouleurFilet()
    for i = 1, 4 do
        local q, n = s.g.coule, i * 3 - 2
        local px, py, pz, long = q[n], q[n + 1], q[n + 2], i % 2 == 1 and 46 or 34
        local bat = 0.8 + 0.2 * sin(now * 1.5 + i * 2.1 + s.grain)
        for f = 1, 2 do
            local g = i * 7 + f * 2.3 + s.grain
            local x0, y0 = px + 3 * sin(g * 3.1), py + 3 * sin(g * 1.7)
            local l, w = long * (0.65 + 0.35 * abs(sin(g))), 1.1 + 1.1 * abs(sin(g * 2.7))
            render.StartBeam(7)
            for k = 0, 6 do
                local u = k / 6
                local x, y = x0 - 16 * s.al * u * u + 1.6 * u * sin(u * 7 - now * 7 + g), y0 + 2.2 * u * sin(u * 5 - now * 6 + g * 2)
                pT:SetUnpacked(s.x + s.dx * x - s.dy * y, s.y + s.dy * x + s.dx * y, s.z + max(1, pz - l * u ^ 1.6))
                COL:SetUnpacked(cr, cv, cb, 255 * (1 - u) ^ 0.45 * (0.75 + 0.25 * sin(u * 12 - now * 10 + g)) * bat * fondu)
                render.AddBeam(pT, w * (1 + 0.5 * u), 0.5, COL)
            end
            render.EndBeam()
        end
    end
end

local function Vifs(s) return s.vu and s.k > 0.01 and s.f < 1 end

OR.Module("phalange", {
    maj = Maj,
    opaque = function()
        if not next(SOLDATS) and not next(CERCLES) then return end
        for _, c in pairs(CERCLES) do OR.DessinerNappe(c.nappe) end
        local now, m, det = CurTime(), nil, 3
        local eye, devant, moi = EyePos(), EyeVector(), LocalPlayer()
        local pos = IsValid(moi) and moi:GetPos() or eye
        for _, s in pairs(SOLDATS) do
            s.la = false
            if Vifs(s) then
                -- derriere la camera, rien ; le detail se decide pour chacun
                pT:SetUnpacked(s.x - eye.x, s.y - eye.y, s.z + 90 - eye.z)
                if pT:Dot(devant) > -170 then
                    s.la, s.det = true, OR.Detail(s.d2)
                    m, det = Mailles(), min(det, s.det)
                    Voiler(s, eye, pos.x, pos.y)
                    s.g = s.g or SAKIN_GARDIEN.Neuf()
                    SAKIN_GARDIEN.Poser(s.g, s, now, PH.arme, FOULEE)
                end
            end
        end
        if not m then return end
        local avant = render.EnableClipping(true)
        for n = 1, 4 do
            local cle = PASSES[n]
            local mat = cle == "contour" and OR.matContour or n == 1 and M.orFixe or M[cle]
            if mat and (det == 1 or n == 1 or n == 4) then
                local piece = n == 3 and "grain" or cle
                render.SetMaterial(mat)
                if n == 4 then render.CullMode(MATERIAL_CULLMODE_CW) end
                for _, s in pairs(SOLDATS) do
                    if s.la and (s.det == 1 or n == 1 or n == 4) then DessinerSoldat(s, piece, m, n == 1 and s.att >= 0.5) end
                end
                if n == 1 then
                    render.SetMaterial(matRouge)
                    for _, s in pairs(SOLDATS) do if s.la and s.att >= 0.5 then DessinerPiece(s, "lance", m.fer.rampe) end end
                    render.SetMaterial(matOeil)
                    for _, s in pairs(SOLDATS) do if s.la and s.d2 < 1700 * 1700 and s.k > 0.98 and s.f <= 0 and s.voile == 1 then DessinerPiece(s, "tete", m.yeux.rampe) end end
                end
                if n == 4 then render.CullMode(MATERIAL_CULLMODE_CCW) end
            end
        end
        render.EnableClipping(avant)
    end,
    translucide = function(now)
        render.SetMaterial(OR.matTrait)
        local cr, cv, cb = OR.CouleurFilet()
        -- son role, a ses pieds : or il garde, rouge il attaque
        for _, s in pairs(SOLDATS) do
            if Vifs(s) and not s.chute and s.k > 0.9 and s.d2 < 1600 * 1600 then
                if s.att > 0.5 then COL:SetUnpacked(226, 74, 44, 210) else COL:SetUnpacked(cr, cv, cb, 170) end
                Anneau(s.x, s.y, s.z + 3, 47, 5, 24)
                if s.la and s.d2 < PRES * PRES and s.voile == 1 then Filets(s, now) end
            end
        end
        -- ce que E ferait : le lanceur seul le voit
        local e = VISE and VISE.e
        if not IsValid(e) or e:IsDormant() then return end
        local p, g = e:GetPos(), VISE.genre
        if g == 1 then COL:SetUnpacked(226, 74, 44, 255)
        elseif g == 3 then COL:SetUnpacked(143, 208, 255, 255)
        else COL:SetUnpacked(255, 222, 150, 255) end
        local r = (g == 2 and 56 or 40) + 2.5 * sin(now * 6)
        Anneau(p.x, p.y, p.z + 4, r, 6, 28)
        Anneau(p.x, p.y, p.z + 4, r + 9, 2.5, 28)
    end,
})

