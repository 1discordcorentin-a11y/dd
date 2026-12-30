-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_hokai_fx.lua
-- ═══════════════════════════════════════════════════════════════
--  FUINJUTSU : HOKAI NO IN — rendu (sub_hokai_no_in)
-- ═══════════════════════════════════════════════════════════════
--
-- Noir et blanc : un sceau d'encre sur la poitrine de la cible, charge a
-- distance par une brume de chakra (celle de la recharge), puis detone.
--
-- Couches d'un sceau, chaque image :
--   · fissures : craquelures qui s'etendent sur le corps avec la charge
--     ($alphatestreference descend : elles "poussent"), encre puis lueur ;
--   · encre    : le sceau (ondes, medaillons 封, epines) ;
--   · lueur    : la meme figure en lumiere, qui pulse avec la charge ;
--   · halo, arcs sur le corps ;
--   · pendant la charge : l'aura de recharge du jeu sur le lanceur, et un
--     flux de brume qui part de ses mains et se tord jusqu'au sceau ;
--   · pierres qui levitent et sol qui craque a partir du palier 2.
-- Fissures, encre et lueur sont limitees aux pixels VISIBLES de la cible
-- (stencil), et ignorent la profondeur : la poitrine bombe devant le plan.
--
-- API (tout est pilote par cl_hokai_no_in.lua) :
--   F.Poser(cible, lanceur)          -> sceau
--   sceau.charge (0..1), sceau.canal (bool)
--   F.Detoner(sceau, puissance, local) local = ecran du lanceur/de la cible
--   F.Retirer(sceau)
--   F.Actif() : vrai tant qu'il reste quelque chose a dessiner
--
-- Zero allocation dans le dessin : vecteurs et couleurs de travail mutes en
-- place, points d'eclairs et brume prealloues par sceau, particules en reserve.

if not CLIENT then return end

ARK_HOKAI_FX = ARK_HOKAI_FX or {}
local F = ARK_HOKAI_FX

local sin, cos, abs, min, max, sqrt, floor, random, Rand = math.sin, math.cos, math.abs, math.min, math.max, math.sqrt, math.floor, math.random, math.Rand
local clamp, TAU, PI, exp = math.Clamp, math.pi * 2, math.pi, math.exp
local IsValid, CurTime = IsValid, CurTime

local T = "slayn/arkaia/arkaia_hokai/arkaia_hokai_"
local M = {
    encre = Material(T .. "sceau"),
    lueur = Material(T .. "sceau_lueur"),
    fissures = Material(T .. "fissures"),
    fissuresLueur = Material(T .. "fissures_lueur"),
    eclair = Material(T .. "eclair"),
    eclats = Material(T .. "eclats"),
    onde = Material(T .. "onde"),
    traits = Material(T .. "traits"),
    flash = Material(T .. "flash"),
    fumee = CreateMaterial("ArkHokaiFumee", "UnlitGeneric", {
        ["$basetexture"] = "particle/smokesprites0001", ["$translucent"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
    }),
    -- lueur ronde sans rayons (le flash, lui, a des rayons d'eclat)
    douce = CreateMaterial("ArkHokaiDouce", "UnlitGeneric", {
        ["$basetexture"] = "particle/particle_glow_04", ["$translucent"] = "1", ["$additive"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
    }),
}
-- item Workshop pas encore republie : jamais de damier violet. Les textures du
-- sceau manquantes prennent la lueur douce du jeu de base (effet discret, rien
-- ne casse) ; F.AssetsManquants le signale.
for _, k in ipairs({ "encre", "lueur", "fissures", "fissuresLueur", "eclair", "eclats", "onde", "traits", "flash" }) do
    if M[k]:IsError() then M[k] = M.douce F.AssetsManquants = true end
end
F.M = M

local PIERRES = {}
for i = 1, 20 do PIERRES[i] = string.format("models/slayn/arkaia/props/arkaia_lowpoly_rocks_-_3_%02d.mdl", i) end

local COMPRESSION = 0.16
local DIST_EFFETS = 2600 * 2600       -- au-dela : ni arcs, ni pierres, ni canal
local MAX_PIERRES, MAX_PARTS, MAX_ARCS = 12, 260, 24
-- charge : l'aura de recharge du chakra (deja au catalogue, la meme pour tous)
local PCF_CHAKRA = "arkaia_1_chakra_add"
local MAX_BRUME = 128

F.Sceaux = F.Sceaux or {}
local Sceaux = F.Sceaux

-- ── vecteurs et couleurs de travail ─────────────────────────────────────────
local UP = Vector(0, 0, 1)
local X1, Y1 = Vector(1, 0, 0), Vector(0, 1, 0)
local q1, q2, q3, q4 = Vector(), Vector(), Vector(), Vector()
local va, vb, vc, vd, ve = Vector(), Vector(), Vector(), Vector(), Vector()
local vEye = Vector()
local cBeam, cSprite, cQuad, cMesh = Color(255, 255, 255), Color(255, 255, 255), Color(255, 255, 255), Color(255, 255, 255)

local function Set(v, x, y, z) v.x, v.y, v.z = x, y, z return v end
local function Copier(dst, src) dst.x, dst.y, dst.z = src.x, src.y, src.z return dst end

-- ── os et repere de la poitrine ─────────────────────────────────────────────
local OS = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1",
             "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
             "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand" }
local function Os(ent)
    local mdl = ent:GetModel()
    local c = ent.ArkHokaiOs
    if c and c.mdl == mdl then return c end
    c = { mdl = mdl }
    for i, nom in ipairs(OS) do c[i] = ent:LookupBone(nom) or false end
    ent.ArkHokaiOs = c
    return c
end
local function PosOs(ent, idx, dst)
    if not idx then return false end
    local m = ent:GetBoneMatrix(idx)
    if not m then return false end
    local p = m:GetTranslation()
    dst.x, dst.y, dst.z = p.x, p.y, p.z
    return true
end

-- repere : s.c (centre, devant la poitrine), s.n (normale), s.u (haut), s.r (droite)
local sp2, sp4, cou, ga, dr = Vector(), Vector(), Vector(), Vector(), Vector()
local function Repere(s)
    local v = s.cible
    if not IsValid(v) then return false end
    local c = Os(v)
    if not (PosOs(v, c[1], sp2) and PosOs(v, c[3], cou) and PosOs(v, c[4], ga) and PosOs(v, c[5], dr)) then return false end
    if not PosOs(v, c[2], sp4) then Copier(sp4, sp2) end
    local u, r, n = s.u, s.r, s.n
    Set(u, cou.x - sp2.x, cou.y - sp2.y, cou.z - sp2.z) u:Normalize()
    Set(r, dr.x - ga.x, dr.y - ga.y, dr.z - ga.z) r:Normalize()
    -- n = u x r ; puis r = n x u (orthonormalise)
    Set(n, u.y * r.z - u.z * r.y, u.z * r.x - u.x * r.z, u.x * r.y - u.y * r.x) n:Normalize()
    Set(r, n.y * u.z - n.z * u.y, n.z * u.x - n.x * u.z, n.x * u.y - n.y * u.x) r:Normalize()
    Set(s.c, sp4.x * 0.55 + sp2.x * 0.45 + n.x * 6.5, sp4.y * 0.55 + sp2.y * 0.45 + n.y * 6.5,
        sp4.z * 0.55 + sp2.z * 0.45 + n.z * 6.5)
    return true
end

-- quad centre en c, axes r/u, demi-cote, rotation (radians)
local function Quad(c, r, u, demi, rot, col)
    local cr, sr = cos(rot) * demi, sin(rot) * demi
    local rx, ry, rz = r.x * cr + u.x * sr, r.y * cr + u.y * sr, r.z * cr + u.z * sr
    local ux, uy, uz = u.x * cr - r.x * sr, u.y * cr - r.y * sr, u.z * cr - r.z * sr
    Set(q1, c.x - rx + ux, c.y - ry + uy, c.z - rz + uz)
    Set(q2, c.x + rx + ux, c.y + ry + uy, c.z + rz + uz)
    Set(q3, c.x + rx - ux, c.y + ry - uy, c.z + rz - uz)
    Set(q4, c.x - rx - ux, c.y - ry - uy, c.z - rz - uz)
    render.DrawQuad(q1, q2, q3, q4, col)
end

-- ── eclairs : points prealloues, deplaces perpendiculairement ──────────────
local function Points(n)
    local t = { n = 0 }
    for i = 1, n + 1 do t[i] = Vector() end
    return t
end
local rngEtat = 1
local function Alea() rngEtat = (rngEtat * 16807) % 2147483647 return rngEtat / 2147483647 * 2 - 1 end
local function Eclair(pts, a, b, n, ampl, graine)
    local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
    local L = sqrt(dx * dx + dy * dy + dz * dz)
    if L < 1e-3 then pts.n = 0 return end
    local ix, iy, iz = dx / L, dy / L, dz / L
    -- p1 = dir x UP (ou x X si vertical) ; p2 = dir x p1
    local p1x, p1y, p1z = iy, -ix, 0
    local l1 = sqrt(p1x * p1x + p1y * p1y)
    if l1 < 1e-3 then p1x, p1y, p1z, l1 = 0, iz, -iy, sqrt(iz * iz + iy * iy) end
    p1x, p1y, p1z = p1x / l1, p1y / l1, p1z / l1
    local p2x, p2y, p2z = iy * p1z - iz * p1y, iz * p1x - ix * p1z, ix * p1y - iy * p1x
    rngEtat = graine % 2147483646 + 1
    local ox, oy = 0, 0
    for i = 0, n do
        local k = i / n
        local env = sin(k * PI) * ampl
        ox = ox * 0.45 + Alea() * 0.55
        oy = oy * 0.45 + Alea() * 0.55
        local p = pts[i + 1]
        p.x = a.x + dx * k + (p1x * ox + p2x * oy) * env
        p.y = a.y + dy * k + (p1y * ox + p2y * oy) * env
        p.z = a.z + dz * k + (p1z * ox + p2z * oy) * env
    end
    pts.n = n + 1
end
local function Faisceau(pts, largeur, r, g, b, a)
    local n = pts.n
    if n < 2 then return end
    cBeam.r, cBeam.g, cBeam.b, cBeam.a = r, g, b, a
    render.StartBeam(n)
    for i = 1, n do
        local k = (i - 1) / (n - 1)
        render.AddBeam(pts[i], largeur * (0.35 + 0.65 * sin(k * PI)), k * 2, cBeam)
    end
    render.EndBeam()
end

-- ── particules (reserve) ────────────────────────────────────────────────────
local Parts = F.Parts or {}
F.Parts = Parts
local nParts = 0
local function Particule(fumee, px, py, pz, vx, vy, vz, vie, t0, s0, s1, vrot, gris, a, frein, grav)
    local p
    if nParts < #Parts then p = Parts[nParts + 1]
    elseif #Parts < MAX_PARTS then p = { pos = Vector(), vel = Vector() } Parts[#Parts + 1] = p
    else return end
    nParts = nParts + 1
    Set(p.pos, px, py, pz) Set(p.vel, vx, vy, vz)
    p.fumee, p.vie, p.t0, p.s0, p.s1 = fumee, vie, t0, s0, s1
    p.rot, p.vrot, p.gris, p.a, p.frein, p.grav, p.case = Rand(0, 360), vrot, gris, a, frein, grav, random(0, 3)
end
local Ondes, Arcs = {}, {}
local nOndes, nArcs = 0, 0
local function Onde(px, py, pz, n, t0, vie, r0, r1, a)
    nOndes = nOndes + 1
    local o = Ondes[nOndes]
    if not o then o = { pos = Vector(), n = Vector() } Ondes[nOndes] = o end
    Set(o.pos, px, py, pz) Copier(o.n, n)
    o.t0, o.vie, o.r0, o.r1, o.a = t0, vie, r0, r1, a
end

-- ── un sceau ────────────────────────────────────────────────────────────────
function F.Poser(cible, lanceur)
    local t = CurTime()
    local s = { cible = cible, lanceur = lanceur, t0 = t, charge = 0, canal = false,
                c = Vector(), n = Vector(), u = Vector(), r = Vector(),
                arcs = {}, prochainArc = 0, pierres = {}, prochainePierre = 0,
                brume = {}, iBrume = 0, accBrume = 0, finBrume = 0 }
    for i = 1, 12 do s.arcs[i] = { a = Vector(), b = Vector(), g = 1, pts = Points(6) } end
    for i = 1, MAX_BRUME do s.brume[i] = { t0 = -1, vie = 1 } end
    Sceaux[#Sceaux + 1] = s
    if Repere(s) then
        local c, n, r, u = s.c, s.n, s.r, s.u
        for i = 1, 22 do
            local a, b, d = Rand(-1, 1), Rand(-1, 1), Rand(0.6, 1.6)
            local x, y, z = r.x * a + u.x * b + n.x * d, r.y * a + u.y * b + n.y * d, r.z * a + u.z * b + n.z * d
            local l = sqrt(x * x + y * y + z * z) + 1e-6
            local v = Rand(80, 240) / l
            Particule(false, c.x, c.y, c.z, x * v, y * v, z * v, Rand(0.5, 0.9), t, Rand(2, 5), Rand(1, 3), Rand(-400, 400), 10, 255, 1.5, 300)
        end
        Onde(c.x + n.x, c.y + n.y, c.z + n.z, n, t, 0.22, 3, 26, 150)
    end
    F.Brule = t
    return s
end

local function RetirerPierres(s)
    for _, p in ipairs(s.pierres) do if IsValid(p.m) then p.m:Remove() end end
end
-- l'aura se coupe par SA poignee : celle de la recharge du joueur continue
local function ArreterAura(s)
    if s.aura then
        if s.aura:IsValid() then s.aura:StopEmission() end
        s.aura = nil
    end
end
function F.Retirer(s)
    for i = #Sceaux, 1, -1 do if Sceaux[i] == s then table.remove(Sceaux, i) end end
    RetirerPierres(s)
    ArreterAura(s)
end

function F.Detoner(s, puissance, ecranLocal)
    s.detone = CurTime()
    s.puissance = clamp(puissance or s.charge, 0, 1)
    s.ecranLocal = ecranLocal
    s.canal = false
    ArreterAura(s)
end

-- explosion (a detone + compression)
local function Exploser(s, t)
    s.explose = true
    local c, n, k = s.c, s.n, s.puissance
    local sol = IsValid(s.cible) and s.cible:GetPos() or c
    Onde(c.x, c.y, c.z, n, t, 0.55, 20, 260 + 340 * k, 255)
    Onde(sol.x, sol.y, sol.z + 3, UP, t, 0.8, 30, 380 + 420 * k, 230)
    Onde(c.x, c.y, c.z, UP, t + 0.05, 0.6, 20, 300 + 300 * k, 180)
    F.Flash = { x = c.x, y = c.y, z = c.z, t0 = t, vie = 0.55, taille = 260 + 520 * k }
    for i = 1, floor(30 + 60 * k) do
        local x, y, z = Rand(-1, 1), Rand(-1, 1), Rand(-0.35, 1)
        local l = sqrt(x * x + y * y + z * z) + 1e-6
        x, y, z = x / l + n.x * 0.6, y / l + n.y * 0.6, z / l + n.z * 0.6
        local v = Rand(350, 1150) * (0.6 + 0.6 * k) / (sqrt(x * x + y * y + z * z) + 1e-6)
        Particule(false, c.x, c.y, c.z, x * v, y * v, z * v, Rand(0.9, 1.8), t, Rand(7, 20), Rand(3, 9), Rand(-600, 600), 8, 255, 1.2, 520)
    end
    for i = 1, floor(16 + 18 * k) do
        local a = Rand(0, TAU)
        local cx, cy = cos(a), sin(a)
        local v = Rand(260, 700)
        local d = Rand(20, 60)
        Particule(true, sol.x + cx * d, sol.y + cy * d, sol.z + Rand(5, 30), cx * v, cy * v, Rand(10, 70),
            Rand(1.4, 2.4), t + Rand(0.08, 0.2), Rand(26, 44), Rand(110, 210), Rand(-30, 30), Rand(185, 225), Rand(80, 140), 2.6, 0)
    end
    for i = 1, 8 do
        Particule(true, c.x + Rand(-20, 20), c.y + Rand(-20, 20), c.z + Rand(-20, 20), Rand(-120, 120), Rand(-120, 120), Rand(140, 320),
            Rand(1.0, 1.8), t + Rand(0.1, 0.2), Rand(26, 44), Rand(90, 170), Rand(-40, 40), Rand(200, 235), Rand(70, 120), 2.0, 0)
    end
    for i = 1, 16 do
        if nArcs >= MAX_ARCS then break end
        nArcs = nArcs + 1
        local a = Arcs[nArcs]
        if not a then a = { a = Vector(), b = Vector(), pts = Points(9) } Arcs[nArcs] = a end
        local x, y, z = Rand(-1, 1), Rand(-1, 1), Rand(-1, 1)
        local l = sqrt(x * x + y * y + z * z) + 1e-6
        local L = Rand(90, 260) * (0.6 + 0.6 * k) / l
        Copier(a.a, c) Set(a.b, c.x + x * L, c.y + y * L, c.z + z * L)
        a.t0, a.vie, a.graine = t, Rand(0.15, 0.35), random(1, 99999)
    end
    for _, p in ipairs(s.pierres) do
        local dx, dy = p.pos.x - c.x, p.pos.y - c.y
        local l = sqrt(dx * dx + dy * dy) + 1e-6
        local v = Rand(500, 1100)
        p.vel = Vector(dx / l * v, dy / l * v, Rand(250, 600))
        p.vrot = AngleRand()
    end
    s.finExplosion = t + 4
    F.Empreinte = { pos = Vector(sol.x, sol.y, sol.z + 0.8), t0 = t, vie = 7, taille = 70 + 90 * k }
    if s.ecranLocal then
        F.Impact = { t0 = t }
        util.ScreenShake(c, 6 + 10 * k, 20, 0.9, 900)
    else
        util.ScreenShake(c, 3 + 5 * k, 20, 0.7, 900)
    end
end

-- pierres : une creee par image au plus (SetModel est synchrone)
local function MajPierres(s, t, dt, proche)
    local k = clamp((s.charge - 0.25) / 0.75, 0, 1)
    local voulu = (s.detone or not proche) and #s.pierres or min(MAX_PIERRES, floor(k * MAX_PIERRES + 0.5))
    if #s.pierres < voulu and s.prochainePierre <= t then
        s.prochainePierre = t + 0.05
        local m = ClientsideModel(PIERRES[random(1, 20)], RENDERGROUP_OPAQUE)
        if IsValid(m) then
            local mn, mx = m:GetModelBounds()
            local taille = max(1, mx:Distance(mn))
            m:SetModelScale(Rand(7, 19) / taille, 0)
            s.pierres[#s.pierres + 1] = { m = m, a = Rand(0, TAU), rr = Rand(55, 150), h = Rand(18, 95), ph = Rand(0, TAU),
                vrot = AngleRand() * 0.25, ang = AngleRand(), t0 = t, sol = s.cible:GetPos().z, pos = Vector() }
        end
    end
    local base = s.cible:GetPos()
    for _, p in ipairs(s.pierres) do
        if IsValid(p.m) then
            if p.vel then
                p.vel.z = p.vel.z - 600 * dt
                p.pos.x, p.pos.y, p.pos.z = p.pos.x + p.vel.x * dt, p.pos.y + p.vel.y * dt, p.pos.z + p.vel.z * dt
                if p.pos.z < p.sol + 2 then p.pos.z = p.sol + 2 p.vel:Mul(0.4) p.vel.z = -p.vel.z * 0.3 end
                p.ang.p, p.ang.y, p.ang.r = p.ang.p + p.vrot.p * dt * 6, p.ang.y + p.vrot.y * dt * 6, p.ang.r + p.vrot.r * dt * 6
            else
                local mont = clamp((t - p.t0) / 1.4, 0, 1)
                mont = mont * mont * (3 - 2 * mont)
                local tr = (0.6 + 2.4 * s.charge) * mont
                local a = p.a + t * 0.12
                Set(p.pos, base.x + cos(a) * p.rr, base.y + sin(a) * p.rr,
                    p.sol + 2 + p.h * mont + sin(t * 1.7 + p.ph) * 4 + Rand(-tr, tr))
                p.ang.p, p.ang.y, p.ang.r = p.ang.p + p.vrot.p * dt, p.ang.y + p.vrot.y * dt, p.ang.r + p.vrot.r * dt
            end
            p.m:SetPos(p.pos)
            p.m:SetAngles(p.ang)
        end
    end
end

-- brume : l'aura de recharge sur le lanceur tant qu'il charge, et des volutes
-- emises a cadence fixe (leur trajet mains -> sceau se calcule au dessin).
-- Plus le sceau est loin, plus le trajet dure ; la cadence reste sous la reserve.
local function MajBrume(s, t, dt, proche)
    local l = s.lanceur
    if not (s.canal and not s.detone and proche and IsValid(l)) then
        ArreterAura(s)
        s.accBrume = 0
        return
    end
    if not (s.aura and s.aura:IsValid()) then
        s.aura = CreateParticleSystem(l, PCF_CHAKRA, PATTACH_ABSORIGIN_FOLLOW, 0)
    end
    local k = s.charge
    local fv = clamp((s.longueurBrume or 250) / 350, 1, 2.2)
    local cadence = min((90 + 70 * k) * fv, MAX_BRUME * 0.85 / (0.7 * fv))
    s.accBrume = s.accBrume + dt * cadence
    while s.accBrume >= 1 do
        s.accBrume = s.accBrume - 1
        s.iBrume = s.iBrume % MAX_BRUME + 1
        local b = s.brume[s.iBrume]
        b.t0 = t - s.accBrume / cadence
        b.vie = (Rand(0.55, 0.7) - 0.12 * k) * fv
        b.off, b.ph, b.spin = Rand(2, 12), Rand(0, TAU), Rand(4, 7.5)
        b.taille, b.rot, b.vrot, b.teinte = Rand(10, 18), Rand(0, TAU), Rand(-2.5, 2.5), Rand(0.7, 1)
    end
    s.finBrume = t + 0.75 * fv
end

-- ── mise a jour (Think) ─────────────────────────────────────────────────────
local dernier = 0
function F.Maj()
    local t = CurTime()
    local dt = clamp(t - dernier, 0, 0.1)
    dernier = t
    Copier(vEye, EyePos())
    for i = #Sceaux, 1, -1 do
        local s = Sceaux[i]
        local ok = IsValid(s.cible)
        if ok and s.detone and not s.explose and t >= s.detone + COMPRESSION then
            Repere(s)
            Exploser(s, t)
        end
        if ok then
            local proche = s.cible:GetPos():DistToSqr(vEye) < DIST_EFFETS
            MajPierres(s, t, dt, proche)
            MajBrume(s, t, dt, proche)
        end
        if (s.finExplosion and t > s.finExplosion) or (not ok and not s.explose) then F.Retirer(s) end
    end
    local i = 1
    while i <= nParts do
        local p = Parts[i]
        if t - p.t0 > p.vie then
            Parts[i], Parts[nParts] = Parts[nParts], Parts[i]
            nParts = nParts - 1
        else
            if t >= p.t0 then
                local f = exp(-p.frein * dt)
                local v = p.vel
                v.x, v.y, v.z = v.x * f, v.y * f, v.z * f - p.grav * dt
                p.pos.x, p.pos.y, p.pos.z = p.pos.x + v.x * dt, p.pos.y + v.y * dt, p.pos.z + v.z * dt
                p.rot = p.rot + p.vrot * dt
            end
            i = i + 1
        end
    end
end

function F.Actif()
    return #Sceaux > 0 or nParts > 0 or nOndes > 0 or nArcs > 0 or F.Flash ~= nil or F.Empreinte ~= nil or F.Impact ~= nil
end

-- ── stencil : pixels visibles de la cible ───────────────────────────────────
local function Stencil(s)
    render.SetStencilWriteMask(0xFF) render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.OverrideColorWriteEnable(true, false)
    s.cible:DrawModel()
    render.OverrideColorWriteEnable(false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    cam.IgnoreZ(true)
end
local function FinStencil()
    cam.IgnoreZ(false)
    render.SetStencilEnable(false)
end
-- le sceau ne se voit que de face
local function Face(s)
    local dx, dy, dz = vEye.x - s.c.x, vEye.y - s.c.y, vEye.z - s.c.z
    local l = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
    return clamp(((dx * s.n.x + dy * s.n.y + dz * s.n.z) / l - 0.05) * 3, 0, 1)
end

-- ── dessin opaque : empreinte, sol, fissures et encre ──────────────────────
function F.DessinerOpaque()
    local t = CurTime()
    Copier(vEye, EyePos())
    local e = F.Empreinte
    if e then
        local age = t - e.t0
        if age > e.vie then F.Empreinte = nil else
            local a = clamp(1 - (age - e.vie * 0.6) / (e.vie * 0.4), 0, 1)
            M.fissures:SetFloat("$alphatestreference", 0.06 + 0.9 * (1 - a))
            render.SetMaterial(M.fissures)
            cQuad.r, cQuad.g, cQuad.b, cQuad.a = 16, 8, 8, 255
            Quad(e.pos, X1, Y1, e.taille * 1.6, 1.1, cQuad)
            render.SetMaterial(M.encre)
            cQuad.r, cQuad.g, cQuad.b, cQuad.a = 255, 255, 255, 235 * a
            Set(va, e.pos.x, e.pos.y, e.pos.z + 0.3)
            Quad(va, X1, Y1, e.taille * (1 + 0.04 * min(age, 1)), 0.4, cQuad)
        end
    end
    for _, s in ipairs(Sceaux) do
        if not s.explose and IsValid(s.cible) and s.cible:GetPos():DistToSqr(vEye) < DIST_EFFETS and Repere(s) then
            local age = t - s.t0
            local pose = clamp(age / 0.32, 0, 1)
            pose = 1 - (1 - pose) ^ 3
            local comp = s.detone and clamp((t - s.detone) / COMPRESSION, 0, 1) or 0
            local k = s.charge
            local ks = clamp((k - 0.2) / 0.8, 0, 1)
            if ks > 0 then
                local base = s.cible:GetPos()
                s.solZ = s.solZ or base.z
                M.fissures:SetFloat("$alphatestreference", 1 - 0.93 * ks)
                render.SetMaterial(M.fissures)
                cQuad.r, cQuad.g, cQuad.b, cQuad.a = 16, 8, 8, 255
                Set(va, base.x, base.y, s.solZ + 0.6)
                Quad(va, X1, Y1, 50 + 150 * ks, 0.7, cQuad)
            end
            local face = Face(s)
            if face > 0 then
                Stencil(s)
                local kf = clamp(k * 1.05, 0, 1)
                s.refFis = 1 - 0.92 * (0.05 + 0.95 * kf)
                s.demiFis = (14 + 36 * kf) * pose
                M.fissures:SetFloat("$alphatestreference", s.refFis)
                render.SetMaterial(M.fissures)
                cQuad.r, cQuad.g, cQuad.b, cQuad.a = 14, 6, 6, 255 * face
                Quad(s.c, s.r, s.u, s.demiFis, 0.3, cQuad)
                render.SetMaterial(M.encre)
                cQuad.r, cQuad.g, cQuad.b, cQuad.a = 255, 255, 255, 255 * pose * face
                local demi = (14.5 + 2 * k) * (0.45 + 0.55 * pose) * (1 - 0.45 * comp)
                Set(va, s.c.x + s.n.x * 0.2, s.c.y + s.n.y * 0.2, s.c.z + s.n.z * 0.2)
                Quad(va, s.r, s.u, demi, (1 - pose) * 0.6 + t * (0.05 + 0.25 * k) * (s.canal and 1 or 0.3), cQuad)
                FinStencil()
            end
        end
    end
end

-- ── dessin translucide : lueurs, arcs, brume, particules, ondes, eclat ─────
local function ParLaDistance(a, b)
    return a.pos:DistToSqr(vEye) > b.pos:DistToSqr(vEye)
end
local trie = {}

-- s'efface pres de l'oeil : la camera du lanceur est juste derriere ses mains,
-- les volutes empilees devant l'objectif l'aveugleraient
local function Pres(x, y, z)
    local ex, ey, ez = x - vEye.x, y - vEye.y, z - vEye.z
    return clamp((sqrt(ex * ex + ey * ey + ez * ez) - 24) / 80, 0, 1)
end

-- flux de brume : chaque volute suit l'axe mains -> sceau en spirale, lente a
-- la sortie des mains, aspiree vers la fin ; bleu du chakra qui blanchit en
-- entrant dans le sceau. Deux couches en un maillage chacune, quads tournes
-- face a la camera : la fumee (lisible sur un fond clair), puis son coeur en
-- lumiere. Les positions sont calculees une fois, dans la reserve du sceau.
local function DessinerBrume(s, t, A)
    local B = s.c
    local dx, dy, dz = B.x - A.x, B.y - A.y, B.z - A.z
    local L = sqrt(dx * dx + dy * dy + dz * dz)
    s.longueurBrume = L
    if L < 4 then return end
    local ix, iy, iz = dx / L, dy / L, dz / L
    local p1x, p1y, p1z = iy, -ix, 0
    local l1 = sqrt(p1x * p1x + p1y * p1y)
    if l1 < 1e-3 then p1x, p1y, l1 = 1, 0, 1 end
    p1x, p1y = p1x / l1, p1y / l1
    local p2x, p2y, p2z = iy * p1z - iz * p1y, iz * p1x - ix * p1z, ix * p1y - iy * p1x
    -- repere face camera, commun au flux
    local nx, ny, nz = vEye.x - (A.x + B.x) * 0.5, vEye.y - (A.y + B.y) * 0.5, vEye.z - (A.z + B.z) * 0.5
    local nl = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    nx, ny, nz = nx / nl, ny / nl, nz / nl
    local rx, ry = ny, -nx
    local rl = sqrt(rx * rx + ry * ry) + 1e-6
    rx, ry = rx / rl, ry / rl
    local ux, uy, uz = ry * nz, -rx * nz, rx * ny - ry * nx
    local k = s.charge
    local n = 0
    for i = 1, MAX_BRUME do
        local b = s.brume[i]
        local age = t - b.t0
        b.vivant = age >= 0 and age < b.vie
        if b.vivant then
            n = n + 1
            local u = age / b.vie
            local ue = u ^ 1.15
            local env = sin(PI * (0.15 + 0.85 * ue))
            local ang = b.ph + b.spin * age
            local ray = b.off * (0.8 + 0.8 * k) * env
            local ca, sa = cos(ang) * ray, sin(ang) * ray
            local arc = L * 0.07 * sin(ue * PI)
            b.x = A.x + dx * ue + p1x * ca + p2x * sa
            b.y = A.y + dy * ue + p1y * ca + p2y * sa
            b.z = A.z + dz * ue + p1z * ca + p2z * sa + arc
            b.tl = b.taille * (0.7 + 0.5 * sin(PI * min(1, ue * 1.2))) * (0.85 + 0.35 * k) * (1 - 0.35 * ue * ue * ue)
            -- (teinte <= 1 : une couleur de sommet au-dela de 255 deborde)
            b.f = clamp(u / 0.1, 0, 1) * clamp((1 - u) / 0.1, 0, 1) * b.teinte * Pres(b.x, b.y, b.z)
            b.ue = ue
            b.ro = b.rot + b.vrot * age
        end
    end
    if n == 0 then return end
    -- lueur douce aux mains
    render.SetMaterial(M.douce)
    local g = (0.28 + 0.18 * k) * (0.85 + 0.15 * sin(t * 7)) * Pres(A.x, A.y, A.z)
    cSprite.r, cSprite.g, cSprite.b, cSprite.a = 70 * g, 115 * g, 255 * g, 255
    local f = 26 + 22 * k
    render.DrawSprite(A, f, f, cSprite)
    -- coeur continu : des lueurs serrees le long du trajet, qui ondulent
    local nc = 22
    local cv = (0.11 + 0.12 * k)
    local tc = 9 + 7 * k
    for i = 0, nc do
        local ue = i / nc
        local env = sin(PI * ue) * (2.5 + 3 * k)
        local o1, o2 = sin(ue * 7 + t * 5) * env, cos(ue * 5 - t * 4) * env
        Set(va, A.x + dx * ue + p1x * o1 + p2x * o2, A.y + dy * ue + p1y * o1 + p2y * o2,
            A.z + dz * ue + p1z * o1 + p2z * o2 + L * 0.07 * sin(ue * PI))
        local cp = cv * Pres(va.x, va.y, va.z)
        cSprite.r, cSprite.g, cSprite.b = (60 + 150 * ue) * cp, (100 + 130 * ue) * cp, 255 * cp
        render.DrawSprite(va, tc, tc, cSprite)
    end
    for couche = 1, 2 do
        local fumee = couche == 1
        render.SetMaterial(fumee and M.fumee or M.douce)
        mesh.Begin(MATERIAL_QUADS, n)
        for i = 1, MAX_BRUME do
            local b = s.brume[i]
            if b.vivant then
                local ue, cr_, cg_, a, taille
                ue = b.ue
                if fumee then
                    cr_, cg_ = 118 + 70 * ue, 158 + 52 * ue
                    a = 255 * (0.28 + 0.2 * k) * b.f
                    taille = b.tl
                else
                    cr_, cg_ = (60 + 140 * ue) * b.f, (100 + 120 * ue) * b.f
                    a = 255 * (0.09 + 0.1 * k) * b.f
                    taille = b.tl
                end
                local cr, sr = cos(b.ro) * taille, sin(b.ro) * taille
                local ax, ay, az = rx * cr + ux * sr, ry * cr + uy * sr, uz * sr
                local bx, by, bz = ux * cr - rx * sr, uy * cr - ry * sr, uz * cr
                local px, py, pz = b.x, b.y, b.z
                local cb = fumee and 255 or 255 * b.f
                Set(q1, px - ax + bx, py - ay + by, pz - az + bz)
                Set(q2, px + ax + bx, py + ay + by, pz + az + bz)
                Set(q3, px + ax - bx, py + ay - by, pz + az - bz)
                Set(q4, px - ax - bx, py - ay - by, pz - az - bz)
                mesh.Position(q1) mesh.TexCoord(0, 0, 0) mesh.Color(cr_, cg_, cb, a) mesh.AdvanceVertex()
                mesh.Position(q2) mesh.TexCoord(0, 1, 0) mesh.Color(cr_, cg_, cb, a) mesh.AdvanceVertex()
                mesh.Position(q3) mesh.TexCoord(0, 1, 1) mesh.Color(cr_, cg_, cb, a) mesh.AdvanceVertex()
                mesh.Position(q4) mesh.TexCoord(0, 0, 1) mesh.Color(cr_, cg_, cb, a) mesh.AdvanceVertex()
            end
        end
        mesh.End()
    end
end

function F.DessinerTranslucide()
    local t = CurTime()
    Copier(vEye, EyePos())
    for _, s in ipairs(Sceaux) do
        if not s.explose and IsValid(s.cible) and s.cible:GetPos():DistToSqr(vEye) < DIST_EFFETS and Repere(s) then
            local age = t - s.t0
            local k = s.charge
            local comp = s.detone and clamp((t - s.detone) / COMPRESSION, 0, 1) or 0
            local brule = clamp(1 - age / 0.6, 0, 1)
            local pulse = 0.5 + 0.5 * sin(t * (3 + 9 * k))
            local int = clamp(0.18 + 0.82 * k + brule * 0.9 + comp * 1.5, 0, 2.2)
            int = int * (0.75 + 0.25 * pulse) * (s.canal and (0.92 + 0.16 * sin(t * 9)) or 1)
            local face = Face(s)
            local rot = t * (0.05 + 0.25 * k) * (s.canal and 1 or 0.3)
            if face > 0 then
                Stencil(s)
                render.SetMaterial(M.lueur)
                local v = clamp(255 * int * face, 0, 255)
                cQuad.r, cQuad.g, cQuad.b, cQuad.a = v, v, v, 255
                local demi = (14.5 + 2 * k) * (1 - 0.45 * comp)
                Set(va, s.c.x + s.n.x * 0.4, s.c.y + s.n.y * 0.4, s.c.z + s.n.z * 0.4)
                Quad(va, s.r, s.u, demi, rot, cQuad)
                if int > 1 then Quad(va, s.r, s.u, demi, rot, cQuad) end
                if s.refFis and k > 0.02 then
                    M.fissuresLueur:SetFloat("$alphatestreference", s.refFis)
                    render.SetMaterial(M.fissuresLueur)
                    local fv = clamp((0.25 + 0.75 * k) * (0.7 + 0.3 * pulse) * face * (1 + comp) * 255, 0, 255)
                    cQuad.r, cQuad.g, cQuad.b = fv, fv, fv
                    Quad(s.c, s.r, s.u, s.demiFis, 0.3, cQuad)
                end
                FinStencil()
            end
            -- halo
            render.SetMaterial(M.flash)
            local hv = clamp((0.15 + 0.6 * k + brule + comp * 2) * 160, 0, 255)
            cSprite.r, cSprite.g, cSprite.b, cSprite.a = hv, hv, hv, 255
            local ht = (18 + 70 * k + 40 * brule) * (1 + 1.2 * comp)
            Set(va, s.c.x + s.n.x * 3, s.c.y + s.n.y * 3, s.c.z + s.n.z * 3)
            render.DrawSprite(va, ht, ht, cSprite)
            -- arcs sur le corps (regeneres a cadence fixe)
            local nA = min(12, floor(1 + 9 * k))
            if t >= s.prochainArc then
                s.prochainArc = t + 0.055
                for i = 1, nA do
                    local a = s.arcs[i]
                    local ang = Rand(0, TAU)
                    local ca, sa, sn = cos(ang), sin(ang), Rand(-0.1, 0.5)
                    local L = Rand(8, 16 + 34 * k)
                    Set(a.a, s.c.x + s.n.x * 1.5, s.c.y + s.n.y * 1.5, s.c.z + s.n.z * 1.5)
                    Set(a.b, s.c.x + (s.r.x * ca + s.u.x * sa + s.n.x * sn) * L,
                        s.c.y + (s.r.y * ca + s.u.y * sa + s.n.y * sn) * L,
                        s.c.z + (s.r.z * ca + s.u.z * sa + s.n.z * sn) * L)
                    a.g = random(1, 99999)
                    a.L = L
                end
                s.nArcs = nA
            end
            render.SetMaterial(M.eclair)
            for i = 1, s.nArcs or 0 do
                local a = s.arcs[i]
                Eclair(a.pts, a.a, a.b, 6, a.L * 0.22, a.g)
                Faisceau(a.pts, 1.6 + 2.4 * k, 235, 238, 255, 255)
            end
            -- brume mains -> sceau (les volutes deja parties finissent leur trajet)
            local l = s.lanceur
            if t < s.finBrume and IsValid(l) then
                local c = Os(l)
                if PosOs(l, c[6], vb) and PosOs(l, c[7], vc) then
                    Set(vd, (vb.x + vc.x) * 0.5, (vb.y + vc.y) * 0.5, (vb.z + vc.z) * 0.5)
                    DessinerBrume(s, t, vd)
                end
            end
        end
    end
    -- particules : fumee triee, puis eclats d'encre en un seul maillage
    local nt = 0
    for i = 1, nParts do
        local p = Parts[i]
        if p.fumee and t >= p.t0 then nt = nt + 1 trie[nt] = p end
    end
    for i = nt + 1, #trie do trie[i] = nil end
    if nt > 1 then table.sort(trie, ParLaDistance) end
    if nt > 0 then
        render.SetMaterial(M.fumee)
        for i = 1, nt do
            local p = trie[i]
            local k = clamp((t - p.t0) / p.vie, 0, 1)
            local taille = p.s0 + (p.s1 - p.s0) * (1 - (1 - k) ^ 2)
            cSprite.r, cSprite.g, cSprite.b = p.gris, p.gris, p.gris
            cSprite.a = p.a * (1 - k) ^ 1.4 * clamp(k * 12, 0, 1)
            render.DrawSprite(p.pos, taille, taille, cSprite)
        end
    end
    local ne = 0
    for i = 1, nParts do if not Parts[i].fumee then ne = ne + 1 end end
    if ne > 0 then
        render.SetMaterial(M.eclats)
        mesh.Begin(MATERIAL_QUADS, ne)
        for i = 1, nParts do
            local p = Parts[i]
            if not p.fumee then
                local k = clamp((t - p.t0) / p.vie, 0, 1)
                local taille = p.s0 + (p.s1 - p.s0) * (1 - (1 - k) ^ 2)
                local a = 255 * (1 - k ^ 3)
                local cx, cy = (p.case % 2) * 0.5, floor(p.case / 2) * 0.5
                -- repere face camera
                local nx, ny, nz = vEye.x - p.pos.x, vEye.y - p.pos.y, vEye.z - p.pos.z
                local nl = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
                nx, ny, nz = nx / nl, ny / nl, nz / nl
                local rx, ry = ny, -nx
                local rl = sqrt(rx * rx + ry * ry) + 1e-6
                rx, ry = rx / rl, ry / rl
                local ux, uy, uz = ry * nz, -rx * nz, rx * ny - ry * nx
                local rr = math.rad(p.rot)
                local cr, sr = cos(rr) * taille, sin(rr) * taille
                local ax, ay, az = rx * cr + ux * sr, ry * cr + uy * sr, uz * sr
                local bx, by, bz = ux * cr - rx * sr, uy * cr - ry * sr, uz * cr
                local px, py, pz = p.pos.x, p.pos.y, p.pos.z
                Set(q1, px - ax + bx, py - ay + by, pz - az + bz)
                Set(q2, px + ax + bx, py + ay + by, pz + az + bz)
                Set(q3, px + ax - bx, py + ay - by, pz + az - bz)
                Set(q4, px - ax - bx, py - ay - by, pz - az - bz)
                mesh.Position(q1) mesh.TexCoord(0, cx, cy) mesh.Color(0, 0, 0, a) mesh.AdvanceVertex()
                mesh.Position(q2) mesh.TexCoord(0, cx + 0.5, cy) mesh.Color(0, 0, 0, a) mesh.AdvanceVertex()
                mesh.Position(q3) mesh.TexCoord(0, cx + 0.5, cy + 0.5) mesh.Color(0, 0, 0, a) mesh.AdvanceVertex()
                mesh.Position(q4) mesh.TexCoord(0, cx, cy + 0.5) mesh.Color(0, 0, 0, a) mesh.AdvanceVertex()
            end
        end
        mesh.End()
    end
    -- empreinte qui s'eteint
    local e = F.Empreinte
    if e then
        local v = clamp(1 - (t - e.t0) / 2.2, 0, 1) ^ 2 * 255
        if v > 1 then
            render.SetMaterial(M.lueur)
            cQuad.r, cQuad.g, cQuad.b, cQuad.a = v, v, v, 255
            Set(va, e.pos.x, e.pos.y, e.pos.z + 0.6)
            Quad(va, X1, Y1, e.taille, 0.4, cQuad)
        end
    end
    -- arcs d'explosion
    if nArcs > 0 then
        render.SetMaterial(M.eclair)
        local i = 1
        while i <= nArcs do
            local a = Arcs[i]
            local age = t - a.t0
            if age > a.vie then
                Arcs[i], Arcs[nArcs] = Arcs[nArcs], Arcs[i]
                nArcs = nArcs - 1
            else
                local k = age / a.vie
                local f = min(1, k * 3)
                Set(ve, a.a.x + (a.b.x - a.a.x) * f, a.a.y + (a.b.y - a.a.y) * f, a.a.z + (a.b.z - a.a.z) * f)
                Eclair(a.pts, a.a, ve, 9, a.a:Distance(ve) * 0.18, a.graine + floor(age * 25))
                Faisceau(a.pts, 5 * (1 - k), 255, 255, 255, 255 * (1 - k))
                i = i + 1
            end
        end
    end
    -- ondes
    if nOndes > 0 then
        render.SetMaterial(M.onde)
        local i = 1
        while i <= nOndes do
            local o = Ondes[i]
            local age = t - o.t0
            if age > o.vie then
                Ondes[i], Ondes[nOndes] = Ondes[nOndes], Ondes[i]
                nOndes = nOndes - 1
            else
                if age >= 0 then
                    local k = age / o.vie
                    local r = o.r0 + (o.r1 - o.r0) * (1 - (1 - k) ^ 3)
                    local v = o.a * (1 - k) ^ 1.5
                    cSprite.r, cSprite.g, cSprite.b, cSprite.a = v, v, v, 255
                    render.DrawQuadEasy(o.pos, o.n, r * 2, r * 2, cSprite, 0)
                end
                i = i + 1
            end
        end
    end
    -- grand eclat
    local f = F.Flash
    if f then
        local age = t - f.t0
        if age > f.vie then F.Flash = nil else
            local k = age / f.vie
            render.SetMaterial(M.flash)
            local v = 255 * (1 - k) ^ 2
            cSprite.r, cSprite.g, cSprite.b, cSprite.a = v, v, v, 255
            local tl = f.taille * (0.6 + 0.8 * k)
            Set(va, f.x, f.y, f.z)
            render.DrawSprite(va, tl, tl, cSprite)
            render.DrawSprite(va, tl * 0.4, tl * 0.4, cSprite)
        end
    end
end

-- ── ecran (lanceur et cible seulement) ──────────────────────────────────────
local cmImpact = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = -0.08, ["$pp_colour_contrast"] = 2.4, ["$pp_colour_colour"] = 0,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local cmGris = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local cTraits, cVoile = Color(255, 255, 255, 255), Color(255, 255, 255, 255)

-- tension : desaturation douce pendant la charge (0..1)
function F.Ecran(tension)
    local t = CurTime()
    local im = F.Impact
    local age = im and (t - im.t0) or 99
    if age > 1 then F.Impact = nil end
    tension = tension or 0
    local sat, con, bri = 1 - 0.55 * tension, 1 + 0.25 * tension, -0.02 * tension
    local w, h = ScrW(), ScrH()
    if age < 0.07 then
        -- image d'impact : noir et blanc tres contraste, puis inversion (1 - ecran)
        DrawColorModify(cmImpact)
        cam.Start2D()
        render.OverrideBlend(true, BLEND_ONE_MINUS_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawRect(0, 0, w, h)
        render.OverrideBlend(false)
        surface.SetMaterial(M.traits)
        cTraits.r, cTraits.g, cTraits.b, cTraits.a = 0, 0, 0, 255
        surface.SetDrawColor(cTraits)
        local s = max(w, h) * 1.25
        surface.DrawTexturedRectRotated(w / 2, h / 2, s, s, (floor(t * 60) % 4) * 7)
        cam.End2D()
        return
    elseif age < 0.95 then
        local k = (age - 0.07) / 0.88
        sat = min(sat, k ^ 1.5)
        con = 1.55 - 0.55 * k
        bri = -0.05 * (1 - k)
    end
    if sat < 0.999 or con > 1.001 then
        cmGris["$pp_colour_colour"] = sat
        cmGris["$pp_colour_contrast"] = con
        cmGris["$pp_colour_brightness"] = bri
        DrawColorModify(cmGris)
    end
    if age < 0.5 then
        local k = clamp((age - 0.07) / 0.43, 0, 1)
        cam.Start2D()
        surface.SetMaterial(M.traits)
        cTraits.r, cTraits.g, cTraits.b, cTraits.a = 255, 255, 255, 200 * (1 - k)
        surface.SetDrawColor(cTraits)
        local s = max(w, h) * (1.25 + 0.4 * k)
        surface.DrawTexturedRectRotated(w / 2, h / 2, s, s, 0)
        cVoile.a = 235 * (1 - k) ^ 3
        surface.SetDrawColor(cVoile)
        surface.DrawRect(0, 0, w, h)
        cam.End2D()
    end
end

-- nettoyage complet (changement de map, deconnexion du client)
function F.Vider()
    for i = #Sceaux, 1, -1 do F.Retirer(Sceaux[i]) end
    nParts, nOndes, nArcs = 0, 0, 0
    F.Flash, F.Empreinte, F.Impact = nil, nil, nil
end

