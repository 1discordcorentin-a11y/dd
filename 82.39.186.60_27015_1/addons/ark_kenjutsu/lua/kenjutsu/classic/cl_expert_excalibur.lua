-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_excalibur.lua
-- ═══════════════════════════════════════════════════════════════
--  EXCALIBUR (rang S) — le client : etats, reseau, sons, pose
-- ═══════════════════════════════════════════════════════════════
--
-- Un etat par lanceur (plusieurs Excalibur en meme temps). Le serveur envoie
-- le depart, la direction figee (verrou), l'impact, et l'arret d'une
-- technique coupee. Tout le reste se deduit du temps : le client rejoue le
-- meme calendrier (sh_expert_excalibur.lua) et se relache seul a la fin,
-- meme si un message se perd.
--
-- Le lanceur voit sa visee en direct (guide au sol) et predit son verrou et
-- son impact ; les autres suivent son angle de vue jusqu'au verrou. La
-- camera n'est jamais touchee : seuls le corps (angle de rendu, tete et
-- buste neutres) et l'arme en main (cachee le temps que l'epee de chakra la
-- remplace) sont poses, puis rendus.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert or not K.Expert.ExcaliburGeo then return end
local X = K.Expert
local G = X.ExcaliburGeo
X.ExcaliburVisuel = X.ExcaliburVisuel or {}
local V = X.ExcaliburVisuel
-- Rechargement a chaud : on rend tout ce que l'ancien fichier avait pose.
if V.ToutEffacer then V.ToutEffacer() end
V.Actifs = {}
V.EcranJusqua = 0
V.SeriesVivantes = 0
local Actifs = V.Actifs

local BUDGET = V.BUDGET or { rochers = 14, etincelles = 80, loin = 6000 }
local Graine = V.Graine or function(i) return (math.sin(i * 127.1) * 43758.5453) % 1 end
local floor, min, max, sqrt = math.floor, math.min, math.max, math.sqrt

local ROCHER = "models/slayn/arkaia/arkaia_custom_rockbig_unlit02/arkaia_custom_rockbig_unlit02.mdl"
-- Le petit rocher est emis par le systeme de debris (dependance du .pcf).
local ROCHER_PETIT = "models/slayn/arkaia/arkaia_custom_rocksmall_unlit02/arkaia_custom_rocksmall_unlit02.mdl"
util.PrecacheModel(X.Modele.excalibur_lame)
util.PrecacheModel(ROCHER)
util.PrecacheModel(ROCHER_PETIT)
local SON = {}
for _, n in ipairs(G.SONS) do
    SON[n] = X.Son["excalibur_" .. n]
    util.PrecacheSound(SON[n])
end
local DEBRIS = X.Particule.ark_excalibur_doton_wall_floor
-- LES GERBES INVISIBLES (21/11/2026). Le systeme de gerbe du pack
-- (arkaia_kenexpert_excalibur_impact.pcf) cite encore `cruel/custom/magic_fire`,
-- un chemin d'auteur jamais livre : les neuf gerbes ne s'affichaient pas et la
-- console criait « unimplemented sprite renderer ». Le v2
-- (scripts/reparer_pcf_dependances.py --materiau) renvoie a la meme texture,
-- livree sous slayn/arkaia/arkaia_fire/magic_fire ; son systeme finit en _v2.
-- Tant qu'il n'est pas publie, chaque gerbe prend un coup bleu COMPLET du
-- catalogue, que `ark_ken_excalibur_effets 0` remet (retour en arriere).
local JET_PCF, JET_V2 = "arkaia_kenexpert_excalibur_impact_v2.pcf", "arkaia_kenexpert_excalibur_impact_burst_v2"
local JET_REPLI = "arkaia_susanoo_hit_blue"
local jetV2, effets
--- Le systeme de chaque gerbe : v2 publie, sinon le repli.
function V.Jet()
    effets = effets or GetConVar("ark_ken_excalibur_effets")
    if effets and not effets:GetBool() then return JET_REPLI end
    if jetV2 == nil then
        jetV2 = file.Exists("particles/" .. JET_PCF, "GAME")
        if jetV2 and not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[JET_PCF]) then
            game.AddParticles("particles/" .. JET_PCF)
        end
    end
    return jetV2 and JET_V2 or JET_REPLI
end
local ANG_JET = Angle(-90, 0, 0)
local C_ROCHER = Color(140, 180, 225)
local GRAVITE_ETINCELLE = Vector(0, 0, -950)
local PLAFOND_SERIES = 44     -- deux impacts complets a la fois, pas plus
local ECRAN_PLEIN, ECRAN_NUL = 3000, 6000
local VIDE = function() end   -- rendu de l'arme cachee
local RENDU = Angle(0, 0, 0)
local NOMS_POSES = { "aim_yaw", "aim_pitch", "body_yaw", "body_pitch", "head_yaw", "head_pitch" }
local TRACE_ROCHER = { mask = MASK_SOLID_BRUSHONLY, output = {} }

-- ── L'arme et la pose du lanceur ──────────────────────────────────────────

local function RestaurerArme(s)
    local w = s.arme
    if IsValid(w) and w.RenderOverride == VIDE then w.RenderOverride = s.armeAvant end
    s.arme, s.armeAvant = nil, nil
end

--- L'arme en main disparait tant que l'epee de chakra la remplace, et
--- revient quand la lame s'est dissipee apres l'impact.
function V.Arme(s, t, now)
    local voulu = t >= s.T.lameDebut and (not s.contact or now - s.contact < G.DISSOLUTION)
    local w = voulu and s.p:GetActiveWeapon() or nil
    if w and not IsValid(w) then w = nil end
    if w == s.arme then return end
    RestaurerArme(s)
    if w then
        s.armeAvant = w.RenderOverride
        w.RenderOverride = VIDE
        s.arme = w
    end
end

--- Vrai tant que l'epee de chakra remplace les lames tenues par ply : la
--- lame de la main gauche (style a deux lames) peut s'y fier pour se cacher
--- elle aussi.
function V.LamesCachees(ply)
    local s = Actifs[ply]
    return s ~= nil and s.arme ~= nil
end

--- DE COMBIEN LA CAMERA RECULE PENDANT LA TECHNIQUE, ou 0.
---
--- Une lame de 3600 unites ne tient pas dans la vue par-dessus l'epaule : on
--- ne voyait ni sa pointe ni ou elle allait tomber. La camera du lanceur
--- recule donc le temps du coup, exactement comme la charge du Kurotsuki.
---
--- La valeur vit dans le niveau (`cam_pullback`), donc elle se regle sur le
--- site ; 0 rend le comportement d'avant. La config est partagee, le client la
--- lit directement : aucun champ de plus a faire passer par le reseau.
--- Lue par `ark_core/cam/cl_ark_camera.lua`, une fois par image.
---
--- LA CAMERA REVIENT D'UN COUP A L'IMPACT. Le recul ne sert qu'a voir la lame
--- tomber : une fois au sol, la vue rentre instantanement derriere le joueur
--- (demande du 4 octobre 2026), sans attendre la fin de la technique ni un
--- fondu. Le second retour, vrai, dit a la camera de ne pas fondre.
function V.CameraRecule(ply)
    local s = Actifs[ply]
    if s == nil then return 0 end
    if s.contact or (s.T and CurTime() >= s.start + s.T.impact) then return 0, true end
    local row = KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE.ken_expert_excalibur
    local lvl = row and row.levels and row.levels[1]
    return tonumber(lvl and lvl.cam_pullback) or 0
end

local function NeutraliserPoses(s, p)
    local poses = s.poses
    if not poses then
        poses = {}
        for _, nom in ipairs(NOMS_POSES) do
            local id = p:LookupPoseParameter(nom)
            if id and id >= 0 then
                local lo, hi = p:GetPoseParameterRange(id)
                poses[#poses + 1] = { nom = nom, min = lo, max = hi, valeur = Lerp(p:GetPoseParameter(nom), lo, hi) }
            end
        end
        s.poses = poses
    end
    for i = 1, #poses do p:SetPoseParameter(poses[i].nom, 0) end
end

-- Le moteur recalcule ces poses a chaque image ; on ne rend la valeur d'avant
-- que si personne ne l'a reprise entre-temps.
local function RestaurerPoses(s)
    local p, poses = s.p, s.poses
    s.poses = nil
    if not poses or not IsValid(p) then return end
    for i = 1, #poses do
        local e = poses[i]
        if math.abs(Lerp(p:GetPoseParameter(e.nom), e.min, e.max)) <= 0.0001 then
            p:SetPoseParameter(e.nom, e.valeur)
        end
    end
    p:InvalidateBoneCache()
end

-- ── Les sons ──────────────────────────────────────────────────────────────

local function Jouer(s, nom)
    if s.sons[nom] or not IsValid(s.p) then return end
    local patch = CreateSound(s.p, SON[nom])
    if not patch then return end
    patch:SetSoundLevel(95)
    patch:PlayEx(0.8, 100)
    s.sons[nom] = patch
end

local function Relacher(s, nom)
    local patch = s.sons[nom]
    if patch then patch:FadeOut(0.08) end
end

--- Saut au depart, charge a la fin de l'impulsion, souffle de la frappe ; un
--- client arrive en retard ne rattrape pas un son deja passe.
function V.Sons(s, t)
    local T = s.T
    if not s.sonSaut then
        s.sonSaut = true
        if t < 0.3 then Jouer(s, "jump") end
    end
    if not s.sonCharge and t >= T.sautFin then
        s.sonCharge = true
        if t < T.frappe and t - T.sautFin < 0.5 then Jouer(s, "charge") end
    end
    if not s.sonFrappe and t >= T.frappe then
        s.sonFrappe = true
        Relacher(s, "charge")
        if t < T.impact then Jouer(s, "swing") end
    end
end

-- ── Les etats ─────────────────────────────────────────────────────────────

function V.Nouveau(p, cle, start, origin, hauteur, yaw, I, D, L, demi, sansCorps)
    local vivant = IsValid(p)
    local s = { p = vivant and p or nil, cle = cle, start = start,
        origin = Vector(origin.x, origin.y, origin.z), height = hauteur, yaw = yaw, yawVue = yaw,
        T = G.Temps({ impact_time = I, duration = D }), longueur = L, demi = demi,
        largeur = demi * G.LAME_LARGEUR, estMoi = vivant and p == LocalPlayer(),
        ligne = {}, n = 0, guide = {}, nGuide = 0, sons = {}, series = {},
        visee = { hit = Vector() }, derniere = { hit = Vector() },
        corpsFini = sansCorps or not vivant }
    if not s.corpsFini then
        s.mins, s.maxs = p:OBBMins(), p:OBBMaxs()
        s.os = p:LookupBone("ValveBiped.Bip01_R_Hand") or -1
        s.matrice = Matrix()
        local m = ClientsideModel(X.Modele.excalibur_lame, RENDERGROUP_TRANSLUCENT)
        if IsValid(m) then m:SetNoDraw(true); m:DrawShadow(false); s.modele = m end
    end
    return s
end

--- La direction figee : la ligne de sol est recalculee ici avec les memes
--- traces que le serveur. Le verrou du serveur remplace toujours la
--- prediction du lanceur.
function V.Verrouiller(s, hit, yaw, serveur)
    if s.verrouServeur and not serveur then return end
    s.yaw = math.NormalizeAngle(yaw)
    local r = math.rad(s.yaw)
    s.fx, s.fy = math.cos(r), math.sin(r)
    s.cx, s.cy = s.fy, -s.fx
    s.hit = s.hit or Vector()
    s.hit:SetUnpacked(hit.x, hit.y, hit.z)
    s.n = G.Ligne(s.hit, s.fx, s.fy, s.longueur, s.p, s.ligne)
    s.verrou = true
    s.yawVue = s.yaw
    if serveur then s.verrouServeur = true end
end

local function Poser(s, nom, pos, ang, duree)
    local P = ARK_PARTICULES
    if not nom or not P or not P.PoserLocal or V.SeriesVivantes >= PLAFOND_SERIES then return end
    local serie = P.PoserLocal(nom, pos, ang, duree, { traine = 1 })
    if serie then
        s.series[#s.series + 1] = serie
        V.SeriesVivantes = V.SeriesVivantes + 1
    end
end

-- Blocs projetes : trajectoire calculee une fois (atterrissage compris), les
-- modeles sont crees quelques-uns par image (V.SuivreImpact).
local function PreparerRochers(s, vie)
    local L, n = s.ligne, s.n
    local g = V.GRAVITE_ROCHER or 1650
    local rochers = {}
    for i = 1, BUDGET.rochers do
        local v = L[1 + floor(Graine(i + 13) * (n - 1))]
        local signe = i % 2 == 0 and 1 or -1
        local echelle = 0.65 + 0.5 * Graine(i + 79)
        local monte = 850 + Graine(i + 531) * 700
        local lat = signe * (310 + Graine(i + 735) * 370)
        local av = (Graine(i + 85) - 0.5) * 240
        local hx, hy = s.cx * lat + s.fx * av, s.cy * lat + s.fy * av
        local plat = 2 * monte / g
        local px, py = v.x + hx * plat, v.y + hy * plat
        TRACE_ROCHER.start = Vector(px, py, v.z + 450)
        TRACE_ROCHER.endpos = Vector(px, py, v.z - 1500)
        TRACE_ROCHER.filter = s.p
        local tr = util.TraceLine(TRACE_ROCHER)
        local sol, vol, garde = -math.huge, vie, true
        if tr.Hit then
            sol = tr.HitPos.z + 80 * echelle
            local disc = monte * monte + 2 * g * (v.z + 80 * echelle - sol)
            if disc < 0 then garde = false
            else
                vol = (monte + sqrt(disc)) / g
                hx, hy = hx * plat / vol, hy * plat / vol
            end
        end
        if garde then
            rochers[#rochers + 1] = { ox = v.x, oy = v.y, oz = v.z, vx = hx, vy = hy, monte = monte, vol = vol,
                sol = sol, echelle = echelle,
                ap = Graine(i + 10) * 360, ay = Graine(i + 20) * 360, ar = Graine(i + 30) * 360,
                sp = 70 + Graine(i + 80) * 110, sy = 90 + Graine(i + 90) * 140, sr = 55 + Graine(i + 100) * 170 }
        end
    end
    s.rochers, s.rocherSuivant = rochers, 1
end

local function Etincelles(s)
    local L, n = s.ligne, s.n
    local em = ParticleEmitter(L[1])
    if not em then return end
    for i = 1, BUDGET.etincelles do
        local v = L[1 + floor(Graine(i + 377) * (n - 1))]
        local e = em:Add("effects/spark", Vector(v.x, v.y, v.z + 20))
        if e then
            local lat, av = (Graine(i + 56) - 0.5) * 1600, (Graine(i + 59) - 0.5) * 280
            e:SetVelocity(Vector(s.cx * lat + s.fx * av, s.cy * lat + s.fy * av, 800 + Graine(i + 82) * 1400))
            e:SetGravity(GRAVITE_ETINCELLE); e:SetAirResistance(100)
            e:SetDieTime(0.8 + Graine(i + 76) * 0.8); e:SetStartAlpha(255); e:SetEndAlpha(0)
            e:SetStartSize(4 + Graine(i) * 6); e:SetEndSize(0); e:SetColor(155, 225, 255)
            e:SetStartLength(80 + Graine(i + 44) * 90); e:SetEndLength(8)
            e:SetCollide(true); e:SetBounce(0.15)
        end
    end
    em:Finish()
end

--- L'impact, a l'instant `quand` (celui du serveur). Les sons, l'ecran et les
--- debris partent une seule fois ; loin de la ligne, pas de debris.
function V.Impacter(s, quand)
    if s.contact or s.n < 2 then return end
    s.contact = quand
    local L, n = s.ligne, s.n
    local now = CurTime()
    local age = now - quand
    local vie = s.T.duree - s.T.impact
    Relacher(s, "charge"); Relacher(s, "swing")
    if age < 0.5 then
        sound.Play(SON.impact, L[1], 95, 100, 0.8)
        sound.Play(SON.explosion, L[math.ceil(n / 2)], 95, 100, 0.8)
    end
    local eye = EyePos()
    local d = sqrt(V.DistSegment2(eye.x, eye.y, eye.z, L[1].x, L[1].y, L[1].z, L[n].x, L[n].y, L[n].z))
    s.forceEcran = d <= ECRAN_PLEIN and 1 or max(0, 1 - (d - ECRAN_PLEIN) / (ECRAN_NUL - ECRAN_PLEIN))
    if s.forceEcran > 0 then V.EcranJusqua = max(V.EcranJusqua, quand + (V.DUREE_ECRAN or 2.5)) end
    if d > BUDGET.loin or age > 1 then return end
    local jet = V.Jet()
    for i = 0, 8 do Poser(s, jet, L[1 + floor(i / 8 * (n - 1))], ANG_JET, 1.6) end
    local ang = Angle(0, s.yaw, 0)
    for i = 1, n, 4 do
        local v = L[i]
        Poser(s, DEBRIS, Vector(v.x, v.y, v.z - 6), ang, vie)
    end
    PreparerRochers(s, vie)
    Etincelles(s)
end

function V.SuivreImpact(s)
    local r = s.rochers
    local i = s.rocherSuivant
    if not r or not i or i > #r then return end
    local fin = min(#r, i + 3)
    while i <= fin do
        local m = ClientsideModel(ROCHER, RENDERGROUP_TRANSLUCENT)
        if IsValid(m) then
            m:SetNoDraw(true); m:DrawShadow(false)
            m:SetModelScale(r[i].echelle, 0); m:SetColor(C_ROCHER)
            r[i].modele = m
        end
        i = i + 1
    end
    s.rocherSuivant = i
end

--- Le guide du lanceur : sa visee du moment, sur la ligne exacte que la lame
--- couvrira (rouge quand la direction n'est pas praticable).
function V.Guide(s, now)
    s.prochainGuide = now + 0.1
    local v = G.Visee(s.p, s.origin, s.height, s.yawVue, s.mins, s.maxs, s.visee)
    if v.valid then
        local d = s.derniere
        d.ok, d.fx, d.fy, d.yaw = true, v.fx, v.fy, v.yaw
        d.hit:SetUnpacked(v.hit.x, v.hit.y, v.hit.z)
    end
    s.guideOk = v.valid
    s.nGuide = G.Ligne(v.hit, v.fx, v.fy, s.longueur, s.p, s.guide)
end

--- Le lanceur fige sa direction lui-meme a la fin de la charge, comme le
--- serveur le fera : la lame part sans attendre le message.
function V.Predire(s)
    s.predit = true
    local v = s.visee.valid and s.visee or (s.derniere.ok and s.derniere)
    if v then V.Verrouiller(s, v.hit, v.yaw, false) end
end

--- Rend tout ce qui tient au corps du lanceur : pose, arme, lame, sons de
--- charge. L'impact, lui, continue jusqu'a `duration`.
function V.FinCorps(s)
    if s.finCorpsFait then return end
    s.finCorpsFait, s.corpsFini = true, true
    RestaurerArme(s)
    RestaurerPoses(s)
    for nom, patch in pairs(s.sons) do
        patch:Stop()
        s.sons[nom] = nil
    end
    if IsValid(s.modele) then s.modele:Remove() end
    s.modele = nil
end

function V.Effacer(s)
    V.FinCorps(s)
    if s.rochers then
        for _, r in ipairs(s.rochers) do
            if IsValid(r.modele) then r.modele:Remove() end
        end
        s.rochers = nil
    end
    local P = ARK_PARTICULES
    local n = #s.series
    for i = n, 1, -1 do
        if P and P.EteindreLocal then P.EteindreLocal(s.series[i]) end
        s.series[i] = nil
    end
    V.SeriesVivantes = max(0, V.SeriesVivantes - n)
    if Actifs[s.cle] == s then Actifs[s.cle] = nil end
end

function V.ToutEffacer()
    for _, s in pairs(Actifs) do V.Effacer(s) end
    V.EcranJusqua = 0
end

-- ── Le reseau ─────────────────────────────────────────────────────────────

local function Meme(s, start) return s and math.abs(s.start - start) < 0.05 end

net.Receive(G.NET, function()
    local genre = net.ReadUInt(2)
    local p = net.ReadEntity()
    local start = net.ReadFloat()
    if genre == G.DEPART then
        local origin, hauteur, yaw = net.ReadVector(), net.ReadFloat(), net.ReadFloat()
        local I, D, L, demi = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        if not IsValid(p) then return end
        local ancien = Actifs[p]
        if ancien then V.Effacer(ancien) end
        Actifs[p] = V.Nouveau(p, p, start, origin, hauteur, yaw, I, D, L, demi)
    elseif genre == G.VERROU then
        local hit, yaw = net.ReadVector(), net.ReadFloat()
        local s = IsValid(p) and Actifs[p]
        if Meme(s, start) then V.Verrouiller(s, hit, yaw, true) end
    elseif genre == G.IMPACT then
        local hit, yaw = net.ReadVector(), net.ReadFloat()
        local I, D, L, demi = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        local s = IsValid(p) and Actifs[p]
        if not Meme(s, start) then
            -- Arrive en cours de route : la rupture seule, sans lame ni pose.
            if s then V.Effacer(s) end
            local cle = IsValid(p) and p or {}
            s = V.Nouveau(p, cle, start, hit, 0, yaw, I, D, L, demi, true)
            Actifs[cle] = s
        end
        if not s.verrouServeur then V.Verrouiller(s, hit, yaw, true) end
        V.Impacter(s, start + I)
    elseif genre == G.ARRET then
        local impact = net.ReadBool()
        local s = IsValid(p) and Actifs[p]
        if Meme(s, start) then
            if impact then V.FinCorps(s) else V.Effacer(s) end
        end
    end
end)

-- ── Le temps ──────────────────────────────────────────────────────────────

hook.Add("Think", "ArkaiaKenExpertExcalibur", function()
    if not next(Actifs) then return end
    local now = CurTime()
    for _, s in pairs(Actifs) do
        local T = s.T
        local t = now - s.start
        if t >= T.duree then
            V.Effacer(s)
        else
            if not s.corpsFini then
                local p = s.p
                if not IsValid(p) or not p:Alive() or t >= T.retour then
                    V.FinCorps(s)
                else
                    if not s.verrou then s.yawVue = p:EyeAngles().y end
                    V.Sons(s, t)
                    V.Arme(s, t, now)
                    if s.estMoi and not s.verrou then
                        if now >= (s.prochainGuide or 0) then V.Guide(s, now) end
                        if t >= T.frappe and not s.predit then V.Predire(s) end
                    end
                end
            end
            -- L'impact se predit tant que le lanceur tient sa lame ; parti ou
            -- mort avant, seul le message du serveur le fera partir.
            if s.verrou and not s.contact and not s.finCorpsFait and t >= T.impact then V.Impacter(s, s.start + T.impact) end
            if s.contact then V.SuivreImpact(s) end
        end
    end
end)

-- ── Le dessin ─────────────────────────────────────────────────────────────

-- Le corps regarde la direction de la frappe, buste et tete neutres : une
-- fois par image et par lanceur (le joueur est dessine plusieurs fois).
local vuImage = setmetatable({}, { __mode = "k" })
hook.Add("PrePlayerDraw", "ArkaiaKenExpertExcalibur", function(p)
    if not next(Actifs) then return end
    local s = Actifs[p]
    if not s or s.corpsFini then return end
    local image = FrameNumber()
    if vuImage[p] == image then return end
    vuImage[p] = image
    RENDU.y = s.yawVue
    p:SetRenderAngles(RENDU)
    NeutraliserPoses(s, p)
    p:InvalidateBoneCache()
end)

hook.Add("PostDrawTranslucentRenderables", "ArkaiaKenExpertExcalibur", function(depth, sky)
    if depth or sky then return end
    if not next(Actifs) or not V.Dessiner then return end
    V.Dessiner(Actifs, CurTime())
end)

hook.Add("RenderScreenspaceEffects", "ArkaiaKenExpertExcalibur", function()
    if CurTime() > V.EcranJusqua or not V.Ecran then return end
    V.Ecran(Actifs, CurTime())
end)

hook.Add("PostCleanupMap", "ArkaiaKenExpertExcalibur", V.ToutEffacer)
hook.Add("ShutDown", "ArkaiaKenExpertExcalibur", V.ToutEffacer)

