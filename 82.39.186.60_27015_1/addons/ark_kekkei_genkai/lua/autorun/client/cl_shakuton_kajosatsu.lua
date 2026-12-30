-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_shakuton_kajosatsu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- SHAKUTON : KAJŌSATSU, CLIENT (rendu v2 « chaleur », 28/11/2026). La logique est dans autorun/shakuton_kajosatsu.lua.
-- Le Shakuton, c'est la CHALEUR, pas le feu ni le soleil : la v1 (textures de Rita, coque de plasma, couronne, langues de
-- feu) faisait des « mini-soleils », refusés par Slayn. Ici :
--   Sphères   des bulles d'air surchauffé : une lentille qui bombe et fait trembler l'image derrière elle, un petit noyau
--             qui rougeoie aux couleurs du corps noir (rouge sombre, puis orange, puis jaune blanc quand la chaleur
--             monte) et un filet de vapeur. Elles tournent sur des orbites inclinées.
--   Ruée      l'air tremble autour du lanceur et dans son sillage, de la vapeur à ses pieds ; chez lui, des lignes de vitesse.
--   Prise     les sphères se serrent sur la cible et chauffent à blanc ; la cible fume (son eau s'évapore) et se dessèche,
--             le sol rougeoie sous elle ; chez la cible, l'image ondule et se délave (chaleur subie).
--   Explosion une onde de chaleur qui tord le monde autour, un éclair bref, un nuage de vapeur qui s'étale et monte, la
--             poussière du sol soufflée, l'air qui tremble encore au-dessus ; image d'impact en silhouettes.
--   Mode      trois petites bulles autour du lanceur.
-- Matériaux du jeu de base (HL2 / GMod) seulement : aucun asset.
if SERVER then return end

ARK_SHAKU_KAJO = ARK_SHAKU_KAJO or {}
local K = ARK_SHAKU_KAJO
K.NET = K.NET or "ArkShakuKajo"
-- banc : la camera (l'hote) voit l'ecran du lanceur (lignes de vitesse, choc de la prise) ; le lanceur y est un bot
K.VoirCommeLanceur = K.VoirCommeLanceur or false
-- banc : la camera voit l'ecran de la cible (chaleur subie) ; la cible y est un bot
K.VoirCommeCible = K.VoirCommeCible or false
-- la distorsion (refraction) : bulles, sillage, cible, onde de choc
if K.Chaleur == nil then K.Chaleur = true end
local ELAN, RUEE, PRISE, EXPLOSION, RATE, FIN = 1, 2, 3, 4, 5, 6

local sin, cos, min, max, Clamp, floor, pi, sqrt = math.sin, math.cos, math.min, math.max, math.Clamp, math.floor, math.pi, math.sqrt
local UP = Vector(0, 0, 1)

-- la lentille : l'air surchauffe bombe l'image (la bosse du canon du strider, HL2). JAMAIS de $refracttint : la teinte
-- couvre tout le carre du sprite (prise v2_sj du 28/11 : rectangles orange autour des spheres, de la cible et au sol)
local MAT_LENTILLE = CreateMaterial("ArkShaku_Lentille", "Refract", {
    ["$normalmap"] = "effects/strider_bulge_normal",
    ["$dudvmap"] = "effects/strider_bulge_dudv",
    ["$refractamount"] = "0.08",
    ["$refracttint"] = "[1 1 1]",
    ["$bluramount"] = "0",
    ["$translucent"] = "1",
    ["$vertexalpha"] = "1",
    ["$vertexcolor"] = "1",
    ["$forcerefract"] = "1",
    ["$nofog"] = "1",
})
-- le tremblement de l'air (HL2) : se lit sur n'importe quel fond
local MAT_CHALEUR = Material("sprites/heatwave")
local MAT_LUEUR = Material("sprites/light_glow02_add")
local MAT_TRAIT = Material("trails/laser")
local MAT_ETINCELLE = Material("effects/spark")
local OVERLAY_SUBIE = "effects/water_warp01"
local FUMEES = { "particle/smokesprites_0001", "particle/smokesprites_0003", "particle/smokesprites_0005",
    "particle/smokesprites_0007", "particle/smokesprites_0009" }

local CB = Color(255, 255, 255, 255)
local BLANC = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local function Doux(x) x = Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Sortie(x) x = Clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end
local function Rebond(x) x = Clamp(x, 0, 1) local c = 1.9 return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2 end

--- couleur du corps noir : k = 0 rouge sombre, 0,5 orange, 1 jaune blanc (la chaleur, pas une flamme)
local function Chaud(k)
    k = Clamp(k, 0, 1)
    if k < 0.5 then
        local s = k / 0.5
        return 150 + 105 * s, 22 + 63 * s, 6 + 14 * s
    end
    local s = (k - 0.5) / 0.5
    return 255, 85 + 140 * s, 20 + 150 * s
end

-- ── etats (un par lanceur) ────────────────────────────────────────────────────────────────────────────────────
K.etats = K.etats or {}       -- lanceur -> etat
K.secs = K.secs or {}         -- cible -> dessechement { t0, t1, fin }
local NB_TRACE = 10

local function NouvelEtat(ply, mode)
    local n = mode and 5 or 3
    local E = { phase = ELAN, t0 = CurTime(), mode = mode, n = n, orbes = {}, centre = Vector(), dir = Vector(1, 0, 0),
        chemin = {}, ci = 0, cheminT = 0, prise0 = Vector(), sol = Vector(), emis = 0 }
    for i = 1, n do
        local O = { pos = Vector(), trace = {}, ti = 0, plein = false, graine = i * 1.618 }
        for k = 1, NB_TRACE do O.trace[k] = Vector() end
        E.orbes[i] = O
    end
    for k = 1, 22 do E.chemin[k] = { p = Vector(), t = -10 } end
    K.etats[ply] = E
    return E
end

-- ── emetteur ──────────────────────────────────────────────────────────────────────────────────────────────────
local emetteur
local function Em(pos)
    if not emetteur then emetteur = ParticleEmitter(pos, false) end
    if emetteur then emetteur:SetPos(pos) end
    return emetteur
end
local vv, pa, pb = Vector(), Vector(), Vector()

-- vapeur (l'eau qui s'evapore) ; s = taille de base, vz = montee, g = gris (blanc par defaut)
local function Vapeur(em, pos, s, vz, vie, alpha, g)
    local p = em:Add(FUMEES[math.random(#FUMEES)], pos)
    if not p then return end
    vv:SetUnpacked(math.Rand(-1, 1) * s * 0.8, math.Rand(-1, 1) * s * 0.8, vz * math.Rand(0.7, 1.3))
    p:SetVelocity(vv)
    p:SetDieTime(vie * math.Rand(0.75, 1.25))
    p:SetStartAlpha(alpha) p:SetEndAlpha(0)
    p:SetStartSize(s * 0.5) p:SetEndSize(s * math.Rand(2.2, 3.2))
    p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.8, 0.8))
    g = (g or 238) + math.random(-6, 6)
    p:SetColor(g, g - 3, g - 9)
    p:SetAirResistance(45)
    p:SetGravity(UP * 35)
    p:SetLighting(false)
end

local function Braise(em, pos, vit, vie)
    local p = em:Add(MAT_ETINCELLE, pos)
    if not p then return end
    vv:SetUnpacked(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-0.2, 1))
    vv:Normalize()
    vv:Mul(vit * math.Rand(0.5, 1.2))
    p:SetVelocity(vv)
    p:SetDieTime(vie * math.Rand(0.6, 1.3))
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(math.Rand(0.8, 1.8)) p:SetEndSize(0)
    p:SetStartLength(math.Rand(6, 16)) p:SetEndLength(2)
    p:SetColor(255, math.random(110, 170), math.random(40, 80))
    p:SetAirResistance(70)
    p:SetGravity(UP * -120)
end

-- ── orbites ───────────────────────────────────────────────────────────────────────────────────────────────────
-- orbe i sur un plan incline (inclinaison `incl`), plans repartis autour de la verticale et qui precessent
local function Orbite(O, i, n, C, r, ang, incl, prec)
    local phi = (i - 1) / n * 2 * pi + prec
    local si = sin(incl)
    local nx, ny, nz = si * cos(phi), si * sin(phi), cos(incl)
    local ux, uy = ny, -nx
    local l = sqrt(ux * ux + uy * uy)
    if l < 0.01 then ux, uy, l = 1, 0, 1 end
    ux, uy = ux / l, uy / l
    -- v = n x u (u.z = 0)
    local vx, vy, vz = -nz * uy, nz * ux, nx * uy - ny * ux
    local a = ang + (i - 1) * 2.1
    local ca, sa = cos(a), sin(a)
    O.pos:SetUnpacked(C.x + (ux * ca + vx * sa) * r, C.y + (uy * ca + vy * sa) * r, C.z + (vz * sa) * r)
end

local function Tracer(O)
    O.ti = O.ti % NB_TRACE + 1
    O.trace[O.ti]:Set(O.pos)
    if O.ti == NB_TRACE then O.plein = true end
end

local cc = Vector()
-- position des orbes de l'etat E pour l'image (appele une fois par image)
local function Placer(ply, E, now)
    local x = now - E.t0
    local C = E.centre
    if E.phase == ELAN or E.phase == RUEE then
        if not IsValid(ply) then return false end
        C:Set(ply:WorldSpaceCenter())
        local r, w
        if E.phase == ELAN then
            vv:Set(ply:GetForward()) vv:Mul(14) C:Add(vv)
            r = 6 + 34 * Rebond(x / 0.24)
            w = 6
        else
            vv:Set(E.dir) vv:Mul(26) C:Add(vv)
            r = 36
            w = 11
        end
        for i = 1, E.n do Orbite(E.orbes[i], i, E.n, C, r, now * w, 1.0, now * 1.6) end
    elseif E.phase == PRISE then
        local c = E.cible
        if not IsValid(c) then return false end
        local xp = now - E.tc
        local s = Doux(xp / 0.22)
        cc:Set(c:WorldSpaceCenter()) cc.z = cc.z + 6
        C:Set(E.prise0) C:Mul(1 - s) vv:Set(cc) vv:Mul(s) C:Add(vv)
        local k = Clamp(xp / E.duree, 0, 1)
        local r = (36 + 16 * s) - 24 * Doux((xp - 0.2) / max(E.duree - 0.2, 0.1))
        local reste = E.duree - xp
        if reste < 0.16 then r = r * Clamp(reste / 0.16, 0, 1) end
        local ang = E.angPrise + 7 * xp + 9 * xp * xp / max(E.duree, 0.5)
        for i = 1, E.n do Orbite(E.orbes[i], i, E.n, C, max(r, 0), ang, 0.95 + 0.25 * sin(xp * 3 + i), xp * (2 + 3 * k)) end
        E.chaleur = k
    end
    for i = 1, E.n do Tracer(E.orbes[i]) end
    return true
end

-- ── dessin d'une bulle ────────────────────────────────────────────────────────────────────────────────────────
local oeil, dirO = Vector(), Vector()
local function Repere(pos)
    dirO:Set(oeil) dirO:Sub(pos)
    local d = dirO:Length()
    if d < 1 then return false end
    dirO:Mul(1 / d)
    return true
end

-- RB = rayon de la bulle d'air brulant ; le noyau n'en est qu'une braise au centre (un gros noyau plein faisait des
-- disques rouges plats, des « ballons » : prise v2_sj du 28/11)
local NOYAU = 0.3

--- le noyau (passe opaque) : petite braise pleine, rouge sombre au repos, orange juste avant l'explosion ; son bord
--- reste rouge sous le coeur clair dessine devant (passe translucide) : le degrade fait le volume
local function Noyau(pos, RB, k)
    local r, g, b = Chaud(0.04 + 0.5 * k)
    render.DrawSphere(pos, RB * NOYAU, 10, 8, Col(r, g, b, 255))
end

--- la bulle autour du noyau (passe translucide) : l'air qui bombe et tremble, puis le rougeoiement
local function Bulle(pos, RB, t, k, force, graine)
    if not Repere(pos) then return end
    local p = 1 + 0.07 * sin(t * 8 + graine * 3) + 0.04 * sin(t * 21 + graine * 5)
    if K.Chaleur then
        if not MAT_LENTILLE:IsError() then
            MAT_LENTILLE:SetFloat("$refractamount", (0.14 + 0.08 * k) * force)
            render.SetMaterial(MAT_LENTILLE)
            local d = RB * 3 * (1 + 0.25 * k) * p
            render.DrawSprite(pos, d, d, BLANC)
        end
        if not MAT_CHALEUR:IsError() then
            render.SetMaterial(MAT_CHALEUR)
            local d = RB * (3.2 + 0.8 * k)
            render.DrawQuadEasy(pos, dirO, d, d * 1.25, BLANC, t * 35 + graine * 60)
        end
    end
    render.SetMaterial(MAT_LUEUR)
    local r, g, b = Chaud(0.25 + 0.6 * k)
    local d = RB * (2 + 0.8 * k) * p
    render.DrawSprite(pos, d, d, Col(r, g, b, (90 + 90 * k) * force))
    -- devant le noyau (sinon il le cache) : le coeur, plus clair que le bord
    pa:Set(dirO) pa:Mul(RB * NOYAU * 1.05) pa:Add(pos)
    r, g, b = Chaud(0.55 + 0.4 * k)
    render.DrawSprite(pa, RB * 0.8, RB * 0.8, Col(r, g, b, 200 * force))
    r, g, b = Chaud(0.8 + 0.2 * k)
    render.DrawSprite(pa, RB * 0.45, RB * 0.45, Col(r, g, b, 255 * force))
end

--- le sillage d'une sphere : un trait qui rougeoie et l'air qui tremble derriere
local function Trainee(O, RB, k, force)
    local nb = O.plein and NB_TRACE or O.ti
    if nb < 3 then return end
    local r, g, b = Chaud(0.3 + 0.6 * k)
    render.SetMaterial(MAT_TRAIT)
    render.StartBeam(nb)
    for j = 0, nb - 1 do
        local s = j / (nb - 1)
        render.AddBeam(O.trace[(O.ti - j - 1) % NB_TRACE + 1], RB * 0.4 * (1 - s) + 0.5, s, Col(r, g, b, 190 * (1 - s) * force))
    end
    render.EndBeam()
    if K.Chaleur and not MAT_CHALEUR:IsError() then
        render.SetMaterial(MAT_CHALEUR)
        render.StartBeam(nb)
        for j = 0, nb - 1 do
            local s = j / (nb - 1)
            render.AddBeam(O.trace[(O.ti - j - 1) % NB_TRACE + 1], RB * 1.6 * (1 - s) + 1, s, BLANC)
        end
        render.EndBeam()
    end
end

-- ── reseau ────────────────────────────────────────────────────────────────────────────────────────────────────
local lignes = { k = 0, cible = 0, pos = Vector(), centre = true }
local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 30), endpos = pos - Vector(0, 0, 900), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit then
        tr = util.TraceLine({ start = pos + Vector(0, 0, 30), endpos = pos - Vector(0, 0, 900), mask = MASK_SOLID,
            filter = function(e) return not e:IsPlayer() end })
    end
    return tr.Hit and tr.HitPos or (pos - Vector(0, 0, 40))
end

local explosions = {}
function K.Explosion(pos, R, petite, cible)
    local E = { pos = Vector(pos), R = R, t0 = CurTime(), petite = petite }
    E.sol = Sol(pos) E.sol.z = E.sol.z + 3
    explosions[#explosions + 1] = E
    if not petite then
        E.pt = ProjectedTexture()
        if IsValid(E.pt) then
            E.pt:SetTexture("effects/flashlight/soft")
            E.pt:SetEnableShadows(true)
            E.pt:SetPos(E.sol + Vector(0, 0, R * 1.6))
            E.pt:SetAngles(Angle(90, 0, 0))
            E.pt:SetFOV(165)
            E.pt:SetNearZ(12)
            E.pt:SetFarZ(R * 1.6 + 1400)
            E.pt:SetColor(Color(255, 120, 50))
            E.pt:SetBrightness(2.5)
            E.pt:Update()
        end
        -- l'image d'impact pour ceux qui regardent (ou qui sont dedans)
        local d = EyePos():Distance(pos)
        local vu = (pos - EyePos()):GetNormalized():Dot(EyeAngles():Forward())
        E.k = Clamp(1.3 - d / 3200, 0, 1)
        E.silhouettes = E.k > 0.2 and (vu > 0.35 or d < R * 1.5)
        E.cible = cible
    else
        E.k = Clamp(1.1 - EyePos():Distance(pos) / 2600, 0, 1) * 0.5
    end
    local em = Em(pos)
    if not em then return end
    local f = petite and 0.4 or 1
    -- le nuage de vapeur : toute l'eau de la cible, evaporee d'un coup ; il s'etale en anneau puis monte
    for _ = 1, floor(34 * f) do
        local ang = math.Rand(0, 2 * pi)
        local v = R * math.Rand(1.0, 3.0)
        pa:SetUnpacked(pos.x + cos(ang) * R * 0.08, pos.y + sin(ang) * R * 0.08, pos.z + math.Rand(-20, 25))
        local p = em:Add(FUMEES[math.random(#FUMEES)], pa)
        if p then
            vv:SetUnpacked(cos(ang) * v, sin(ang) * v, math.Rand(-0.15, 0.9) * v * 0.6)
            p:SetVelocity(vv)
            -- 3 a 5,5 s et R x 0,9 : le nuage cachait le combat plus de 4 s (prise v2b_kiri du 28/11)
            p:SetDieTime(math.Rand(2.4, 4))
            p:SetStartAlpha(140) p:SetEndAlpha(0)
            p:SetStartSize(R * math.Rand(0.14, 0.22)) p:SetEndSize(R * math.Rand(0.55, 0.75))
            p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.6, 0.6))
            local g = math.random(226, 244)
            p:SetColor(g, g - 4, g - 10)
            p:SetAirResistance(150)
            p:SetGravity(UP * 45)
            p:SetLighting(false)
        end
    end
    -- la colonne qui monte au centre
    for _ = 1, floor(18 * f) do
        local ang = math.Rand(0, 2 * pi)
        local r = R * math.Rand(0, 0.25)
        pa:SetUnpacked(pos.x + cos(ang) * r, pos.y + sin(ang) * r, pos.z + math.Rand(-10, 30))
        Vapeur(em, pa, R * math.Rand(0.2, 0.32), R * math.Rand(1.6, 3.2), math.Rand(3.5, 6), 130)
    end
    -- la poussiere du sol, soufflee par l'onde
    for _ = 1, floor(26 * f) do
        local ang = math.Rand(0, 2 * pi)
        pa:SetUnpacked(E.sol.x + cos(ang) * R * 0.2, E.sol.y + sin(ang) * R * 0.2, E.sol.z + 6)
        local p = em:Add(FUMEES[math.random(#FUMEES)], pa)
        if p then
            local v = R * math.Rand(2.6, 4.2)
            vv:SetUnpacked(cos(ang) * v, sin(ang) * v, math.Rand(10, 70))
            p:SetVelocity(vv)
            p:SetDieTime(math.Rand(1.6, 2.8))
            p:SetStartAlpha(150) p:SetEndAlpha(0)
            p:SetStartSize(R * 0.12) p:SetEndSize(R * math.Rand(0.4, 0.6))
            p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-1, 1))
            local g = math.random(120, 150)
            p:SetColor(g + 18, g, g - 22)
            p:SetAirResistance(115)
            p:SetLighting(false)
        end
    end
    for _ = 1, floor(14 * f) do Braise(em, pos, R * 2.4, 1.0) end
end

net.Receive(K.NET, function()
    local phase = net.ReadUInt(3)
    local ply = net.ReadEntity()
    local now = CurTime()
    if phase == ELAN then
        local mode = net.ReadBool()
        if IsValid(ply) then NouvelEtat(ply, mode) end
    elseif phase == RUEE then
        local dir = net.ReadVector()
        local d = net.ReadFloat()
        local E = K.etats[ply] or (IsValid(ply) and NouvelEtat(ply, false))
        if E then
            E.phase, E.dir, E.finRuee = RUEE, dir, now + d
            if ply == LocalPlayer() or K.VoirCommeLanceur then lignes.cible = 1 lignes.centre = true lignes.fin = now + d end
        end
    elseif phase == PRISE then
        local c = net.ReadEntity()
        local d = net.ReadFloat()
        local E = K.etats[ply] or (IsValid(ply) and NouvelEtat(ply, false))
        if E and IsValid(c) then
            E.phase, E.cible, E.tc, E.duree = PRISE, c, now, max(d, 0.3)
            E.prise0:Set(E.centre)
            if E.prise0:IsZero() and IsValid(ply) then E.prise0:Set(ply:WorldSpaceCenter()) end
            E.angPrise = now * 11
            E.sol:Set(Sol(c:GetPos()))
            E.chaleur = 0
            K.secs[c] = { t0 = now, t1 = now + E.duree }
            local lp = LocalPlayer()
            if ply == lp or c == lp or K.VoirCommeLanceur then
                lignes.k = 1 lignes.cible = 0 lignes.centre = false lignes.pos:Set(c:WorldSpaceCenter()) lignes.fin = now + 0.35
                K.Choc = now
            end
        end
    elseif phase == EXPLOSION then
        local c = net.ReadEntity()
        local pos = net.ReadVector()
        local R = net.ReadFloat()
        net.ReadBool()
        K.etats[ply] = nil
        if IsValid(c) and K.secs[c] then K.secs[c].fin = now end
        K.Explosion(pos, R, false, c)
    elseif phase == RATE then
        local pos = net.ReadVector()
        local R = net.ReadFloat()
        K.etats[ply] = nil
        K.Explosion(pos, R, true)
    elseif phase == FIN then
        local E = K.etats[ply]
        if E and IsValid(E.cible) then K.secs[E.cible] = nil end
        K.etats[ply] = nil
    end
end)

-- ── chaque image : placement des spheres, vapeur, lumieres ──────────────────────────────────────────────────────
local BONES = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_L_UpperArm",
    "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_Pelvis",
    "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm" }
local imagePlacee = -1
local function Tirage(taux, dt)
    local n = taux * dt
    return floor(n) + ((math.random() < n % 1) and 1 or 0)
end
local function MettreAJour()
    local f = FrameNumber()
    if f == imagePlacee then return end
    imagePlacee = f
    local now = CurTime()
    local dt = FrameTime()
    for ply, E in pairs(K.etats) do
        if now - E.t0 > 8 or not Placer(ply, E, now) then
            if IsValid(E.cible) and K.secs[E.cible] and not K.secs[E.cible].fin then K.secs[E.cible] = nil end
            K.etats[ply] = nil
        else
            local em = Em(E.centre)
            local k = E.chaleur or 0
            if em then
                -- chaque bulle laisse filer un peu de vapeur
                for i = 1, E.n do
                    if Tirage(4 + 6 * k, dt) > 0 then
                        Vapeur(em, E.orbes[i].pos, math.Rand(4, 7), math.Rand(25, 50), math.Rand(0.7, 1.1), 55 + 30 * k, 225)
                    end
                end
            end
            if E.phase == RUEE and IsValid(ply) and em then
                -- le sillage : vapeur soulevee aux pieds, quelques braises
                local pied = ply:GetPos()
                for _ = 1, Tirage(40, dt) do
                    pa:SetUnpacked(pied.x + math.Rand(-16, 16), pied.y + math.Rand(-16, 16), pied.z + math.Rand(4, 40))
                    Vapeur(em, pa, math.Rand(14, 22), math.Rand(30, 70), math.Rand(0.9, 1.4), 70, 215)
                end
                if math.random() < 0.3 then Braise(em, ply:WorldSpaceCenter(), 90, 0.5) end
                if now > E.cheminT then
                    E.cheminT = now + 0.02
                    E.ci = E.ci % #E.chemin + 1
                    local P = E.chemin[E.ci]
                    P.p:Set(ply:WorldSpaceCenter()) P.t = now
                end
            elseif E.phase == PRISE and IsValid(E.cible) and em then
                -- la cible fume : son eau s'evapore par tout le corps, de plus en plus fort
                local c = E.cible
                for _ = 1, min(Tirage(40 + 90 * k, dt), 7) do
                    local b = c:LookupBone(BONES[math.random(#BONES)])
                    local p = b and c:GetBonePosition(b)
                    if p then Vapeur(em, p, math.Rand(9, 15), math.Rand(60, 130), math.Rand(1.2, 2.0), 85, 236) end
                end
            end
            -- la lumiere des spheres (chaude, de plus en plus claire)
            local dl = DynamicLight(0x534B0000 + (IsValid(ply) and ply:EntIndex() or 0))
            if dl then
                local r, g, b = Chaud(0.35 + 0.6 * k)
                dl.pos = E.centre
                dl.r, dl.g, dl.b = r, g, b
                dl.brightness = 2 + 2.5 * k + 0.3 * sin(now * 23)
                dl.decay = 1200
                dl.size = 220 + 180 * k
                dl.dietime = now + 0.1
            end
        end
    end
end

-- ── le dessin ─────────────────────────────────────────────────────────────────────────────────────────────────
--- rayon de la bulle (le noyau en est NOYAU)
local function Rayon(E) return (E.mode and 12 or 14) * (1 + 0.25 * (E.chaleur or 0)) end
local RAYON_MODE = 8

-- le Mode Shakuton : trois petites bulles autour du lanceur (liste rafraichie 4 fois par seconde)
local modeJ = {}
timer.Create("ArkShakuKajo_Mode", 0.25, 0, function()
    for i = #modeJ, 1, -1 do modeJ[i] = nil end
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Bool("ArkShakuMode", false) and p:Alive() and not p:GetNoDraw() then modeJ[#modeJ + 1] = p end
    end
end)
local MODE_ORBES = { { pos = Vector(), graine = 0.3 }, { pos = Vector(), graine = 1.4 }, { pos = Vector(), graine = 2.6 } }
local mc = Vector()
local function PlacerMode(p, now)
    mc:Set(p:WorldSpaceCenter()) mc.z = mc.z + 4
    for i = 1, 3 do Orbite(MODE_ORBES[i], i, 3, mc, 30, now * 3.4 + p:EntIndex(), 1.05, now * 0.9) end
end
local function ModeVisible(p)
    if K.etats[p] then return false end
    if p == LocalPlayer() and not p:ShouldDrawLocalPlayer() then return false end
    return true
end
--- vrai si ce joueur est le joueur local vu de l'interieur (les effets poses sur lui couvriraient son ecran)
local function VuDeDedans(p)
    return p == LocalPlayer() and not p:ShouldDrawLocalPlayer()
end

hook.Add("PostDrawOpaqueRenderables", "ArkShakuKajo_Coeurs", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    if next(K.etats) == nil and #modeJ == 0 then return end
    MettreAJour()
    local t = CurTime()
    render.SetColorMaterial()
    for _, E in pairs(K.etats) do
        if E.phase ~= ELAN or t - E.t0 > 0.03 then
            local R = Rayon(E)
            for i = 1, E.n do Noyau(E.orbes[i].pos, R, E.chaleur or 0) end
        end
    end
    for _, p in ipairs(modeJ) do
        if IsValid(p) and ModeVisible(p) then
            PlacerMode(p, t)
            for i = 1, 3 do Noyau(MODE_ORBES[i].pos, RAYON_MODE, 0) end
        end
    end
end)

local function DessinerExplosions(now)
    for i = #explosions, 1, -1 do
        local E = explosions[i]
        local x = now - E.t0
        if x > 3.4 then
            if IsValid(E.pt) then E.pt:Remove() end
            table.remove(explosions, i)
        else
            local R = E.R
            local dOeil = oeil:Distance(E.pos)
            -- l'onde de chaleur : une lentille qui grossit et tord tout le monde autour, puis l'anneau qui file au sol
            if K.Chaleur and x < 0.75 and not MAT_LENTILLE:IsError() then
                render.SetMaterial(MAT_LENTILLE)
                if x < 0.6 then
                    MAT_LENTILLE:SetFloat("$refractamount", (E.petite and 0.1 or 0.2) * (1 - x / 0.6) ^ 1.4)
                    local d = R * (0.4 + 2.6 * Sortie(x / 0.6))
                    render.DrawSprite(E.pos, d, d, BLANC)
                end
                MAT_LENTILLE:SetFloat("$refractamount", (E.petite and 0.06 or 0.12) * (1 - x / 0.75) ^ 1.2)
                local d2 = R * (0.6 + 3.4 * Sortie(x / 0.75))
                render.DrawQuadEasy(E.sol + UP * 2, UP, d2, d2, BLANC, 0)
            end
            -- l'eclair : bref, orange puis blanc au coeur ; il s'efface quand l'oeil est dedans (prises f1/f2 de la v1)
            if x < 0.3 then
                local g = (1 - x / 0.3) ^ 2 * Clamp((dOeil - R * 0.3) / (R * 0.7), 0.25, 1)
                render.SetMaterial(MAT_LUEUR)
                render.DrawSprite(E.pos, R * 1.5, R * 1.5, Col(255, 120, 45, 210 * g))
                render.DrawSprite(E.pos, R * 0.6, R * 0.6, Col(255, 225, 185, 255 * g))
            end
            -- le sol brule : une lueur rouge qui s'eteint lentement
            local vie = Clamp(x / 0.08, 0, 1) * (1 - Doux((x - 0.6) / 2.4))
            if vie > 0 then
                local r, g, b = Chaud(0.15 + 0.5 * (1 - Clamp(x / 2.5, 0, 1)))
                local d = R * (E.petite and 1.1 or 2.0)
                render.SetMaterial(MAT_LUEUR)
                render.DrawQuadEasy(E.sol + UP, UP, d, d, Col(r, g, b, 175 * vie), 0)
            end
            -- l'air tremble longtemps au-dessus : une colonne de chaleur qui monte
            if K.Chaleur and not E.petite and x > 0.15 and not MAT_CHALEUR:IsError() then
                local fin = 1 - Doux((x - 2.3) / 1.0)
                if fin > 0 then
                    render.SetMaterial(MAT_CHALEUR)
                    for j = 0, 2 do
                        pa:Set(E.sol) pa.z = pa.z + R * (0.3 + 0.55 * j) + x * 70
                        local s = R * (1.5 - 0.3 * j) * fin
                        render.DrawSprite(pa, s, s * 1.4, BLANC)
                    end
                end
            end
            if IsValid(E.pt) then
                -- de nuit, le tonemap amplifie : la lumiere retombe en 0,8 s (prise x1 de la v1, persos blancs 1 s)
                E.pt:SetBrightness(2.5 * (1 - Clamp(x / 0.8, 0, 1)) ^ 2)
                E.pt:Update()
            end
            local dl = DynamicLight(0x534B5000 + i)
            if dl then
                dl.pos = E.pos
                dl.r, dl.g, dl.b = 255, 120, 50
                dl.brightness = (E.petite and 2 or 3) * (1 - Clamp(x / 0.8, 0, 1)) ^ 2
                dl.decay = 3000
                dl.size = R * (E.petite and 3 or 4.5)
                dl.dietime = now + 0.1
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkShakuKajo_Halos", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    if next(K.etats) == nil and #modeJ == 0 and #explosions == 0 then return end
    MettreAJour()
    oeil:Set(EyePos())
    local t = CurTime()
    -- la refraction lit l'image de CETTE image (sinon une copie perimee : le « trou » du Mirage)
    if K.Chaleur then render.UpdateRefractTexture() end
    for ply, E in pairs(K.etats) do
        local R = Rayon(E)
        local force = E.phase == ELAN and Clamp((t - E.t0) / 0.12, 0, 1) or 1
        local chaleur = E.chaleur or 0
        -- l'elan : l'air bombe d'un coup autour du lanceur
        if E.phase == ELAN and K.Chaleur and IsValid(ply) and not VuDeDedans(ply) and not MAT_LENTILLE:IsError() then
            local x = Clamp((t - E.t0) / 0.25, 0, 1)
            MAT_LENTILLE:SetFloat("$refractamount", 0.12 * (1 - x))
            render.SetMaterial(MAT_LENTILLE)
            local d = 40 + 170 * Sortie(x)
            render.DrawSprite(ply:WorldSpaceCenter(), d, d, BLANC)
        end
        -- la ruee : l'air tremble autour du lanceur et dans son sillage
        if K.Chaleur and not MAT_CHALEUR:IsError() and (E.phase == RUEE or (E.phase == PRISE and t - E.tc < 0.5)) then
            local nb = #E.chemin
            local vieMax = 0.4
            local cnt = 0
            for j = 0, nb - 1 do
                local P = E.chemin[(E.ci - j - 1) % nb + 1]
                if t - P.t < vieMax then cnt = cnt + 1 end
            end
            render.SetMaterial(MAT_CHALEUR)
            if cnt >= 2 then
                render.StartBeam(cnt)
                for j = 0, cnt - 1 do
                    local P = E.chemin[(E.ci - j - 1) % nb + 1]
                    local v = 1 - (t - P.t) / vieMax
                    render.AddBeam(P.p, 70 * v + 8, j * 0.25, BLANC)
                end
                render.EndBeam()
            end
            if E.phase == RUEE and IsValid(ply) and not VuDeDedans(ply) then
                render.DrawSprite(ply:WorldSpaceCenter(), 110, 150, BLANC)
            end
        end
        -- la prise : la cible tremble dans l'air brulant, le sol rougeoie sous elle
        if E.phase == PRISE and IsValid(E.cible) then
            local c = E.cible
            local fi = Clamp((t - E.tc) / 0.2, 0, 1)
            if K.Chaleur and not VuDeDedans(c) then
                local cpos = c:WorldSpaceCenter()
                if not MAT_CHALEUR:IsError() then
                    render.SetMaterial(MAT_CHALEUR)
                    render.DrawSprite(cpos, 130 + 70 * chaleur, 170 + 90 * chaleur, BLANC)
                end
                if not MAT_LENTILLE:IsError() then
                    MAT_LENTILLE:SetFloat("$refractamount", (0.03 + 0.05 * chaleur) * fi)
                    render.SetMaterial(MAT_LENTILLE)
                    render.DrawSprite(cpos, 100 + 60 * chaleur, 140 + 80 * chaleur, BLANC)
                end
            end
            local r, g, b = Chaud(0.15 + 0.6 * chaleur)
            local p = 0.85 + 0.15 * sin(t * 17)
            local d = 150 + 110 * chaleur
            render.SetMaterial(MAT_LUEUR)
            render.DrawQuadEasy(E.sol + UP * 2, UP, d, d, Col(r, g, b, 165 * p * fi), 0)
        end
        for i = 1, E.n do
            local O = E.orbes[i]
            Trainee(O, R, chaleur, force)
            Bulle(O.pos, R, t + i * 0.37, chaleur, force, O.graine)
        end
    end
    for _, p in ipairs(modeJ) do
        if IsValid(p) and ModeVisible(p) then
            for i = 1, 3 do Bulle(MODE_ORBES[i].pos, RAYON_MODE, t + i * 0.5, 0, 0.75, MODE_ORBES[i].graine) end
        end
    end
    if #explosions > 0 then DessinerExplosions(t) end
end)

-- ── la cible se desseche ──────────────────────────────────────────────────────────────────────────────────────
local function Sec(ply)
    local S = K.secs[ply]
    if not S then return 0 end
    local now = CurTime()
    if S.fin then
        local x = now - S.fin
        if x > 4.5 then K.secs[ply] = nil return 0 end
        return 1 - Doux((x - 1.8) / 2.7)
    end
    if now > S.t1 + 1 then K.secs[ply] = nil return 0 end
    return 0.75 * Clamp((now - S.t0) / max(S.t1 - S.t0, 0.1), 0, 1)
end
hook.Add("PrePlayerDraw", "ArkShakuKajo_Sec", function(ply)
    if not K.secs[ply] or K.EnImpact then return end
    local k = Sec(ply)
    if k <= 0 then return end
    ply.ArkShakuTeinte = true
    render.SetColorModulation(1 - 0.4 * k, 1 - 0.55 * k, 1 - 0.63 * k)
end)
hook.Add("PostPlayerDraw", "ArkShakuKajo_Sec", function(ply)
    if not ply.ArkShakuTeinte then return end
    ply.ArkShakuTeinte = nil
    render.SetColorModulation(1, 1, 1)
end)

-- ── l'ecran ───────────────────────────────────────────────────────────────────────────────────────────────────
local NB_LIGNES = 44
local LIGNES = {}
for i = 1, NB_LIGNES do LIGNES[i] = { a = (i - 1) / NB_LIGNES * 2 * pi, poly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } } } end
local function DessinerLignes()
    local now = CurTime()
    if lignes.fin and now > lignes.fin then lignes.cible = 0 end
    lignes.k = lignes.k + (lignes.cible - lignes.k) * min(1, FrameTime() * (lignes.cible > lignes.k and 14 or 6))
    local k = lignes.k
    if k < 0.02 then return end
    local W, H = ScrW(), ScrH()
    local cx, cy = W * 0.5, H * 0.5
    if not lignes.centre then
        local sp = lignes.pos:ToScreen()
        cx, cy = Clamp(sp.x, -W * 0.2, W * 1.2), Clamp(sp.y, -H * 0.2, H * 1.2)
    end
    local Rmax = sqrt(W * W + H * H)
    local r0 = min(W, H) * (0.3 - 0.08 * k)
    draw.NoTexture()
    for i = 1, NB_LIGNES do
        local L = LIGNES[i]
        local graine = floor(now * 15) * 7.31 + i * 3.17
        local h = (sin(graine) * 43758.5453) % 1
        local h2 = (sin(graine * 1.7) * 12345.678) % 1
        if h2 < 0.55 then
            local a = L.a + (h - 0.5) * 0.1
            local ca, sa = cos(a), sin(a)
            local r1 = r0 + (Rmax - r0) * (0.15 + 0.35 * h)
            local demi = (3 + 11 * h2) * (0.7 + 0.6 * k)
            local P = L.poly
            P[1].x, P[1].y = cx + ca * r1, cy + sa * r1
            P[2].x, P[2].y = cx + ca * Rmax + sa * demi, cy + sa * Rmax - ca * demi
            P[3].x, P[3].y = cx + ca * Rmax - sa * demi, cy + sa * Rmax + ca * demi
            surface.SetDrawColor(255, 110 + 50 * h, 40 + 40 * h, (120 + 110 * h) * k)
            surface.DrawPoly(P)
        end
    end
end

local IMAGE_IMPACT = 0.1
-- l'image d'impact : un instant, le monde disparait dans la chaleur et les corps restent en silhouettes noires.
-- A l'etage 2D, apres tout le post-traitement (sinon l'eclair et l'additif la delavent : erreur n° 12 de Rita).
local function DessinerImpact()
    local now = CurTime()
    local I
    for _, E in ipairs(explosions) do
        if E.silhouettes and now - E.t0 < IMAGE_IMPACT then I = E end
    end
    if not I then return end
    local W, H = ScrW(), ScrH()
    local sp = I.pos:ToScreen()
    cam.Start2D()
        surface.SetDrawColor(225, 62, 16, 255)
        surface.DrawRect(0, 0, W, H)
        surface.SetMaterial(MAT_LUEUR)
        local s = min(W, H) * 1.6
        surface.SetDrawColor(255, 160, 80, 255)
        surface.DrawTexturedRect(sp.x - s * 0.5, sp.y - s * 0.5, s, s)
        surface.SetDrawColor(255, 238, 210, 255)
        surface.DrawTexturedRect(sp.x - s * 0.18, sp.y - s * 0.18, s * 0.36, s * 0.36)
    cam.End2D()
    local v = render.GetViewSetup and render.GetViewSetup()
    if v then cam.Start3D(v.origin, v.angles, v.fov_unscaled or v.fov) else cam.Start3D() end
        -- les corps passent dans le POCHOIR, sans couleur, puis le pochoir est rempli de noir : la silhouette reste
        -- noire quels que soient les materiaux et les autres crochets de dessin (avec un materiau force, des corps
        -- sortaient blancs ou gris)
        render.ClearDepth()
        render.SetStencilEnable(true)
        render.ClearStencil()
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.OverrideColorWriteEnable(true, false)
        K.EnImpact = true
        local lp = LocalPlayer()
        local r2 = (I.R * 3.5) ^ 2
        for _, p in ipairs(player.GetAll()) do
            if p:Alive() and not p:GetNoDraw() and (p ~= lp or p:ShouldDrawLocalPlayer())
                and p:GetPos():DistToSqr(I.sol) < r2 then
                p:DrawModel()
            end
        end
        K.EnImpact = false
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        render.ClearBuffersObeyStencil(5, 3, 2, 255, false)
        render.SetStencilEnable(false)
    cam.End3D()
end

-- apres l'image d'impact : un voile chaud qui retombe ; au choc de la prise, un eclair bref chez le lanceur et la cible
local function DessinerVoile()
    local now = CurTime()
    local W, H = ScrW(), ScrH()
    for _, E in ipairs(explosions) do
        local x = now - E.t0
        if not E.petite and x >= IMAGE_IMPACT and x < 0.55 then
            local g = (1 - (x - IMAGE_IMPACT) / (0.55 - IMAGE_IMPACT)) ^ 2
            surface.SetDrawColor(255, 105, 30, 90 * g * E.k)
            surface.DrawRect(0, 0, W, H)
        end
    end
    if K.Choc then
        local x = now - K.Choc
        if x > 0.18 then K.Choc = nil
        else
            surface.SetDrawColor(255, 170, 100, 110 * (1 - x / 0.18))
            surface.DrawRect(0, 0, W, H)
        end
    end
end

--- la chaleur subie par le joueur local (0 a 1) : il est la cible d'une prise, ou il vient d'exploser
local function ChaleurSubie()
    local c = LocalPlayer()
    if K.VoirCommeCible then c = next(K.secs) end
    if not IsValid(c) or not K.secs[c] then return 0 end
    return Sec(c)
end

local CMF = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkShakuKajo_Eclair", function()
    local s = (next(K.secs) ~= nil) and ChaleurSubie() or 0
    if #explosions == 0 and s <= 0.02 then return end
    local now = CurTime()
    local k = 0
    for _, E in ipairs(explosions) do
        local x = now - E.t0
        if x < 1.2 then k = max(k, (1 - x / 1.2) ^ 2.5 * E.k) end
    end
    -- chez la cible : l'image ondule dans l'air brulant
    if s > 0.02 then DrawMaterialOverlay(OVERLAY_SUBIE, 0.01 + 0.05 * s) end
    if k <= 0.01 and s <= 0.02 then return end
    CMF["$pp_colour_brightness"] = 0.04 * k
    CMF["$pp_colour_contrast"] = 1 + 0.08 * k
    CMF["$pp_colour_colour"] = (1 + 0.3 * k) * (1 - 0.35 * s)
    CMF["$pp_colour_addr"] = 0.06 * k + 0.05 * s
    CMF["$pp_colour_addg"] = 0.03 * k + 0.012 * s
    CMF["$pp_colour_addb"] = -0.06 * k - 0.03 * s
    DrawColorModify(CMF)
end)

hook.Add("HUDPaintBackground", "ArkShakuKajo_Ecran", function()
    DessinerImpact()
    DessinerVoile()
    DessinerLignes()
end)
--- tout l'etage 2D d'un coup (le banc l'appelle avant sa capture : son tournage coupe le HUD)
function K.Dessiner2D()
    DessinerImpact()
    cam.Start2D()
        DessinerVoile()
        DessinerLignes()
    cam.End2D()
end

