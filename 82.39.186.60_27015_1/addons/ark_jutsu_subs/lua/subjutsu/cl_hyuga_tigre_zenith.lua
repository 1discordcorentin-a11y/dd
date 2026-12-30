-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_hyuga_tigre_zenith.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- HYUGA : LE TIGRE DU ZENITH (sub_hyuga_tigre_zenith) — rendu client.
-- Tout se rejoue depuis l'instant du lancement (t0, envoye par le serveur), aux instants de L.Temps :
--   poings charges (bleu a gauche, violet a droite) ; avec les Lions Jumeaux, deux petits lions (ceux d'Hinata, du
--   jeu) quittent les mains et montent au ciel ; le ciel s'ouvre (vortex de nuages, coeur d'encre, eclat
--   blanc) ; le lanceur s'eleve dans les airs ; le tigre geant a l'encre du jeu (3efb_2guyawa1, le
--   Tigre de Gai) sort du vortex et tourne en ronde dessous ; le lanceur vise (viseur au sol = la zone) et le lache :
--   il plonge sur le point vise en ouvrant la gueule (sa sequence « plongee ») ; l'impact (image figee grise et lignes
--   de vitesse, eclair blanc, marque d'encre au sol, ondes, gouttes) ; puis le tourbillon blanc au point d'impact.
-- Le lanceur voit la scene par une camera (ARK_CINE, fondue depuis sa camera de jeu ; ark_tigre_zenith_camera 0 la
-- coupe) : cinematique de l'appel, puis camera a l'epaule plus haute et plus reculee qui suit sa souris pendant la
-- visee, puis la plongee et l'impact vus de derriere lui.
-- Tous les dessins vivent dans PostDrawTranslucentRenderables avec la condition « effet actif » (jamais seulement quand
-- le lanceur est dessine) ; les crochets ne sont poses que pendant un effet.
if SERVER then return end

local L = ARK_TIGRE_ZENITH
local Num = L.Num
local MATREL = "slayn/arkaia/arkaia_tigre_zenith/"
-- les planches de l'impact (couronne, onde) : 30/11, tous les assets de la technique renommes dans un seul dossier
-- (lions_lab/outils/construire_publication.py, RENOMMAGE_tigre_zenith_avant_apres.txt)
local MATIMPACT = MATREL .. "arkaia_tigre_zenith_impact_"

local cvCamera = CreateClientConVar("ark_tigre_zenith_camera", "1", true, false,
    "Tigre du Zenith : 1 = la camera suit le tigre quand tu lances la technique, 0 = camera de jeu", 0, 1)

-- reglages de rendu (modifiables au banc).
-- Le tigre (3efb_2guyawa1_01_body01) : tete vers +X, ~760 u de long a l'echelle 1 ; sa sequence
-- « plongee » (3efb_2guyawa1_blt00, 2,93 s) ouvre la gueule. Les petits lions des mains : le lion des Lions Jumeaux
-- d'Hinata (2jskbod1), pose de liaison « reference ».
L.R = L.R or {
    seq = "reference", seq_vitesse = 0,        -- petits lions : pose de liaison (la sequence « eveil » est verticale)
    tete = Vector(15, 0, 0),                   -- museau du petit lion (u du modele)
    halo = 1.10,                               -- epaisseur du halo de chakra des petits lions
    chakra = 0.45,                             -- flammes de chakra sur les petits lions
    halo_force = 0.9,
    petit = 1.25,                              -- echelle des lions des mains (Lions Jumeaux)
    tigre_seq = "plongee",
    tigre_nez = Vector(320, 0, 60),            -- museau du tigre (u du modele, echelle 1)
    tigre_gueule = 0.45,                       -- part de la sequence jouee (au banc, 0,95 = gorge noire face camera)
    vortex = 900,                              -- rayon du vortex ouvert (u)
    distance = 12000,                          -- au-dela, rien n'est dessine
    couronne = 1.0,                            -- rayon de la couronne d'encre du jeu au pic / rayon de la zone
    onde = 1.0,                                -- force de l'onde blanche du jeu (x opacite 0,5 d'origine)
}
L.R.couronne = L.R.couronne or 1.0
L.R.onde = L.R.onde or 1.0
local R = L.R
-- l'enchainement apres l'impact (s) : image figee gris fonce (video de reference), couronne d'encre du jeu, flash blanc
-- et etoile (Hirudora du jeu), voile cyan (le souffle du tigre du jeu), puis le tourbillon
local APRES = { gris = 0.35, flash = 0.8, flash_fin = 1.3, voile_fin = 2.4 }
L.APRES = APRES
L.R.halo_tigre = L.R.halo_tigre or 1.045      -- epaisseur du halo cyan du tigre (echelle des os du double)
L.R.foudre = L.R.foudre or 1.0                -- frequence des eclairs (x)
L.R.post = L.R.post or 1.0                    -- force des effets d'ecran (x)
local CYAN = Color(110, 225, 255)
local CYAN_V = Vector(0.42, 0.86, 1.0)
local MODELE_TIGRE = "models/slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith.mdl"
local MODELE_LION = "models/slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_lion.mdl"
-- le lion de droite est violet : ses trois materiaux (corps, ombre, contour) ont une variante teintee
local MATS_VIOLET = {
    MATREL .. "arkaia_tigre_zenith_lion_1_violet",
    MATREL .. "arkaia_tigre_zenith_lion_2_violet",
    MATREL .. "arkaia_tigre_zenith_lion_contour_violet",
}

-- 1 = bleu (gauche), 2 = violet (droite) ; le violet garde peu de rouge (au banc, 176/96/255 tirait au rose)
local COUL = { Color(80, 160, 255), Color(118, 66, 255) }
local CV = { Vector(0.32, 0.63, 1.0), Vector(0.44, 0.24, 1.0) }
local HAUT = Vector(0, 0, 1)
local BAS = Vector(0, 0, -1)

local mats = {}
local function Mat(n)
    local m = mats[n]
    if not m then
        m = Material(string.find(n, "/", 1, true) and n or (MATREL .. n))
        mats[n] = m
    end
    return m
end

-- nuages cel (modele/fumee_encre.py), deux formes en alternance (avant L.Impact, qui s'en sert)
local NUAGES = { "nuage_cel_1", "nuage_cel_2", "nuage_cel_3", "nuage_cel_4" }
local function MatNuage(i) return Mat(NUAGES[(i % 4) + 1]) end

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
--- couleur d'un dessin ADDITIF qui s'efface : l'additif ignore l'alpha, on baisse le RVB (textures pre-multipliees)
local function Add(col, a)
    local k = math.Clamp(a, 0, 255) / 255
    return Color(col.r * k, col.g * k, col.b * k, 255)
end
local function Fenetre(t, a, b) return Lisse((t - a) / math.max(b - a, 0.001)) end

L.fx = L.fx or {}       -- un etat par lancement (cle = table) : { ply, t0, ... }

-- ── modeles clients ─────────────────────────────────────────────────────────────────────────────────────────
--- un modele client : `halo` = le double grossi par les os (halo de chakra), `violet` = materiaux violets (petit lion)
local function Modele(mdl, echelle, halo, violet, seq)
    -- (banc 30/11) util.IsValidModel rend false pour le lion des mains (9 os, 3 materiaux, charge pourtant tres bien) :
    -- les petits lions ne s'affichaient jamais. Le fichier present suffit (sinon ClientsideModel donnerait l'erreur).
    if not isstring(mdl) or not (util.IsValidModel(mdl) or file.Exists(mdl, "GAME")) then return nil end
    local e = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    -- echelle posee UNE fois (jamais de SetModelScale par image : erreur Chastiefol n° 7)
    e:SetModelScale(echelle, 0)
    if halo then
        local s = Vector(halo, halo, halo)
        for i = 0, e:GetBoneCount() - 1 do e:ManipulateBoneScale(i, s) end
    end
    if violet then
        for i, m in ipairs(MATS_VIOLET) do e:SetSubMaterial(i - 1, m) end
    end
    seq = seq or R.seq
    local q = e:LookupSequence(seq)
    if q and q >= 0 then e:ResetSequence(q) end
    e.ArkSeq = seq
    return e
end

local function Retirer(e) if IsValid(e) then e:Remove() end end

local function Poser(e, pos, ang, seq, cycle)
    if not IsValid(e) then return end
    if e.ArkSeq ~= seq then
        local q = e:LookupSequence(seq)
        if q and q >= 0 then e:ResetSequence(q) end
        e.ArkSeq = seq
    end
    e:SetPos(pos)
    e:SetAngles(ang)
    e:SetCycle(cycle % 1)
    e:InvalidateBoneCache()
end

-- ── geometrie de la scene ───────────────────────────────────────────────────────────────────────────────────
local function Bezier(a, c, b, u)
    local v = 1 - u
    return a * (v * v) + c * (2 * u * v) + b * (u * u)
end
local function Tangente(a, c, b, u)
    return (c - a) * (2 * (1 - u)) + (b - c) * (2 * u)
end

-- Le trajet du tigre (30/11, visee) : il sort du coeur du vortex en plongeant, s'incurve dans une RONDE sous le
-- vortex (il tourne en attendant que le lanceur vise), puis plonge de sa ronde sur le point vise.
local NEZ_MILIEU = 380      -- u du modele (echelle 1) du milieu du corps au museau : la ronde passe par le milieu

--- la ronde : museau et direction a l'instant t (le milieu du corps sur le cercle, sens trigonometrique)
local function Ronde(st, t)
    local x = t - st.T.orbite
    local g = st.th1 + st.w * x
    local M = st.O + Vector(math.cos(g), math.sin(g), 0) * st.Ro + HAUT * (st.houle * math.sin(x * 1.7))
    local d = Vector(-math.sin(g), math.cos(g), -0.12)
    d:Normalize()
    return M + d * (NEZ_MILIEU * st.ech), d
end

--- position du museau, direction, avancement et phase (« sortie », « ronde », « plongee ») du tigre a l'instant t
--- (depuis t0) ; en plongee, u > 1 = il s'enfonce apres l'impact
local function EtatTigre(st, t)
    local T = st.T
    if t < T.orbite then
        local u = math.Clamp((t - T.sortie) / math.max(T.orbite - T.sortie, 0.05), 0, 1)
        local A = st.V - HAUT * 40
        local B, dB = Ronde(st, T.orbite)
        local C = B - dB * (B:Distance(A) * 0.6)
        -- rapide a la sortie, il ralentit en entrant dans la ronde (sans s'arreter : il enchaine sur elle)
        local e = u * (1.6 - 0.6 * u)
        local d = Tangente(A, C, B, math.max(e, 0.02))
        d:Normalize()
        return Bezier(A, C, B, e), d, u, "sortie"
    end
    if not st.te or t < T.envoi then
        local p, d = Ronde(st, t)
        return p, d, 0, "ronde"
    end
    if not st.depart then st.depart, st.dDepart = Ronde(st, T.envoi) end
    local A = st.depart
    local B = st.cible + st.D * 40
    -- (banc v1 : de sa ronde, souvent derriere le lanceur, il fondait droit sur la camera, qui est derriere lui : on
    -- ne voyait que sa tete en travers de l'ecran) il passe HAUT au-dessus du lanceur, vers un point haut devant
    -- lui, puis plonge sur le point vise : toute la plongee reste devant la camera
    if not st.cDepart then
        local P = st.G + HAUT * st.Hvol
        local c = P + st.D * (math.max((B - P):Length2D(), 300) * 0.3)
        c.z = math.max(A.z, P.z + 300 * st.k, B.z + 700) + 150 * st.k
        st.cDepart = c
    end
    local C = st.cDepart
    local Tp = math.max(T.impact - T.envoi, 0.05)
    local u = (t - T.envoi) / Tp
    if u <= 1 then
        local e = math.Clamp(u, 0, 1) ^ 1.5
        local d = Tangente(A, C, B, math.max(e, 0.02))
        d:Normalize()
        -- il quitte sa ronde en virant (pas de cap qui saute d'un coup)
        local vir = Fenetre(t, T.envoi, T.envoi + 0.3)
        if vir < 1 then
            d = LerpVector(vir, st.dDepart, d)
            d:Normalize()
        end
        return Bezier(A, C, B, e), d, u, "plongee"
    end
    local d = Tangente(A, C, B, 1)
    d:Normalize()
    -- apres l'impact il continue sur sa lancee (vitesse de fin de course), le sol le coupe
    local v = Tangente(A, C, B, 1):Length() * 1.5 / Tp
    return B + d * (v * (t - T.impact)), d, u, "plongee"
end

-- ── reception ───────────────────────────────────────────────────────────────────────────────────────────────
local Installer, Desinstaller

local function Commencer(ply, t0, pos, H, yaw, bonus, lvl, Hvol)
    local cfg = L.Config(lvl) or {}
    local st = { ply = ply, t0 = t0, G = pos, H = H, yaw = yaw, bonus = bonus, cfg = cfg, T = L.Temps(cfg),
        Hvol = Hvol or 0 }
    st.k = math.Clamp(H / Num(cfg.hauteur_ciel, 1150), 0.35, 1)
    st.V = pos + HAUT * H
    st.F = Angle(0, yaw, 0):Forward()
    st.Rt = Angle(0, yaw, 0):Right()
    st.R = Num(cfg.zenith_rayon, 460)
    st.portee = Num(cfg.zenith_portee, 1800)
    st.visee = math.max(Num(cfg.zenith_visee, 4), 0.2)
    -- avant le lacher, la direction du point vise est celle du regard de depart
    st.D, st.DR = Vector(st.F), Vector(st.Rt)
    local ech = Num(cfg.echelle, 1.2) * st.k * (bonus and 1.1 or 1)
    st.ech = ech
    -- la ronde du tigre sous le vortex : le milieu de son corps sur un cercle (corps rigide : un rayon serre ferait
    -- deborder la queue), il la rejoint devant le lanceur
    -- (banc v3 : plus bas, sa queue pendante passait en haut de l'ecran pendant la visee, une grande tache blanche)
    st.O = st.V - HAUT * (170 * st.k)
    st.Ro = 0.8 * R.vortex * st.k
    st.w = 0.75
    st.houle = 25 * st.k
    st.th1 = math.rad(yaw)
    local mdl = isstring(cfg.modele) and cfg.modele or MODELE_TIGRE
    st.tigre = { corps = Modele(mdl, ech, nil, false, R.tigre_seq),
        -- le double grossi par les os : halo de chakra cyan (le tigre du jeu brille de taches cyan-vert)
        halo = Modele(mdl, ech, R.halo_tigre, false, R.tigre_seq),
        trace = {}, ttrace = 0, rubans = { {}, {}, {} } }
    st.eclairs = {}
    st.prochainEclair = 0
    st.foudre = 0
    st.nEclair = 0
    if bonus then
        local ml = isstring(cfg.modele_lion) and cfg.modele_lion or MODELE_LION
        st.petits = {}
        for i = 1, 2 do
            st.petits[i] = { corps = Modele(ml, R.petit, nil, i == 2), halo = Modele(ml, R.petit, 1.15), trace = {} }
        end
    end
    st.emetteur = ParticleEmitter(pos, false)
    st.id = tostring(t0) .. tostring(ply)
    L.fx[st] = true
    Installer()
    -- la camera du lanceur
    if ply == LocalPlayer() and cvCamera:GetBool() and ARK_CINE and ARK_CINE.Play then
        -- une seule cinematique, longue (la visee et la plongee n'ont pas de duree connue) : elle se termine par un
        -- second plan court qui la reprend et la fond vers la camera de jeu (L.FinCamera), apres le flash
        local duree = st.T.vise + st.visee + Num(cfg.plongee_max, 1.8) + APRES.flash_fin + 4
        st.cine = true
        ARK_CINE.Play({
            duration = duree, blendIn = 0.45, blendOut = 0.75,
            shot = function(p, u, base)
                if not L.fx[st] or st.annule then return end
                local o, v, fov = L.Vue(st, CurTime() - st.t0)
                return o, (v - o):Angle(), fov
            end,
        })
    end
    return st
end

--- la version RP (sub_hyuga_tigre_zenith_rp, 02/12) : le nuage seul, ouvert jusqu'a RP_FERMER ; ni tigre, ni camera,
--- ni eclairs, ni effet d'ecran, ni titre. Il s'ouvre et se referme plus lentement que celui du Tigre.
local function CommencerRP(ply, id, t0, pos, H, duree)
    local cfg = L.Config(1, L.JID_RP) or {}
    local st = { rp = true, rpId = id, ply = ply, t0 = t0, G = pos, H = H, cfg = cfg, duree = duree,
        T = { ouverture = 0, eclat = 1e5, sortie = 1e5, impact = 1e5 }, ouvre = 2.5, fermeture = 2 }
    st.k = math.Clamp(H / Num(cfg.hauteur_ciel, 1150), 0.35, 1)
    st.V = pos + HAUT * H
    L.fx[st] = true
    Installer()
    return st
end

--- la camera du lanceur rend la main : un plan court qui reprend la meme vue et la fond vers la camera de jeu
function L.FinCamera(st)
    if st.cineFin or not st.cine or not (ARK_CINE and ARK_CINE.Play) then return end
    st.cineFin = true
    ARK_CINE.Play({
        duration = 0.9, blendIn = 0, blendOut = 0.8,
        shot = function(p, u, base)
            if not L.fx[st] then return end
            local o, v, fov = L.Vue(st, CurTime() - st.t0)
            return o, (v - o):Angle(), fov
        end,
    })
end

local function Trouver(ply, centre)
    local meilleur, bt
    for st in pairs(L.fx) do
        if not st.impact and not st.annule and not st.rp then
            if (IsValid(ply) and st.ply == ply) or (centre and (st.cible or st.G):DistToSqr(centre) < 640000) then
                if not bt or st.t0 > bt then meilleur, bt = st, st.t0 end
            end
        end
    end
    return meilleur
end

net.Receive(L.NET, function()
    local ph = net.ReadUInt(L.BITS)
    local ply = net.ReadEntity()
    if ph == L.LANCER then
        local t0, pos, H, yaw, bonus, lvl, Hvol = net.ReadFloat(), net.ReadVector(), net.ReadFloat(), net.ReadFloat(),
            net.ReadBool(), net.ReadUInt(4), net.ReadFloat()
        Commencer(ply, t0, pos, H, yaw, bonus, lvl, Hvol)
    elseif ph == L.ENVOI then
        local te, cible, Tp = net.ReadFloat(), net.ReadVector(), net.ReadFloat()
        local st = Trouver(ply)
        if not st then return end
        local T = st.T
        st.te, st.cible = te, cible
        T.envoi = te - st.t0
        T.impact = T.envoi + Tp
        T.arrivee = T.impact - 0.4
        local D = cible - st.G
        D.z = 0
        if D:LengthSqr() < 100 then D = Vector(st.F) end
        D:Normalize()
        st.D = D
        st.DR = D:Angle():Right()
        local tr = util.TraceLine({ start = cible + HAUT * 40, endpos = cible - HAUT * 120, mask = MASK_SOLID_BRUSHONLY })
        st.nCible = (tr.Hit and tr.HitNormal.z > 0.6) and tr.HitNormal or HAUT
        st.rotAnnonce = math.random(0, 359)
    elseif ph == L.IMPACT then
        local centre, Rz, duree, Rt, n = net.ReadVector(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadUInt(8)
        local st = Trouver(ply, centre)
        if not st then return end
        st.impact = { t = CurTime(), centre = centre, R = Rz, duree = duree, Rt = Rt, n = n }
        L.Impact(st)
    elseif ph == L.RP_OUVRIR then
        local id, t0, pos, H, duree = net.ReadUInt(16), net.ReadFloat(), net.ReadVector(), net.ReadFloat(),
            net.ReadFloat()
        CommencerRP(ply, id, t0, pos, H, duree)
    elseif ph == L.RP_FERMER then
        local id = net.ReadUInt(16)
        for st in pairs(L.fx) do
            if st.rp and st.rpId == id and not st.finT then
                st.finT = CurTime()
                st.annule = true
            end
        end
    elseif ph == L.FIN then
        local raison = net.ReadString()
        for st in pairs(L.fx) do
            if st.ply == ply and not st.finT and not st.rp then
                st.finT = CurTime()
                if not st.impact then st.annule = true end
                if st.tourbillon then st.tourbillon.fin = math.min(st.tourbillon.fin, CurTime() + 0.4) end
            end
        end
        if ply == LocalPlayer() and ARK_CINE and ARK_CINE.Stop and raison ~= "" then
            for st in pairs(L.fx) do if st.ply == ply and st.annule and st.cine then ARK_CINE.Stop() end end
        end
    end
end)

-- ── l'impact (effets ponctuels) ─────────────────────────────────────────────────────────────────────────────
function L.Impact(st)
    local I = st.impact
    local c = I.centre
    I.rot = math.random(0, 359)
    -- la marque et les ondes suivent la pente du sol (au banc, un sol a peine incline coupait le disque en deux)
    local tr = util.TraceLine({ start = c + HAUT * 60, endpos = c - HAUT * 200, mask = MASK_SOLID_BRUSHONLY })
    I.normal = (tr.Hit and tr.HitNormal.z > 0.6) and tr.HitNormal or HAUT
    -- le tourbillon blanc se leve au flash (video : 9,2 s), il dure jusqu'a la fin des tics du serveur
    st.tourbillon = { debut = I.t + APRES.flash, fin = I.t + I.duree, R = I.Rt }
    -- (Hirudora du jeu, 2:28.4) eclats d'encre et de chakra cyan-vert qui volent et tournoient en 3D, et un anneau de
    -- nuages cel qui se souleve autour de la marque (au banc 29/11 soir, vu d'en haut, la couronne seule = un disque plat)
    local ke = math.Clamp(I.R / 500, 0.5, 1.6)
    I.eclats = {}
    for i = 1, 34 do
        local g = math.Rand(0, math.pi * 2)
        local dh = Vector(math.cos(g), math.sin(g), 0)
        local genre = i <= 20 and 1 or (i <= 27 and 2 or 3)
        I.eclats[i] = {
            p0 = c + dh * math.Rand(20, 90) * ke + HAUT * math.Rand(15, 50),
            v = dh * math.Rand(450, 1250) * ke + HAUT * math.Rand(350, 950),
            a0 = AngleRand(), axe = VectorRand():GetNormalized(), w = math.Rand(360, 900) * (math.random(2) == 1 and 1 or -1),
            lg = math.Rand(60, 170) * ke, la = math.Rand(24, 60) * ke, cell = math.random(0, 3), genre = genre,
            vie = math.Rand(1.1, 1.8),
        }
    end
    -- (banc m1 : 28 grosses bouffees = un tas d'autocollants de pres) le bourrelet est un mur de nuage (maillage) ;
    -- quelques bouffees seulement cassent son sommet, et une colonne monte au centre
    I.anneau = {}
    for i = 1, 12 do
        I.anneau[i] = { g = (i / 12) * math.pi * 2 + math.Rand(-0.15, 0.15), r = math.Rand(0.95, 1.12),
            h = math.Rand(0.85, 1.1), s = math.Rand(0.18, 0.3), m = MatNuage(i + math.random(0, 3)),
            ro = math.Rand(-15, 15), f = math.random(2) == 1 }
    end
    for i = 13, 17 do
        I.anneau[i] = { g = math.Rand(0, math.pi * 2), r = math.Rand(0.0, 0.2), h = math.Rand(1.0, 1.6), col = true,
            s = math.Rand(0.3, 0.42), m = MatNuage(i), ro = math.Rand(-15, 15), f = math.random(2) == 1 }
    end
    I.rotMur = math.Rand(0, 360)
    I.liste = {}
    local em = st.emetteur
    if em then
        em:SetPos(c)
        -- gouttes d'encre projetees
        for k = 1, 46 do
            local p = em:Add(Mat("goutte"), c + VectorRand() * 30 + HAUT * 20)
            if p then
                local d = VectorRand() d.z = 0 d:Normalize()
                p:SetVelocity(d * math.Rand(300, 900) + HAUT * math.Rand(250, 700))
                p:SetGravity(Vector(0, 0, -1200))
                p:SetDieTime(math.Rand(0.9, 1.6))
                p:SetStartAlpha(255) p:SetEndAlpha(0)
                p:SetStartSize(math.Rand(10, 26)) p:SetEndSize(math.Rand(4, 10))
                p:SetRoll(math.Rand(0, 360))
                p:SetColor(255, 255, 255)
                p:SetCollide(true) p:SetBounce(0.05)
            end
        end
        -- poussiere blanche en anneau
        for k = 1, 30 do
            local a = math.rad(k * 12 + math.Rand(-5, 5))
            local d = Vector(math.cos(a), math.sin(a), 0)
            local p = em:Add(MatNuage(k), c + d * 60 + HAUT * 20)
            if p then
                p:SetVelocity(d * math.Rand(500, 900) + HAUT * math.Rand(20, 80))
                p:SetAirResistance(140)
                p:SetDieTime(math.Rand(1.6, 2.6))
                p:SetStartAlpha(200) p:SetEndAlpha(0)
                p:SetStartSize(math.Rand(50, 80)) p:SetEndSize(math.Rand(150, 220))
                p:SetRoll(0)
                p:SetColor(235, 237, 246)
            end
        end
    end
    -- effets d'encre deja en jeu (article 9)
    ParticleEffect("arkaia_inkuton_explode_2", c + HAUT * 10, Angle(0, 0, 0))
    ParticleEffect("arkaia_hyuga_onde", c + HAUT * 4, Angle(0, 0, 0))
    -- lumiere de l'impact (douce : erreur Dragon n° 4, la vegetation blanchit au-dela de 4-5)
    -- un indice propre a cette lumiere (les modeles clients n'ont pas d'indice d'entite)
    local dl = DynamicLight(23000 + (IsValid(st.ply) and st.ply:EntIndex() or 0))
    if dl then
        dl.pos = c + HAUT * 80
        dl.r, dl.g, dl.b = 150, 140, 255
        dl.brightness = 4
        dl.decay = 1800
        dl.size = 900
        dl.dietime = CurTime() + 0.6
    end
end

-- ── dessin ──────────────────────────────────────────────────────────────────────────────────────────────────
--- un lion : le corps du jeu (rendu toon et coque de contour d'origine, eclairage uniforme : du chakra, pas de la
--- matiere eclairee par la map), les flammes de chakra qui courent dessus, puis le halo (double grossi, faces
--- arriere, additif). `alpha` < 1 : le corps opaque ne s'efface pas, seuls flammes et halo baissent.
local function DessinerLion(L1, pos, ang, seq, cycle, i, alpha, chakra)
    local corps, halo = L1.corps, L1.halo
    if not IsValid(corps) or alpha <= 0.02 then return end
    Poser(corps, pos, ang, seq, cycle)
    Poser(halo, pos, ang, seq, cycle)
    local c = CV[i]
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0.95, 0.97, 1.0)
    render.SetModelLighting(BOX_TOP, 1.15, 1.15, 1.2)
    render.SetModelLighting(BOX_BOTTOM, 0.55, 0.6, 0.75)
    corps:DrawModel()
    render.SuppressEngineLighting(false)
    if chakra > 0 then
        render.MaterialOverride(Mat("lion_chakra"))
        render.SetColorModulation(c.x * chakra * alpha, c.y * chakra * alpha, c.z * chakra * alpha)
        corps:DrawModel()
    end
    if IsValid(halo) and R.halo_force > 0 then
        local f = R.halo_force * alpha
        render.CullMode(MATERIAL_CULLMODE_CW)
        render.MaterialOverride(Mat("lion_chakra"))
        render.SetColorModulation(c.x * f, c.y * f, c.z * f)
        halo:DrawModel()
        render.CullMode(MATERIAL_CULLMODE_CCW)
    end
    render.MaterialOverride(nil)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
end

local function Origine(tete, ang, ech)
    return tete - ang:Forward() * (R.tete.x * ech) - ang:Up() * (R.tete.z * ech)
end

--- une trainee (ruban) le long des positions passees de la tete ; `additif` : le RVB s'efface (pas l'alpha)
local function Trainee(tr, larg, mat, col, alpha, additif)
    local n = #tr
    if n < 2 then return end
    render.SetMaterial(mat)
    render.StartBeam(n)
    for j = n, 1, -1 do
        local f = (n - j) / (n - 1)
        local a = alpha * (1 - f)
        render.AddBeam(tr[j], larg * (1 - f * 0.85), f, additif and Add(col, a) or ColorAlpha(col, a))
    end
    render.EndBeam()
end

local function Garder(tr, p, maxi)
    tr[#tr + 1] = p
    if #tr > maxi then table.remove(tr, 1) end
end

-- ── cartes et bouffees (Slayn, 29/11 soir : « les particules font un peu trop 2D, tres simple ») ────────────────────
-- Le Hirudora du jeu n'a pas de fumee floue : des nuages cel a bord festonne (blanc, gris-bleu, ombre nette) empiles
-- en profondeur, et des eclats d'encre anguleux qui tournoient en 3D. Ici : une carte = un quad oriente librement
-- (atlas possible) ; les bouffees sont des cartes face a la camera, triees de la plus lointaine a la plus proche.
local function Carte(p, dr, up, w, h, col, u0, v0, u1, v1)
    u0, v0, u1, v1 = u0 or 0, v0 or 0, u1 or 1, v1 or 1
    local x, y = dr * (w * 0.5), up * (h * 0.5)
    local r, g, b, a = col.r, col.g, col.b, col.a
    mesh.Begin(MATERIAL_QUADS, 1)
    mesh.Position(p - x + y) mesh.TexCoord(0, u0, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(p + x + y) mesh.TexCoord(0, u1, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(p + x - y) mesh.TexCoord(0, u1, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(p - x - y) mesh.TexCoord(0, u0, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.End()
end

--- dessine une liste de bouffees { p = pos, s = taille, c = Color, m = materiau, r = roulis (deg) } face a la camera
--- (le haut de la texture reste vers le haut de l'ecran : l'ombre cel reste en bas)
local function Bouffees(liste)
    local n = #liste
    if n == 0 then return end
    local oeil = EyePos()
    for i = 1, n do liste[i].d = liste[i].p:DistToSqr(oeil) end
    table.sort(liste, function(x, y) return x.d > y.d end)
    local ea = EyeAngles()
    local dr0, up0 = ea:Right(), ea:Up()
    for i = 1, n do
        local b = liste[i]
        if b.c.a > 1 then
            local ro = math.rad(b.r or 0)
            local cs, sn = math.cos(ro), math.sin(ro)
            render.SetMaterial(b.m)
            -- `f` : retournee en miroir (casse la repetition des quatre formes)
            if b.f then
                Carte(b.p, dr0 * cs + up0 * sn, up0 * cs - dr0 * sn, b.s, b.s, b.c, 1, 0, 0, 1)
            else
                Carte(b.p, dr0 * cs + up0 * sn, up0 * cs - dr0 * sn, b.s, b.s, b.c)
            end
        end
    end
end

local MAT_ECLATS_ADD
local function MatEclatsAdd()
    MAT_ECLATS_ADD = MAT_ECLATS_ADD or CreateMaterial("ark_tigre_zenith_eclats_add", "UnlitGeneric", {
        ["$basetexture"] = MATREL .. "eclats_encre", ["$additive"] = "1", ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    return MAT_ECLATS_ADD
end

-- ── mur de nuage (banc m1 : de pres, les bouffees separees faisaient des autocollants) ─────────────────────────────
-- Un anneau evase (maillage) habille de la texture mur_nuage (festons blancs en haut, corps gris, cel) : un bourrelet
-- de nuage d'un seul tenant, comme la vague blanche du Hirudora du jeu. Alpha-test : il ecrit la profondeur (l'anneau
-- s'occulte lui-meme sans tri) ; `seuil` 0,45 = entier, vers 1 = il se dissout en lambeaux, par le bas.
local MUR, MAT_MUR
--- (banc n1 : cercle parfait de hauteur constante = un gateau) anneau irregulier : la crete monte et descend, le
--- rayon ondule, le mur se bombe vers l'exterieur a mi-hauteur (une vague qui deferle)
local function MurMaillage()
    if MUR then return MUR end
    local tris, n, rep, evase = {}, 64, 5, 0.22
    local function S(a, rang)
        local g = a * math.pi * 2
        local ond = 1 + 0.05 * math.sin(g * 5 + 0.7) + 0.03 * math.sin(g * 11 + 2.1)
        local crete = 1 + 0.28 * math.sin(g * 3 + 1.3) + 0.16 * math.sin(g * 7 + 0.4) + 0.08 * math.sin(g * 13)
        local r, z, v
        if rang == 0 then r, z, v = ond, 0, 0.995
        elseif rang == 1 then r, z, v = ond * (1 + evase * 0.75), 0.55 * crete, 0.5
        else r, z, v = ond * (1 + evase), crete, 0.06 end
        tris[#tris + 1] = { pos = Vector(math.cos(g) * r, math.sin(g) * r, z), u = a * rep, v = v,
            color = Color(255, 255, 255, 255), normal = HAUT }
    end
    for j = 0, n - 1 do
        local a0, a1 = j / n, (j + 1) / n
        for rg = 0, 1 do
            S(a0, rg) S(a0, rg + 1) S(a1, rg + 1)
            S(a0, rg) S(a1, rg + 1) S(a1, rg)
        end
    end
    MUR = Mesh()
    MUR:BuildFromTriangles(tris)
    return MUR
end
local MAT_VENT
--- un mur : centre, rayon du bas, hauteur, rotation (deg), seuil (0,45 entier -> 1 dissous), gris (0-1) ;
--- `vent` : mur de vent strie translucide (tourbillon), `seuil` y sert d'opacite inverse (0,45 plein -> 1 nul)
local function Mur(c, r, h, rot, seuil, gris, vent)
    if seuil >= 0.99 or r <= 1 or h <= 1 then return end
    local mat
    if vent then
        MAT_VENT = MAT_VENT or CreateMaterial("ark_tigre_zenith_mur_vent", "UnlitGeneric", {
            ["$basetexture"] = MATREL .. "mur_vent", ["$translucent"] = "1", ["$nocull"] = "1", ["$vertexcolor"] = "1",
            ["$vertexalpha"] = "1" })
        mat = MAT_VENT
        mat:SetFloat("$alpha", math.Clamp((1 - seuil) / 0.55, 0, 1))
    else
        MAT_MUR = MAT_MUR or CreateMaterial("ark_tigre_zenith_mur", "UnlitGeneric", {
            ["$basetexture"] = MATREL .. "mur_nuage", ["$alphatest"] = "1", ["$alphatestreference"] = "0.45",
            ["$nocull"] = "1", ["$vertexcolor"] = "1" })
        mat = MAT_MUR
        mat:SetFloat("$alphatestreference", seuil)
    end
    mat:SetVector("$color", Vector(gris, gris, gris))
    local m = Matrix()
    m:Translate(c)
    m:Rotate(Angle(0, rot, 0))
    m:Scale(Vector(r, r, h))
    render.SetMaterial(mat)
    cam.PushModelMatrix(m)
    MurMaillage():Draw()
    cam.PopModelMatrix()
end

--- eclairage cel du tigre : une lumiere directionnelle (passe par la lightwarp du materiau : aplat blanc / aplat gris
--- net) venue du cote de la camera, un peu d'en haut et de cote, plus un cube ambiant oriente pareil (au banc 29/11,
--- l'eclairage uniforme d'avant donnait un tigre plat comme du papier)
local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function EclairageCel(centre, cote)
    -- (banc m1 : lumiere venue de la camera = tout ce qu'on voit est eclaire, tigre toujours plat) lumiere de COTE et
    -- d'en haut : un tiers de ce qu'on voit passe dans l'aplat gris
    local cle = EyePos() - centre
    cle:Normalize()
    cle = cle * 0.45 + HAUT * 0.6 + cote * 0.9
    cle:Normalize()
    render.SuppressEngineLighting(true)
    for i = 1, 6 do
        local k = 0.22 + 0.55 * math.max(DIRS[i]:Dot(cle), 0)
        render.SetModelLighting(i - 1, k * 0.96, k * 0.98, k * 1.04)
    end
    render.SetLocalModelLights({ { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.85, 0.85, 0.88), dir = -cle } })
end
local function FinEclairage()
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

local blanc = Color(255, 255, 255)
local encre = Color(14, 14, 20)

-- ── l'orage : eclairs entre les nuages du vortex, vers le sol, puis le long du tigre ──────────────────────────────
-- (Slayn, 29/11 soir : « un petit peu d'eclair ») ; trace en 3 passes (halo bleu, trait electrique, coeur blanc)
local function Zigzag(a, b, n, ecart)
    local d = b - a
    local long = d:Length()
    local dir = d:GetNormalized()
    local p1 = dir:Cross(math.abs(dir.z) < 0.9 and HAUT or Vector(1, 0, 0))
    p1:Normalize()
    local p2 = dir:Cross(p1)
    local pts = { a }
    for i = 1, n - 1 do
        local f = i / n
        local amp = ecart * long * (0.35 + math.sin(f * math.pi))
        pts[#pts + 1] = a + d * f + p1 * math.Rand(-amp, amp) + p2 * math.Rand(-amp, amp)
    end
    pts[#pts + 1] = b
    return pts
end

-- les sprites HL2 ne sont pas tous additifs (au banc 29/11 : eclairs NOIRS avec la couleur pre-multipliee) :
-- materiaux additifs propres sur leurs textures
local MAT_ADD = {}
local function MatAdd(tex)
    local m = MAT_ADD[tex]
    if not m then
        m = CreateMaterial("ark_tigre_zenith_" .. string.gsub(tex, "%W", "_"), "UnlitGeneric", {
            ["$basetexture"] = tex, ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
            ["$nocull"] = "1" })
        MAT_ADD[tex] = m
    end
    return m
end

local MAT_SOUS
local function TraitEclair(pts, larg, a)
    local n = #pts
    if n < 2 or a <= 0.01 then return end
    -- sous-couche bleu nuit translucide : sur les nuages blancs, l'additif seul ne se voit pas (banc 29/11)
    MAT_SOUS = MAT_SOUS or CreateMaterial("ark_tigre_zenith_eclair_sous", "UnlitGeneric", {
        ["$basetexture"] = "sprites/bluelaser1", ["$translucent"] = "1", ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    render.SetMaterial(MAT_SOUS)
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg * 2.0, j / n, Color(18, 34, 80, 125 * a)) end
    render.EndBeam()
    render.SetMaterial(MatAdd("sprites/bluelaser1"))
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg * 4.5, j / n, Add(Color(70, 130, 255), 150 * a)) end
    render.EndBeam()
    render.SetMaterial(MatAdd("sprites/lgtning"))
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg, (j / n) * 3 + a, Add(Color(185, 225, 255), 255 * a)) end
    render.EndBeam()
    render.SetMaterial(MatAdd("sprites/laserbeam"))
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg * 0.3, j / n, Add(blanc, 255 * a)) end
    render.EndBeam()
end

--- un eclair de a vers b ; `force` 0-1 (lumiere, eclair d'ecran, son) ; `sol` = il frappe le sol (secousse)
local function NouvelEclair(st, a, b, larg, duree, force, sol)
    local long = (b - a):Length()
    local E = { pts = Zigzag(a, b, sol and 16 or 11, 0.07), t0 = CurTime(), duree = duree, larg = larg, branches = {} }
    for _ = 1, math.random(1, sol and 3 or 2) do
        local i = math.random(3, #E.pts - 2)
        local p = E.pts[i]
        local fin = p + (b - a):GetNormalized() * (long * math.Rand(0.12, 0.3)) + VectorRand() * (long * 0.16)
        E.branches[#E.branches + 1] = Zigzag(p, fin, 6, 0.12)
    end
    st.eclairs[#st.eclairs + 1] = E
    st.foudre = math.max(st.foudre, force)
    st.nEclair = st.nEclair + 1
    local dl = DynamicLight(23100 + (st.nEclair % 4) + 4 * (IsValid(st.ply) and st.ply:EntIndex() or 0))
    if dl then
        dl.pos = b + HAUT * 30
        dl.r, dl.g, dl.b = 150, 190, 255
        dl.brightness = 2 + 3 * force
        dl.decay = 4000
        dl.size = 900 + 900 * force
        dl.dietime = CurTime() + duree
    end
    local sons = st.cfg.sons_eclair
    if istable(sons) and #sons > 0 and EyePos():DistToSqr(b) < 4500 * 4500 then
        sound.Play(sons[math.random(#sons)], b, sol and 105 or 92, math.random(88, 112), 0.55 + 0.45 * force)
    end
    if sol then util.ScreenShake(b, 3, 25, 0.35, 1800) end
end

--- l'orage du vortex : rare a l'ouverture, plus dense jusqu'a la sortie, eclairs au sol aux temps forts, puis des
--- arcs courts qui crepitent le long du tigre pendant la plongee
local function Orage(st, t)
    local T = st.T
    if st.annule or t < T.ouverture or t > T.impact + 0.1 then return end
    local ct = CurTime()
    local Rv = R.vortex * st.k
    local V = st.V
    -- les frappes au sol, aux temps forts : le ciel s'ouvre, l'eclat, le tigre sort
    st.frappes = st.frappes or {}
    for k, tf in ipairs({ T.ouverture + 0.25, T.eclat - 0.05, T.sortie + 0.35 }) do
        if not st.frappes[k] and t >= tf then
            st.frappes[k] = true
            local g = math.Rand(0, math.pi * 2)
            local cible = st.G + Vector(math.cos(g), math.sin(g), 0) * math.Rand(320, 700) * st.k
            local tr = util.TraceLine({ start = cible + HAUT * 200, endpos = cible - HAUT * 600, mask = MASK_SOLID_BRUSHONLY })
            if tr.Hit then cible = tr.HitPos end
            local dep = V + Vector(math.cos(g), math.sin(g), 0) * (Rv * math.Rand(0.4, 0.8))
            NouvelEclair(st, dep, cible, 34 * (0.6 + 0.4 * st.k), 0.32, 1, true)
        end
    end
    -- (30/11) au lacher, un eclair frappe le point vise : tout le monde voit ou le tigre va tomber
    if st.te and not st.frappeCible and t >= T.envoi + 0.08 then
        st.frappeCible = true
        local g = math.Rand(0, math.pi * 2)
        local dep = V + Vector(math.cos(g), math.sin(g), 0) * (Rv * 0.25)
        NouvelEclair(st, dep, st.cible + HAUT * 4, 40 * (0.6 + 0.4 * st.k), 0.42, 1, true)
    end
    if ct < st.prochainEclair then return end
    local dense = Fenetre(t, T.ouverture, T.sortie)
    st.prochainEclair = ct + math.Rand(0.09, 0.32) / (math.max(R.foudre, 0.1) * (0.45 + 0.55 * dense))
    -- (la ronde peut durer 4 s : l'orage s'espace, sinon les tonnerres s'empilent)
    if t >= T.orbite and not st.te then st.prochainEclair = st.prochainEclair + math.Rand(0.25, 0.5) end
    if t < T.sortie then
        -- d'un nuage a l'autre, au bord et SOUS le vortex (au banc, dans les nuages blancs, l'additif ne se voyait pas :
        -- devant le ciel gris, si)
        local g1 = math.Rand(0, math.pi * 2)
        if math.random() < 0.55 then
            -- a travers l'oeil noir du vortex : la ou un eclair se voit le mieux
            local g2 = g1 + math.pi + math.Rand(-0.9, 0.9)
            local a = V + Vector(math.cos(g1), math.sin(g1), 0) * (Rv * math.Rand(0.3, 0.6)) - HAUT * math.Rand(10, 40)
            local b = V + Vector(math.cos(g2), math.sin(g2), 0) * (Rv * math.Rand(0.3, 0.6)) - HAUT * math.Rand(10, 60)
            NouvelEclair(st, a, b, 22 * (0.6 + 0.4 * st.k), math.Rand(0.12, 0.22), 0.35, false)
        else
            local g2 = g1 + math.Rand(0.5, 1.3) * (math.random(2) == 1 and 1 or -1)
            local a = V + Vector(math.cos(g1), math.sin(g1), 0) * (Rv * math.Rand(0.9, 1.4)) - HAUT * math.Rand(40, 160)
            local b = V + Vector(math.cos(g2), math.sin(g2), 0) * (Rv * math.Rand(1.0, 1.6)) - HAUT * math.Rand(120, 320)
            NouvelEclair(st, a, b, 22 * (0.6 + 0.4 * st.k), math.Rand(0.12, 0.22), 0.35, false)
        end
    else
        -- le long du tigre : arcs courts autour de son corps (le chakra qui crepite)
        local nez, d = EtatTigre(st, t)
        local ech = st.ech
        local centre = nez - d * (260 * ech)
        local a = centre + VectorRand() * (230 * ech)
        local b = a + VectorRand() * (260 * ech) - d * (120 * ech)
        NouvelEclair(st, a, b, 14 * (0.6 + 0.4 * st.k), math.Rand(0.08, 0.16), 0.2, false)
    end
end

local function DessinerEclairs(st)
    local ct = CurTime()
    local i = 1
    while i <= #st.eclairs do
        local E = st.eclairs[i]
        local x = (ct - E.t0) / E.duree
        if x >= 1 then
            table.remove(st.eclairs, i)
        else
            -- trois pulsations qui s'eteignent
            local a = (1 - x) * (0.45 + 0.55 * math.abs(math.cos(x * 9.5)))
            TraitEclair(E.pts, E.larg, a)
            for _, br in ipairs(E.branches) do TraitEclair(br, E.larg * 0.5, a * 0.8) end
            i = i + 1
        end
    end
    -- l'eclair d'ecran retombe vite
    st.foudre = math.max(st.foudre - FrameTime() * 5, 0)
end

local function DessinerVortex(st, t)
    local T = st.T
    -- (version RP : `ouvre` / `fermeture` plus longs)
    local ouvert = Fenetre(t, T.ouverture, T.ouverture + (st.ouvre or 0.6))
    local ferme = st.annule and (1 - Fenetre(CurTime() - (st.finT or CurTime()), 0, st.fermeture or 0.5))
        or (1 - Fenetre(t, T.impact + 0.35, T.impact + 1.7))
    local o = ouvert * ferme
    local V = st.V
    -- les couches du vortex sont a plat : vues de profil (un joueur loin du lanceur), elles feraient une plaque dans le
    -- ciel ; elles s'effacent quand on les regarde de biais (vu d'en dessous, rien ne change)
    local vue = math.abs((V - EyePos()):GetNormalized().z)
    o = o * Lisse((vue - 0.12) / 0.3)
    if o <= 0.005 then return end
    local Rv = R.vortex * st.k * (0.25 + 0.75 * ouvert)
    local ct = CurTime()
    local k = st.k
    -- fond : lavis sombre doux (le ciel s'assombrit sous l'orage)
    render.SetMaterial(Mat("vortex_nuages"))
    render.DrawQuadEasy(V + HAUT * 40, BAS, Rv * 3.4, Rv * 3.4, Color(92, 96, 108, 190 * o), -ct * 10 + 120)
    -- (Slayn 29/11 soir : « trop 2D ») un ENTONNOIR et non un disque : des couches de plus en plus hautes, etroites et
    -- sombres, qui tournent de plus en plus vite ; on voit au travers du coeur de chacune la suivante (le tunnel de la
    -- video de reference), et la parallaxe joue quand la camera bouge. Le coeur noir flou d'avant (un disque) est retire.
    local tunnel = {
        { 560, 0.95, "vortex_coeur", 255, -ct * 30 },
        { 430, 0.9, "vortex_encre_2", 105, ct * 78 },
        { 290, 1.3, "vortex_encre_1", 150, -ct * 58 + 40 },
        { 150, 1.8, "vortex_encre_2", 200, ct * 42 + 100 },
    }
    for _, c in ipairs(tunnel) do
        local g = c[4]
        render.SetMaterial(Mat(c[3]))
        render.DrawQuadEasy(V + HAUT * (c[1] * k), BAS, Rv * c[2], Rv * c[2], Color(g, g, math.min(g + 6, 255), 250 * o),
            c[5])
    end
    -- lueur cyan au fond du tunnel (le chakra du tigre qui attend)
    local lu = (0.35 + 0.15 * math.sin(ct * 7)) * o * Fenetre(t, T.ouverture + 0.3, T.eclat)
    if lu > 0.01 then
        render.SetMaterial(Mat("eclat_add"))
        render.DrawQuadEasy(V + HAUT * (500 * k), BAS, Rv * 0.9, Rv * 0.9, Add(CYAN, 255 * lu), ct * 25)
    end
    -- (retour de Slayn 29/11 soir : « des paquets de fumee, sans detail ») le vortex de la video de reference = de longs coups
    -- de pinceau blancs en spirale, fibreux, des amas de nuages a bords nets et un lavis d'encre : deux grandes
    -- textures de 1 024 px (modele/fumee_encre.py) qui tournent a des vitesses differentes, plus de petits paquets
    render.SetMaterial(Mat("vortex_encre_2"))
    render.DrawQuadEasy(V + HAUT * 12, BAS, Rv * 3.1, Rv * 3.1, Color(255, 255, 255, 245 * o), ct * 16)
    render.SetMaterial(Mat("vortex_encre_1"))
    render.DrawQuadEasy(V - HAUT * 4, BAS, Rv * 2.35, Rv * 2.35, Color(255, 255, 255, 250 * o), ct * 30 + 70)
    -- meches de vent qui s'enroulent vers l'oeil en montant (mouvement et profondeur dans la spirale)
    render.SetMaterial(Mat("vent_encre"))
    -- (banc m1 : six rubans larges = bandes de plastique translucides) quatre meches fines, plus discretes
    for w = 1, 4 do
        local n = 14
        render.StartBeam(n + 1)
        for j = 0, n do
            local f = j / n
            local g = w * 1.571 + f * 2.4 + ct * 0.9
            local r = Rv * (1.45 - 1.15 * f)
            local p = V + Vector(math.cos(g) * r, math.sin(g) * r, 0) + HAUT * ((-30 + 220 * f) * k)
            local al = 120 * o * math.sin(math.pi * f)
            render.AddBeam(p, Rv * 0.06 * (1 - 0.5 * f), f * 1.5 - ct * 1.2 + w * 0.3, Color(250, 251, 255, al))
        end
        render.EndBeam()
    end
    -- nuages cel au bord : le contour du vortex n'est plus un cercle net, il bouillonne en relief (banc m1 : trop gros,
    -- trop clairs, deux formes repetees = des autocollants) ; plus nombreux, plus petits, gris d'orage, 4 formes en miroir
    if not st.bords then
        st.bords = {}
        -- (banc n1 : petites bouffees isolees = du pop-corn) un banc continu : rayons serres, tailles qui se chevauchent
        for i = 1, 34 do
            st.bords[i] = { g = (i / 34) * math.pi * 2 + math.Rand(-0.08, 0.08), r = math.Rand(1.0, 1.28),
                h = math.Rand(-60, 50), s = math.Rand(0.42, 0.72), m = MatNuage(i + math.random(0, 3)),
                ro = math.Rand(-18, 18), f = math.random(2) == 1 }
        end
        st.liste = {}
    end
    local liste = st.liste
    for i = #liste, 1, -1 do liste[i] = nil end
    for i, b in ipairs(st.bords) do
        local g = b.g + ct * 0.45
        local gris = 150 + 70 * (b.h + 70) / 130
        liste[i] = { p = V + Vector(math.cos(g) * Rv * b.r, math.sin(g) * Rv * b.r, b.h * k), s = Rv * b.s,
            c = Color(gris, gris, gris + 6, 250 * o), m = b.m, r = b.ro, f = b.f }
    end
    -- l'eclat : le ciel se dechire, des nuages jaillissent de l'oeil vers le bord
    local x = (t - T.eclat) / 0.7
    if x > 0 and x < 1 then
        local ex = 1 - (1 - x) ^ 3
        for i = 1, 10 do
            local g = i * 0.628 + ct * 0.3
            local r = Rv * (0.15 + 0.85 * ex)
            liste[#liste + 1] = { p = V + Vector(math.cos(g) * r, math.sin(g) * r, -40 * k - 60 * ex * k),
                s = Rv * (0.3 + 0.35 * ex), c = Color(250, 251, 253, 255 * (1 - Lisse((x - 0.6) / 0.4)) * o),
                m = MatNuage(i), r = (i * 37) % 30 - 15, f = i % 2 == 0 }
        end
    end
    Bouffees(liste)
    -- l'eclat blanc au coeur, au moment ou le ciel s'ouvre en grand (les rayons durs, en retrait : ils faisaient
    -- image de banque ; la lueur douce reste)
    local e = Fenetre(t, T.eclat, T.eclat + 0.12) * (1 - Fenetre(t, T.eclat + 0.18, T.eclat + 0.7))
    if e > 0.005 then
        render.SetMaterial(Mat("eclat"))
        render.DrawQuadEasy(V - HAUT * 12, BAS, Rv * 1.3 * e, Rv * 1.3 * e, Color(255, 255, 255, 110 * e), ct * 30)
        render.SetMaterial(Mat("eclat_add"))
        render.DrawQuadEasy(V - HAUT * 14, BAS, Rv * 2.2 * e, Rv * 2.2 * e, Add(Color(200, 210, 255), 255 * e), -ct * 20)
    end
end

local function DessinerMains(st, t)
    local ply = st.ply
    if not IsValid(ply) or not ply:Alive() or st.annule then return end
    local T = st.T
    local fin = 1 - Fenetre(t, T.impact + 0.05, T.impact + 0.4)
    local a = Fenetre(t, 0, 0.25) * fin
    if a <= 0.01 then return end
    for i, nom in ipairs({ "anim_attachment_LH", "anim_attachment_RH" }) do
        local id = ply:LookupAttachment(nom)
        local at = id and id > 0 and ply:GetAttachment(id)
        if at then
            local c = COUL[i]
            local pul = 1 + 0.18 * math.sin(CurTime() * 14 + i)
            render.SetMaterial(Mat("sprites/light_glow02_add"))
            render.DrawSprite(at.Pos, 46 * pul, 46 * pul, Add(c, 255 * a))
            render.DrawSprite(at.Pos, 18 * pul, 18 * pul, Add(blanc, 230 * a))
            render.SetMaterial(Mat("chakra_feu_add"))
            render.DrawSprite(at.Pos + HAUT * 8, 30 * pul, 48 * pul, Add(c, 255 * a))
            -- petites flammes qui montent des poings
            local em = st.emetteur
            if em and CurTime() >= (st["tmain" .. i] or 0) then
                st["tmain" .. i] = CurTime() + 0.04
                local p = em:Add(Mat("chakra_feu_add"), at.Pos + VectorRand() * 4)
                if p then
                    p:SetVelocity(HAUT * math.Rand(40, 90) + VectorRand() * 12)
                    p:SetDieTime(math.Rand(0.3, 0.5))
                    p:SetStartAlpha(255) p:SetEndAlpha(0)
                    p:SetStartSize(math.Rand(9, 15)) p:SetEndSize(2)
                    p:SetColor(c.r, c.g, c.b)
                end
            end
        end
    end
end

local function DessinerPetits(st, t)
    if not st.petits then return end
    local T = st.T
    local u = (t - T.envol) / math.max(T.ouverture + 0.5 - T.envol, 0.1)
    if u < 0 or u > 1.05 then return end
    local ply = st.ply
    for i = 1, 2 do
        local P = st.petits[i]
        if not P.depart then
            local id = IsValid(ply) and ply:LookupAttachment(i == 1 and "anim_attachment_LH" or "anim_attachment_RH")
            local at = id and id > 0 and ply:GetAttachment(id)
            P.depart = at and at.Pos or (st.G + HAUT * 60)
        end
        local s = i == 1 and -1 or 1
        local e = Lisse(u) ^ 1.3
        local B = st.V + st.Rt * (s * 60 * st.k)
        local C = P.depart + HAUT * (st.H * 0.4) + st.Rt * (s * 160)
        local tete = Bezier(P.depart, C, B, e)
        local d = Tangente(P.depart, C, B, math.max(e, 0.02))
        d:Normalize()
        local ang = d:Angle()
        Garder(P.trace, tete, 18)
        local alpha = Fenetre(u, 0, 0.12) * (1 - Fenetre(u, 0.85, 1.0))
        DessinerLion(P, Origine(tete, ang, R.petit), ang, R.seq, CurTime() * R.seq_vitesse * 1.3, i, alpha, 1.1)
        Trainee(P.trace, 26, Mat("chakra_add"), COUL[i], 255 * alpha, true)
    end
end

--- angle du tigre : son avant (+X du modele) dans la direction de plongee, le haut de sa tete vers l'ARRIERE du
--- lanceur : une camera qui regarde le ciel a son « haut » tourne vers l'arriere (au banc, avec l'avant, le tigre
--- arrivait la tete en bas)
--- (30/11, ronde) : en ronde son dos penche vers le centre du cercle (il vire) ; a la sortie on part du dos vers
--- l'arriere du lanceur (camera qui regarde le ciel) ; en plongee le dos vers le haut et vers le lanceur. Les
--- changements se fondent (jamais un tigre qui se retourne d'un coup)
local function PrefRonde(st, nez)
    local c = st.O - nez
    c.z = 0
    if c:LengthSqr() > 1 then c:Normalize() end
    return HAUT + c * 0.55
end
local function AngleTigre(st, nez, d, phase, t)
    local T = st.T
    local pref
    if phase == "sortie" then
        local u = math.Clamp((t - T.sortie) / math.max(T.orbite - T.sortie, 0.05), 0, 1)
        pref = LerpVector(Lisse(u), -st.F + HAUT * 0.3, PrefRonde(st, nez))
    elseif phase == "ronde" then
        pref = PrefRonde(st, nez)
    else
        st.prefDepart = st.prefDepart or PrefRonde(st, st.depart or nez)
        pref = LerpVector(Fenetre(t, T.envoi, T.envoi + 0.35), st.prefDepart, HAUT - st.D * 0.6)
    end
    local haut = pref - d * d:Dot(pref)
    if haut:LengthSqr() < 0.01 then haut = st.Rt end
    haut:Normalize()
    return d:AngleEx(haut)
end

local function DessinerTigre(st, t)
    local T = st.T
    if t < T.sortie then return end
    local tImp = st.impact and (st.impact.t - st.t0) or T.impact
    -- comme dans la video : a l'impact le tigre disparait (image figee grise, puis la marque vue d'en haut)
    if t > tImp + 0.06 then return end
    -- interrompu : le tigre deja sorti se dissout en 0,4 s (gouttes d'encre)
    if st.annule and CurTime() - (st.finT or CurTime()) > 0.4 then return end
    local Tg = st.tigre
    local corps = Tg and Tg.corps
    if not IsValid(corps) then return end
    local tt = math.min(t, T.impact + 0.5)
    local nez, d, u, phase = EtatTigre(st, tt)
    local ang = AngleTigre(st, nez, d, phase, tt)
    local ech = st.ech
    local orig = nez - ang:Forward() * (R.tigre_nez.x * ech) - ang:Up() * (R.tigre_nez.z * ech)
    -- la gueule s'ouvre pendant la plongee (sequence du jeu) ; figee grande ouverte a l'impact ; en ronde elle
    -- respire a peine
    local cycle
    if phase == "plongee" then
        cycle = 0.1 + math.Clamp(u, 0, 1) * (R.tigre_gueule - 0.1)
    else
        cycle = 0.07 + 0.04 * math.sin(CurTime() * 2.3)
    end
    Poser(corps, orig, ang, R.tigre_seq, cycle)
    local ancienClip = render.EnableClipping(true)
    -- rien au-dessus des nuages tant qu'il en sort ; puis plus rien a couper la-haut
    render.PushCustomClipPlane(BAS, -(st.V.z + (t < T.orbite + 0.4 and 10 or 4000)))
    -- rien sous le sol au point vise (il s'y engouffre)
    render.PushCustomClipPlane(HAUT, (st.cible or st.G).z - 6)
    -- l'encre du jeu, blanche et noire : eclairage cel (aplat blanc cote camera, aplat gris net de l'autre cote),
    -- jamais l'eclairage de la map (pas d'ombre de la map sur un dessin)
    EclairageCel(nez - d * (300 * ech), st.Rt)
    corps:DrawModel()
    FinEclairage()
    -- (Hirudora du jeu) un halo cyan l'entoure ; (banc 29/11 soir) plus de voile de chakra qui defile SUR le pelage :
    -- ses stries faisaient des bandes ondulees sur la face en gros plan
    render.SuppressEngineLighting(true)
    local halo = Tg.halo
    if IsValid(halo) then
        Poser(halo, orig, ang, R.tigre_seq, cycle)
        render.MaterialOverride(Mat("lion_chakra"))
        render.CullMode(MATERIAL_CULLMODE_CW)
        local f = 0.8 + 0.2 * math.sin(CurTime() * 13)
        render.SetColorModulation(CYAN_V.x * f, CYAN_V.y * f, CYAN_V.z * f)
        halo:DrawModel()
        render.CullMode(MATERIAL_CULLMODE_CCW)
    end
    render.MaterialOverride(nil)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(ancienClip)
    -- trois rubans de chakra (cyan au museau, cyan-vert aux flancs) qui le suivent
    local vole = phase ~= "plongee" or u < 1
    if phase ~= "plongee" or u < 1.02 then
        local dr, up = ang:Right(), ang:Up()
        Garder(Tg.rubans[1], nez - d * (60 * ech), 16)
        Garder(Tg.rubans[2], nez - d * (300 * ech) + dr * (170 * ech) + up * (60 * ech), 16)
        Garder(Tg.rubans[3], nez - d * (300 * ech) - dr * (170 * ech) + up * (60 * ech), 16)
    end
    local ar = 230 * (1 - Fenetre(t, T.impact - 0.05, T.impact + 0.05))
    if ar > 2 then
        Trainee(Tg.rubans[1], 150 * ech, Mat("chakra_add"), CYAN, ar, true)
        Trainee(Tg.rubans[2], 110 * ech, Mat("chakra_add"), Color(120, 255, 210), ar * 0.8, true)
        Trainee(Tg.rubans[3], 110 * ech, Mat("chakra_add"), Color(120, 255, 210), ar * 0.8, true)
    end
    -- il sort du ciel : la terre tremble sous son rugissement
    if not st.secoueSortie then
        st.secoueSortie = true
        util.ScreenShake(st.G, 4, 18, 1.4, 4000)
    end
    -- gouttes d'encre et volutes blanches qui s'arrachent de la criniere pendant la descente
    local em = st.emetteur
    if em and vole and CurTime() >= Tg.ttrace then
        -- (la ronde peut durer : un peu moins de matiere arrachee qu'en plongee)
        Tg.ttrace = CurTime() + (phase == "plongee" and 0.03 or 0.05)
        local larg = 420 * ech
        for k = 1, 2 do
            local p = em:Add(Mat("goutte"), orig + VectorRand() * larg * 0.5)
            if p then
                p:SetVelocity(d * 400 + VectorRand() * 120)
                p:SetGravity(Vector(0, 0, -900))
                p:SetDieTime(1.0)
                p:SetStartAlpha(240) p:SetEndAlpha(0)
                p:SetStartSize(math.Rand(16, 34)) p:SetEndSize(6)
                p:SetColor(255, 255, 255)
            end
        end
        -- braises orangees arrachees a la gueule (Hirudora du jeu, 2:28.7)
        if phase == "plongee" and u > 0.35 then
            for _ = 1, 2 do
                local s = em:Add("effects/spark", nez + VectorRand() * (90 * ech))
                if s then
                    s:SetVelocity(-d * math.Rand(200, 500) + VectorRand() * 220)
                    s:SetDieTime(math.Rand(0.4, 0.8))
                    s:SetStartAlpha(255) s:SetEndAlpha(0)
                    s:SetStartSize(math.Rand(4, 9)) s:SetEndSize(1)
                    s:SetStartLength(math.Rand(20, 50)) s:SetEndLength(4)
                    s:SetColor(255, math.random(150, 210), 80)
                    s:SetGravity(Vector(0, 0, -300))
                end
            end
        end
        -- nuages cel qui s'arrachent du corps (la video de reference : le tigre sort ENVELOPPE de nuages) ; roulis nul :
        -- l'ombre nette de la texture reste en bas
        Tg.nNuage = (Tg.nNuage or 0) + 1
        for k = 1, 2 do
            local q = em:Add(MatNuage(Tg.nNuage + k), orig - d * (math.Rand(150, 520) * ech) + VectorRand() * larg * 0.45)
            if q then
                q:SetVelocity(-d * math.Rand(120, 300) + VectorRand() * 90)
                q:SetAirResistance(60)
                q:SetDieTime(math.Rand(0.7, 1.1))
                q:SetStartAlpha(235) q:SetEndAlpha(0)
                q:SetStartSize(math.Rand(70, 120) * ech) q:SetEndSize(math.Rand(190, 280) * ech)
                q:SetRoll(0)
                q:SetColor(240, 242, 248)
            end
        end
    end
end

-- ── l'impact du jeu : 3efb_2guyawa1_hit00_ge00, rejoue image par image ────────────────────────
-- Couronne d'encre (06_00..06_04 : bord sombre au sol, disque bleu pale, murets qui se levent, bords dechires de la
-- planche ground00 qui change de rangee toutes les 2 images) et onde blanche shock01 (bande qui file du centre au bord).
-- Geometrie et courbes relues dans le xfbin par lions_lab/storm/effets_tigre.py (cm du jeu, 30 i/s).
local SOL_COURONNE = {
    xy = { 0.0009766, 0.0009766, 0.0009766, 0.003906, 0.02368, 0.04346, 0.04932, 0.05249, 0.05396, 0.05469, 0.05542, 0.05591, 0.0564, 0.05664, 0.05688, 0.05688, 0.05688, 0.05347, 0.04492, 0.03296, 0.02051 },
    z = { 0.002197, 0.002197, 0.002197, 0.007568, 0.03516, 0.05908, 0.06396, 0.06641, 0.06787, 0.07007, 0.07349, 0.07764, 0.08203, 0.08618, 0.08984, 0.09229, 0.09302, 0.08643, 0.06958, 0.04688, 0.02271 },
    h = { 4.96, 4.96, 4.96, 4.85, 4.29, 3.81, 3.71, 3.66, 3.63, 3.59, 3.52, 3.44, 3.35, 3.26, 3.19, 3.14, 3.13, 3.26, 3.6, 4.06, 4.54 },
    op = { 0, 0, 0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0 },
    v = { 0.75, 0.75, 0.75, 0, 0, 0.125, 0.125, 0.25, 0.25, 0.375, 0.375, 0.5, 0.5, 0.625, 0.625, 0.75, 0.75, 0.75, 0.875, 0, 0.125 },
}
local SOL_ONDE = { echelle = 16.29, op = 0.5, v = { 0.7, 0.7, 0.7, 0.7, 0.6751, 0.6043, 0.4939, 0.3499, 0.1784, -0.01443, -0.2226, -0.4398, -0.6602, -0.8774, -1.086, -1.278, -1.45, -1.594, -1.704, -1.775, -1.8 } }
local K_CM = 0.4985                       -- u GMod par cm du jeu (1 m = 49,85 u)
local COURONNE_MAX = 6201.8 * 0.05688     -- rayon du bord au pic (cm)
-- pieces dans l'ordre du jeu : r0, h0, v0 (bord interieur) -> r1, h1, v1 (exterieur), couleur de sommet, planche,
-- repetitions U / echelle V du materiau, depart U
local PIECES = {
    { 5441.4, -20.1, 0.99, 6201.8, -15.0, 0.75, Color(42, 42, 42), "couronne", 12, 0.5, 0.18 },        -- 06_00
    { 0, 20.5, 0.029, 5441.4, 0, 0.99, Color(195, 212, 255), "disque", 3, 0.125, 0.18 },              -- 06_01
    { 5441.4, 0, 0.99, 5812.4, 735.9, 0.75, Color(42, 42, 42), "couronne", 12, 0.5, 0 },                -- 06_02
    { 5441.4, 0, 0.99, 5812.4, 735.9, 0.75, Color(195, 212, 255), "couronne", 12, 0.5, 0 },             -- 06_03
    { 5697.4, 0, 0.99, 6286.9, 396.3, 0.78, Color(42, 42, 42), "couronne", 12, 0.5, 0.18 },             -- 06_04
}
-- l'onde : 8 cercles (rayon cm, v, alpha), 48 secteurs, U x3, V x2, alpha nul au bord (pre-multiplie : noir)
local ONDE = { { 0, 0.022, 1 }, { 7.8, 0.119, 1 }, { 15.6, 0.216, 1 }, { 28.3, 0.406, 1 }, { 40, 0.594, 1 },
    { 48.7, 0.776, 1 }, { 52.3, 0.876, 1 }, { 55.2, 0.971, 0 } }

local MAILLAGES
local function Maillages()
    if MAILLAGES then return MAILLAGES end
    MAILLAGES = {}
    for i, p in ipairs(PIECES) do
        local r0, h0, v0, r1, h1, v1, col, _, us, vs, u0 = unpack(p)
        local tris, n = {}, 32
        local function S(r, h, v, a)
            local g = a * math.pi * 2
            tris[#tris + 1] = { pos = Vector(math.cos(g) * r, math.sin(g) * r, h), u = (a + u0) * us, v = v * vs,
                color = col, normal = HAUT }
        end
        for j = 0, n - 1 do
            local a0, a1 = j / n, (j + 1) / n
            S(r0, h0, v0, a0) S(r1, h1, v1, a0) S(r1, h1, v1, a1)
            S(r0, h0, v0, a0) S(r1, h1, v1, a1) S(r0, h0, v0, a1)
        end
        local m = Mesh()
        m:BuildFromTriangles(tris)
        MAILLAGES[i] = m
    end
    local tris, n = {}, 48
    local function S(k, a)
        local o = ONDE[k]
        local g = a * math.pi * 2
        local c = 255 * o[3]
        tris[#tris + 1] = { pos = Vector(math.cos(g) * o[1], math.sin(g) * o[1], 0), u = a * 3, v = o[2] * 2,
            color = Color(c, c, c, 255), normal = HAUT }
    end
    for k = 1, #ONDE - 1 do
        for j = 0, n - 1 do
            local a0, a1 = j / n, (j + 1) / n
            S(k, a0) S(k + 1, a0) S(k + 1, a1)
            S(k, a0) S(k + 1, a1) S(k, a1)
        end
    end
    MAILLAGES.onde = Mesh()
    MAILLAGES.onde:BuildFromTriangles(tris)
    return MAILLAGES
end

--- valeur d'une courbe du jeu (1 = image 0) a l'image f, lineaire ; `palier` = sans interpolation (planche)
local function Courbe(T, f, palier)
    local i = math.floor(f)
    if i < 0 then return T[1] end
    if i >= #T - 1 then return T[#T] end
    if palier then return T[i + 1] end
    return Lerp(f - i, T[i + 1], T[i + 2])
end

local mTex = Matrix()
local function Decaler(mat, v)
    mTex:SetTranslation(Vector(0, v, 0))
    mat:SetMatrix("$basetexturetransform", mTex)
end

local function DessinerSolJeu(st, dt)
    local I = st.impact
    local f = dt * 30
    if f > #SOL_ONDE.v + 30 then return end
    local M = Maillages()
    local N = I.normal or HAUT
    local ang = N:Angle()
    ang.p = ang.p + 90
    ang:RotateAroundAxis(N, I.rot)
    -- echelle : la couronne au pic couvre la zone de degats (R.couronne x rayon)
    local F = (I.R * R.couronne) / (COURONNE_MAX * K_CM)
    local base = I.centre + N * 3
    -- la couronne
    local op = Courbe(SOL_COURONNE.op, f)
    if op > 0.01 and f < #SOL_COURONNE.op then
        local sxy = Courbe(SOL_COURONNE.xy, f) * K_CM * F
        local sz = Courbe(SOL_COURONNE.z, f) * K_CM * F
        local m = Matrix()
        m:Translate(base + N * (Courbe(SOL_COURONNE.h, f) * K_CM * F))
        m:Rotate(ang)
        m:Scale(Vector(sxy, sxy, sz))
        local v = Courbe(SOL_COURONNE.v, f, true)
        cam.PushModelMatrix(m)
        for i, p in ipairs(PIECES) do
            -- le disque 06_01 (planche board01 du jeu = 4 x 4 blanc) : remplace par la marque eclaboussee plus bas
            if p[8] ~= "disque" then
                local mat = Mat(MATIMPACT .. p[8])
                mat:SetFloat("$alpha", op)
                Decaler(mat, p[8] == "couronne" and v * p[10] / 0.5 or 0)
                render.SetMaterial(mat)
                M[i]:Draw()
            end
        end
        cam.PopModelMatrix()
    end
    -- la marque au sol : filaments blancs qui rayonnent, lavis cel, giclures d'encre (modele/fumee_encre.py) ; elle
    -- grandit avec la couronne puis reste jusqu'au tourbillon (au banc 29/11 soir : le disque uni vu d'en haut = plat)
    local am = Fenetre(dt, 0.03, 0.1) * (1 - Fenetre(dt, 2.2, 3.4))
    if am > 0.01 then
        local sxy = Courbe(SOL_COURONNE.xy, math.min(f, 16)) * K_CM * F
        local taille = 2 * 5441.4 * sxy * 1.08
        render.SetMaterial(Mat("sol_eclabousse"))
        render.DrawQuadEasy(base + N * 4, N, taille, taille, Color(225, 232, 255, 245 * am), I.rot)
    end
    -- l'onde blanche (additive, opacite 0,5 du jeu ; la bande quitte le disque a l'image 20)
    local nv = #SOL_ONDE.v
    if f < nv + 2 then
        local s = SOL_ONDE.echelle * K_CM * F
        local m = Matrix()
        m:Translate(base + N * 2)
        m:Rotate(ang)
        m:Scale(Vector(s, s, s))
        local mat = Mat(MATIMPACT .. "onde")
        local k = SOL_ONDE.op * R.onde
        mat:SetVector("$color", Vector(k, k, k))
        Decaler(mat, Courbe(SOL_ONDE.v, f))
        render.SetMaterial(mat)
        cam.PushModelMatrix(m)
        M.onde:Draw()
        cam.PopModelMatrix()
    end
end

local function DessinerImpact(st)
    local I = st.impact
    if not I then return end
    local dt = CurTime() - I.t
    local N = I.normal or HAUT
    local c = I.centre + N * 6
    DessinerSolJeu(st, dt)
    -- temps « image figee » : pendant le gris, les eclats et les nuages avancent au ralenti (x 0,2), puis repartent
    local te = dt < APRES.gris and dt * 0.2 or (APRES.gris * 0.2 + dt - APRES.gris)
    -- les eclats : chute balistique, rotation 3D autour d'un axe propre, couches d'encre / blanc / chakra additif
    if I.eclats then
        local g = Vector(0, 0, -1500)
        for _, E in ipairs(I.eclats) do
            local x = te / E.vie
            if x < 1 then
                local p = E.p0 + E.v * te + g * (0.5 * te * te)
                if p.z < c.z then p.z = c.z end
                local an = Angle(E.a0.p, E.a0.y, E.a0.r)
                an:RotateAroundAxis(E.axe, E.w * te)
                local al = 255 * (1 - Lisse((x - 0.65) / 0.35))
                local u0, v0 = (E.cell % 2) * 0.5, math.floor(E.cell / 2) * 0.5
                if E.genre == 3 then
                    render.SetMaterial(MatEclatsAdd())
                    Carte(p, an:Right(), an:Up(), E.la, E.lg, Add(Color(120, 255, 215), al), u0, v0, u0 + 0.5, v0 + 0.5)
                else
                    render.SetMaterial(Mat("eclats_encre"))
                    local col = E.genre == 1 and Color(26, 28, 38, al) or Color(250, 251, 255, al)
                    Carte(p, an:Right(), an:Up(), E.la, E.lg, col, u0, v0, u0 + 0.5, v0 + 0.5)
                end
            end
        end
    end
    -- l'anneau de nuages cel qui se souleve autour de la marque, et la colonne au centre
    if I.anneau and te < 2.4 then
        local ex = 1 - (1 - math.Clamp(te / 0.7, 0, 1)) ^ 3
        -- deux murs : l'exterieur s'evase et se couche, l'interieur monte plus haut ; ils se dissolvent par le bas
        local rm = I.R * (0.3 + 0.75 * ex)
        -- (banc n1 : deux murs hauts = un gateau a etages) un seul mur, plus bas, qui se dissout plus vite
        local hm = I.R * (0.12 + 0.2 * ex)
        local seuil = 0.45 + 0.55 * Lisse((te - 0.6) / 0.9)
        Mur(c - N * 4, rm, hm, I.rotMur + te * 18, seuil, 1)
        local liste = I.liste
        for i = #liste, 1, -1 do liste[i] = nil end
        local al = 250 * (1 - Lisse((te - 0.9) / 0.9))
        for i, b in ipairs(I.anneau) do
            local r = b.col and I.R * b.r or rm * (1 + 0.22) * b.r
            local h = b.col and (I.R * (0.15 + 0.5 * ex) * b.h + 70 * te) or hm * b.h
            local gr = b.col and 246 or 236
            liste[i] = { p = c + Vector(math.cos(b.g) * r, math.sin(b.g) * r, h), s = I.R * b.s * (0.6 + 0.5 * ex),
                c = Color(gr, gr, gr + 4, al), m = b.m, r = b.ro, f = b.f }
        end
        Bouffees(liste)
    end
    local df = dt - APRES.flash
    -- eclat blanc dresse au centre, au flash
    local e = df >= 0 and Fenetre(df, 0, 0.05) * (1 - Fenetre(df, 0.08, 0.45)) or 0
    if e > 0.005 then
        render.SetMaterial(Mat("eclat"))
        render.DrawSprite(c + HAUT * 90, 900 * e, 900 * e, Color(255, 255, 255, 255 * e))
        render.SetMaterial(Mat("eclat_add"))
        render.DrawSprite(c + HAUT * 90, 1300 * e, 1300 * e, Add(Color(190, 200, 255), 230 * e))
    end
end

local function DessinerTourbillon(st)
    local W = st.tourbillon
    if not W then return end
    local ct = CurTime()
    if ct > W.fin + 0.5 then return end
    local x = ct - W.debut
    local a = Fenetre(x, 0, 0.2) * (1 - Fenetre(ct, W.fin - 0.45, W.fin + 0.05))
    if a <= 0.005 then return end
    -- (30/11) le tourbillon reste au point d'impact (le lanceur est en l'air, loin)
    local c = st.impact.centre
    local Rt = W.R
    -- (comparaison a la video, 29/11) : vu d'en haut, un grand anneau blanc qui tourne autour du lanceur = la spirale du
    -- vortex posee a plat au sol, en deux couches qui tournent vite en sens contraires
    render.SetMaterial(Mat("vortex_encre_2"))
    render.DrawQuadEasy(c + HAUT * 10, HAUT, Rt * 2.9, Rt * 2.9, Color(255, 255, 255, 190 * a), -ct * 260)
    render.SetMaterial(Mat("vortex_encre_1"))
    render.DrawQuadEasy(c + HAUT * 46, HAUT, Rt * 2.4, Rt * 2.4, Color(250, 252, 255, 160 * a), ct * 190 + 40)
    -- (Slayn 29/11 soir : « trop 2D ») du volume : la video de reference (10,6 s) montre un MUR de vent blanc qui tourne autour
    -- du lanceur ; deux murs de nuage (maillage) qui tournent vite en sens contraires, ils montent au debut et se
    -- dissolvent a la fin (banc m1 : une chaine de bouffees en spirale faisait un mille-pattes)
    -- (banc n1 : murs de nuage pleins = gateau en couches) murs de VENT stries translucides qui tournent vite
    local monte = Lisse(x / 0.35)
    local seuil = 0.45 + 0.55 * (1 - a)
    Mur(c, Rt * 0.66, 210 * monte, ct * 170 + 90, seuil, 0.86, true)
    Mur(c, Rt * 0.88, 140 * monte, -ct * 230, seuil, 1, true)
    -- bandes de vent au pinceau (texture nette et fibreuse, modele/fumee_encre.py : au banc 29/11 soir, l'ancienne
    -- bande floue faisait une nappe brouillee vue de cote) ; cone qui s'evase, bandes fines qui spiralent
    local n = 36
    render.SetMaterial(Mat("vent_encre"))
    for b = 1, 11 do
        local h = 4 + (b - 1) * 32
        local r = Rt * (0.5 + 0.055 * b) * (0.92 + 0.08 * math.sin(ct * 3 + b))
        local decal = ct * (1.6 + b * 0.22) + b * 0.37
        -- une bande sur deux ombree gris-bleu : sur la neige, le blanc seul ne se voit pas
        local col = b % 2 == 0 and Color(168, 180, 204, 250 * a) or Color(250, 251, 255, 245 * a)
        render.StartBeam(n + 1)
        for j = 0, n do
            local ang = (j / n) * math.pi * 2
            -- chaque bande penche et tourne (elles spiralent au lieu d'empiler des anneaux plats)
            local p = c + Vector(math.cos(ang) * r, math.sin(ang) * r, h + math.sin(ang + ct * 5 + b * 1.7) * 24)
            render.AddBeam(p, 84 + b * 6, j / n * 3 + decal, col)
        end
        render.EndBeam()
        if b % 2 == 0 then
            local r2 = r * 0.97
            render.SetMaterial(Mat("trainee"))
            render.StartBeam(n + 1)
            for j = 0, n do
                local ang = (j / n) * math.pi * 2 + ct * (3.4 + b * 0.3)
                local p = c + Vector(math.cos(ang) * r2, math.sin(ang) * r2, h + 22 + math.sin(ang * 3) * 6)
                render.AddBeam(p, 16, (j / n) * 0.9, Color(255, 255, 255, 150 * a * (j / n)))
            end
            render.EndBeam()
        end
    end
    -- poussiere au sol qui tourne
    local em = st.emetteur
    if em and ct >= (W.tpous or 0) then
        W.tpous = ct + 0.06
        local ang = ct * 6
        for k = 0, 1 do
            local g = ang + k * math.pi
            local d = Vector(math.cos(g), math.sin(g), 0)
            local p = em:Add(MatNuage(k), c + d * Rt * 0.85 + HAUT * 12)
            if p then
                p:SetVelocity(Vector(-d.y, d.x, 0) * 420 + HAUT * 40)
                p:SetAirResistance(80)
                p:SetDieTime(0.9)
                p:SetStartAlpha(190 * a) p:SetEndAlpha(0)
                p:SetStartSize(36) p:SetEndSize(100)
                p:SetColor(190, 198, 216)
                p:SetRoll(0)
            end
        end
    end
end

-- ── le viseur du lanceur et l'annonce du point vise (30/11) ─────────────────────────────────────────────────
--- les points d'un cercle au sol (rayon r autour de c), chacun pose par une trace pour epouser pente et marches ;
--- recalcules seulement quand le centre bouge
local function PointsCercle(cache, c, r, n)
    if cache.c and cache.c:DistToSqr(c) < 16 and math.abs(cache.r - r) < 2 then return cache.pts end
    cache.c, cache.r = Vector(c), r
    local pts = cache.pts or {}
    for j = 0, n do
        local g = (j / n) * math.pi * 2
        local p = c + Vector(math.cos(g) * r, math.sin(g) * r, 0)
        local tr = util.TraceLine({ start = p + HAUT * 120, endpos = p - HAUT * 200, mask = MASK_SOLID_BRUSHONLY })
        pts[j + 1] = tr.Hit and (tr.HitPos + HAUT * 4) or (p + HAUT * 4)
    end
    cache.pts = pts
    return pts
end

local function Cercle(pts, larg, col, decal)
    local n = #pts
    if n < 2 then return end
    -- (banc v1 : trails/laser est rose, le cyan virait au violet ; banc v2 : un trait additif seul ne se voit pas sur
    -- la neige) un trait d'encre au pinceau dessous (la trainee, prise a sa tete : u fixe), le chakra cyan dessus
    local a = math.max(col.r, col.g, col.b) / 255
    -- (banc v3 : prise a u 0,12 la trainee n'etait qu'un fil gris) le plein du coup de pinceau, large
    render.SetMaterial(Mat("trainee"))
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg * 2.4, 0.45, Color(255, 255, 255, 250 * a)) end
    render.EndBeam()
    render.SetMaterial(Mat("chakra_add"))
    render.StartBeam(n)
    for j = 1, n do render.AddBeam(pts[j], larg, (j / n) * 6 + (decal or 0), col) end
    render.EndBeam()
end

--- le viseur (le lanceur seul ; le banc le montre pour son porteur via L.ViseurPour) : la zone qui sera frappee,
--- la ou le serveur fera tomber le tigre (meme calcul, L.Cible)
local function DessinerViseur(st, t)
    if st.annule or st.te or not IsValid(st.ply) then return end
    if st.ply ~= LocalPlayer() and st.ply ~= L.ViseurPour then return end
    local T = st.T
    local a = Fenetre(t, T.vise - 0.5, T.vise)
    if a <= 0.01 then return end
    local c, n = L.Cible(st.ply, st.portee)
    if not c then return end
    if n.z < 0.6 then n = HAUT end
    st.viseur = c
    local ct = CurTime()
    local Rz = st.R
    local pul = 0.8 + 0.2 * math.sin(ct * 7)
    -- la zone : un lavis d'encre sombre
    render.SetMaterial(Mat("sol_encre"))
    render.DrawQuadEasy(c + n * 3, n, Rz * 2.15, Rz * 2.15, Color(255, 255, 255, 80 * a), ct * 6)
    st.cacheViseur = st.cacheViseur or {}
    Cercle(PointsCercle(st.cacheViseur, c, Rz, 48), 30, Add(CYAN, 235 * a * pul), -ct * 0.6)
    -- quatre crans d'encre qui tournent, pointes vers le centre
    render.SetMaterial(Mat("trainee"))
    for i = 0, 3 do
        local g = ct * 0.9 + i * math.pi * 0.5
        local dx = Vector(math.cos(g), math.sin(g), 0)
        render.StartBeam(2)
        render.AddBeam(c + dx * (Rz * 0.6) + n * 6, 30, 0.95, Color(255, 255, 255, 230 * a))
        render.AddBeam(c + dx * (Rz * 0.86) + n * 6, 30, 0.05, Color(255, 255, 255, 230 * a))
        render.EndBeam()
    end
    render.SetMaterial(Mat("eclat_add"))
    render.DrawQuadEasy(c + n * 6, n, 110 * pul, 110 * pul, Add(Color(200, 240, 255), 210 * a), ct * 40)
end

--- l'annonce (tout le monde) : du lacher a l'impact, l'ombre du tigre grandit au point vise et un anneau cyan se
--- resserre sur la zone
local function DessinerAnnonce(st, t)
    if not st.te or st.impact or st.annule then return end
    local T = st.T
    local x = (t - T.envoi) / math.max(T.impact - T.envoi, 0.05)
    if x < 0 or x > 1.1 then return end
    local c, n, Rz = st.cible, st.nCible or HAUT, st.R
    local a = Fenetre(x, 0, 0.2)
    render.SetMaterial(Mat("sol_encre"))
    local s = Rz * (1.3 + 0.9 * Lisse(x))
    render.DrawQuadEasy(c + n * 3, n, s, s, Color(255, 255, 255, 210 * a * Lisse(x * 1.2)), st.rotAnnonce or 0)
    st.cacheAnnonce = st.cacheAnnonce or {}
    local base = PointsCercle(st.cacheAnnonce, c, Rz * 1.5, 48)
    local k = (1.5 - 0.5 * Lisse(x)) / 1.5
    local pts = st.ptsAnnonce or {}
    for j, p in ipairs(base) do pts[j] = LerpVector(k, c + n * 4, p) end
    st.ptsAnnonce = pts
    Cercle(pts, 36, Add(CYAN, 255 * a), CurTime() * 2)
end

-- ── fin d'un lancement ──────────────────────────────────────────────────────────────────────────────────────
local function Liberer(st)
    L.fx[st] = nil
    if st.tigre then Retirer(st.tigre.corps) Retirer(st.tigre.halo) end
    for _, lg in ipairs(st.petits or {}) do Retirer(lg.corps) Retirer(lg.halo) end
    if st.emetteur then st.emetteur:Finish() st.emetteur = nil end
end

local function Fini(st, ct)
    local t = ct - st.t0
    if st.rp then
        if st.finT then return ct - st.finT > st.fermeture + 0.3 end
        return t > st.duree + 10      -- (filet) la fermeture n'est jamais arrivee
    end
    if st.annule then return ct - (st.finT or ct) > 1.2 end
    if st.impact then
        local W = st.tourbillon
        return ct - st.impact.t > 5.2 and (not W or ct > W.fin + 0.6)
    end
    -- l'impact n'est jamais arrive (paquet perdu, lanceur hors de portee) : on oublie
    if st.te then return ct > st.te + 8 end
    return t > st.T.vise + st.visee + 8
end

local function Dessiner(bDepth, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    local ct = CurTime()
    local oeil = EyePos()
    local d2 = R.distance * R.distance
    for st in pairs(L.fx) do
        if Fini(st, ct) then
            Liberer(st)
        elseif st.rp then
            if oeil:DistToSqr(st.G) < d2 then DessinerVortex(st, ct - st.t0) end
        elseif oeil:DistToSqr(st.G) < d2 then
            local t = ct - st.t0
            local T = st.T
            -- (lanceur) la main revient a la visee : regard pose devant lui, vers le sol, a ~700 u (le viseur part
            -- de la, pas de la ou la souris a erre pendant la cinematique)
            if st.ply == LocalPlayer() and not st.anglesVise and not st.annule and t >= T.vise - 0.6 then
                st.anglesVise = true
                LocalPlayer():SetEyeAngles(Angle(math.deg(math.atan2(st.Hvol + 64, 700)), st.yaw, 0))
            end
            if st.cine and st.impact and not st.cineFin and ct >= st.impact.t + APRES.flash_fin + 0.15 then
                L.FinCamera(st)
            end
            DessinerViseur(st, t)
            DessinerAnnonce(st, t)
            DessinerVortex(st, t)
            Orage(st, t)
            DessinerEclairs(st)
            DessinerMains(st, t)
            DessinerPetits(st, t)
            DessinerTigre(st, t)
            DessinerImpact(st)
            DessinerTourbillon(st)
        end
    end
    if next(L.fx) == nil then Desinstaller() end
end

-- ── ecran (Slayn, 29/11 soir : « du bon post-process, des effets d'ecran ») ───────────────────────────────────
--   orage : le monde se desature (le tigre, le vortex et les eclairs, dessines apres, gardent leurs couleurs, comme
--   dans le Hirudora du jeu), vignette, rayons depuis le coeur du vortex, halo lumineux a l'eclat et sur le tigre,
--   eclairs d'ecran a chaque foudre ; plongee : flou de vitesse ; impact : image figee gris fonce (reference) et lignes
--   de vitesse ; flash : voile blanc, etoile a quatre branches (jeu) ; puis voile cyan qui retombe (jeu).
--- force pour le joueur local : pleine pres du lanceur, nulle au-dela de ~4 500 u
local function Proche(p)
    return 1 - Lisse((EyePos():Distance(p) - 1500) / 3000)
end

local AMB = {}
local function Ambiance()
    local a = AMB
    a.monde, a.bloom, a.rayons, a.flou, a.foudre = 0, 0, 0, 0, 0
    a.gris, a.lignes, a.eclair, a.etoile, a.voile = 0, 0, 0, 0, 0
    a.vortex, a.centre = nil, nil
    local ct = CurTime()
    local post = math.max(R.post, 0)
    for st in pairs(L.fx) do
        local T = st.T
        local t = ct - st.t0
        local f = Proche(st.G) * post * (ARK_VUE and ARK_VUE.Facteur(st.ply, st.G, 1500) or 1)      -- vue dégagée en bataille
        if f > 0 and not st.annule and not st.rp then
            local tImp = st.impact and (st.impact.t - st.t0) or T.impact
            local dt = t - tImp
            -- (30/11) pendant la visee le monde reprend un peu ses couleurs (il faut voir le sol et les cibles, comme
            -- la video de reference), puis se desature de nouveau au lacher
            local ciel = Fenetre(t, T.ouverture, T.sortie)
            local m = ciel * 0.75 * (1 - 0.65 * Fenetre(t, T.vise - 0.4, T.vise + 0.2))
            if st.te then m = math.max(m, ciel * 0.75 * Fenetre(t, T.envoi, T.envoi + 0.35)) end
            if dt >= 0 then m = m * (1 - Fenetre(dt, APRES.gris, APRES.flash)) end
            a.monde = math.max(a.monde, f * m)
            local b = 0.6 * Fenetre(t, T.eclat - 0.1, T.eclat + 0.08) * (1 - Fenetre(t, T.eclat + 0.3, T.eclat + 0.9))
                + 0.4 * Fenetre(t, T.sortie, T.sortie + 0.3) * (1 - Fenetre(t, T.vise - 0.4, T.vise))
            if st.te then
                b = b + 0.4 * Fenetre(t, T.envoi, T.envoi + 0.3) * (1 - Fenetre(dt, -0.05, 0.1))
            end
            a.bloom = math.max(a.bloom, f * b)
            local r = Fenetre(t, T.ouverture + 0.3, T.eclat) * (1 - Fenetre(t, T.sortie + 0.4, T.orbite + 0.2))
            if f * r > a.rayons then a.vortex = st.V a.rayons = f * r end
            a.flou = math.max(a.flou, f * Fenetre(t, T.impact - 0.7, T.impact - 0.2) * (1 - Fenetre(dt, 0, 0.05)))
            a.foudre = math.max(a.foudre, f * (st.foudre or 0))
            local I = st.impact
            if I then
                local fi = Proche(I.centre) * post * (ARK_VUE and ARK_VUE.Facteur(st.ply, I.centre, 1200) or 1)
                local fl = APRES.flash
                if dt >= 0 and dt < APRES.gris then a.gris = math.max(a.gris, fi) end
                local lg = 0
                if dt >= 0 and dt < APRES.gris + 0.08 then lg = 1 - Fenetre(dt, APRES.gris, APRES.gris + 0.08) end
                if dt >= fl and dt < APRES.flash_fin then lg = math.max(lg, 1 - Fenetre(dt, fl + 0.1, APRES.flash_fin)) end
                a.lignes = math.max(a.lignes, fi * lg)
                a.eclair = math.max(a.eclair, fi * Fenetre(dt, fl, fl + 0.05) * (1 - Fenetre(dt, fl + 0.1, APRES.flash_fin)))
                local e = Fenetre(dt, fl - 0.03, fl + 0.03) * (1 - Fenetre(dt, fl + 0.06, fl + 0.45))
                if e > a.etoile then a.centre = I.centre end
                a.etoile = math.max(a.etoile, fi * e)
                a.voile = math.max(a.voile, fi * Fenetre(dt, fl + 0.1, fl + 0.35) * (1 - Fenetre(dt, APRES.flash_fin, APRES.voile_fin)))
            end
        end
    end
    return a
end

local cmMonde = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
--- apres le monde opaque, AVANT nos dessins translucides : seul le monde perd ses couleurs
local function MondeGris(bDepth, bSky, ciel3d)
    if bDepth or ciel3d or (bSky and render.GetRenderTarget()) or ARK_KIRI_RENDU then return end
    local a = Ambiance()
    if a.monde <= 0.01 and a.gris <= 0.01 then return end
    -- (banc 29/11 : ciel et neige delavaient le tigre blanc) le monde passe au gris moyen, comme le fond du Hirudora
    -- du jeu : le tigre blanc, les nuages et les eclairs ressortent dessus. Image figee : le monde s'aplatit en gris
    -- sombre presque uni (video de reference 8,45 s ; au banc, le motif de la neige se lisait encore), nos effets non.
    cmMonde["$pp_colour_colour"] = math.max(1 - 0.85 * a.monde - a.gris, 0)
    cmMonde["$pp_colour_contrast"] = 1 + 0.05 * a.monde - 0.72 * a.gris
    -- (le contraste baisse : la luminosite remonte d'autant pour garder le meme gris moyen)
    cmMonde["$pp_colour_brightness"] = -0.3 * a.monde + 0.4 * a.gris
    cmMonde["$pp_colour_addb"] = 0.015 * a.monde
    DrawColorModify(cmMonde)
end

local cm = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local function EffetEcran()
    if ARK_KIRI_RENDU then return end
    local a = Ambiance()
    if a.rayons > 0.01 and a.vortex then
        local s = a.vortex:ToScreen()
        if s.visible then DrawSunbeams(0.86, 0.24 * a.rayons, 0.14, s.x / ScrW(), s.y / ScrH()) end
    end
    if a.bloom > 0.01 then DrawBloom(0.8, 1.2 * a.bloom, 7, 7, 2, 1.0, 0.75, 0.92, 1.0) end
    -- (banc m1 : a 0,55 les images fantomes du tigre faisaient des bandes ondulees sur sa face) flou plus leger
    if a.flou > 0.01 then DrawMotionBlur(0.5, 0.28 * a.flou, 0.01) end
    local gris, eclair, voile, foudre = a.gris, a.eclair, a.voile, a.foudre
    if gris <= 0 and eclair <= 0 and voile <= 0.01 and foudre <= 0.01 then return end
    cm["$pp_colour_colour"] = math.max(1 - gris - 0.35 * voile, 0)
    cm["$pp_colour_contrast"] = 1 - 0.15 * gris + 0.12 * foudre
    cm["$pp_colour_brightness"] = -0.22 * gris + 0.16 * eclair + 0.1 * foudre + 0.04 * voile
    cm["$pp_colour_addg"] = 0.05 * voile
    cm["$pp_colour_addb"] = 0.11 * voile + 0.03 * foudre
    DrawColorModify(cm)
end

--- les dessins 2D (lignes de vitesse, voile blanc) ; le banc l'appelle aussi a la capture (il coupe le HUD)
function L.Dessiner2D()
    if next(L.fx) == nil then return end
    cam.Start2D()
    L.Dessiner2DCorps()
    cam.End2D()
end

-- ── le titre (Slayn 30/11 : le texte japonais de Cruel Sun, « juste à droite le texte, c'est tout ») ────────────
-- chez le lanceur seulement : trois colonnes a droite (kanji au pinceau 天頂の虎, lecture, nom) apparaissent en
-- fondu quand la tete du tigre sort du ciel, et repartent en fondu. Rien d'autre (ni bandes, ni flash).
-- Ecrit avec la POLICE (Slayn : « autant le mettre en police ») : Yuji Syuku (OFL, ark_jutsu_subs/resource/fonts/
-- arkaia_yuji_syuku.ttf, livree par l'article 1 comme les autres polices : UI_AVANCEE.md), encre noire, lisere
-- blanc, halo cyan ; le nom latin en Courier New gras.
-- Mise en page de rita_lab/cinema/carton.py (un carton 512 x 1024 haut de 76 % de l'ecran).
-- (banc t1 : tenue 1,5 s, il debordait d'une seconde sur la visee) parti quand la main revient au lanceur
local TITRE = { debut = -0.05, entree = 0.4, tenue = 1.0, sortie = 0.6,
    kanji = "天頂の虎", lecture = "てんちょうのとら", latin = "TIGRE DU ZÉNITH" }       -- debut : depuis T.sortie
-- colonnes : x et y de depart, pas, taille des lettres (em), rayon du lisere, rayon de l'encre (pixels du carton
-- 512 x 1024), police, hauteur de ligne / em de la police (GMod : size = hauteur de ligne ; banc t2 : a size = em, les
-- kanji sortaient a 0,7 de l'image), japonais (le client Linux n'affiche rien au-dela de Latin-1 : wiki FontData
-- « extended »), espace entre mots.
-- (wiki « Finding the Font Name » : sous Windows le nom interne de la police, sous Linux le nom du fichier)
local YUJI = system.IsLinux() and "arkaia_yuji_syuku.ttf" or "Yuji Syuku"
local COLONNES = {
    { "kanji",   168, 60, 222, 196, 9, 3, YUJI, 1.448, true },
    { "lecture", 306, 70,  64,  48, 5, 1, YUJI, 1.448, true },
    { "latin",   414, 52,  60,  56, 5, 1, "Courier New", 1.133, false, 38 },
}
local polices = {}
--- polices a la taille de l'ecran : creees une fois au chargement (jamais dans un crochet de dessin, wiki
--- surface.CreateFont), recreees seulement si la resolution change ; le texte et son halo flou. Le carton fait 76 % de
--- la hauteur, sauf si les kanji depassaient 255 (limite de size) : tout le carton retrecit alors d'un bloc, net.
local function Polices()
    local s = math.min(ScrH() * 0.76 / 1024, 255 / (COLONNES[1][5] * COLONNES[1][9]))
    for _, c in ipairs(COLONNES) do
        local taille = math.Clamp(math.floor(c[5] * c[9] * s), 8, 255)
        local poids = c[8] == "Courier New" and 800 or 500
        surface.CreateFont("ArkTigreTitre_" .. c[1], { font = c[8], size = taille, weight = poids, antialias = true,
            extended = true })
        -- halo : le flou de 14 px du carton image (rita_lab/cinema/carton.py)
        surface.CreateFont("ArkTigreTitre_" .. c[1] .. "_halo", { font = c[8], size = taille, weight = poids,
            antialias = true, extended = true, blursize = math.Clamp(math.floor(14 * s), 2, 80) })
    end
    polices.s = s
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkTigreZenith_Polices", Polices)
local cTexte, cLisere, cHalo = Color(14, 12, 18), Color(250, 252, 255), Color(110, 225, 255)
local RONDE = {}
for i = 0, 11 do RONDE[#RONDE + 1] = { math.cos(i * math.pi / 6), math.sin(i * math.pi / 6) } end
local function Car(c, police, x, y, col) draw.SimpleText(c, police, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
local function DessinerTitre(st, w, h)
    if st.annule or (st.ply ~= LocalPlayer() and st.ply ~= L.ViseurPour) then return end
    local x = CurTime() - st.t0 - st.T.sortie - TITRE.debut
    local D = TITRE.entree + TITRE.tenue + TITRE.sortie
    if x < 0 or x > D then return end
    local a = Lisse(x / TITRE.entree) * (1 - Lisse((x - TITRE.entree - TITRE.tenue) / TITRE.sortie))
    local s = polices.s
    local ch = 1024 * s
    local x0, y0 = w - ch * 0.5 - w * 0.035, h * 0.5 - ch * 0.5
    cTexte.a, cLisere.a, cHalo.a = 255 * a, 255 * a, 255 * a
    local linux = system.IsLinux()
    for _, c in ipairs(COLONNES) do
        if not (linux and c[10]) then
            local police = "ArkTigreTitre_" .. c[1]
            local cx, y, pas = x0 + c[2] * s, y0 + c[3] * s, c[4] * s
            local rl, re = c[6] * s, c[7] * s
            for _, car in utf8.codes(TITRE[c[1]]) do
                local ch1 = utf8.char(car)
                if ch1 == " " then
                    y = y + (c[11] or 0) * s
                else
                    local cy = y + pas * 0.5
                    -- halo cyan (le lisere floute : le flou pose aux memes decalages que le lisere ; banc t2, un seul
                    -- flou au centre ne se voyait pas), lisere blanc tout autour, puis l'encre epaissie
                    for k = 1, #RONDE, 2 do
                        Car(ch1, police .. "_halo", cx + RONDE[k][1] * rl, cy + RONDE[k][2] * rl, cHalo)
                    end
                    for _, o in ipairs(RONDE) do Car(ch1, police, cx + o[1] * rl, cy + o[2] * rl, cLisere) end
                    for k = 1, #RONDE, 3 do
                        Car(ch1, police, cx + RONDE[k][1] * re, cy + RONDE[k][2] * re, cTexte)
                    end
                    Car(ch1, police, cx, cy, cTexte)
                    y = y + pas
                end
            end
        end
    end
end

local GRAD = { "vgui/gradient-l", "vgui/gradient-r", "gui/gradient_down", "gui/gradient_up" }
function L.Dessiner2DCorps()
    local w, h = ScrW(), ScrH()
    local a = Ambiance()
    -- vignette sombre pendant l'orage
    local vg = math.max(a.monde, a.gris)
    if vg > 0.01 then
        local bw, bh = w * 0.28, h * 0.32
        surface.SetDrawColor(6, 8, 14, 205 * vg)
        surface.SetMaterial(Mat(GRAD[1])) surface.DrawTexturedRect(0, 0, bw, h)
        surface.SetMaterial(Mat(GRAD[2])) surface.DrawTexturedRect(w - bw, 0, bw, h)
        surface.SetMaterial(Mat(GRAD[3])) surface.DrawTexturedRect(0, 0, w, bh)
        surface.SetMaterial(Mat(GRAD[4])) surface.DrawTexturedRect(0, h - bh, w, bh)
    end
    -- lignes de vitesse (image figee, puis flash)
    if a.lignes > 0.01 then
        surface.SetMaterial(Mat("lignes"))
        surface.SetDrawColor(255, 255, 255, 255 * a.lignes)
        local s = math.max(w, h) * (1.2 + 0.05 * math.sin(CurTime() * 40))
        surface.DrawTexturedRect(w / 2 - s / 2, h / 2 - s / 2, s, s)
    end
    -- voile blanc du flash, puis voile cyan
    if a.eclair > 0.01 then
        surface.SetDrawColor(255, 255, 255, 140 * a.eclair)
        surface.DrawRect(0, 0, w, h)
    end
    if a.voile > 0.01 then
        surface.SetDrawColor(150, 215, 255, 50 * a.voile)
        surface.DrawRect(0, 0, w, h)
    end
    -- etoile a quatre branches au point d'impact (Hirudora du jeu, 2:00.2)
    if a.etoile > 0.01 and a.centre then
        local s = (a.centre + HAUT * 70):ToScreen()
        if s.visible then
            local e = a.etoile
            local x, y = s.x, s.y
            surface.SetMaterial(Mat("sprites/light_glow02_add"))
            local c = Add(Color(200, 235, 255), 255 * e)
            surface.SetDrawColor(c.r, c.g, c.b, 255)
            surface.DrawTexturedRectRotated(x, y, h * 0.9 * e, h * 0.9 * e, 0)
            surface.SetDrawColor(255, 255, 255, 255)
            local lg = w * 1.5 * (0.6 + 0.4 * e)
            surface.DrawTexturedRectRotated(x, y, lg, h * 0.035 * e, 0)
            surface.DrawTexturedRectRotated(x, y, h * 0.035 * e, h * 1.3 * (0.6 + 0.4 * e), 0)
            surface.SetDrawColor(c.r, c.g, c.b, 255)
            surface.DrawTexturedRectRotated(x, y, lg * 0.35, h * 0.02 * e, 45)
            surface.DrawTexturedRectRotated(x, y, lg * 0.35, h * 0.02 * e, -45)
        end
    end
    -- le titre, par-dessus tout
    for st in pairs(L.fx) do DessinerTitre(st, w, h) end
end

-- ── camera du lanceur (et plan « lanceur » du banc) ───────────────────────────────────────────────────────
--- vue scenarisee a l'instant t (depuis t0) : origine, point vise, champ
--- la vue a l'epaule de la visee : plus haute et plus reculee que la camera de jeu (le sol devant lui, le viseur),
--- elle suit le regard du lanceur (sa souris ; au banc, les ordres du bot)
local function VueVisee(st)
    local ply = st.ply
    local ea = IsValid(ply) and ply:EyeAngles() or Angle(30, st.yaw, 0)
    local E = IsValid(ply) and ply:EyePos() or (st.G + HAUT * (st.Hvol + 64))
    local f, r = ea:Forward(), ea:Right()
    -- (banc v1 : a 60 u au-dessus de l'oeil, le lanceur cachait le viseur) plus haut : il passe dans le tiers bas de
    -- l'ecran, le viseur reste au centre (comme la video de reference)
    local o = E - f * 230 + HAUT * 115 + r * 50
    return o, o + f * 1000, 75
end

function L.Vue(st, t)
    local T, G, F, V = st.T, st.G, st.F, st.V
    local ply = st.ply
    -- le lanceur, en l'air
    local P = IsValid(ply) and ply:GetPos() or (G + HAUT * st.Hvol)
    -- 1. l'appel : (banc v1 : la camera regardait le ciel avant qu'on le voie decoller) d'abord on le VOIT
    -- s'elever : camera derriere et plus bas que lui, qui monte moins vite que lui et le suit des yeux ; puis elle
    -- le rejoint et leve les yeux vers le ciel qui s'ouvre
    local h = math.max(P.z - G.z, 0)
    local dos = G - F * 300 + st.Rt * 70 + HAUT * (70 + 0.45 * h)
    local monte = P - F * 250 + st.Rt * 60 + HAUT * 130
    local leve = Fenetre(t, 0.85, 1.4)
    local o = LerpVector(leve, dos, monte)
    local v = LerpVector(leve, P + HAUT * 50 + F * 60, V)
    local fov = Lerp(leve, 72, 82)
    -- le tigre sort du ciel : la camera suit son corps jusqu'a sa ronde
    if t >= T.sortie then
        local nezT, dT = EtatTigre(st, math.min(t, T.vise))
        local suit = Fenetre(t, T.sortie + 0.25, T.sortie + 0.6)
        o = LerpVector(suit, o, monte + HAUT * 40)
        v = LerpVector(suit, v, nezT - dT * (NEZ_MILIEU * st.ech))
    end
    -- 2. la visee : camera a l'epaule, la souris au lanceur
    local vis = Fenetre(t, T.vise - 0.5, T.vise)
    if vis > 0 then
        local o2, v2, f2 = VueVisee(st)
        o, v, fov = LerpVector(vis, o, o2), LerpVector(vis, v, v2), Lerp(vis, fov, f2)
    end
    if not st.te then return o, v, fov end
    -- 3. le lacher : derriere le lanceur face au point vise ; le tigre passe au-dessus et fond sur la cible
    local D, DR, C = st.D, st.DR, st.cible
    local x = Fenetre(t, T.envoi, T.envoi + 0.45)
    local o3 = P - D * 260 + DR * 90 + HAUT * 150 + D * (180 * Fenetre(t, T.envoi, T.impact))
    -- (banc v1) la camera regarde d'abord le ciel devant le point vise (le tigre y passe), puis descend avec lui
    local v3 = C + HAUT * (520 * (1 - Fenetre(t, T.envoi + 0.35, T.impact - 0.15)))
    o, v, fov = LerpVector(x, o, o3), LerpVector(x, v, v3), Lerp(x, fov, 80)
    -- 4. (Slayn 29/11 soir : « trop 2D ») l'impact en 3/4 au-dessus du point d'impact, cote lanceur, ~50 degres,
    -- comme la video de reference (9-10,6 s) : la couronne, les nuages, les eclats et le cone du tourbillon montrent leur
    -- relief. Ramenee devant un mur s'il y en a un.
    local plonge = Fenetre(t, T.impact - 0.05, T.impact + 0.12)
    if plonge > 0 then
        if not st.dessusSur then
            local dessus = C - D * 640 + DR * 120 + HAUT * (760 * (0.6 + 0.4 * st.k))
            local tr = util.TraceLine({ start = C + HAUT * 80, endpos = dessus, mask = MASK_SOLID_BRUSHONLY })
            st.dessusSur = tr.Hit and (tr.HitPos + (C + HAUT * 80 - dessus):GetNormalized() * 30) or dessus
        end
        o = LerpVector(plonge, o, st.dessusSur)
        v = LerpVector(plonge, v, C + D * 60)
        fov = Lerp(plonge, fov, 80)
    end
    return o, v, fov
end

-- ── crochets (poses le temps d'un effet) ─────────────────────────────────────────────────────────────────
Installer = function()
    hook.Add("PostDrawOpaqueRenderables", "ArkTigreZenith_Monde", MondeGris)
    hook.Add("PostDrawTranslucentRenderables", "ArkTigreZenith_Dessin", Dessiner)
    hook.Add("RenderScreenspaceEffects", "ArkTigreZenith_Ecran", EffetEcran)
    hook.Add("HUDPaint", "ArkTigreZenith_2D", L.Dessiner2D)
end
Desinstaller = function()
    hook.Remove("PostDrawOpaqueRenderables", "ArkTigreZenith_Monde")
    hook.Remove("PostDrawTranslucentRenderables", "ArkTigreZenith_Dessin")
    hook.Remove("RenderScreenspaceEffects", "ArkTigreZenith_Ecran")
    hook.Remove("HUDPaint", "ArkTigreZenith_2D")
end

hook.Add("ShutDown", "ArkTigreZenith_Fin", function()
    for st in pairs(L.fx) do Liberer(st) end
end)

