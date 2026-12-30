-- oink.industries
-- lua source: addons/ark_mannequins/lua/ark_mannequins/sh_mannequins.lua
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

-- Mannequins d'entrainement : les reglages, lus des deux cotes.

ARK_MANNEQUINS = ARK_MANNEQUINS or {}
local M = ARK_MANNEQUINS

M.CLASSE_FIXE    = "ark_mannequin_fixe"
M.CLASSE_COUREUR = "ark_mannequin_coureur"

-- LE MODELE EST LIVRE PAR LA COLLECTION WORKSHOP (item « V1-1 Content #1 »),
-- rien n'est copie dans le depot. A ne pas confondre avec
-- `models/slayn/arkaia/arkaia_mannequinentrainement/...`, un autre mannequin
-- sans ces animations.
M.MODELE = "models/ark_toshi_mannequin/ark_toshi_mannequin.mdl"

-- Les cinq sequences du modele. Toutes sont verifiees avant la pose : il en
-- manque une, la commande refuse au lieu de poser une statue.
M.SEQ = {
    idle   = "idle",
    marche = "marche",
    course = "course",
    gauche = "impact_gauche",
    droite = "impact_droite",
}

-- LE PETIT SAUT DE `idle`, LU DANS LE .MDL (09/11/2026). La sequence fait 361
-- images a 30 i/s, soit 12 s ; l'os `saut` quitte le sol a l'image 244 et y
-- revient a l'image 258 (6,3 unites au plus haut). Le saut est DANS l'animation :
-- l'entite, elle, ne bouge pas. On exprime la fenetre en fraction du cycle pour
-- qu'elle reste juste si la duree de la sequence change.
M.SAUT_DEBUT = 243 / 360
M.SAUT_FIN   = 258 / 360

-- LE COMPTEUR DE DEGATS. Pas de points de vie : le mannequin encaisse tout,
-- sans fin. Une SERIE est une suite de coups sans pause de plus de 5 s ; elle
-- affiche son total et ses degats par seconde, puis retombe a 0.
--
-- DPS = total / (dernier coup - premier coup), avec une duree d'au moins 1 s.
-- On s'arrete au DERNIER coup et pas a « maintenant » : pendant les 5 s
-- d'attente qui ferment la serie, personne ne frappe, et un compteur qui
-- baisserait tout seul mesurerait l'attente, pas le joueur. Le plancher d'une
-- seconde evite le chiffre absurde du premier coup (une duree de ~0).
M.SERIE_PAUSE   = 5
M.DPS_DUREE_MIN = 1

-- La sante MOTEUR, tenue a cette valeur : certaines techniques testent
-- `Health() > 0` avant de frapper. Elle ne mesure rien. Tres haute : un PNJ
-- dont la sante moteur tombe a 0 meurt, et un seul coup enorme ne doit pas y
-- suffire (elle est remise a cette valeur apres chaque coup).
M.SANTE_MOTEUR = 1000000000

-- Vitesse de course d'un joueur sans grade dans le core
-- (ARK_RecalculateFinalSpeed : baseRun = 400) : la vitesse que le core rend au
-- coureur, rapportee a celle-ci, donne la part de sa vitesse qui lui reste.
M.COURSE_REFERENCE = 400

-- La boite d'un joueur : le mannequin reste SOLIDE avec elle, sinon la melee et
-- le kenjutsu (qui cherchent leur cible par une trace) passeraient a travers.
M.MINS = Vector(-16, -16, 0)
M.MAXS = Vector(16, 16, 72)

-- Deplacement au sol du coureur (et validation de sa piste).
M.VITESSE   = 300     -- unites par seconde
M.MARCHE    = 18      -- une marche qu'il franchit (sv_stepsize du joueur)
M.CHUTE     = 18      -- un rebord qu'il descend ; au-dela, c'est un vide
M.PENTE_MIN = 0.7     -- normale du sol : au-dessous (~45 degres), il s'arrete
M.REESSAI   = 0.5     -- arrete par un obstacle, il retente toutes les 0,5 s

-- Le recul du coureur touche (le fixe, lui, reste ou il est pose).
M.RECUL_DISTANCE = 24
M.RECUL_DUREE    = 0.18

-- La piste : bornes acceptees, en metres, et la conversion en unites.
M.UNITES_PAR_METRE = 39.37
M.PISTE_MIN        = 10
M.PISTE_MAX        = 100
M.PISTE_DEFAUT     = 100

-- La pose de la demo, devant le joueur.
M.DIST_FIXE    = 70    -- a portee de frappe
M.DIST_COUREUR = 360   -- plus loin, la piste passe en travers du regard

-- Le compteur : cache au-dela de cette distance, et derriere un mur.
M.COMPTEUR_PORTEE = 1800

