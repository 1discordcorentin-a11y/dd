-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c24b311d3108.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combos.lua",[=[
--[[
    SunsetEasyRP - Combos (retourne, lancer du marteau, Shoryuken, suplex, home run)
    Partage : moteur commun des animations a deux pantins

    Chaque combo (fichiers sh_combo_*.lua) decrit seulement son deroule et ses
    images cles ; ce moteur en tire, a partir de la meme horloge et des memes
    donnees des deux cotes, la place et la posture des deux pantins. Le serveur
    sait donc ou se trouve la victime au moment du coup et y pose son ragdoll,
    identique au pantin que voient les joueurs.

    Reperes : A = pied du tireur pendant l'action (au sol), av = du tireur vers
    la victime, gauche = sa gauche. Une cle donne le bassin (hx en avant de A,
    hy a gauche, hz au-dessus du sol), l'orientation du corps (p : + = penche en
    avant, - = en arriere ; y : tourne a gauche ; r : roulis) et la posture
    (SunsetTirBut.ChampsPose, en degres).

    Definition d'un combo (SunsetTirBut.Combo.Enregistrer) :
      cfg            table de reglages (sh_config.lua) : DistancePrise,
                     VitesseApproche, camera, HauteurLibre...
      yawVictime     orientation de la victime par rapport au tireur (180 = face
                     a lui, 0 = dos a lui)
      Temps(dA)      deroule ; doit donner T.saisie (fin de l'approche),
                     T.impact (le ragdoll part) et T.finTireur
      ClesTireur(T), ClesVictime(T)
      vol            nom d'un instant de T : de la jusqu'a T.impact, la victime
                     suit une parabole jusqu'a PointFrappe(s)
      Tour(T, t)     rotation sur place (degres) ajoutee au tireur, et a la
                     victime si victimeTourne (elle tourne alors autour de A)
      Vitesse(s)     vitesse du ragdoll au coup, pour une force x1
      Evenements(T)  sons { t, son, qui = "T"/"V", volume, ton, secousse }
      Place          traces a verifier { av, gauche, haut, msg } depuis A
      Accessoire     objet dans la main droite { modele, de, a, prise }
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.Combo = SunsetTirBut.Combo or {}
local K = SunsetTirBut.Combo
K.Types = K.Types or {}

local vHaut = Vector(0, 0, 1)
local HB = 38 -- hauteur du bassin d'un joueur debout

local tChamps = { "hx", "hy", "hz", "p", "y", "r" }
for _, s in ipairs(SunsetTirBut.ChampsPose) do tChamps[#tChamps + 1] = s end
K.Champs = tChamps
K.HauteurBassin = HB

function K.Enregistrer(sType, def)
    def.type = sType
    def.yawVictime = def.yawVictime or 180
    K.Types[sType] = def
end

-- Ajoute une cle ; raccourcis : brasAv / bras / coude = les deux bras,
-- jambes = { hanches, genoux } des deux cotes. Une valeur donnee pour un seul
-- cote (brasAvG...) l'emporte sur le raccourci.
local tRaccourcis = {
    brasAv = { "brasAvG", "brasAvD" },
    bras = { "brasG", "brasD" },
    coude = { "coudeG", "coudeD" },
}
function K.Cle(tCles, t, v)
    v.t = t
    for sCourt, tCotes in pairs(tRaccourcis) do
        if v[sCourt] ~= nil then
            for _, s in ipairs(tCotes) do
                if v[s] == nil then v[s] = v[sCourt] end
            end
            v[sCourt] = nil
        end
    end
    if v.jambes then
        if v.hanche == nil then v.hanche = v.jambes[1] end
        if v.hancheG == nil then v.hancheG = v.jambes[1] end
        if v.genou == nil then v.genou = v.jambes[2] end
        if v.genouG == nil then v.genouG = v.jambes[2] end
        v.jambes = nil
    end
    tCles[#tCles + 1] = v
end

-- Cle de depart : debout, bras le long du corps
function K.Debout(tCles, t, hx, v)
    v = v or {}
    v.hx, v.hy, v.hz, v.p, v.y, v.r = hx or 0, 0, HB, 0, 0, 0
    for _, s in ipairs(SunsetTirBut.ChampsPose) do
        if v[s] == nil then v[s] = 0 end
    end
    K.Cle(tCles, t, v)
end

function K.Completer(tCles)
    return SunsetTirBut.CompleterCles(tCles, tChamps)
end

function K.Etat(tCles, t, tSortie)
    return SunsetTirBut.Interpoler(tCles, t, tChamps, tSortie)
end

-- Point du repere de la scene, tourne de fOrbite degres autour de A
local function Point(s, hx, hy, hz, fOrbite)
    local x, y = hx, hy
    if fOrbite ~= 0 then
        local a = math.rad(fOrbite)
        local c, si = math.cos(a), math.sin(a)
        x, y = hx * c - hy * si, hx * si + hy * c
    end
    return s.prise + s.av * x + s.gauche * y + vHaut * hz
end
K.Point = Point

--------------------------------------------------------------------------------
-- Scene : s.type, s.prise, s.yaw, s.dureeApproche doivent etre remplis
--------------------------------------------------------------------------------
function K.Preparer(s)
    local def = K.Types[s.type]
    s.def = def
    local ang = Angle(0, s.yaw, 0)
    s.av = ang:Forward()
    s.gauche = -ang:Right()
    s.T = def.Temps(s.dureeApproche)
    s.clesT = K.Completer(def.ClesTireur(s.T))
    s.clesV = K.Completer(def.ClesVictime(s.T))
    if def.vol then
        local e = K.Etat(s.clesV, s.T[def.vol])
        local fOrbite = def.victimeTourne and def.Tour and def.Tour(s.T, s.T[def.vol]) or 0
        s.posLacher = Point(s, e.hx, e.hy, e.hz, fOrbite)
        s.posFrappe = def.PointFrappe(s)
    end
    local eFin = K.Etat(s.clesT, s.T.finTireur)
    s.posFinTireur = Point(s, eFin.hx, eFin.hy, 0, 0)
end

local function Tour(s, t)
    return s.def.Tour and s.def.Tour(s.T, t) or 0
end

-- Bassin, angles et posture du tireur a l'instant t
function K.Tireur(s, t, tSortie)
    local e = K.Etat(s.clesT, t, tSortie)
    local bassin = Point(s, e.hx, e.hy, e.hz, 0)
    return bassin, Angle(e.p, s.yaw + e.y + Tour(s, t), e.r), e
end

-- Bassin, angles et posture de la victime a l'instant t (en vol : parabole
-- jusqu'au point de frappe)
function K.Victime(s, t, tSortie)
    local def, T = s.def, s.T
    local e = K.Etat(s.clesV, t, tSortie)
    local fOrbite = def.victimeTourne and Tour(s, math.min(t, T.impact)) or 0
    local ang = Angle(e.p, s.yaw + def.yawVictime + e.y + fOrbite, e.r)
    if not def.vol or t < T[def.vol] then
        return Point(s, e.hx, e.hy, e.hz, fOrbite), ang, e
    end
    local D = T.impact - T[def.vol]
    if D <= 0 then return s.posFrappe, ang, e end
    local tau = math.min(t, T.impact) - T[def.vol]
    local g = def.cfg.Gravite or 600
    local v0 = (s.posFrappe - s.posLacher) / D + vHaut * (0.5 * g * D)
    return s.posLacher + v0 * tau - vHaut * (0.5 * g * tau * tau), ang, e
end

-- Origine du modele pour un bassin et des angles donnes (pivot au bassin)
function K.Origine(bassin, ang)
    return bassin - ang:Up() * HB
end

-- Direction de la jambe droite du tireur (bassin -> pied) pour une cle
function K.DirectionJambe(s, e)
    local p, h = math.rad(e.p), math.rad(e.hanche)
    local avCorps = s.av * math.cos(p) - vHaut * math.sin(p)
    local hautCorps = s.av * math.sin(p) + vHaut * math.cos(p)
    return -hautCorps * math.cos(h) + avCorps * math.sin(h)
end

-- Vitesse dans le repere de la scene (av, gauche, haut)
function K.Vecteur(s, fAv, fGauche, fHaut)
    return s.av * (fAv or 0) + s.gauche * (fGauche or 0) + vHaut * (fHaut or 0)
end
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_config.lua",[=[
--[[
    SunsetEasyRP - Tir au but
    Configuration
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.Config = SunsetTirBut.Config or {}
local C = SunsetTirBut.Config

-- Visee
C.Portee = 140              -- distance max pour selectionner un joueur (unites)
C.Recharge = 0              -- secondes entre deux tirs au but du meme joueur (0 = aucune attente)

-- Remise en jeu a la fin de la scene
-- true : la victime reapparait la ou son ragdoll est tombe (place libre la plus
-- proche) ; false : a sa place d'origine
C.VictimeLaOuTombee = true
-- true : le tireur revient a sa place d'origine ; false : la ou il a frappe
C.TireurRetourDepart = true

-- Elan du tireur
C.ElanMin = 150             -- le tireur recule au moins de ca avant de courir
C.ElanMax = 260
C.ElanMinimumAccepte = 60   -- en dessous (mur derriere), le tir est refuse
C.VitesseCourse = 300       -- unites / seconde

-- Placement : le corps de la victime s'allonge dans l'axe du tir, la tete
-- reste a sa place ; le tireur plante son pied d'appui juste devant la tete
C.LongueurCorps = 62
C.DistanceFrappe = 18       -- entre la tete et le bassin du tireur au moment du tir
C.DecalageHanche = 4        -- pied droit a droite du bassin

-- Deroule (secondes)
C.Preparation = 0.7         -- le tireur regarde le "ballon" avant de s'elancer
C.Armer = 0.22              -- jambe droite armee vers l'arriere
C.Frappe = 0.10             -- la jambe fouette vers l'avant
C.ImpactDansFrappe = 0.45   -- moment du contact dans la frappe (0 a 1)
C.Accompagner = 0.40        -- jambe haute apres le tir
C.Retour = 0.45             -- retour en position debout
C.PoseApres = 0.8           -- avant de rendre la main au tireur

-- Vol de la victime : vitesse donnee a tout le ragdoll au contact, pour une
-- force x1. Le clic droit de l'arme multiplie ces valeurs de x1 a x10.
-- (x10 = 16 000 : le serveur accepte jusqu'a 20 000, cf. vehiclespeed.lua)
C.ForceAvant = 1600
C.ForceHaut = 950
C.ForceTete = 350           -- en plus sur la tete, pour le coup du lapin
C.ForceDefaut = 5           -- force a la prise de l'arme
C.ForceMax = 10
C.VolMin = 3                -- la victime est rendue quand son ragdoll ne bouge
C.VolMax = 30           -- plus (apres VolMin), au plus tard apres VolMax

-- Camera exterieure des deux joueurs pendant la scene
C.DistanceCamera = 140
C.CameraCote = 22          -- degres : 0 = derriere, 90 = pile de profil (cote droit, celui du pied qui frappe) ; negatif = cote gauche
C.CameraPlongee = 12        -- degres en plus vers le bas

-- Posture de frappe (degres), images cles relatives au debut de l'armement.
--   hanche : jambe droite vers l'avant (+) / l'arriere (-)
--   genou  : flexion du genou droit ; genouG : flexion de la jambe d'appui
--   buste  : buste penche en arriere (+) / en avant (-)
--   brasG / brasD : bras ecartes sur le cote
C.Pose = {
    { t = 0,    hanche = 0,   genou = 0,  genouG = 0,  buste = 0,  brasG = 0,  brasD = 0 },
    { t = "armer",       hanche = -38, genou = 95, genouG = 20, buste = -6, brasG = 45, brasD = 25 },
    { t = "frappe",      hanche = 75,  genou = 10, genouG = 12, buste = 18, brasG = 70, brasD = 40 },
    { t = "accompagner", hanche = 100, genou = 5,  genouG = 8,  buste = 22, brasG = 60, brasD = 35 },
    { t = "retour",      hanche = 0,   genou = 0,  genouG = 0,  buste = 0,  brasG = 0,  brasD = 0 },
}

-- Sons
C.SonFrappe = "weapons/iceaxe/iceaxe_swing1.wav"
C.SonsImpact = {
    "physics/body/body_medium_impact_hard1.wav",
    "physics/body/body_medium_impact_hard2.wav",
    "physics/body/body_medium_impact_hard3.wav",
    "physics/body/body_medium_impact_hard4.wav",
}

--------------------------------------------------------------------------------
-- Coup de pied retourne (weapon_sunseteasy_retourne)
-- Saisie par les epaules, deux coups de genou dans le ventre, lancer juste
-- au-dessus du tireur, retourne acrobatique : la victime part derriere lui.
-- Visee, force (clic droit), recharge, remise en jeu et camera a la souris :
-- memes reglages que le tir au but ci-dessus.
--------------------------------------------------------------------------------
C.Retourne = C.Retourne or {}
local CR = C.Retourne

CR.DistancePrise = 30       -- entre les deux joueurs pendant la saisie
CR.VitesseApproche = 250    -- le tireur marche jusqu'a la victime (u/s)
CR.HauteurBassin = 38       -- hauteur du bassin d'un joueur debout
CR.LongueurJambe = 34       -- du bassin au coup de pied
CR.EpaisseurVictime = 8     -- le pied frappe sous le bassin de la victime
CR.Gravite = 600            -- chute de la victime lancee en l'air
CR.HauteurLibre = 135       -- plafond minimum au-dessus du tireur
CR.PlaceDerriere = 70       -- recul libre minimum derriere le tireur

-- Deroule (secondes)
CR.Saisie = 0.35            -- attrape les epaules, la victime se penche
CR.Genou = 0.42             -- un coup de genou (il y en a deux)
CR.GenouImpact = 0.13       -- contact du genou dans ce coup
CR.Soulever = 0.30          -- flexion puis lancer au-dessus de la tete
CR.Vol = 0.55               -- la victime en l'air jusqu'au retourne
CR.Saut = 0.32              -- le tireur saute et bascule en arriere avant le contact
CR.Accompagner = 0.12       -- jambe qui finit son mouvement
CR.Chute = 0.30             -- le tireur retombe sur le dos
CR.AuSol = 0.35             -- reste au sol
CR.Releve = 0.50            -- se releve d'un coup de reins
CR.PoseApres = 0.40         -- avant de rendre la main au tireur

-- Vol de la victime pour une force x1 (multiplie par le clic droit)
CR.ForceArriere = 1600      -- vers l'arriere du tireur
CR.ForceHaut = 1100

-- Camera : de profil pour voir le retourne ; la souris la tourne toujours
CR.DistanceCamera = 170
CR.CameraCote = 80
CR.CameraPlongee = 6

CR.SonsGenou = {
    "physics/body/body_medium_impact_hard5.wav",
    "physics/body/body_medium_impact_hard6.wav",
}
CR.SonLancer = "npc/zombie/claw_miss1.wav"
CR.SonChute = "physics/body/body_medium_impact_soft3.wav"

--------------------------------------------------------------------------------
-- Lancer du marteau (weapon_sunseteasy_marteau)
-- Attrape les chevilles, bascule la victime tete en bas, tourne sur lui-meme
-- de plus en plus vite et la lache : elle part en spirale sur sa gauche.
--------------------------------------------------------------------------------
C.Marteau = C.Marteau or {}
local CM = C.Marteau

CM.DistancePrise = 30
CM.VitesseApproche = 250
CM.HauteurLibre = 100
CM.Rayon = 95               -- place libre autour du tireur pour faire tourner la victime

CM.Attrape = 0.35           -- se baisse et attrape les chevilles
CM.Bascule = 0.40           -- la bascule tete en bas
CM.Tours = 3                -- tours complets avant de lacher
CM.DureeTours = 1.6         -- duree des tours (de plus en plus vite)
CM.Freinage = 0.8           -- dernier tour freine apres le lacher
CM.PoseApres = 0.3

CM.Vitesse = { av = 700, gauche = 1500, haut = 800 }   -- force x1

CM.DistanceCamera = 220
CM.CameraCote = 30
CM.CameraPlongee = 25       -- vue un peu d'en haut pour voir les tours

CM.SonAttrape = "physics/body/body_medium_impact_soft1.wav"
CM.SonTour = "npc/zombie/claw_miss1.wav"
CM.SonLacher = "npc/zombie/claw_miss2.wav"

--------------------------------------------------------------------------------
-- Shoryuken (weapon_sunseteasy_shoryuken)
-- Deux directs au visage, puis uppercut saute en vrille : la victime part a la
-- verticale et retombe du ciel.
--------------------------------------------------------------------------------
C.Shoryuken = C.Shoryuken or {}
local CS = C.Shoryuken

CS.DistancePrise = 24
CS.VitesseApproche = 250
CS.HauteurLibre = 130       -- le tireur saute haut

CS.Garde = 0.25             -- se met en garde
CS.Coup = 0.26              -- un direct (il y en a deux)
CS.CoupImpact = 0.08        -- contact du poing dans ce direct
CS.Accroupi = 0.22          -- s'accroupit avant l'uppercut
CS.Montee = 0.45            -- uppercut saute en vrille, jusqu'au sommet
CS.Chute = 0.35
CS.Reception = 0.35
CS.PoseApres = 0.35

CS.Vitesse = { av = 400, gauche = 0, haut = 2000 }     -- force x1 : surtout vers le ciel

CS.DistanceCamera = 180
CS.CameraCote = 60
CS.CameraPlongee = 0

CS.SonsCoup = {
    "physics/body/body_medium_impact_hard1.wav",
    "physics/body/body_medium_impact_hard3.wav",
}
CS.SonUppercut = "weapons/iceaxe/iceaxe_swing1.wav"
CS.SonReception = "physics/body/body_medium_impact_soft3.wav"

--------------------------------------------------------------------------------
-- Suplex allemand (weapon_sunseteasy_suplex)
-- Par derriere, ceinture la taille, pont arriere : tete plantee dans le sol,
-- la victime rebondit au loin comme une balle.
--------------------------------------------------------------------------------
C.Suplex = C.Suplex or {}
local CX = C.Suplex

CX.DistancePrise = 14       -- colle au dos de la victime
CX.VitesseApproche = 250
CX.HauteurLibre = 115
CX.PlaceDerriere = 65       -- la victime atterrit derriere le tireur

CX.Ceinture = 0.35          -- passe les bras autour de la taille
CX.Flexion = 0.25
CX.Pont = 0.45              -- souleve et bascule jusqu'a la tete au sol
CX.Tenu = 0.40              -- tient le pont
CX.Releve = 0.55
CX.PoseApres = 0.35

CX.Vitesse = { av = -1300, gauche = 0, haut = 1500 }   -- force x1 : rebond vers l'arriere

CX.DistanceCamera = 170
CX.CameraCote = 85          -- de profil pour voir le pont
CX.CameraPlongee = 5

CX.SonCeinture = "physics/body/body_medium_impact_soft1.wav"
CX.SonSouleve = "npc/zombie/claw_miss1.wav"
CX.SonSol = "physics/body/body_medium_break2.wav"

--------------------------------------------------------------------------------
-- Home run (weapon_sunseteasy_homerun)
-- Lance la victime en l'air devant lui et la frappe au pied-de-biche quand
-- elle redescend : elle part en cloche sur sa gauche. Le pied-de-biche n'est
-- qu'un modele dans la main du pantin, aucune arme n'est donnee.
--------------------------------------------------------------------------------
C.HomeRun = C.HomeRun or {}
local CH = C.HomeRun

CH.DistancePrise = 28
CH.VitesseApproche = 250
CH.HauteurLibre = 125

CH.Empoigne = 0.30
CH.Soulever = 0.30          -- flexion puis lancer
CH.Vol = 0.80               -- la victime monte puis redescend sur la batte
CH.Elan = 0.20              -- duree de la frappe
CH.Accompagner = 0.25
CH.Pose = 0.40              -- admire son coup
CH.Retour = 0.40
CH.PoseApres = 0.25

-- Ou la batte touche la victime (bassin), dans le repere du tireur
CH.PointFrappe = { av = 38, gauche = -6, haut = 55 }

CH.Vitesse = { av = 600, gauche = 1500, haut = 900 }   -- force x1

CH.Batte = "models/weapons/w_crowbar.mdl"
-- Point du modele tenu dans la main (le pied-de-biche est dans l'axe Y du
-- modele, de -15.6 a 18.6) : tenu pres du bout, il prolonge l'avant-bras
CH.PriseBatte = Vector(-0.63, -12, -3.65)

CH.DistanceCamera = 180
CH.CameraCote = 25
CH.CameraPlongee = 8

CH.SonEmpoigne = "physics/body/body_medium_impact_soft1.wav"
CH.SonLancer = "npc/zombie/claw_miss1.wav"
CH.SonBatte = "weapons/crowbar/crowbar_impact1.wav"
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_tirbut.lua",[=[
--[[
    SunsetEasyRP - Tir au but
    Partage : deroule, posture de frappe, rotations, blocage des joueurs en scene
]]--

SunsetTirBut = SunsetTirBut or {}
local C = SunsetTirBut.Config

-- Champs de posture des pantins (cf. le squelette dans cl_tirbut.lua)
SunsetTirBut.ChampsPose = {
    "buste", "torsion", "tete",
    "brasAvG", "brasG", "coudeG",
    "brasAvD", "brasD", "coudeD",
    "hanche", "genou", "hancheG", "genouG",
}

-- SUNSET PERF 29/10/2026 : capture du 28/10 23h47 (74 joueurs) : le StartCommand
-- plus bas coute 0,065 ms/tick cote serveur (chaque commande de chaque joueur),
-- pour un GetNW2Bool presque toujours faux. Cote serveur, sv_tirbut.lua, seul a
-- ecrire ce NW2Bool, en tient une copie dans SunsetTirBut.tOccupe : lecture de
-- table. Tant que sv_tirbut.lua n'annonce pas sa copie (bMiroirOccupe), et cote
-- client, c'est le NW2Bool comme avant. Meme reponse dans tous les cas.
local TB = SunsetTirBut

-- Joueur pris dans une scene (tireur ou victime), vrai des deux cotes
function SunsetTirBut.Occupe(ply)
    if TB.bMiroirOccupe then return IsValid(ply) and TB.tOccupe[ply] == true end
    return IsValid(ply) and ply:GetNW2Bool("SunsetTirBut_Occupe", false)
end

-- Cible possible : un joueur en vie ou un PNJ (pour tester sans second joueur)
function SunsetTirBut.CibleValide(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() then return ent:Alive() end
    if not ent:IsNPC() then return false end
    -- La vie des PNJ n'est pas envoyee aux clients : seul le serveur la verifie
    return CLIENT or ent:Health() > 0
end

--------------------------------------------------------------------------------
-- Deroule d'une scene, en secondes depuis son debut
--------------------------------------------------------------------------------
function SunsetTirBut.Temps(dureeCourse)
    local T = {}
    T.course = C.Preparation
    T.frappe = T.course + dureeCourse
    T.impact = T.frappe + C.Armer + C.Frappe * C.ImpactDansFrappe
    T.finFrappe = T.frappe + C.Armer + C.Frappe + C.Accompagner + C.Retour
    T.finTireur = T.finFrappe + C.PoseApres
    return T
end

-- Posture de frappe a k secondes du debut de l'armement (images cles de la config)
local tClesPose
local function ClesPose()
    if tClesPose then return tClesPose end
    local tDurees = {
        armer = C.Armer,
        frappe = C.Armer + C.Frappe,
        accompagner = C.Armer + C.Frappe + C.Accompagner,
        retour = C.Armer + C.Frappe + C.Accompagner + C.Retour,
    }
    tClesPose = {}
    for i, cle in ipairs(C.Pose) do
        local t = isstring(cle.t) and tDurees[cle.t] or cle.t or 0
        tClesPose[i] = table.Copy(cle)
        tClesPose[i].t = t
    end
    return tClesPose
end

local tChamps = { "hanche", "genou", "genouG", "buste", "brasG", "brasD" }

function SunsetTirBut.Pose(k, tSortie)
    local cles = ClesPose()
    tSortie = tSortie or {}
    local a, b = cles[1], cles[#cles]
    if k <= a.t then b = a
    elseif k >= b.t then a = b
    else
        for i = 1, #cles - 1 do
            if k >= cles[i].t and k <= cles[i + 1].t then
                a, b = cles[i], cles[i + 1]
                break
            end
        end
    end
    local f = 0
    if b.t > a.t then
        f = (k - a.t) / (b.t - a.t)
        f = f * f * (3 - 2 * f)
    end
    for _, s in ipairs(tChamps) do
        tSortie[s] = Lerp(f, a[s] or 0, b[s] or 0)
    end
    return tSortie
end

--------------------------------------------------------------------------------
-- Images cles generiques : chaque cle { t = ..., champ = valeur } ; un champ
-- absent reprend la valeur de la cle precedente. mode sur une cle, pour le
-- segment qui y mene : "chute" accelere (gravite), "freine" part vite et
-- ralentit, "lineaire" vitesse constante ; sinon depart et arrivee adoucis.
--------------------------------------------------------------------------------
function SunsetTirBut.CompleterCles(cles, tChampsListe)
    local prec
    for _, c in ipairs(cles) do
        for _, f in ipairs(tChampsListe) do
            if c[f] == nil then c[f] = prec and prec[f] or 0 end
        end
        prec = c
    end
    return cles
end

function SunsetTirBut.Interpoler(cles, t, tChampsListe, tSortie)
    tSortie = tSortie or {}
    local a, b = cles[1], cles[#cles]
    if t <= a.t then b = a
    elseif t >= b.t then a = b
    else
        for i = 1, #cles - 1 do
            if t >= cles[i].t and t <= cles[i + 1].t then
                a, b = cles[i], cles[i + 1]
                break
            end
        end
    end
    local f = 0
    if b.t > a.t then
        f = (t - a.t) / (b.t - a.t)
        if b.mode == "chute" then f = f * f
        elseif b.mode == "freine" then f = 1 - (1 - f) * (1 - f)
        elseif b.mode ~= "lineaire" then f = f * f * (3 - 2 * f) end
    end
    for _, s in ipairs(tChampsListe) do
        tSortie[s] = Lerp(f, a[s] or 0, b[s] or 0)
    end
    return tSortie
end

--------------------------------------------------------------------------------
-- Rotations dans le monde (formule de Rodrigues), independantes des axes locaux
-- des os : on sait toujours dans quel sens tourner un membre.
--------------------------------------------------------------------------------

-- Matrice de rotation de deg degres autour de l'axe (unitaire) passant par pivot
function SunsetTirBut.MatriceRotation(axe, deg, pivot)
    local a = math.rad(deg)
    local c, s = math.cos(a), math.sin(a)
    local t = 1 - c
    local x, y, z = axe.x, axe.y, axe.z

    local r11, r12, r13 = t * x * x + c,     t * x * y - s * z, t * x * z + s * y
    local r21, r22, r23 = t * x * y + s * z, t * y * y + c,     t * y * z - s * x
    local r31, r32, r33 = t * x * z - s * y, t * y * z + s * x, t * z * z + c

    local px, py, pz = pivot.x, pivot.y, pivot.z
    local tx = px - (r11 * px + r12 * py + r13 * pz)
    local ty = py - (r21 * px + r22 * py + r23 * pz)
    local tz = pz - (r31 * px + r32 * py + r33 * pz)

    return Matrix({
        { r11, r12, r13, tx },
        { r21, r22, r23, ty },
        { r31, r32, r33, tz },
        { 0, 0, 0, 1 },
    })
end

-- Sens (+1 / -1) dans lequel tourner autour de axe pour amener la direction de
-- vers la direction vers (une rotation positive pousse de vers axe x de)
function SunsetTirBut.Sens(axe, de, vers)
    return axe:Cross(de):Dot(vers) >= 0 and 1 or -1
end

-- Rotation qui amene de vers vers, de deg degres autour de axe
function SunsetTirBut.Tourner(axe, de, vers, deg, pivot)
    return SunsetTirBut.MatriceRotation(axe, SunsetTirBut.Sens(axe, de, vers) * deg, pivot)
end

--------------------------------------------------------------------------------
-- Joueurs en scene : ni deplacement, ni tir, ni changement d'arme
--------------------------------------------------------------------------------
hook.Add("StartCommand", "SunsetTirBut_Bloquer", function(ply, cmd)
    if TB.bMiroirOccupe then
        if not TB.tOccupe[ply] then return end -- joueur toujours valide ici
    elseif TB.bVeille or not SunsetTirBut.Occupe(ply) then -- bVeille : client hors scene (cl_tirbut.lua)
        return
    end
    cmd:ClearMovement()
    cmd:ClearButtons()
end)

hook.Add("PlayerSwitchWeapon", "SunsetTirBut_Bloquer", function(ply)
    if SunsetTirBut.Occupe(ply) then return true end
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_ambiance.lua",[=[
--[[
    Villa sur l'île : les trois ambiances. Chaque éclairage est calculé d'avance dans des textures ; changer d'ambiance = changer les textures
    des matières de la villa, sur ce PC seulement. Les autres groupes ont leurs propres réglages sur le leur.
]]
local V = SunsetVilla
local CHEMIN = "models/sunseteasy/qg_villa/"
local min, max, sin, abs, floor, exp = math.min, math.max, math.sin, math.abs, math.floor, math.exp

--[[
    suffixe : textures à prendre ; teintes : couleur des matières sans lumière calculée ; eau, flamme : couleur des jets ;
    dedans, dehors : lumière reçue par les joueurs et les objets
]]
local AMB = {
    jour = { suffixe = "", teintes = {}, eau = { 1, 1, 1 }, dedans = { .78, .74, .68 }, dehors = { .95, .93, .88 } },
    soir = { suffixe = "_soir", eau = { 1, .84, .74 }, dedans = { .74, .58, .44 }, dehors = { .86, .58, .44 },
        teintes = { feuilles = { .92, .62, .44 }, mer = { .78, .62, .66 }, eau_piscine = { .86, .86, .90 }, eau_bassin = { .9, .86, .88 }, eau_film = { 1, .84, .76 }, verre = { 1, .80, .66 }, verre_clair = { 1, .86, .74 } } },
    nuit = { suffixe = "_nuit", eau = { .56, .74, .88 }, dedans = { .62, .50, .38 }, dehors = { .26, .29, .38 },
        teintes = { feuilles = { .20, .25, .24 }, mer = { .13, .17, .27 }, eau_piscine = { .42, .82, .96 }, eau_bassin = { .46, .82, .94 }, eau_film = { .5, .7, .84 }, verre = { .30, .36, .48 }, verre_clair = { .42, .5, .56 } } },
}
-- Zones de couleur du mode soirée : décalage dans l'arc-en-ciel
local ZONES = { mosaique = .33, frise = .33, eau_piscine = .33, eau_bassin = .33, eau_film = .33, parquet = .62, marbre = .62, plafond = .62, noyer = .62, chene = .62, deco = .62, led_villa = .62, led_jardin = .12 }
local LEDS = { led_villa = true, led_jardin = true }
local FIXES = { ciel = true, large = true, mer = true, braise = true, mur = true, verre = true, verre_clair = true, boules = true } -- pas touchées par la soirée

local mats                 -- { nom, matière, var, base, doublée }
local montree, voulue      -- ambiance affichée, ambiance demandée
local voile = 1            -- 0 = noir, 1 = normal
local calme = false        -- plus rien ne change : inutile de redire les teintes

-- Couleur vive : h de 0 à 1
local function composante(n, h) local k = (n + h) % 6 return 1 - max(0, min(1, min(k, 4 - k))) end
function V.Arc(h)
    h = (h - floor(h)) * 6
    return composante(5, h), composante(3, h), composante(1, h)
end

-- Battement de la soirée à l'instant t : 1 sur le temps fort, puis redescend
function V.Pouls(t, force)
    local b = V.Battement(t)
    b = b - floor(b)
    return b < .08 and b / .08 or exp(-(b - .08) * (force or 3.2))
end

-- Depuis combien de temps la soirée est lancée, ou rien
function V.Fete(t)
    local d = V.Lire(nil, "fete")
    return d and t >= d and t - d or nil
end

local function lister()
    mats = {}
    for _, f in ipairs(file.Find("materials/" .. CHEMIN .. "*.vmt", "GAME") or {}) do
        local nom = string.StripExtension(f)
        local mat = Material(CHEMIN .. nom)
        local m = { nom = nom, mat = mat }
        if nom ~= "jet" and nom ~= "effets" and nom ~= "effets_lum" and not mat:IsError() then
            if mat:GetTexture("$texture2") then m.var, m.base = "$texture2", nom == "deco" and "deco_lum" or "lumiere" end
            if nom == "unies" or nom == "ciel" or nom == "large" then m.var, m.base = "$basetexture", nom end
            mats[#mats + 1] = m
        end
    end
    V.AvecAmbiances = file.Exists("materials/" .. CHEMIN .. "lumiere_nuit.vtf", "GAME")
end

local function poser(nom)
    montree = nom
    local suffixe = AMB[nom].suffixe
    for _, m in ipairs(mats) do
        if m.var and m.suffixe ~= suffixe and (suffixe == "" or file.Exists("materials/" .. CHEMIN .. m.base .. suffixe .. ".vtf", "GAME")) then
            m.mat:SetTexture(m.var, CHEMIN .. m.base .. suffixe)
            m.suffixe = suffixe
        end
    end
    calme = false
end

local teinte = Vector()
local function teinter(t)
    local a, fete = AMB[montree], V.Fete(t)
    local monte = fete and min(1, fete / 2) or 0
    local p = fete and V.Pouls(t) or 0
    local tour = fete and V.Battement(t) / 16
    for _, m in ipairs(mats) do
        local c = a.teintes[m.nom]
        local r, g, b = voile, voile, voile
        if c then r, g, b = r * c[1], g * c[2], b * c[3] end
        if fete and not FIXES[m.nom] then
            local x, y, z = V.Arc(tour + (ZONES[m.nom] or 0))
            local q = monte * (LEDS[m.nom] and 1 or .48)
            local f = LEDS[m.nom] and .75 + .5 * p or 1 - monte * (.14 - .22 * p)
            r, g, b = r * f * (1 - q + q * (x * 1.15 + .08)), g * f * (1 - q + q * (y * 1.15 + .08)), b * f * (1 - q + q * (z * 1.15 + .08))
        end
        teinte:SetUnpacked(r, g, b)
        m.mat:SetVector("$color2", teinte)
    end
    calme = not fete and voile >= 1
end

-- Lumière reçue à cet endroit (repère de la villa), pour ce qui bouge : joueurs, billes, verres
function V.Lumiere(x, y, z)
    local a, t = AMB[montree or "jour"], CurTime()
    local c = (y > -60 and y < 336 and x > -772 and x < 664) and a.dedans or a.dehors
    local r, g, b = c[1], c[2], c[3]
    local fete = V.Fete(t)
    if fete then
        local u, v, w = V.Arc(V.Battement(t) / 8 + x / 900)
        local q = .5 * min(1, fete / 2) * (.5 + .5 * V.Pouls(t))
        r, g, b = r * (1 - q) + u * q, g * (1 - q) + v * q, b * (1 - q) + w * q
    end
    return r * voile, g * voile, b * voile
end

-- Couleur de l'eau qui vole (jets, gouttes)
function V.TeinteEau()
    local c = AMB[montree or "jour"].eau
    return c[1] * voile, c[2] * voile, c[3] * voile
end
function V.AmbianceMontree() return montree or "jour" end

-- Les réglages sont relus à chaque image : le changement passe par un court fondu au noir des lumières
local avant = 0
hook.Add("PreRender", "SunsetVilla.Ambiance", function()
    local d = V.Decor()
    if not d or not V.Dedans(d) then return end
    if not mats then lister() end
    local t = RealTime()
    local dt = min(.1, t - avant)
    if t - avant > 1 then montree = nil end -- on vient d'arriver : l'ambiance du groupe, sans fondu
    avant = t
    voulue = V.Lire(nil, "amb", "jour")
    if not AMB[voulue] or not V.AvecAmbiances then voulue = "jour" end
    if not montree then
        voile = 1
        poser(voulue)
    elseif montree ~= voulue then
        voile = max(0, voile - dt / .45)
        calme = false
        if voile == 0 then poser(voulue) end
    elseif voile < 1 then
        voile = min(1, voile + dt / .8)
        calme = false
    end
    if not calme or V.Fete(CurTime()) then teinter(CurTime()) end
end)

-- ------------------------------------------------------------ joueurs éclairés comme la pièce
local force = false
local function rendre()
    if not force then return end
    force = false
    render.SuppressEngineLighting(false)
end
function V.Eclairer(x, y, z)
    local r, g, b = V.Lumiere(x, y, z)
    force = true
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(r * .72, g * .72, b * .72)
    render.SetModelLighting(BOX_TOP, r * 1.15, g * 1.15, b * 1.15)
    render.SetModelLighting(BOX_FRONT, r * .9, g * .9, b * .9)
    render.SetModelLighting(BOX_BOTTOM, r * .4, g * .4, b * .4)
end
V.FinEclairer = rendre

-- SUNSET PERF 21/12/2026 : l'oeil dans la villa, le soir, la nuit ou pendant une soirée ? Demandé une fois par image. Avant, chaque
-- joueur dessiné faisait tout le calcul, même à l'autre bout de la ville (0,16 ms par image).
local image, decor = -1, nil
local function eclaire()
    local n = FrameNumber()
    if n ~= image then
        local d = V.Decor()
        image, decor = n, d and V.Dedans(d) and (V.AmbianceMontree() ~= "jour" or V.Fete(CurTime())) and d or nil
    end
    return decor
end

local function aEclairer(ent)
    local d = eclaire()
    if not d then return end
    local p, ox, oy, oz = ent:GetPos(), V.Origine(d)
    return p.x - ox, p.y - oy, p.z - oz
end
hook.Add("PrePlayerDraw", "SunsetVilla.Ambiance", function(ply)
    if not eclaire() then return end
    if V.Groupe(ply) ~= V.Groupe(LocalPlayer()) then return end -- caché par le QG : ne rien laisser d'ouvert
    local x, y, z = aEclairer(ply)
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostPlayerDraw", "SunsetVilla.Ambiance", rendre)
hook.Add("PreDrawViewModel", "SunsetVilla.Ambiance", function(_, ply)
    local x, y, z = aEclairer(IsValid(ply) and ply or LocalPlayer())
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostDrawViewModel", "SunsetVilla.Ambiance", rendre)
hook.Add("PreDrawPlayerHands", "SunsetVilla.Ambiance", function(_, _, ply)
    local x, y, z = aEclairer(IsValid(ply) and ply or LocalPlayer())
    if x then V.Eclairer(x, y, z) end
end)
hook.Add("PostDrawPlayerHands", "SunsetVilla.Ambiance", rendre)
hook.Add("PostDrawTranslucentRenderables", "SunsetVilla.Ambiance", rendre)

-- ------------------------------------------------------------ menu
local envoyer = function(ordre, v, p)
    net.Start("SunsetVilla.Maison")
    net.WriteString(ordre)
    net.WriteType(v)
    net.WriteType(p)
    net.SendToServer()
end

net.Receive("SunsetVilla.Menu", function()
    local nom, donnees = net.ReadString(), net.ReadType()
    if V.Menus[nom] then V.Menus[nom](donnees) end
end)

V.EnvoyerMaison = envoyer

-- Taper en cadence : la moyenne des derniers coups donne le rythme, le dernier coup donne le temps fort
local coups = {}
function V.TaperRythme()
    local t = RealTime()
    if coups[1] and t - coups[#coups][1] > 2 then coups = {} end
    coups[#coups + 1] = { t, CurTime() }
    if #coups > 8 then table.remove(coups, 1) end
    if #coups >= 4 and t > coups[1][1] then envoyer("rythme", 60 * (#coups - 1) / (t - coups[1][1]), coups[#coups][2]) end
end
function V.NombreCoups() local n = #coups return n > 0 and RealTime() - coups[n][1] < 2 and n or 0 end

-- Version Lua du menu (joueurs en 32 bits). Les autres ont la page, voir cl_page.lua.
function V.Menus.maison()
    local UI = V.UI
    local u = UI.U
    local f = UI.Fenetre("Ambiance de la villa", 470, 246)
    f.Dessin = function(_, l, h)
        draw.SimpleText(V.AvecAmbiances and "Pour toute ta villa." or "Il manque le contenu de la villa (ambiances).", "SunsetVilla.MPetit", u(20), u(52), UI.GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Rythme des lumières", "SunsetVilla.MPetit", u(20), u(174), UI.GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if V.Fete(CurTime()) then draw.RoundedBox(u(5), l - u(34), u(169), u(10), u(10), Color(226, 182, 104, 60 + 195 * V.Pouls(CurTime()))) end
    end
    for i, a in ipairs(V.Ambiances) do
        UI.Poser(UI.Bouton(f, a[2], function() envoyer("amb", a[1]) end, function() return V.Lire(nil, "amb", "jour") == a[1] end), 20 + (i - 1) * 146, 68, 138, 40)
    end
    UI.Poser(UI.Bouton(f, function() return V.Lire(nil, "fete") and "Arrêter la soirée" or "Mode soirée" end, function() envoyer("fete") end, function() return V.Lire(nil, "fete") ~= nil end), 20, 116, 430, 40)
    local function regler(n) envoyer("rythme", V.Lire(nil, "bpm", V.BPM) + n) end
    UI.Poser(UI.Bouton(f, "−", function() regler(-2) end), 20, 190, 40, 36)
    UI.Poser(UI.Bouton(f, function() return math.Round(V.Lire(nil, "bpm", V.BPM)) .. " bpm" end, function() end), 66, 190, 92, 36)
    UI.Poser(UI.Bouton(f, "+", function() regler(2) end), 164, 190, 40, 36)
    UI.Poser(UI.Bouton(f, function() local n = V.NombreCoups() return n > 0 and n < 4 and "Encore " .. 4 - n .. "..." or "Tape en rythme avec la musique" end, function() end), 212, 190, 238, 36).OnMousePressed = V.TaperRythme
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_arcade.lua",[=[
-- Villa sur l'île : l'écran de la borne d'arcade. Les règles du serpent sont dans sh_arcade.lua.
local V = SunsetVilla
local A, UI = V.Arcade, V.UI
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local J = {}
V.JeuxCl.arcade = J

-- Dalle de l'écran : coin haut gauche, inclinaison, taille en points (20 points par unité)
local COIN, PENCHE, L, H = Vector(-461, 304.86, 244.43), Angle(0, 0, 80.6), 520, 365
local C = 22                                                  -- points par case
local X0, Y0 = floor((L - A.L * C) / 2), 30
local FOND, NOIR, VERT, TETE, FRUIT, TXT, OR, CADRE = Color(10, 14, 26), Color(4, 6, 12), Color(74, 214, 130), Color(170, 255, 190), Color(255, 92, 84), Color(224, 236, 255), Color(255, 206, 96), Color(40, 60, 110)

local s, vir, graine, depart, recus          -- partie rejouée ici : serpent, virages par pas, recus = virages déjà comptés
local attente, prochain = {}, 0              -- mes virages pas encore confirmés ; premier pas libre
local moi = false

local function refaire(T)
    s, vir, recus = A.Neuf(T.graine), {}, #T.tours
    for i = 1, #T.tours, 2 do vir[T.tours[i]] = T.tours[i + 1] end
    for _, q in ipairs(attente) do vir[q[1]] = vir[q[1]] or q[2] end
end

net.Receive("SunsetVilla.Arcade", function()
    local pas, dir = net.ReadUInt(16), net.ReadUInt(3)
    local T = V.PartieDe("arcade")
    if not T or not T.tours or not s then return end
    T.tours[#T.tours + 1], T.tours[#T.tours + 2] = pas, dir
    if moi then
        local q = table.remove(attente, 1)
        if q and q[1] == pas and q[2] == dir then return end
        refaire(T) -- le serveur a joué ce virage à un autre pas : on s'aligne sur lui
    else
        vir[pas] = dir
        if s.n >= pas then refaire(T) end
    end
end)

local function avancer(T, t)
    moi = V.MonNumero(T) == T.tour
    if not T.depart then s, depart = nil, nil return end
    if not s or depart ~= T.depart or graine ~= T.graine then
        depart, graine, attente, prochain = T.depart, T.graine, {}, 0
        refaire(T)
    end
    local retard = moi and 0 or A.RETARD + .25
    for _ = 1, 4000 do
        if s.mort or T.depart + s.t + A.Duree(s) + retard > t then break end
        local avant = s.score
        A.Pas(s, vir[s.n + 1])
        if t - T.depart - s.t - retard < .4 then
            if s.mort then V.Son("perdu", J.Lieu, .6) elseif s.score > avant then V.Son("point", J.Lieu, .5, min(150, 96 + s.score)) end
        end
    end
end
J.Lieu = Vector(-448, 303, 236)

local function rect(c, x, y, l, h) surface.SetDrawColor(c) surface.DrawRect(x, y, l, h) end
local function case(c, n, r) rect(c, X0 + (n % 64 - 1) * C + r, Y0 + (floor(n / 64) - 1) * C + r, C - 2 * r, C - 2 * r) end
local function texte(t, p, x, y, c, a) draw.SimpleText(t, "SunsetVilla.A" .. p, x, y, c or TXT, a or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end

local pret
function J.Dessiner(T, t, o)
    if not pret then
        pret = true
        surface.CreateFont("SunsetVilla.A1", { font = "Courier New", size = 26, weight = 900, extended = true, antialias = true })
        surface.CreateFont("SunsetVilla.A2", { font = "Courier New", size = 62, weight = 900, extended = true, antialias = true })
    end
    if T then avancer(T, t) else s, depart = nil, nil end
    local ox, oy = V.Dessin.Oeil()
    if oy > 304 or (ox + 448) ^ 2 + (oy - 304) ^ 2 > 122500 then return end
    local rec = V.Lire(nil, "rec")
    cam.Start3D2D(o + COIN, PENCHE, .05)
    rect(NOIR, 0, 0, L, H)
    if T and (s or T.scores and T.scores[T.tour]) then
        local score = s and s.score or T.scores[T.tour]
        texte(UI.Couper(T.j[T.tour].nom, "SunsetVilla.A1", 250), "1", X0, 15, TXT, TEXT_ALIGN_LEFT)
        texte(string.format("%03d", score), "1", L - X0, 15, OR, TEXT_ALIGN_RIGHT)
        rect(CADRE, X0 - 3, Y0 - 3, A.L * C + 6, A.H * C + 6)
        rect(FOND, X0, Y0, A.L * C, A.H * C)
        if s then
            for i = s.queue, s.tete - 1 do case(VERT, s.c[i], 1) end
            case(TETE, s.c[s.tete], 0)
            if s.f and not s.mort then case(FRUIT, s.f, 3 + 1.5 * sin(t * 6)) end
        end
        if not s or s.mort then
            rect(Color(4, 6, 12, 190), 0, 130, L, 120)
            texte("PERDU", "2", L / 2, 172, FRUIT)
            texte(T.nouveau == T.tour and "NOUVEAU RECORD !" or "SCORE " .. score, "1", L / 2, 222, OR)
        elseif t < T.depart then
            texte(math.ceil(T.depart - t), "2", L / 2, 190, OR)
        end
    elseif T and T.phase == "jeu" then
        texte(UI.Couper(T.j[T.tour].nom, "SunsetVilla.A2", L - 40), "2", L / 2, 120, VERT)
        texte("À TOI DE JOUER", "1", L / 2, 186)
        if t % 1 < .65 then texte("ESPACE POUR COMMENCER", "1", L / 2, 236, OR) end
        if T.scores[1] then texte("À BATTRE : " .. T.scores[1], "1", L / 2, 306) end
    else
        texte("SERPENT", "2", L / 2, 96, VERT)
        for i = 0, 9 do rect(i == 9 and TETE or VERT, (t * 70 + i * 24) % (L + 260) - 240, 162 + 14 * sin(t * 2.4 + i * .55), 21, 21) end
        if t % 1 < .65 then texte("E POUR JOUER", "1", L / 2, 244, OR) end
        if rec and rec.score > 0 then texte("RECORD " .. rec.score .. "  " .. UI.Couper(rec.nom, "SunsetVilla.A1", 260), "1", L / 2, 312) end
    end
    surface.SetDrawColor(0, 0, 0, 46) -- lignes d'un vieil écran
    for y = 0, H, 4 do surface.DrawRect(0, y, L, 1) end
    cam.End3D2D()
end

-- ------------------------------------------------------------ commandes
local DIR = { [KEY_UP] = 1, [KEY_RIGHT] = 2, [KEY_DOWN] = 3, [KEY_LEFT] = 4, [KEY_Z] = 1, [KEY_W] = 1, [KEY_D] = 2, [KEY_S] = 3, [KEY_Q] = 4, [KEY_A] = 4 }
function J.Touche(T, n, k)
    if T.phase == "fini" then
        if (k == KEY_SPACE or k == KEY_ENTER) and not T.deux then V.EnvoyerJeu("arcade", "seul") end
        return
    end
    if T.tour ~= n then return end
    if not T.depart then
        if k == KEY_SPACE or k == KEY_ENTER then V.EnvoyerJeu("arcade", "pret") end
        return
    end
    local d = DIR[k]
    if not d or not s or s.mort or not moi then return end
    local pas = max(s.n + 1, prochain)
    if pas > s.n + 3 then return end -- deux virages d'avance au plus
    local avant = s.dir
    for p = s.n + 1, pas - 1 do avant = vir[p] or avant end
    if (d - avant) % 2 == 0 then return end
    prochain = pas + 1
    vir[pas] = d
    attente[#attente + 1] = { pas, d }
    V.EnvoyerJeu("arcade", "tourner", { pas, d })
end
function J.Clic(T, n) J.Touche(T, n, KEY_SPACE) end

function J.Vue() return Vector(-448, 279, 249), Vector(-448, 303.4, 235.2), 54 end
function J.Resume(T) return T.deux and T.j[1].nom .. " contre " .. T.j[2].nom or "Serpent : " .. T.j[1].nom end
function J.Tete(T, n, l, h)
    local TJ, U = V.TexteJeu, UI.U
    if T.deux then TJ(T.j[1].nom .. " " .. (T.scores[1] or "-") .. "     " .. T.j[2].nom .. " " .. (T.scores[2] or "-"), "Moyen", l / 2, U(34)) end
    if T.phase == "fini" then
        if not T.deux then TJ("Espace : rejouer", "Petit", l / 2, h - U(52)) end
    elseif T.tour ~= n then
        TJ("C'est à " .. T.j[3 - n].nom .. " de jouer", "Moyen", l / 2, h - U(58))
    else
        TJ("Flèches ou ZQSD : tourner", "Petit", l / 2, h - U(52))
    end
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_billard.lua",[=[
-- Villa sur l'île : le billard à l'écran. Billes, queue, visée. Les règles et le calcul du coup sont dans sh_billard.lua.
local V = SunsetVilla
local B, D, UI = V.Billard, V.Dessin, V.UI
local R, BX, BY, BZ = B.R, B.X, B.Y, B.Z
local sin, cos, sqrt, min, max, floor, abs, pi = math.sin, math.cos, math.sqrt, math.min, math.max, math.floor, math.abs, math.pi
local J = {}
V.JeuxCl.billard = J

local table0 = B.Placer()        -- table au repos : le triangle est en place
local vu, sim, simNo, reste       -- dernier état reçu, coup en cours, son numéro
local chutes = {}                 -- billes qui tombent dans une poche
local cap, site, effet, charge = 0, .42, 0, nil -- ma visée : direction, hauteur de la caméra, effet, début de l'appui
local autre = { a = 0, f = 0, va = 0, vf = 0, t = -9 } -- visée de l'adversaire
local envoi, libre, bascule = 0, false, 0

net.Receive("SunsetVilla.Queue", function()
    autre.va, autre.vf, autre.t = net.ReadFloat(), net.ReadFloat(), RealTime()
end)

-- ------------------------------------------------------------ le coup en cours
local direct = true -- faux quand on rattrape un coup déjà commencé : pas de bruit
local function choc(x, y, q, genre, i)
    if genre == 3 then chutes[#chutes + 1] = { i, x, y, RealTime() } end
    if not direct or q < 4 then return end
    local vol = min(1, q / 130) ^ .7
    if genre == 1 then V.Son("bille", Vector(BX + x, BY + y, BZ), vol * .8, 94 + math.random(0, 12))
    elseif genre == 2 then V.Son("bande", Vector(BX + x, BY + y, BZ), vol * .5, 94 + math.random(0, 12))
    else V.Son("poche", Vector(BX + x, BY + y, BZ), .7, 95 + math.random(0, 10)) end
end

local function avancer(T, t)
    if T ~= vu then
        vu = T
        if T.coup and simNo ~= T.no then
            local c = T.coup
            sim, simNo, reste = B.Lancer(T.b, c[1] / 32768, c[2] / 32768, c[3] / 1000 * B.MAX, c[4] / 100), T.no, true
            sim.choc, sim.frappe = choc, false
        elseif not T.coup then
            sim, simNo = nil, nil
        end
    end
    if not sim or t < T.coup[5] then return end
    if not sim.frappe then
        sim.frappe = true
        if t - T.coup[5] < .3 then V.Son("queue", Vector(BX + T.b.x[0], BY + T.b.y[0], BZ), .35 + .65 * T.coup[3] / 1000) end
    end
    local but = floor((t - T.coup[5]) / B.Pas)
    direct = but - sim.n < 40
    for _ = 1, 400 do
        if not reste or sim.n >= but then break end
        reste = B.Avancer(sim)
    end
end

-- ------------------------------------------------------------ billes : une sphère par numéro, qui roule vraiment
local MAT
local mailles, tours, derniers = {}, {}, {}
local function maille(i)
    local tri, N, M = {}, 14, 9
    local cx, cy = i % 4, floor(i / 4)
    local function p(a, b)
        local s = sin(pi * b / M)
        return { pos = Vector(cos(2 * pi * a / N) * s * R, sin(2 * pi * a / N) * s * R, cos(pi * b / M) * R), u = (cx + .03 + .94 * a / N) / 4, v = (cy + .03 + .94 * b / M) / 4, color = color_white }
    end
    for b = 0, M - 1 do
        for a = 0, N - 1 do
            if b > 0 then tri[#tri + 1] = p(a, b) tri[#tri + 1] = p(a + 1, b) tri[#tri + 1] = p(a + 1, b + 1) end
            if b < M - 1 then tri[#tri + 1] = p(a, b) tri[#tri + 1] = p(a + 1, b + 1) tri[#tri + 1] = p(a, b + 1) end
        end
    end
    local m = Mesh(MAT)
    m:BuildFromTriangles(tri)
    return m
end

-- Rotation d'une bille : neuf nombres (lignes x, y, z)
local function tourner(i, dx, dy)
    local m, d = tours[i], sqrt(dx * dx + dy * dy)
    if not m or d < 1e-5 then return end
    if d > 12 then return end -- replacée à la main
    local kx, ky, a = -dy / d, dx / d, d / R
    local c, s = cos(a), sin(a)
    local q = 1 - c
    local r1, r2, r3, r4, r5, r6, r7, r8, r9 = c + kx * kx * q, kx * ky * q, ky * s, kx * ky * q, c + ky * ky * q, -kx * s, -ky * s, kx * s, c
    for k = 1, 3 do
        local x, y, z = m[k], m[k + 3], m[k + 6]
        m[k], m[k + 3], m[k + 6] = r1 * x + r2 * y + r3 * z, r4 * x + r5 * y + r6 * z, r7 * x + r8 * y + r9 * z
    end
end
local function orienter(i) -- au hasard, mais un numéro vers le haut
    local a, p = i * 2.4, (i % 5 - 2) * .22 + pi / 2
    local c, s, cp, sp = cos(a), sin(a), cos(p), sin(p)
    tours[i] = { c * cp, -s, c * sp, s * cp, c, s * sp, -sp, 0, cp }
end

local place
local function bille(i, x, y, z, o)
    local m = tours[i]
    for k = 0, 2 do
        for q = 0, 2 do place:SetField(k + 1, q + 1, m[k * 3 + q + 1]) end
    end
    place:SetField(1, 4, o.x + x) place:SetField(2, 4, o.y + y) place:SetField(3, 4, o.z + z)
    cam.PushModelMatrix(place)
    mailles[i]:Draw()
    cam.PopModelMatrix()
end

-- Volume de la bille : ombre dessous et reflet dessus, sur un carré tourné vers l'oeil
local OMBRE = { 513 / 1024, 769 / 1024, 767 / 1024, 1023 / 1024 }
local function volume(x, y, z, fort)
    local ox, oy, oz = D.Oeil()
    local dx, dy, dz = ox - x, oy - y, oz - z
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d < 4 then return end
    local k = R / d
    local l = R * (1 - k) * 1.04
    D.sprite(D.FEUX, OMBRE, x + dx * k, y + dy * k, z + dz * k, l, l, 255 * fort, 255 * fort, 255 * fort, 1)
end

-- ------------------------------------------------------------ queue et ligne de visée
local function queue(x, y, a, recul, lr, lv, lb)
    local dx, dy = cos(a), sin(a)
    local d0, z0 = R + .5 + recul, BZ + R + .25
    local function p(d) return BX + x - dx * d, BY + y - dy * d, z0 + (d - R) * .115 end
    local L = D.FEUX
    for _, s in ipairs({ { 0, .5, .24, .25, 70, 120, 190 }, { .5, 1.6, .26, .28, 240, 236, 224 }, { 1.6, 33, .28, .46, 214, 172, 112 }, { 33, 34, .48, .48, 220, 178, 96 }, { 34, 56, .48, .66, 62, 34, 26 }, { 56, 57.4, .68, .66, 26, 24, 26 } }) do
        local ax, ay, az = p(d0 + s[1])
        local bx, by, bz = p(d0 + s[2])
        D.baton(L, ax, ay, az, bx, by, bz, s[3], s[4], s[5] * lr * .72, s[6] * lv * .72, s[7] * lb * .72, 1)
        D.baton(L, ax, ay, az + s[3] * .4, bx, by, bz + s[4] * .4, s[3] * .4, s[4] * .4, s[5] * lr, s[6] * lv, s[7] * lb, .8)
    end
end

local function trait(x1, y1, x2, y2, l, a)
    local dx, dy = x2 - x1, y2 - y1
    local d = sqrt(dx * dx + dy * dy)
    if d < .05 then return end
    dx, dy = -dy / d * l, dx / d * l
    local z = BZ + .16
    D.aplat(D.FEUX, BX + x1 + dx, BY + y1 + dy, z, BX + x2 + dx, BY + y2 + dy, z, BX + x2 - dx, BY + y2 - dy, z, BX + x1 - dx, BY + y1 - dy, z, 255, 255, 255, a)
end
local function rond(x, y, r, a)
    for k = 0, 15 do trait(x + cos(k * pi / 8) * r, y + sin(k * pi / 8) * r, x + cos((k + 1) * pi / 8) * r, y + sin((k + 1) * pi / 8) * r, .07, a) end
end

-- Jusqu'où va la blanche, et quelle bille elle touche
local function viser(b, dx, dy)
    local x, y, loin, touche = b.x[0], b.y[0], 200
    for i = 1, 15 do
        if b.x[i] then
            local ex, ey = b.x[i] - x, b.y[i] - y
            local p = ex * dx + ey * dy
            local e2 = ex * ex + ey * ey - p * p
            if p > 0 and e2 < 4 * R * R then
                local d = p - sqrt(4 * R * R - e2)
                if d < loin then loin, touche = d, i end
            end
        end
    end
    if abs(dx) > 1e-4 then local d = ((dx > 0 and 42.7 - R or R - 42.7) - x) / dx if d < loin then loin, touche = d, nil end end
    if abs(dy) > 1e-4 then local d = ((dy > 0 and 20.7 - R or R - 20.7) - y) / dy if d < loin then loin, touche = d, nil end end
    return max(0, loin), touche
end

local function force()
    if not charge then return 0 end
    local k = (RealTime() - charge) / 1.3 % 2
    k = k > 1 and 2 - k or k
    return .03 + .97 * k ^ 1.4
end

function J.Dessiner(T, t, o)
    if not MAT then
        MAT = Material("models/sunseteasy/qg_villa/boules")
        place = Matrix()
        for i = 0, 15 do mailles[i] = maille(i) orienter(i) end
    end
    if T then avancer(T, t) elseif vu then vu, sim, simNo = nil, nil, nil end
    local b = sim or T and T.b or table0
    local lr, lv, lb = V.Lumiere(BX, BY, BZ)
    lr, lv, lb = min(1, lr * 1.2), min(1, lv * 1.2), min(1, lb * 1.2)
    MAT:SetVector("$color2", Vector(lr, lv, lb))
    render.SetMaterial(MAT)
    local apres = sim and reste and T.coup and t > T.coup[5] and max(0, min(B.Pas, t - T.coup[5] - sim.n * B.Pas)) or 0
    for i = 0, 15 do
        local x, y = b.x[i], b.y[i]
        if x then
            if apres > 0 then x, y = x + sim.vx[i] * apres, y + sim.vy[i] * apres end
            local d = derniers[i]
            if d then tourner(i, x - d[1], y - d[2]) d[1], d[2] = x, y else derniers[i] = { x, y } end
            bille(i, BX + x, BY + y, BZ + R, o)
            volume(BX + x, BY + y, BZ + R, (lr + lv + lb) / 3)
            D.plat(D.SPRITES, D.LUEUR, BX + x, BY + y, BZ + .12, R * 1.9, 0, 0, 0, .75)
        end
    end
    local rt = RealTime()
    for k = #chutes, 1, -1 do
        local c = chutes[k]
        local a = (rt - c[4]) / .28
        if a >= 1 then table.remove(chutes, k) else bille(c[1], BX + c[2], BY + c[3], BZ + R - 7 * a * a, o) end
    end

    if not T or T.phase ~= "jeu" then return end
    local n = V.MonNumero(T)
    if T.coup then -- la queue finit son geste
        local a = t - T.coup[5]
        if a < .5 then queue(T.b.x[0], T.b.y[0], math.atan2(T.coup[2], T.coup[1]), a < 0 and 9 * T.coup[3] / 1000 * min(1, -a / .12) or -1.1 * min(1, a / .1), lr, lv, lb) end
        return
    end
    local x, y = T.b.x[0], T.b.y[0]
    if n == T.tour and V.EnJeu() == "billard" then
        local dx, dy = cos(cap), sin(cap)
        local d, i = viser(T.b, dx, dy)
        local gx, gy = x + dx * d, y + dy * d
        trait(x + dx * R, y + dy * R, gx - dx * R, gy - dy * R, .07, .55)
        rond(gx, gy, R, .7)
        if i then
            local ex, ey = (T.b.x[i] - gx) / (2 * R), (T.b.y[i] - gy) / (2 * R)
            local p = dx * ex + dy * ey
            trait(T.b.x[i] + ex * R, T.b.y[i] + ey * R, T.b.x[i] + ex * (R + 11 * p), T.b.y[i] + ey * (R + 11 * p), .07, .6)
            local sx, sy = dx - ex * p, dy - ey * p
            local q = sqrt(sx * sx + sy * sy)
            if q > .05 then trait(gx + sx / q * R, gy + sy / q * R, gx + sx / q * (R + 8 * q), gy + sy / q * (R + 8 * q), .05, .35) end
        end
        queue(x, y, cap, .6 + 9 * force(), lr, lv, lb)
    elseif rt - autre.t < 3 then
        local k = min(1, FrameTime() * 9)
        autre.a = autre.a + ((autre.va - autre.a + pi) % (2 * pi) - pi) * k
        autre.f = autre.f + (autre.vf - autre.f) * k
        queue(x, y, autre.a, .6 + 9 * autre.f, lr, lv, lb)
    end
end

-- ------------------------------------------------------------ écran de jeu
function J.Ouvrir() charge, effet, site = nil, 0, .42 end

local function aMoi(T, n) return T.phase == "jeu" and T.tour == n and not T.coup end

function J.Penser(T, n)
    local dx, dy = V.Souris()
    local a = aMoi(T, n)
    if a ~= libre then
        libre, bascule = a, RealTime()
        if a then
            charge, effet = nil, 0
            local i, mieux = nil, 1e9 -- on commence tourné vers la bille la plus proche qui compte
            local camp = T.camp and T.camp[n]
            if camp and B.Reste(T.b, camp) == 0 then camp = nil i = 8 end
            for k = 1, 15 do
                if i ~= 8 and T.b.x[k] and k ~= 8 and (not camp or B.Camp(k) == camp) then
                    local d = (T.b.x[k] - T.b.x[0]) ^ 2 + (T.b.y[k] - T.b.y[0]) ^ 2
                    if d < mieux then i, mieux = k, d end
                end
            end
            if i and T.b.x[i] then cap = math.atan2(T.b.y[i] - T.b.y[0], T.b.x[i] - T.b.x[0]) end
        end
    end
    if not a then return end
    local fin = (input.IsKeyDown(KEY_LSHIFT) or charge) and .16 or 1
    cap = (cap - dx * .0021 * fin) % (2 * pi)
    site = math.Clamp(site + dy * .0016, .2, 1.3)
    if T.b and RealTime() > envoi and T.b.x[0] then
        envoi = RealTime() + .12
        if #player.GetAll() > 1 then V.EnvoyerJeu("billard", "viser", { cap, force() }) end
    end
end

function J.Clic(T, n, b)
    if not aMoi(T, n) then return end
    if b == MOUSE_LEFT then charge = RealTime() elseif b == MOUSE_RIGHT then charge = nil end
end
function J.Lacher(T, n, b)
    if b ~= MOUSE_LEFT or not charge or not aMoi(T, n) then return end
    local f = force()
    charge = nil
    V.EnvoyerJeu("billard", "tirer", { floor(cos(cap) * 32768 + .5), floor(sin(cap) * 32768 + .5), floor(f * 1000), floor(effet * 100 + .5) })
end
function J.Molette(_, _, s) effet = math.Clamp(effet + s * .25, -1, 1) end

function J.Vue(T, n)
    if aMoi(T, n) then
        local x, y = BX + T.b.x[0], BY + T.b.y[0]
        local dx, dy, c, s = cos(cap), sin(cap), cos(site), sin(site)
        return Vector(x - dx * c * 44, y - dy * c * 44, BZ + 3 + s * 44), Vector(x + dx * 10, y + dy * 10, BZ + 1), 58, 6 + 24 * min(1, (RealTime() - bascule) / .7)
    end
    return Vector(BX, BY - 46, BZ + 58), Vector(BX, BY + 1, BZ), 66
end

local CAMPS = { "pleines", "rayées" }
local function joueur(T, i)
    local q, camp = T.j[i], T.camp and T.camp[i]
    if not camp then return q.nom end
    local r = B.Reste(T.b, camp)
    return q.nom .. " (" .. CAMPS[camp] .. " : " .. (r == 0 and "la noire !" or r) .. ")"
end
function J.Resume(T) return T.deux and joueur(T, 1) .. "  contre  " .. joueur(T, 2) or "Billard : " .. T.j[1].nom .. " s'entraîne" end

function J.Tete(T, n, l, h)
    local u, TJ = UI.U, V.TexteJeu
    local t = CurTime()
    if T.deux then
        TJ(joueur(T, 1), "Moyen", l / 2 - u(30), u(34), T.tour == 1 and UI.OR or UI.CLAIR, TEXT_ALIGN_RIGHT)
        TJ(joueur(T, 2), "Moyen", l / 2 + u(30), u(34), T.tour == 2 and UI.OR or UI.CLAIR, TEXT_ALIGN_LEFT)
    end
    if T.info then TJ(T.info, "Petit", l / 2, u(62), UI.CLAIR) end
    if T.phase ~= "jeu" or T.coup then return end
    if T.tour ~= n then return TJ("C'est à " .. T.j[3 - n].nom .. " de jouer", "Moyen", l / 2, h - u(64)) end
    if T.limite then
        local r = max(0, math.ceil(T.limite - t))
        if r <= 20 then TJ(r .. " s", "Titre", l / 2, u(92), r <= 8 and UI.OR or UI.CLAIR) end
    end
    local f = force()
    local x, y, w = l / 2 - u(130), h - u(86), u(260)
    surface.SetDrawColor(0, 0, 0, 130)
    surface.DrawRect(x, y, w, u(5))
    surface.SetDrawColor(226, 182 - 90 * f, 104 - 60 * f, 255)
    surface.DrawRect(x, y, w * f, u(5))
    TJ("Souris : viser     Clic maintenu puis lâché : tirer     Maj : viser plus fin     Molette : effet " .. (effet > 0 and "avant" or effet < 0 and "arrière" or "(aucun)") .. (effet ~= 0 and " " .. abs(effet) * 100 .. " %" or ""), "Petit", l / 2, h - u(58))
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_conso.lua",[=[
--[[
    Villa sur l'île : menu du bar et du frigo, bras qui se lève pour boire, joueurs qui titubent, rappel des soins.
]]
local V = SunsetVilla
local UI = V.UI

function V.Menus.conso(lieu)
    local L = {}
    for _, c in ipairs(V.Consos) do if c[lieu] then L[#L + 1] = c end end
    local lignes = math.ceil(#L / 3)
    local f = UI.Fenetre(lieu == "bar" and "Le bar" or "Le frigo", 470, 70 + lignes * 46)
    for i, c in ipairs(L) do
        local b = UI.Bouton(f, c.nom, function()
            net.Start("SunsetVilla.Conso")
            net.WriteString(c.id)
            net.SendToServer()
            f:Remove()
        end)
        UI.Poser(b, 20 + (i - 1) % 3 * 146, 58 + math.floor((i - 1) / 3) * 46, 138, 38)
    end
end

-- ------------------------------------------------------------ le bras des joueurs qui boivent
-- Bras droit levé, le produit à la bouche (angles cherchés en jeu par le calcul : écart de 1 unité). Un jeu pour boire, un pour manger.
local OS = { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand" }
local BOIRE = { Angle(12, -65, 9), Angle(-5, -16, 6), Angle(-11, -6, -11) }
local MANGER = { Angle(36, -73, 1), Angle(1, -16, 52), Angle(-38, -25, -6) }
local REPOS = { angle_zero, angle_zero, Angle(0, 0, 22) } -- poignet redressé : le verre tient droit
local DOS = "ValveBiped.Bip01_Spine1" -- un joueur qui a bu tangue, vu par les autres
local leves, saouls = {}, {} -- joueurs dont le bras ou le dos est déplacé
local function bras(ply, f, boire)
    for i, os in ipairs(OS) do
        local b = ply:LookupBone(os)
        if b then ply:ManipulateBoneAngles(b, f and LerpAngle(f, REPOS[i], (boire and BOIRE or MANGER)[i]) or angle_zero) end
    end
end
local function dos(ply, f, t)
    local b = ply:LookupBone(DOS)
    if b then ply:ManipulateBoneAngles(b, Angle(math.sin(t * 1.3) * 13 * f, math.sin(t * .9 + 1) * 9 * f, math.sin(t * 1.7 + 2) * 5 * f)) end
end
hook.Add("Think", "SunsetVilla.Bras", function()
    local d = V.Decor()
    local ici = d and V.Dedans(d)
    if not ici and not next(leves) and not next(saouls) then return end
    local moi, t = V.Groupe(LocalPlayer()), CurTime()
    -- SUNSET PERF 22/12/2026 : seulement ceux de la villa (sh_groupe.lua) et ceux dont un os est encore déplacé
    local proches = V.Proches
    for _, ply in player.Iterator() do
        if not (proches[ply] or leves[ply] or saouls[ply]) then continue end
        local mien = ici and V.Groupe(ply) == moi
        local w = mien and ply:GetActiveWeapon()
        local f = w and IsValid(w) and w:GetClass() == V.ClasseConso and w.Leve and w:Leve()
        if f then
            local c = w:Infos()
            local boire = c ~= nil and c.boire == true
            local pose = boire and f or f + 2
            if leves[ply] ~= pose then
                leves[ply] = pose
                bras(ply, f, boire)
            end
        elseif leves[ply] then
            leves[ply] = nil
            bras(ply)
        end
        f = mien and ply ~= LocalPlayer() and not ply:InVehicle() and V.Ivresse(ply) or 0
        if f > .1 then
            saouls[ply] = true
            dos(ply, f, t + ply:EntIndex())
        elseif saouls[ply] then
            saouls[ply] = nil
            dos(ply, 0, 0)
        end
    end
    for ply in pairs(leves) do if not IsValid(ply) then leves[ply] = nil end end
    for ply in pairs(saouls) do if not IsValid(ply) then saouls[ply] = nil end end
end)

-- ------------------------------------------------------------ allongé sur un lit : le corps reste droit
hook.Add("CalcMainActivity", "SunsetVilla.Lit", function(ply)
    if not V.Proches[ply] then return end -- loin de la villa
    local v = ply:InVehicle() and ply:GetVehicle()
    if not IsValid(v) or not v:GetNW2Bool("villa_lit", false) then return end
    local s = ply:LookupSequence("pose_standing_02")
    if s and s > 0 then return ACT_HL2MP_IDLE, s end
end)

-- ------------------------------------------------------------ rappel des soins, petit, en bas de l'écran
local fondu, texte = 0, ""
hook.Add("HUDPaint", "SunsetVilla.Soins", function()
    local ply = LocalPlayer()
    if not V.Decor() or not IsValid(ply) then return end
    if fondu <= 0 and not V.Proches[ply] then return end -- loin de la villa, et le rappel a fini de s'effacer
    local s = V.SoinDe(ply)
    local soigne = s and ply:Health() < ply:GetMaxHealth()
    if soigne then texte = s.texte .. " : " .. ply:Health() .. " / " .. ply:GetMaxHealth() .. " PV" end
    fondu = math.Approach(fondu, soigne and 1 or 0, FrameTime() * 2)
    if fondu <= 0 then return end
    UI.Polices()
    draw.SimpleTextOutlined(texte, "SunsetVilla.MPetit", ScrW() / 2, ScrH() - UI.U(72), Color(150, 226, 170, 255 * fondu), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 150 * fondu))
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_effets.lua",[=[
--[[
    Villa sur l'île : dessin des feux, des jets d'eau, des bulles et de la vapeur.
    Aucune entité ni particule du moteur : la position de chaque flamme, goutte ou filet d'eau se calcule à partir de l'heure.
    Tout part en quatre envois à la carte graphique (jets, sprites, feux, lumière), et rien n'est dessiné hors de vue ou trop loin.
]]
local V = SunsetVilla
local G = 420          -- pesanteur des jets (unités par seconde²)
local MAXI = 1400      -- carrés par envoi, au plus
local ATLAS = 1024
-- Morceaux de effets.png : x, y, largeur, hauteur (voir _outils/qg_dubai/textures_effets.py)
local function place(x, y, l, h) return { (x + 1) / ATLAS, (y + 1) / ATLAS, (x + l - 1) / ATLAS, (y + h - 1) / ATLAS } end
local ETINCELLE, GOUTTE, LUEUR = place(0, 512, 64, 64), place(64, 512, 64, 128), place(256, 512, 256, 256)
local ROND, VAPEUR, MOUSSE, GERBE = place(512, 512, 256, 256), place(768, 512, 256, 256), place(0, 768, 256, 256), place(256, 768, 256, 256)
local PLEIN = { 156 / ATLAS, 536 / ATLAS } -- un point blanc et opaque, pour les aplats
local FLAMMES = {}
for k = 0, 15 do FLAMMES[k] = place(k % 8 * 128, math.floor(k / 8) * 256, 128, 256) end

local CHEMIN = "models/sunseteasy/qg_villa/"
local M_JET, M_SPRITE, M_LUMIERE = Material(CHEMIN .. "jet"), Material(CHEMIN .. "effets"), Material(CHEMIN .. "effets_lum")

local sin, cos, floor, sqrt, min, max, abs, pi = math.sin, math.cos, math.floor, math.sqrt, math.min, math.max, math.abs, math.pi

-- Hasard toujours pareil pour les mêmes nombres, entre 0 et 1
local function h(a, b)
    local s = sin(a * 12.9898 + b * 78.233) * 43758.5453
    return s - floor(s)
end

-- ------------------------------------------------------------ envois
-- Un carré = 21 nombres à la suite : 4 coins, image, couleur, transparence des deux premiers puis des deux derniers coins
local function lot() return { n = 0 } end
local JETS, SPRITES, LUMIERE, FEUX = lot(), lot(), lot(), lot() -- FEUX : comme SPRITES, mais garde sa couleur la nuit
local FETE -- secondes depuis le début de la soirée, ou rien (réglé avant chaque dessin)

local function carre(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, u0, v0, u1, v1, r, g, b, a, a2)
    local n = L.n
    if n >= MAXI then return end
    local i = n * 21
    L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6] = x1, y1, z1, x2, y2, z2
    L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12] = x3, y3, z3, x4, y4, z4
    L[i + 13], L[i + 14], L[i + 15], L[i + 16] = u0, v0, u1, v1
    L[i + 17], L[i + 18], L[i + 19], L[i + 20], L[i + 21] = r, g, b, a, a2 or a
    L.n = n + 1
end

local coin = Vector()
local function envoyer(L, mat, tr, tv, tb) -- tr, tv, tb : lumière de l'ambiance sur l'eau
    tr, tv, tb = tr or 1, tv or 1, tb or 1
    local n = L.n
    if n == 0 then return end
    L.n = 0
    local pos, coul, uv, suivant, poser = mesh.Position, mesh.Color, mesh.TexCoord, mesh.AdvanceVertex, coin.SetUnpacked
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 0, (n - 1) * 21, 21 do
        local u0, v0, u1, v1, r, g, b = L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17] * tr, L[i + 18] * tv, L[i + 19] * tb
        local a, a2 = L[i + 20] * 255, L[i + 21] * 255
        poser(coin, L[i + 1], L[i + 2], L[i + 3]) pos(coin) uv(0, u0, v0) coul(r, g, b, a) suivant()
        poser(coin, L[i + 4], L[i + 5], L[i + 6]) pos(coin) uv(0, u1, v0) coul(r, g, b, a) suivant()
        poser(coin, L[i + 7], L[i + 8], L[i + 9]) pos(coin) uv(0, u1, v1) coul(r, g, b, a2) suivant()
        poser(coin, L[i + 10], L[i + 11], L[i + 12]) pos(coin) uv(0, u0, v1) coul(r, g, b, a2) suivant()
    end
    mesh.End()
end

-- Vue en cours : oeil, droite, haut, et droite à plat pour ce qui doit rester debout
local OX, OY, OZ, AX, AY, AZ, DX, DY, DZ, HX, HY, HZ, PX, PY

-- Carré tourné vers l'oeil
local function sprite(L, p, x, y, z, l, t, r, g, b, a)
    local dx, dy, dz, hx, hy, hz = DX * l, DY * l, DZ * l, HX * t, HY * t, HZ * t
    carre(L, x - dx + hx, y - dy + hy, z - dz + hz, x + dx + hx, y + dy + hy, z + dz + hz, x + dx - hx, y + dy - hy, z + dz - hz, x - dx - hx, y - dy - hy, z - dz - hz, p[1], p[2], p[3], p[4], r, g, b, a)
end

-- Carré debout, posé sur son pied ; penche décale le haut
local function debout(L, p, x, y, z, l, t, r, g, b, a, inverse, penche)
    local dx, dy, q = PX * l, PY * l, (penche or 0)
    local u0, u1 = p[1], p[3]
    if inverse then u0, u1 = u1, u0 end
    carre(L, x - dx + q, y - dy, z + t, x + dx + q, y + dy, z + t, x + dx, y + dy, z, x - dx, y - dy, z, u0, p[2], u1, p[4], r, g, b, a)
end

-- Carré couché sur l'eau
local function plat(L, p, x, y, z, l, r, g, b, a, tourne)
    local c, s = cos(tourne or 0) * l, sin(tourne or 0) * l
    carre(L, x - c + s, y - s - c, z, x + c + s, y + s - c, z, x + c - s, y + s + c, z, x - c - s, y - s + c, z, p[1], p[2], p[3], p[4], r, g, b, a)
end

-- ------------------------------------------------------------ feu
-- Foyer rond de rayon r, ou en longueur (demi-longueur ly) ; f : 0 = calme, 1 = attisé ; base : 0 éteint, 1 allumé
local function feu(x, y, z, r, ly, n, haut, f, base, t, s)
    local fort = (1 + 1.25 * f) * base
    if fort <= .02 then return end
    for k = 1, n do
        local ph = t * (.75 + .45 * h(k, s)) + h(k, s + 9)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 31, c))
        local fx, fy = ly and (h(k, c) - .5) * r or cos(an) * q * r * .78, ly and (h(k + 31, c) * 2 - 1) * ly or sin(an) * q * r * .78
        local t2 = haut * (.5 + .6 * h(k + 62, c)) * (ly and 1 or 1.15 - .45 * q) * fort * min(1, .45 + a * 2.4)
        local l = haut * (.24 + .12 * h(k + 93, c)) * (.65 + .35 * fort)
        local al = min(1, a * 5) * min(1, (1 - a) * 2.4) * min(1, base * 1.5)
        debout(FEUX, FLAMMES[floor(t * 15 + k * 5) % 16], x + fx, y + fy, z + a * haut * .22 * fort, l, t2, 255, 255, 255, al * .95, k % 2 == 0, sin(t * 1.3 + k) * t2 * .05)
    end
    -- les braises respirent
    local v = .5 + .22 * sin(t * 5.1 + s) + .16 * sin(t * 12.7 + s * 2) + .12 * sin(t * 23.3)
    if ly then
        carre(LUMIERE, x + 3.4, y - ly * 1.15, z + haut * 1.1, x + 3.4, y + ly * 1.15, z + haut * 1.1, x + 3.4, y + ly * 1.15, z - 2, x + 3.4, y - ly * 1.15, z - 2, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], 255, 110, 34, min(1, (.35 + .4 * v) * base))
    else
        plat(LUMIERE, LUEUR, x, y, z + .5, r * 1.25, 255, 120, 34, min(1, (.35 + .5 * v) * fort))
        sprite(LUMIERE, LUEUR, x, y, z + haut * .45 * fort, r * 2 * (.8 + .3 * f), haut * 1.1 * fort, 255, 112, 36, (.12 + .06 * v) * base)
    end
end

-- Une braise : grain orange plein (se voit aussi devant un ciel clair) et son halo ; chaud : 1 = jaune vif, 0 = rouge sombre
local function braise(x, y, z, ta, chaud, al)
    sprite(FEUX, LUEUR, x, y, z, ta * 2.6, ta * 2.6, 255, 104, 16, al * .55)
    sprite(FEUX, ETINCELLE, x, y, z, ta, ta * 1.3, 255, 84 + 130 * chaud, 10 + 90 * chaud * chaud, al)
end

-- Braises qui s'envolent, toujours là quand le feu brûle
local function braises(x, y, z, r, ly, n, haut, f, base, t, s)
    local r_ta = ly and 1.3 or 2.5 -- plus petites dans la cheminée
    for k = 1, n do
        local vie = 1.5 + 1.6 * h(k, s + 3)
        local ph = t / vie + h(k, s + 4)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k + 7, c), sqrt(h(k + 17, c)) * r * .8
        local monte = haut * (.8 + 1.1 * h(k + 27, c)) * (1 + .8 * f)
        local vire = (3 + 9 * a) * sin(t * (2 + 2 * h(k, 5)) + k * 2.4)
        local bx, by = ly and (h(k + 7, c) - .5) * r or cos(an) * q + vire + 16 * a * a, ly and (h(k + 17, c) * 2 - 1) * ly or sin(an) * q + vire * .7
        local brille = (1 - a) ^ .7 * min(1, a * 9) * (.62 + .38 * sin(t * 19 + k * 7)) * base
        local ta = (.7 + .7 * h(k + 37, c)) * (1 - .35 * a) * r_ta
        braise(x + bx, y + by, z + 2 + monte * a, ta, 1 - a, min(1, brille * 2))
    end
end

-- Gerbes d'étincelles quand on attise : trois souffles, chacun retombe
local function gerbes(x, y, z, r, t, debut, s)
    for j = 0, 2 do
        local t0 = t - debut - j * 1.5
        if t0 > 0 and t0 < 2.2 then
            for k = 1, 26 do
                local i = k + j * 40
                local vie = .9 + 1.2 * h(i, s)
                local a = t0 - .25 * h(i, s + 1)
                if a > 0 and a < vie then
                    local an, vl, vz = 2 * pi * h(i, s + 2), 12 + 46 * h(i, s + 3), 95 + 120 * h(i, s + 4)
                    local q = r * .4 * h(i, s + 5) + vl * a
                    local bz = z + 4 + vz * a - 60 * a * a
                    local reste = 1 - a / vie
                    local ta = (.8 + .8 * h(i, s + 6)) * (.5 + .5 * reste) * 2.4
                    braise(x + cos(an) * q + 5 * sin(a * 9 + i), y + sin(an) * q + 5 * cos(a * 8 + i), bz, ta, reste, reste ^ .6)
                end
            end
        end
    end
end

-- ------------------------------------------------------------ eau
-- Impact sur l'eau : deux ronds qui s'élargissent et une petite gerbe
local function impact(x, y, z, t, k, f, t2)
    for i = 0, 1 do
        local ph = t * 1.5 + k * .37 + i * .5
        ph = ph - floor(ph)
        plat(SPRITES, ROND, x, y, z + .35, (3 + 12 * ph) * t2, 255, 255, 255, (1 - ph) * .7 * f, k + i)
    end
    debout(SPRITES, GERBE, x, y, z, 6 * t2, (9 + 2 * sin(t * 17 + k)) * t2, 255, 255, 255, .6 * f, floor(t * 11 + k) % 2 == 0)
end

--[[
    Jet d'eau : chaque point du ruban est l'eau sortie il y a « a » secondes, avec la vitesse qu'avait la buse à ce moment-là.
    Une buse qui bouge ou qui change de force donne donc de vraies vagues dans l'air.
    vit(instant, k) : vitesse de sortie ; vmax : vitesse verticale maximum ; zb : hauteur où l'eau retombe
]]
local function jet(x, y, z, zb, vit, k, vmax, larg, n, gouttes, t, r, g, b)
    local duree = (vmax + sqrt(max(0, vmax * vmax - 2 * G * (zb - z)))) / G
    local pas, t0 = duree / n, floor(t)
    local px, py, pz, psx, psy, psz, pv, pa
    for j = 0, n do
        local a = j * pas
        local te = t - a
        local vx, vy, vz = vit(te, k)
        if vz <= 8 then
            px = nil
        else
            local cx, cy, cz, vc = x + vx * a, y + vy * a, z + vz * a - .5 * G * a * a, vz - G * a
            -- trop faible pour atteindre la hauteur voulue (démarrage, arrêt) : l'eau retombe à la hauteur de la buse
            local sol = vz * vz > 2 * G * (zb - z + 1) and zb or z
            local fini = vc < 0 and cz < sol
            if fini then
                if not px then return end
                local f = pz > sol and min(1, (pz - sol) / max(.01, pz - cz)) or 0
                cx, cy, cz = px + (cx - px) * f, py + (cy - py) * f, sol
            end
            local ex, ey, ez = cx - OX, cy - OY, cz - OZ
            local sx, sy, sz = vy * ez - vc * ey, vc * ex - vx * ez, vx * ey - vy * ex
            local l = larg * (.55 + .95 * a / duree) / max(.001, sqrt(sx * sx + sy * sy + sz * sz))
            sx, sy, sz = sx * l, sy * l, sz * l
            local v, al = (te - t0) * -2, .92 - .42 * a / duree
            if px then
                if sx * psx + sy * psy + sz * psz < 0 then sx, sy, sz = -sx, -sy, -sz end
                carre(JETS, px - psx, py - psy, pz - psz, px + psx, py + psy, pz + psz, cx + sx, cy + sy, cz + sz, cx - sx, cy - sy, cz - sz, 0, pv, 1, v, r, g, b, pa, al)
            end
            if fini then impact(cx, cy, cz, t, k, min(1, vz / 120), larg / 3.2) break end
            px, py, pz, psx, psy, psz, pv, pa = cx, cy, cz, sx, sy, sz, v, al
        end
    end
    for i = 1, gouttes do -- gouttes qui se détachent
        local ph = t / duree + h(k, i)
        local c = floor(ph)
        local a = (ph - c) * duree
        local vx, vy, vz = vit(t - a, k)
        local cz = z + vz * a - .5 * G * a * a
        if vz > 8 and cz > zb and (vz > G * a or zb <= z or vz * vz > 2 * G * (zb - z + 1)) then
            local e, ta = 5 + 12 * a, .7 + .8 * h(i, c)
            sprite(SPRITES, GOUTTE, x + vx * a + (h(i + 5, c + k) - .5) * e, y + vy * a + (h(i + 9, c + k) - .5) * e, cz + (h(i + 13, c + k) - .5) * e * .6, ta, ta * 1.7, 255, 255, 255, .85)
        end
    end
end

local function vapeur(x, y, z, r, n, haut, al, t, s)
    for k = 1, n do
        local ph = t * (.13 + .07 * h(k, s)) + h(k, s + 1)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 5, c)) * r
        local ta = 9 + 17 * a
        sprite(SPRITES, VAPEUR, x + cos(an) * q + 10 * a, y + sin(an) * q, z + 4 + haut * a, ta, ta, 255, 255, 255, sin(pi * a) * al)
    end
end

local function bulles(x, y, z, r, n, al, saut, t, s)
    for k = 1, n do
        local ph = t * (.8 + .7 * h(k, s)) + h(k, s + 1)
        local c = floor(ph)
        local a = ph - c
        local an, q = 2 * pi * h(k, c), sqrt(h(k + 5, c)) * r
        local bx, by = x + cos(an) * q, y + sin(an) * q
        plat(SPRITES, MOUSSE, bx, by, z + .3 + .02 * (k % 8), 5 + 7 * a, 255, 255, 255, sin(pi * a) * al, k + c)
        if k % 2 == 0 and saut > 0 then
            local a2 = a * .55
            local gz = (70 + 50 * h(k, c + 2)) * saut * a2 - .5 * G * a2 * a2
            if gz > 0 then sprite(SPRITES, GOUTTE, bx + 9 * a * (h(k, 3) - .5), by + 9 * a * (h(k, 4) - .5), z + gz, .8, 1.2, 255, 255, 255, .9 * al) end
        end
    end
end

-- Douche : filets qui tombent de la pomme, arrivent au sol puis s'arrêtent dans l'ordre
local function douche(x, y, z, sol, t, debut, fin)
    local a, b = t - debut, t - fin
    local bas = max(sol, z - .5 * G * a * a)
    local haut = b > 0 and z - .5 * G * b * b or z
    if a < 0 or haut <= sol then return end
    local v = t * 2.4
    v = v - floor(v)
    for k = 1, 11 do
        local an, q = k * 2.4, 6.6 * sqrt(k / 11)
        local fx, fy, l = x + cos(an) * q, y + sin(an) * q, .9 + .5 * h(k, 1)
        local dx, dy = PX * l, PY * l
        local v0 = v + h(k, 2)
        carre(JETS, fx - dx, fy - dy, haut, fx + dx, fy + dy, haut, fx + dx * 1.6, fy + dy * 1.6, bas, fx - dx * 1.6, fy - dy * 1.6, bas, 0, -v0, 1, (haut - bas) / 70 - v0, 235, 248, 255, .62, .42)
    end
    if bas <= sol then
        for k = 1, 5 do
            local ph = t * 2.2 + h(k, 8)
            local c = floor(ph)
            ph = ph - c
            local an, q = 2 * pi * h(k, c), 7 * h(k + 3, c)
            plat(SPRITES, ROND, x + cos(an) * q, y + sin(an) * q, sol + .3 + k * .03, 1.5 + 5 * ph, 255, 255, 255, (1 - ph) * .6, k)
            debout(SPRITES, GERBE, x + cos(an) * q, y + sin(an) * q, sol, 4, 5 + 3 * ph, 255, 255, 255, (1 - ph) * .55, k % 2 == 0)
        end
        vapeur(x, y, sol, 9, 4, 60, .13, t, 4)
    end
end

-- ------------------------------------------------------------ chorégraphie de la piscine
local DEBUT, FIN, EFFET = 0, 0, nil -- réglés avant chaque dessin

local function souffle(te, retard) -- force de l'eau sortie à l'instant te
    return V.Force(EFFET, te - retard, DEBUT, FIN - retard)
end
-- Soirée : hauteur selon le battement au moment où l'eau est sortie. ecart : décalage dans la mesure
local function cadence(te, ecart, bas)
    if not FETE then return 1 end
    local b = V.Battement(te) / 2 + (ecart or 0)
    return bas + (1 - bas) * (.5 + .5 * cos(2 * pi * b)) -- en douceur : une eau qui change de force trop vite se casse en pointes
end
local function couleur(k, t, r, g, b) -- couleur d'un jet : celle d'avant, ou une lumière qui tourne
    if not FETE then return r, g, b end
    local x, y, z = V.Arc(V.Battement(t) / 8 + k)
    return 70 + 185 * x, 70 + 185 * y, 70 + 185 * z
end
local function vertical(haut, f) return sqrt(2 * G * max(0, haut * f)) end

-- Tunnel au-dessus des pas sur l'eau : 5 arches de chaque côté, qui se croisent
local TUNNEL = vertical(128, 1)
local function arche(te, k)
    local rang, cote = floor((k - 1) / 2), k % 2 == 0 and 1 or -1
    local f = souffle(te, rang * .45) * cadence(te, rang * .1 + (cote > 0 and .5 or 0), .78)
    local vz = vertical(112 + 14 * sin(te * 1.8 - rang * .9), f)
    return -cote * 104 * G / (2 * max(vz, 120)) * f, 0, vz
end
-- Deux couronnes de 8 jets, penchées, qui tournent sur elles-mêmes
local COURONNE = vertical(104, 1)
local function couronne(te, k)
    local f, an = souffle(te, 5 + (k % 8) * .12), k * pi / 4
    local penche = an + pi * .5 * sin((te - DEBUT) * .55)
    local vz = vertical(72 + 30 * sin(te * 1.5 + k * pi / 2), f * cadence(te, k % 2 * .5, .6))
    return -cos(penche) * 30 * f, -sin(penche) * 30 * f, vz
end
-- Grand jet au milieu de chaque couronne, plus haut au final
local GRAND = vertical(190, 1)
local function grand(te, k)
    local s = te - DEBUT
    local vz = vertical(s > 26 and 178 or 96 + 22 * sin(te * 2.1 + k), souffle(te, 10) * cadence(te, 0, .5))
    return 7 * sin(te * 1.9 + k), 7 * cos(te * 1.6), vz
end
-- Rangée le long de la mer : une vague qui court d'un bout à l'autre
local RANGEE = vertical(96, 1)
local function rangee(te, k)
    local s = te - DEBUT
    local onde = .5 + .5 * sin(te * 2.6 - k * .62)
    if FETE then -- la rangée fait égaliseur : chaque jet saute à sa hauteur sur chaque temps
        local b = V.Battement(te)
        local c = floor(b)
        local a = b - c
        a = a * a * (3 - 2 * a)
        onde = .15 + .85 * (h(k, c) * (1 - a) + h(k, c + 1) * a)
    elseif s > 30 then onde = max(onde, .75 + .25 * sin(te * 5 + k * pi)) end
    return 3 * sin(te + k), 14, vertical(18 + 74 * onde, souffle(te, 14 + k * .12))
end

local function piscine(t, detail)
    local n, g = detail and 10 or 7, detail and 3 or 0
    for k = 1, 10 do
        local cote = k % 2 == 0 and 1 or -1
        jet(-50 + cote * 52, -440 + floor((k - 1) / 2) * 25, 2, 2, arche, k, TUNNEL, 2.9, n + 2, g, t, couleur(k * .05, t, 238, 250, 255))
    end
    local s = t - DEBUT
    if s > 5 then
        for k = 1, 16 do
            local c, an = k > 8 and 1 or 0, k * pi / 4
            local rose = max(0, min(1, (s - 24) / 3)) * .22 -- l'eau se teinte à peine au final
            jet((c == 1 and -335 or 215) + cos(an) * 46, -525 + sin(an) * 46, 2, 2, couronne, k, COURONNE, 2.5, n, g, t, couleur(.3 + k / 16, t, 255, 250 - 90 * rose, 255 - 60 * rose))
        end
    end
    if s > 10 then for k = 1, 2 do jet(k == 1 and 215 or -335, -525, 2, 2, grand, k, GRAND, 4.6, n + 3, g * 3, t, couleur(.5 + k * .25, t, 244, 252, 255)) end end
    if s > 14 then for k = 0, 10 do jet(-440 + k * 74, -708, 2, 2, rangee, k, RANGEE, 2.6, n, g, t, couleur(k / 11, t, 240, 251, 255)) end end
end

-- ------------------------------------------------------------ fontaine de l'entrée
local FX, FY, JCT = 0, 552, vertical(74, 1)
local VOL = (JCT + sqrt(JCT * JCT - 2 * G * 20.3)) / G
local function lys(te, k) -- dix jets du bassin vers la coupe
    local f = souffle(te, (k % 5) * .18) * (FETE and .75 + .25 * cadence(te, k % 2 * .5, 0) or 1)
    local vz, an = vertical(64 + 10 * sin(te * 1.7 + k * pi / 2.5 * 2), f), k * pi / 5
    return -cos(an) * 46 / VOL * f, -sin(an) * 46 / VOL * f, vz
end
local COEUR = vertical(70, 1)
local function coeur(te)
    return 3 * sin(te * 3), 3 * cos(te * 2.3), vertical(7 + 2 * sin(te * 5), 1) + (COEUR - vertical(9, 1)) * souffle(te, 1.2)
end

local function fontaine(t, marche, detail)
    local v = t * 1.5
    v = v - floor(v)
    local R1, R2, n = 34.8, 37.5, detail and 20 or 12
    for k = 0, n - 1 do -- la coupe déborde tout autour
        local a, b = 2 * pi * k / n, 2 * pi * (k + 1) / n
        local ca, sa, cb, sb = cos(a), sin(a), cos(b), sin(b)
        carre(JETS, FX + ca * R1, FY + sa * R1, 33.6, FX + cb * R1, FY + sb * R1, 33.6, FX + cb * R2, FY + sb * R2, 14.8, FX + ca * R2, FY + sa * R2, 14.8, k % 2, -v, k % 2 + 1, .3 - v, 232, 248, 255, .5, .34)
        if k % 2 == 0 then
            local ph = t * 1.2 + h(k, 1)
            ph = ph - floor(ph)
            plat(SPRITES, ROND, FX + ca * (R2 + 2), FY + sa * (R2 + 2), 14.9, 3 + 8 * ph, 255, 255, 255, (1 - ph) * .5, k)
        end
    end
    jet(FX, FY, 34.8, 34.9, coeur, 1, marche and COEUR or vertical(9, 1), 2.2, marche and 10 or 5, marche and 5 or 0, t, 240, 251, 255)
    if marche then for k = 1, 10 do jet(FX + cos(k * pi / 5) * 58, FY + sin(k * pi / 5) * 58, 14.5, 34.9, lys, k, JCT, 2.1, detail and 11 or 8, detail and 3 or 0, t, couleur(k / 10, t, 240, 251, 255)) end end
end

-- ------------------------------------------------------------ joueurs dans l'eau : remous et éclaboussures
local ECLATS = {} -- { x, y, surface, début, force }
local function nageurs(t, o)
    for _, ply in player.Iterator() do
        if not V.Proches[ply] then continue end -- la liste oublie aussi VillaMouille
        local p, prof, e = ply:GetPos(), nil, nil
        local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
        if ply:Alive() and not ply:InVehicle() and not ply:IsDormant() then prof, e = V.Eau(x, y, z) end
        if prof and prof > 3 then
            local v = ply:GetVelocity()
            if not ply.VillaMouille and v.z < -150 then
                ECLATS[#ECLATS + 1] = { x, y, e.z, t, min(1, -v.z / 480) }
                sound.Play("ambient/water/water_splash" .. math.random(3) .. ".wav", o + Vector(x, y, e.z), 75, math.random(92, 108), .7)
            end
            ply.VillaMouille = true
            if prof < 80 then
                local f = min(1, sqrt(v.x * v.x + v.y * v.y) / 130)
                for i = 0, 2 do
                    local ph = t * (.55 + .5 * f) + i / 3
                    ph = ph - floor(ph)
                    plat(SPRITES, ROND, x, y, e.z + .4 + i * .04, 12 + 26 * ph, 255, 255, 255, (1 - ph) * min(1, ph * 5) * (.22 + .4 * f), i)
                end
                if f > .25 then plat(SPRITES, MOUSSE, x, y, e.z + .55, 17 + 2 * sin(t * 9), 255, 255, 255, .5 * f, t) end
            end
        elseif not prof then
            ply.VillaMouille = nil
        end
    end
    for i = #ECLATS, 1, -1 do
        local s = ECLATS[i]
        local a, f = t - s[4], s[5]
        if a > 1.2 or a < 0 then
            table.remove(ECLATS, i)
        else
            local x, y, z, r = s[1], s[2], s[3], a / 1.2
            for j = 0, 2 do local q = min(1, r * (1.3 - j * .3)) plat(SPRITES, ROND, x, y, z + .5 + j * .04, 10 + 70 * q * f, 255, 255, 255, (1 - q) * .8, j) end
            plat(SPRITES, MOUSSE, x, y, z + .7, (14 + 34 * r) * f + 6, 255, 255, 255, (1 - r) * .9, i)
            for j = 1, 5 do local an = j * 1.2566 + i debout(SPRITES, GERBE, x + cos(an) * (8 + 26 * r), y + sin(an) * (8 + 26 * r), z, 15 * f + 5, max(1, (200 * a - 210 * a * a) * f), 255, 255, 255, (1 - r) * .8, j % 2 == 0) end
            for j = 1, 18 do
                local an, vl, vz = 2 * pi * h(j, i), 30 + 70 * h(j, 2), (120 + 130 * h(j, 3)) * (.4 + .6 * f)
                local bz = vz * a - .5 * G * a * a
                if bz > 0 then sprite(SPRITES, GOUTTE, x + cos(an) * vl * a, y + sin(an) * vl * a, z + bz, 1.2, 2, 255, 255, 255, .9) end
            end
        end
    end
end

-- Outils de dessin pour la soirée et les jeux (cl_fete.lua, cl_jeux.lua et les suivants). Positions dans le repère de la villa.
V.Dessin = {
    JETS = JETS, SPRITES = SPRITES, LUMIERE = LUMIERE, FEUX = FEUX, LUEUR = LUEUR, ROND = ROND, VAPEUR = VAPEUR, PLEIN = PLEIN, carre = carre, sprite = sprite, plat = plat, debout = debout, h = h,
    Oeil = function() return OX, OY, OZ end,
}
-- Aplat d'une couleur, par ses quatre coins
function V.Dessin.aplat(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, r, g, b, a, a2)
    carre(L, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], r, g, b, a, a2)
end
-- Bâton de a vers b, tourné vers l'oeil ; l1, l2 : demi-largeurs
function V.Dessin.baton(L, ax, ay, az, bx, by, bz, l1, l2, r, g, b, a, a2)
    local vx, vy, vz, ex, ey, ez = bx - ax, by - ay, bz - az, (ax + bx) / 2 - OX, (ay + by) / 2 - OY, (az + bz) / 2 - OZ
    local sx, sy, sz = vy * ez - vz * ey, vz * ex - vx * ez, vx * ey - vy * ex
    local q = sqrt(sx * sx + sy * sy + sz * sz)
    if q < .001 then return end
    sx, sy, sz = sx / q, sy / q, sz / q
    V.Dessin.aplat(L, ax - sx * l1, ay - sy * l1, az - sz * l1, ax + sx * l1, ay + sy * l1, az + sz * l1, bx + sx * l2, by + sy * l2, bz + sz * l2, bx - sx * l2, by - sy * l2, bz - sz * l2, r, g, b, a, a2)
end

-- ------------------------------------------------------------ tout dessiner
local E = V.EffetParNom
local MAT = Matrix()

-- Assez près et pas derrière l'oeil
local function enVue(x, y, z, r, loin)
    local dx, dy, dz = x - OX, y - OY, z - OZ
    local d2 = dx * dx + dy * dy + dz * dz
    if d2 > loin * loin then return false end
    return d2 < r * r or dx * AX + dy * AY + dz * AZ > -r, d2
end

-- Début et fin d'un jeu d'eau : celui lancé avec E, ou la soirée (à la fin, l'eau retombe au lieu de disparaître)
local soir
local function marche(e, t)
    local a, b = V.Etat(e)
    if FETE then
        soir = { t - FETE, t }
        return soir[1], 1e9
    end
    if soir and t - soir[2] < 6 and t >= soir[2] and not (t >= a and t < b) then return soir[1], soir[2] + e.baisse end
    return a, b
end

function V.DessinerEffets()
    local d = V.Decor() -- l'état est sur le décor, pas sur les vitres qui appellent ce dessin
    if not d then return end
    local t, o, oeil, ang = CurTime(), d:GetPos(), EyePos(), EyeAngles()
    local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
    OX, OY, OZ = oeil.x - o.x, oeil.y - o.y, oeil.z - o.z
    AX, AY, AZ, DX, DY, DZ, HX, HY, HZ = av.x, av.y, av.z, dr.x, dr.y, dr.z, ha.x, ha.y, ha.z
    local l = sqrt(AX * AX + AY * AY)
    if l > .05 then PX, PY = AY / l, -AX / l else PX, PY = DX, DY end

    FETE = V.Fete(t)

    -- piscine et bassins d'abord, feux ensuite : le plus transparent dessous. En soirée, les jets tournent tout seuls et suivent le rythme.
    local debut, fin = marche(E.piscine, t)
    if t >= debut and t < fin + 4 and enVue(-70, -525, 60, 460, 1900) then
        EFFET, DEBUT, FIN = E.piscine, debut, fin
        piscine(t, (OX + 70) ^ 2 + (OY + 525) ^ 2 < 722500)
    end

    local vu, d2 = enVue(FX, FY, 40, 100, 1100)
    if vu then
        debut, fin = marche(E.fontaine, t)
        EFFET, DEBUT, FIN = E.fontaine, debut, fin
        fontaine(t, t >= debut and t < fin + 2, d2 < 250000)
    end

    vu, d2 = enVue(452, -600, 45, 80, 900)
    if vu then
        debut, fin = marche(E.jacuzzi, t)
        local f = V.Force(E.jacuzzi, t, debut, fin)
        bulles(452, -600, 39.7, 47, f > 0 and 30 or 6, .4 + .45 * f, f, t, 2)
        vapeur(452, -600, 39, 42, f > 0 and 9 or 4, 62, .10 + .12 * f, t, 3)
    end

    if enVue(-700, -655, 50, 60, 700) then
        debut, fin = V.Etat(E.douche)
        douche(-700, -655, 89.5, 7.9, t, debut, fin)
    end
    if enVue(710, 198, 230, 60, 600) then
        debut, fin = V.Etat(E.douche_bain)
        douche(710, 198, 266.6, 185.8, t, debut, fin)
    end

    nageurs(t, o)
    if V.MediaJoue and V.MediaJoue("sono") and enVue(-520, -135, 30, 110, 1000) then -- le pied des enceintes bat au rythme
        local v = FETE and .3 + .7 * V.Pouls(t) or .45 + .55 * abs(cos(t * 3.4)) ^ 3
        for i = -1, 1, 2 do plat(LUMIERE, LUEUR, -520 + i * 52, -138, 6.7, 30 + 5 * v, 255, 168, 70, .5 * v) end
    end

    for i = 1, 2 do
        local e, x, y, z, r = E.feu, -645, -500, -8.7, 27
        if i == 2 then e, x, y, z, r = E.brasero, -50, -575, -3.2, 21 end
        vu, d2 = enVue(x, y, z + 30, 90, 1300)
        if vu then
            debut, fin = V.Etat(e)
            local f, pres = V.Force(e, t, debut, fin), d2 < 360000
            if FETE then f = max(f, .85 * V.Pouls(t, 2.4) * min(1, FETE / 2)) end -- les flammes sautent sur le temps fort
            feu(x, y, z, r, nil, pres and 14 or 8, r * 1.15, f, 1, t, i)
            braises(x, y, z, r, nil, pres and 34 or 12, r * 3.4, f, 1, t, i)
            if f > 0 then gerbes(x, y, z, r, t, debut, i) end
        end
    end
    if OX < 216 and enVue(220, 0, 46, 60, 700) then
        debut, fin = V.Etat(E.cheminee)
        local f = V.Force(E.cheminee, t, debut, fin)
        if f < .98 then -- éteinte : un voile sombre sur les braises
            local a = .95 * (1 - f)
            carre(SPRITES, 218.8, -36.2, 39.3, 218.8, 36.2, 39.3, 218.8, 36.2, 34.8, 218.8, -36.2, 34.8, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], 14, 11, 10, a)
            carre(SPRITES, 224.2, -36.2, 39.3, 224.2, 36.2, 39.3, 218.8, 36.2, 39.3, 218.8, -36.2, 39.3, PLEIN[1], PLEIN[2], PLEIN[1], PLEIN[2], 14, 11, 10, a)
        end
        feu(221, 0, 38.6, 3, 34, 13, 15, 0, f, t, 5)
        braises(221, 0, 38.6, 3, 34, 9, 10, 0, f, t, 5)
    end

    if V.DessinerJeux then V.DessinerJeux(t, o) end
    if FETE then V.DessinerFete(t, FETE, o) end
    if JETS.n + SPRITES.n + FEUX.n + LUMIERE.n == 0 then return end
    local tr, tv, tb = V.TeinteEau()
    MAT:SetTranslation(o)
    cam.PushModelMatrix(MAT)
    envoyer(JETS, M_JET, tr, tv, tb)
    envoyer(SPRITES, M_SPRITE, tr, tv, tb)
    envoyer(FEUX, M_SPRITE)
    envoyer(LUMIERE, M_LUMIERE)
    cam.PopModelMatrix()
end

-- ------------------------------------------------------------ sons et lumière du feu
-- Boucles du jeu de base. vol : volume de près ; portee : on n'entend plus rien au-delà ; effet : seulement quand il tourne
local SONS = {
    { "ambient/fire/fire_small_loop1.wav", Vector(-645, -500, 0), .45, 420 },
    { "ambient/fire/fire_small_loop2.wav", Vector(-50, -575, 4), .45, 380 },
    { "ambient/fire/fire_small_loop2.wav", Vector(214, 0, 46), .35, 300, "cheminee" },
    { "ambient/water/water_run1.wav", Vector(0, 552, 26), .30, 420 },
    { "ambient/water/water_flow_loop1.wav", Vector(0, 552, 30), .40, 600, "fontaine" },
    { "ambient/water/water_in_boat1.wav", Vector(452, -600, 40), .55, 420, "jacuzzi" },
    { "ambient/water/water_flow_loop1.wav", Vector(-70, -520, 20), .60, 1100, "piscine" },
    { "ambient/water/water_run1.wav", Vector(-700, -655, 50), .50, 320, "douche" },
    { "ambient/water/water_run1.wav", Vector(710, 198, 230), .50, 260, "douche_bain" },
}
-- Bruit au moment où l'effet démarre
local DEPARTS = {
    feu = { "ambient/fire/mtov_flame2.wav", Vector(-645, -500, 10) }, brasero = { "ambient/fire/mtov_flame2.wav", Vector(-50, -575, 10) },
    cheminee = { "ambient/fire/ignite.wav", Vector(214, 0, 46) }, toilettes = { "ambient/machines/usetoilet_flush1.wav", Vector(604, 176, 204) },
}

local function couper(s)
    if IsValid(s.canal) then s.canal:Stop() end
    s.canal, s.demande, s.fort = nil, nil, nil
end

local function charger(s)
    s.demande = true
    sound.PlayFile("sound/" .. s[1], "noplay noblock", function(c)
        if not IsValid(c) then return end
        if not s.demande or IsValid(s.canal) then c:Stop() return end
        s.canal, s.fort = c, 0
        c:EnableLooping(true)
        c:SetVolume(0)
        c:Play()
    end)
end

local function ecouter(d, t)
    local dedans = V.Dedans(d)
    if not dedans then -- loin de la villa et plus aucun son chargé : rien à faire (SUNSET PERF 21/12/2026)
        local reste = false
        for _, s in ipairs(SONS) do if s.demande then reste = true break end end
        if not reste then
            for _, s in pairs(DEPARTS) do s.vu = nil end
            return
        end
    end
    local o, oeil, dr = d:GetPos(), EyePos(), EyeAngles():Right()
    for _, s in ipairs(SONS) do
        local v, dx, dy, dz = 0, s[2].x + o.x - oeil.x, s[2].y + o.y - oeil.y, s[2].z + o.z - oeil.z
        local dist = sqrt(dx * dx + dy * dy + dz * dz)
        if dedans and dist < s[4] then
            v = s[3] * (1 - dist / s[4]) ^ 1.6
            if s[5] then local a, b = V.Etat(E[s[5]]) v = v * V.Force(E[s[5]], t, a, b) end
        end
        if v > .004 then
            s.muet = nil
            if not s.demande then charger(s) end
        elseif s.demande then
            s.muet = s.muet or t
            if t - s.muet > 4 then couper(s) end
        end
        if IsValid(s.canal) then
            s.fort = s.fort + (v - s.fort) * .35
            s.canal:SetVolume(min(1, s.fort))
            s.canal:SetPan(dist > 1 and (dx * dr.x + dy * dr.y + dz * dr.z) / dist * .7 or 0)
        end
    end
    for id, s in pairs(DEPARTS) do
        local a = V.Etat(E[id])
        if s.vu and a > s.vu and t - a < 1 and dedans then sound.Play(s[1], o + s[2], 70, 100, .8) end
        s.vu = a
    end
end

-- Les joueurs près du feu sont éclairés par les flammes
local FOYERS = { { "feu", -645, -500, 18 }, { "brasero", -50, -575, 20 }, { "cheminee", 196, 0, 50 } }
local function eclairer(d, t)
    local o, oeil = d:GetPos(), EyePos()
    for i, s in ipairs(FOYERS) do
        local dx, dy, dz = s[2] + o.x - oeil.x, s[3] + o.y - oeil.y, s[4] + o.z - oeil.z
        if dx * dx + dy * dy + dz * dz < 250000 then
            local a, b = V.Etat(E[s[1]])
            local f = V.Force(E[s[1]], t, a, b)
            local force = s[1] == "cheminee" and f * .7 or .8 + f
            local l = force > .05 and DynamicLight(7300 + i, true)
            if l then
                l.pos = Vector(s[2] + o.x, s[3] + o.y, s[4] + o.z)
                l.r, l.g, l.b = 255, 132, 48
                l.brightness = force * (1 + .18 * sin(t * 9 + i) + .12 * sin(t * 21))
                l.Decay, l.Size, l.DieTime = 900, 200, t + .25
            end
        end
    end
end

-- ------------------------------------------------------------ la tête sous l'eau : vue trouble et sons étouffés
local COULEUR = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = .05, ["$pp_colour_addb"] = .07, ["$pp_colour_brightness"] = -.03, ["$pp_colour_contrast"] = .86, ["$pp_colour_colour"] = .85, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local function sousLEau()
    local d = V.Decor()
    if not d then return false end
    local oeil, ox, oy, oz = EyePos(), V.Origine(d)
    return (V.Eau(oeil.x - ox, oeil.y - oy, oeil.z - oz)) ~= nil
end
hook.Add("RenderScreenspaceEffects", "SunsetVilla.SousLEau", function()
    if not sousLEau() then return end
    DrawMaterialOverlay("effects/water_warp01", .06)
    DrawColorModify(COULEUR)
end)
local etouffe = false

-- ------------------------------------------------------------ rappel « E » à l'écran, petit et sans boîte
local vise, texte, fondu, prochain, sonAvant = nil, nil, 0, 0, 0

function V.ArreterEffets()
    if etouffe and IsValid(LocalPlayer()) then etouffe = false LocalPlayer():SetDSP(0) end
    ECLATS = {}
    for _, s in ipairs(SONS) do couper(s) end
    for _, s in pairs(DEPARTS) do s.vu = nil end
    vise, texte, fondu = nil, nil, 0
end

hook.Add("Think", "SunsetVilla.Effets", function()
    local t = RealTime()
    if t < prochain then return end
    prochain = t + .1
    local d, ply = V.Decor(), LocalPlayer()
    if not d or not IsValid(ply) then
        if sonAvant ~= 0 then sonAvant = 0 V.ArreterEffets() end
        return
    end
    sonAvant = 1
    local ct = CurTime()
    ecouter(d, ct)
    local sous = sousLEau()
    if sous ~= etouffe then etouffe = sous ply:SetDSP(sous and 14 or 0) end
    vise = nil
    if not V.Dedans(d) then return end
    eclairer(d, ct)
    if not ply:Alive() or ply:InVehicle() then return end
    local e, g = V.Viser(ply)
    vise = e and V.TexteEffet(e, g, ct)
    if vise then texte = vise end
end)

local taille
local function polices()
    if taille == ScrH() then return end
    taille = ScrH()
    surface.CreateFont("SunsetVilla.Touche", { font = "Roboto", size = math.max(12, ScrH() * 15 / 1080), weight = 800, extended = true, antialias = true })
    surface.CreateFont("SunsetVilla.Texte", { font = "Roboto", size = math.max(13, ScrH() * 17 / 1080), weight = 600, extended = true, antialias = true })
end

hook.Add("HUDPaint", "SunsetVilla.Effets", function()
    fondu = math.Approach(fondu, vise and 1 or 0, FrameTime() * 7)
    if fondu <= 0 or not texte then return end
    local x, y, touche = ScrW() / 2, ScrH() * .62, string.upper(input.LookupBinding("+use") or "E")
    local P = Sunset and Sunset.Epure
    if P and P.Touche and P.Texte and Sunset.CreateFont then -- sur le serveur : le style du HUD
        local police, ecart = Sunset:CreateFont("Medium", 16), P.U(8)
        local lt = P.LargeurTouche(touche, 13)
        x = x - (lt + ecart + P.Largeur(texte, police)) / 2
        P.Touche(x, y, touche, 13, fondu)
        P.Texte(texte, police, x + lt + ecart, y, P.cTexte, nil, nil, fondu)
        return
    end
    polices()
    surface.SetFont("SunsetVilla.Touche")
    local tw, th = surface.GetTextSize(touche)
    surface.SetFont("SunsetVilla.Texte")
    local lw = surface.GetTextSize(texte)
    local c = math.max(tw + 10, th + 6)
    x = math.Round(x - (c + 8 + lw) / 2)
    draw.RoundedBox(5, x, math.Round(y - (th + 6) / 2), c, th + 6, Color(32, 37, 66, 235 * fondu))
    draw.SimpleText(touche, "SunsetVilla.Touche", x + c / 2, y, Color(238, 240, 255, 255 * fondu), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleTextOutlined(texte, "SunsetVilla.Texte", x + c + 8, y, Color(238, 240, 255, 255 * fondu), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 170 * fondu))
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_fete.lua",[=[
--[[
    Villa sur l'île : la soirée. Projecteurs autour de la piscine, boule à facettes dans le salon, reflets qui tournent.
    Les jets d'eau, les flammes et les bandeaux lumineux suivent aussi le rythme (cl_effets.lua et cl_ambiance.lua).
    Rien n'est envoyé par le serveur : tout se calcule à partir de l'heure de début et du rythme du groupe, donc pareil pour tous ses membres.
]]
local V = SunsetVilla
local D = V.Dessin
local sin, cos, pi, floor, min, max, sqrt, abs = math.sin, math.cos, math.pi, math.floor, math.min, math.max, math.sqrt, math.abs
local LUMIERE, FEUX, LUEUR, h = D.LUMIERE, D.FEUX, D.LUEUR, D.h

-- Projecteurs : pied du faisceau, direction de repos (degrés), longueur
local PROJOS = {
    { -512, -700, 18, 60, 420 }, { 384, -700, 18, 120, 420 }, { -512, -296, 18, -50, 420 }, { 372, -296, 18, -130, 420 },
    { -90, -744, 14, 90, 460 }, { 190, -744, 14, 100, 460 }, { -330, -744, 14, 80, 460 },
}
local SALON = { -222, 216, -54, 330, 12.6, 384 } -- pièce où tournent les reflets de la boule
local BOULE = { -60, 10, 296, 15 }

-- Faisceau : deux voiles l'un dans l'autre, qui s'effacent vers le bout
local function faisceau(x, y, z, dx, dy, dz, l, r, g, b, a)
    D.baton(LUMIERE, x, y, z, x + dx * l, y + dy * l, z + dz * l, 3, 34, r, g, b, a * .34, 0)
    D.baton(LUMIERE, x, y, z, x + dx * l * .8, y + dy * l * .8, z + dz * l * .8, 1.4, 11, r, g, b, a * .5, 0)
    D.sprite(LUMIERE, LUEUR, x, y, z, 15, 15, r, g, b, a)
end

-- Où le rayon parti de la boule touche la pièce : point et côté
local function mur(x, y, z, dx, dy, dz)
    local t, cote, q = 1e9, nil, nil
    if dx > 1e-4 then q = (SALON[2] - x) / dx if q < t then t, cote = q, 1 end elseif dx < -1e-4 then q = (SALON[1] - x) / dx if q < t then t, cote = q, 1 end end
    if dy > 1e-4 then q = (SALON[4] - y) / dy if q < t then t, cote = q, 2 end elseif dy < -1e-4 then q = (SALON[3] - y) / dy if q < t then t, cote = q, 2 end end
    if dz > 1e-4 then q = (SALON[6] - z) / dz if q < t then t, cote = q, 3 end elseif dz < -1e-4 then q = (SALON[5] - z) / dz if q < t then t, cote = q, 3 end end
    return x + dx * t, y + dy * t, z + dz * t, cote, t
end

local function boule(t, monte, pouls)
    local ox, oy, oz = D.Oeil()
    local x, y, r = BOULE[1], BOULE[2], BOULE[4]
    local z = BOULE[3] + 90 * (1 - monte) -- elle descend du plafond
    if (ox - x) ^ 2 + (oy - y) ^ 2 > 1690000 then return end
    D.aplat(FEUX, x - .3, y, z + r, x + .3, y, z + r, x + .3, y, 392, x - .3, y, 392, 60, 60, 66, 1)
    local tour, N, M = t * .55, 18, 9
    for i = 0, M - 1 do
        local a0, a1 = pi * i / M, pi * (i + 1) / M
        local s0, c0, s1, c1 = sin(a0) * r, cos(a0) * r, sin(a1) * r, cos(a1) * r
        for k = 0, N - 1 do
            local b0, b1 = tour + 2 * pi * k / N, tour + 2 * pi * (k + 1) / N
            local bm = (b0 + b1) / 2
            if cos(bm) * (ox - x) + sin(bm) * (oy - y) > -r then -- seulement les facettes tournées vers l'oeil
                local eclat = h(k + floor(tour * 3), i) -- chacune renvoie un autre coin de la pièce
                local q = eclat > .86 and 1 or .16 + .38 * eclat
                local u, v, w = V.Arc(eclat * 3 + t * .1)
                if q < 1 then u, v, w = .75 + .25 * u, .75 + .25 * v, .78 + .22 * w end
                D.aplat(FEUX, x + cos(b0) * s0, y + sin(b0) * s0, z + c0, x + cos(b1) * s0, y + sin(b1) * s0, z + c0, x + cos(b1) * s1, y + sin(b1) * s1, z + c1, x + cos(b0) * s1, y + sin(b0) * s1, z + c1, 255 * u * q, 255 * v * q, 255 * w * q, 1)
            end
        end
    end
    if monte < 1 then return end
    local rythme = V.Battement(t) / 16
    for k = 1, 120 do -- reflets sur les murs, le sol et le plafond
        local a, b = 2 * pi * h(k, 1) + tour, -.95 + 1.75 * h(k, 2)
        local q = sqrt(1 - min(.98, b * b))
        local px, py, pz, cote, l = mur(x, y, z, cos(a) * q, sin(a) * q, b)
        local u, v, w = V.Arc(h(k, 3) + rythme)
        local al, ta = (.75 + .25 * pouls) * min(1, 320 / l), 5 + l * .022
        u, v, w = 95 + 160 * u, 95 + 160 * v, 95 + 160 * w
        if cote == 3 then
            D.plat(LUMIERE, LUEUR, px, py, pz + (b < 0 and .9 or -1.2), ta * 1.7, u, v, w, al, a)
        elseif cote == 1 then
            px = px - (px > 0 and 2.6 or -2)
            D.carre(LUMIERE, px, py - ta, pz + ta, px, py + ta, pz + ta, px, py + ta, pz - ta, px, py - ta, pz - ta, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], u, v, w, al)
        elseif py > 200 then
            D.carre(LUMIERE, px - ta, py - 2, pz + ta, px + ta, py - 2, pz + ta, px + ta, py - 2, pz - ta, px - ta, py - 2, pz - ta, LUEUR[1], LUEUR[2], LUEUR[3], LUEUR[4], u, v, w, al)
        end
    end
end

function V.DessinerFete(t, depuis)
    local ox, oy = D.Oeil()
    local monte, b, pouls = min(1, depuis / 2.5), V.Battement(t), V.Pouls(t)
    local mesure = floor(b / 4)

    if oy < 200 then
        for k, p in ipairs(PROJOS) do
            local u, v, w = V.Arc(b / 16 + k * .19)
            -- toutes les quatre mesures, une autre chorégraphie : balayage, croix, vagues
            local choix = floor(mesure / 4) % 3
            local cap = math.rad(p[4]) + (choix == 0 and .8 * sin(b * pi / 8 + k) or choix == 1 and (k % 2 == 0 and .7 or -.7) * cos(b * pi / 4) or .5 * sin(b * pi / 4 + k * .8))
            local site = .85 + (choix == 1 and .25 or .38) * sin(b * pi / 8 + k * 1.3)
            local q = cos(site)
            faisceau(p[1], p[2], p[3], cos(cap) * q, sin(cap) * q, sin(site), p[5], 255 * u, 255 * v, 255 * w, monte * (.42 + .4 * pouls))
        end
        for k = 1, 5 do -- flaques de lumière qui glissent sur la terrasse
            local u, v, w = V.Arc(b / 8 + k / 5)
            D.plat(LUMIERE, LUEUR, -440 + k * 150 + 70 * sin(b * pi / 8 + k * 2), -205 + 38 * cos(b * pi / 6 + k), 8.1 + k * .05, 62 + 10 * pouls, 255 * u, 255 * v, 255 * w, monte * (.3 + .3 * pouls))
        end
    end
    if oy < 340 and ox > -320 and ox < 330 then boule(t, min(1, depuis / 3), pouls) end
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_flechettes.lua",[=[
-- Villa sur l'île : les fléchettes à l'écran. Les règles sont dans sh_flechettes.lua.
local V = SunsetVilla
local F, D, UI = V.Flechettes, V.Dessin, V.UI
local sin, cos, min, max, pi = math.sin, math.cos, math.min, math.max, math.pi
local J = {}
V.JeuxCl.flechettes = J

local u, v, appui = 0, 0, nil -- endroit visé, heure de l'appui
local plantees = {}           -- heure de chaque fléchette déjà entendue
local COULEURS = { { 206, 48, 40 }, { 40, 110, 190 } }

-- La main tremble, un peu plus quand on garde trop longtemps
local function tremble(t)
    local k = .6 + (appui and max(0, RealTime() - appui - 1) * .9 or 0)
    return k * (sin(t * 1.7) * .9 + sin(t * 3.1 + 1) * .5), k * (sin(t * 2.1 + 2) * .8 + sin(t * 3.7) * .5)
end
local function vise()
    local a, b = tremble(RealTime())
    return u + a, v + b
end

-- Une fléchette : pointe, corps, tige, ailettes. x, y, z = la pointe ; elle arrive vers -x
local function flechette(x, y, z, monte, c, lr, lv, lb)
    local L, B = D.FEUX, D.baton
    local function p(d) return x + d, y, z + d * monte end
    local ax, ay, az = p(0)
    for _, s in ipairs({ { 1.2, .06, 190, 192, 198 }, { 3.6, .24, 206, 168, 92 }, { 5.2, .11, 40, 38, 42 } }) do
        local bx, by, bz = p(s[1])
        B(L, ax, ay, az, bx, by, bz, s[2], s[2], s[3] * lr, s[4] * lv, s[5] * lb, 1)
        ax, ay, az = bx, by, bz
    end
    local x1, _, z1 = p(4.8)
    local x2, _, z2 = p(7)
    for k = 0, 1 do
        local dy, dz = k == 0 and .85 or 0, k == 1 and .85 or 0
        D.aplat(L, x1, y, z1, x1 + .5, y + dy, z1 + dz, x2, y + dy, z2 + dz, x2, y, z2, c[1] * lr, c[2] * lv, c[3] * lb, 1)
        D.aplat(L, x1, y, z1, x1 + .5, y - dy, z1 - dz, x2, y - dy, z2 - dz, x2, y, z2, c[1] * lr * .8, c[2] * lv * .8, c[3] * lb * .8, 1)
    end
end

local function cercle(x, y, z, r, l, a, rr, g, b)
    for k = 0, 23 do
        local a1, a2 = k * pi / 12, (k + 1) * pi / 12
        local c1, s1, c2, s2 = cos(a1), sin(a1), cos(a2), sin(a2)
        D.aplat(D.FEUX, x, y + c1 * r, z + s1 * r, x, y + c2 * r, z + s2 * r, x, y + c2 * (r + l), z + s2 * (r + l), x, y + c1 * (r + l), z + s1 * (r + l), rr, g, b, a)
    end
end

function J.Dessiner(T, t)
    if not T then return end
    local lr, lv, lb = V.Lumiere(F.X + 10, F.Y, F.Z)
    local c = COULEURS[T.tour] or COULEURS[1]
    for i, f in ipairs(T.fl) do
        local a = (t - f[4]) / .22 -- en vol, puis plantée
        local y, z = F.Y + f[1], F.Z + f[2]
        if a < 1 then
            a = max(0, a)
            flechette(F.X + 76 * (1 - a), F.Y + f[1] * a, F.Z + 2 + (f[2] - 2) * a + 9 * a * (1 - a), .25 - .3 * a, c, lr, lv, lb)
        else
            local choc = max(0, 1 - (a - 1) / 1.6)
            flechette(F.X - .5, y, z, .05 + (i % 3) * .03 + .12 * choc * sin(t * 60), c, lr, lv, lb)
            if plantees[i] ~= f[4] then
                plantees[i] = f[4]
                if a < 3 then V.Son("flechette", Vector(F.X, y, z), .8, 96 + i * 3) end
            end
        end
    end
    if V.EnJeu() ~= "flechettes" or T.phase ~= "jeu" or V.MonNumero(T) ~= T.tour or T.reste <= 0 then return end
    local a, b = vise()
    local q = appui and F.Cercle(RealTime() - appui) or 1
    cercle(F.X + .6, F.Y + a, F.Z + b, .22, .1, 1, 255, 255, 255)
    cercle(F.X + .6, F.Y + a, F.Z + b, .5 + F.Ecart(q) * 1.15, .16, appui and .95 or .4, 255, 214 - 60 * q, 120 - 40 * q)
end

function J.Ouvrir() u, v, appui = 0, -2, nil end
function J.Penser(T, n)
    local dx, dy = V.Souris()
    u, v = math.Clamp(u + dx * .022, -17, 17), math.Clamp(v - dy * .022, -17, 17)
    if T.tour ~= n or T.reste <= 0 or T.phase ~= "jeu" then appui = nil end
end
function J.Clic(T, n, b)
    if T.phase ~= "jeu" or T.tour ~= n or T.reste <= 0 then return end
    if b ~= MOUSE_LEFT then appui = nil return end
    appui = RealTime()
    V.EnvoyerJeu("flechettes", "armer")
end
function J.Lacher(T, n, b)
    if b ~= MOUSE_LEFT or not appui then return end
    local a, c = vise()
    local d = RealTime() - appui
    appui = nil
    if d > .12 then V.EnvoyerJeu("flechettes", "lancer", { a, c }) end
end

function J.Vue() return Vector(F.X + 78, F.Y, F.Z + 3), Vector(F.X, F.Y + u * .12, F.Z + v * .12), 36 end
function J.Resume(T) return T.deux and T.j[1].nom .. " " .. T.tot[1] .. "  contre  " .. T.j[2].nom .. " " .. T.tot[2] or "Fléchettes : " .. T.j[1].nom .. " " .. T.tot[1] end

function J.Tete(T, n, l, h)
    local U, TJ = UI.U, V.TexteJeu
    TJ("Volée " .. min(T.volee, T.max) .. " / " .. T.max, "Petit", l / 2, U(28), UI.GRIS)
    if T.deux then
        TJ(T.j[1].nom .. "   " .. T.tot[1], "Titre", l / 2 - U(30), U(56), T.tour == 1 and UI.OR or UI.CLAIR, TEXT_ALIGN_RIGHT)
        TJ(T.tot[2] .. "   " .. T.j[2].nom, "Titre", l / 2 + U(30), U(56), T.tour == 2 and UI.OR or UI.CLAIR, TEXT_ALIGN_LEFT)
    else
        TJ(T.tot[1], "Geant", l / 2, U(64), UI.OR)
    end
    local f = T.fl[#T.fl]
    if f and T.derniere and CurTime() - f[4] > .22 then
        local s = 0
        for _, q in ipairs(T.fl) do s = s + q[3] end
        TJ(T.derniere .. "     Volée : " .. s, "Moyen", l / 2, h - U(92))
    end
    if T.phase ~= "jeu" then return end
    if T.tour ~= n then return TJ("C'est à " .. T.j[3 - n].nom .. " de lancer", "Moyen", l / 2, h - U(58)) end
    local r = T.limite and math.ceil(T.limite - CurTime()) or 99
    if r <= 10 then TJ(max(0, r) .. " s", "Titre", l / 2, U(98), UI.OR) end
    if T.reste > 0 then TJ("Souris : viser     Clic maintenu, lâche quand le cercle est petit     Il te reste " .. T.reste .. (T.reste > 1 and " fléchettes" or " fléchette"), "Petit", l / 2, h - U(58)) end
end
]=])

