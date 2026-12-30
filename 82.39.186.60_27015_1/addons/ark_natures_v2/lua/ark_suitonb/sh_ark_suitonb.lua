-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suitonb/sh_ark_suitonb.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Suiton B « Requins en orbite » (Arkaia) : addon AUTONOME, valide par Toshi le 10/12/2026.
-- Quatre requins d'eau tournent autour du lanceur, partent un par un vers le point vise et explosent en eau sur l'adversaire.
-- Le lanceur n'est jamais bloque. Aucun nom commun avec le kit Suiton du 03/12 : tout est en « suitonb ».
--
-- Arkaia (natures V2, 12/12/2026) : rang B du Suiton, `nv2_suiton_requin`. Il n'est plus dans autorun/ : le socle
-- (autorun/!sh_ark_natures_v2.lua, N.KITS.Suiton) le charge en modes 1 et 2, puis ark_nv2/raccords/sv_suiton_requin.lua
-- le branche sur la barre de combat (niveau, valeurs de l'arbre et du panel, chakra, recharge, cibles, degats).
--   · l'arme d'essai du kit (menu Q) est retiree : la barre est la seule porte d'entree ;
--   · INTERRUPTEUR `ark_suitonb` : 1 par defaut (coupe-circuit : 0 = lancer refuse), relu a chaque lancer ;
--   · S.Config(niveau) : valeurs d'un niveau (le raccord y met celles de l'arbre).
-- Rendu non touche.

ARK_SUITONB = ARK_SUITONB or {}
local S = ARK_SUITONB

S.NOM = "Suiton : Requins en orbite"
S.NET_REACTION = "ArkSuitonB_Reaction"
S.SONS = "slayn/arkaia/arkaia_suiton/requins/"
S.MDL_GERBE = "models/slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_impact.mdl"
S.MDL_REQUIN = "models/slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_requin.mdl"
S.MDL_REACTION = "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl"
S.SEQ_REACTION = "arkaia_doton_garde_sta0"
S.DUREE_REACTION = 1.4
S.MAT = "slayn/arkaia/arkaia_storm/suiton_gerbe/arkaia_storm_suiton_gerbe_"

-- *** VALEURS DE JEU PROVISOIRES *** : degats PAR requin (4 requins), zone = rayon de l'explosion (u)
-- Arkaia : valeurs de repli ; en jeu, celles de l'arbre (ark_nv2/arbres/sh_suiton.lua) et du panel, par S.Config.
S.NIVEAUX = {
    { degats = 22, chakra = 70, recharge = 30, zone = 100 },
    { degats = 24, chakra = 74, recharge = 29, zone = 100 },
    { degats = 26, chakra = 78, recharge = 28, zone = 100 },
    { degats = 28, chakra = 82, recharge = 27, zone = 100 },
    { degats = 30, chakra = 86, recharge = 26, zone = 100 },
}

-- Arkaia : point de raccord, valeurs d'un niveau (1..5). Le raccord serveur le remplace.
S.Config = S.Config or function(niveau) return S.NIVEAUX[niveau] end

-- reglages de l'image et du vol (valides : ne pas changer)
S.ORBITE = {
    n = 4,                         -- requins
    rayon = 145,                   -- u : rayon de l'orbite
    omega = 3.6,                   -- rad/s : un tour en 1,75 s
    hauteur = 44,                  -- u au-dessus des pieds du lanceur
    etages = { 12, -4, -12, 4 },   -- u ajoutes a la hauteur, par requin
    houle = 7,                     -- u
    periode_houle = 1.1,           -- s
    formation = 0.35,              -- s : sortie de l'eau
    sortie = 30,                   -- u
    apparition = 0.09,             -- s entre deux apparitions
    ech = 0.6,                     -- echelle de reference du corps
    tete = 42,                     -- u devant le centre du corps
    depart0 = 1.05,                -- s : depart du 1er requin
    ecart = 0.5,                   -- s entre deux departs
    vitesse = 900,                 -- u/s
    v0 = 0.58,                     -- part de la vitesse au depart
    elan = 0.34,                   -- s jusqu'a la pleine vitesse
    portee = 1800,                 -- u
    touche = 46,                   -- u : rayon de touche autour de la tete
    fondu = 0.067,                 -- s : le requin disparait dans sa gerbe
    gueule = 0.36,                 -- ouverture de la machoire
}
S.GERBE = {
    vie = 1.5,                     -- s
    ips = 28, ips2 = 9,            -- images de la gerbe par seconde : avant / apres l'image 6
    gravite = 1150,                -- u/s2
    paires = { 0, 0.05, 0.11, 0.18 },
    bouillon = { 14, 40, 62, 26, 52, 70, 34, 58, 20 },
    flaque = 74, anneau = 150,     -- u
    sol_max = 150,                 -- u
}

-- Arkaia : 1 par defaut (la technique n'existe en jeu qu'une fois declaree dans l'arbre) ; 0 = coupe-circuit, lancer refuse.
-- Jamais archivee (server.vdf l'ecraserait en silence).
local cv = CreateConVar("ark_suitonb", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY }, "Suiton B « Requins en orbite » : 1 = actif (defaut), 0 = coupe", 0, 1)
function S.Actif() return cv:GetBool() end

if SERVER then
    AddCSLuaFile("ark_suitonb/cl_reaction.lua")
    include("ark_suitonb/sv_technique.lua")
else
    include("ark_suitonb/cl_reaction.lua")
end

-- Arkaia : arme d'essai du kit (weapon_ark_suitonb, clic gauche = lancer au niveau 1) retiree.

