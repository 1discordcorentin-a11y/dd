-- oink.industries
-- lua source: addons/!_ark_fx/lua/autorun/sh_ark_screenfx.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--
-- LES EFFETS D'ECRAN — LE CATALOGUE.
--
-- Une technique ne regle pas douze nombres : elle nomme un effet. « souffle »,
-- « brulure », « genjutsu ». Le reglage vit ici, en un seul endroit, et il est
-- le meme pour tout le serveur — c'est ce qui fait qu'une explosion de Katon et
-- une explosion de Doton se ressemblent, au lieu d'etre deux bricolages.
--
-- CE FICHIER EST DE LA DONNEE PURE. Aucune logique, aucun hook. Il est partage
-- serveur/client parce que le serveur envoie un NUMERO d'effet, jamais son
-- reglage : la table ci-dessous est la seule chose qui les met d'accord.
--
-- ── COMMENT UN EFFET SE DEROULE DANS LE TEMPS ──────────────────────────────
--
--   montee (fadeIn)  ->  plateau (hold)  ->  descente (fadeOut)
--        0 -> 1              1                    1 -> 0
--
-- Ce chiffre unique — appelons-le le POIDS — vaut 0 quand l'effet n'est pas la
-- et 1 quand il est a fond. Toutes les couches d'un effet le suivent ensemble :
-- la teinte, le flou, la secousse montent et redescendent d'un seul geste.
--
-- Un effet qui n'a plus de poids se retire tout seul, sans que personne ait a
-- envoyer un ordre d'arret. C'est ce qui le rend increvable : un message perdu
-- ne peut pas laisser un joueur teinte en rouge pour le reste de sa session.
--
-- La COURBE dit la maniere de monter :
--   LINEAIRE  la progression brute. Franche, mecanique. Pour ce qui clignote.
--   DOUX      accelere puis freine. C'est le defaut, et ce qu'on veut presque
--             toujours : l'oeil ne voit ni le depart ni l'arrivee.
--   COUP      tout de suite au maximum, puis relache. Pour ce qui FRAPPE : un
--             impact doit avoir deja eu lieu quand on le remarque.

ARK_FX = ARK_FX or {}

ARK_FX.LINEAIRE = 1
ARK_FX.DOUX     = 2
ARK_FX.COUP     = 3

-- ── LE CATALOGUE ───────────────────────────────────────────────────────────
--
-- Chaque entree peut porter les couches suivantes. Toutes sont facultatives :
-- ce qu'on n'ecrit pas ne coute rien et ne se dessine pas.
--
--   fadeIn / hold / fadeOut  secondes. La duree totale en est la somme.
--   courbe                   ARK_FX.LINEAIRE | .DOUX | .COUP
--
--   couleur = {}   cibles de correction colorimetrique, atteintes au poids 1.
--                  Neutre : brightness 0, contrast 1, colour 1 (saturation),
--                  add* 0. On ne cite QUE ce qu'on deplace.
--   flou    = n    adoucissement plein ecran, 0 a 1. Le seul flou qui ne coute
--                  aucune cible de rendu — a preferer partout ou il suffit.
--   trainee = n    remanence facon vitesse, 0 a 1. Cher : garde une image d'une
--                  frame a l'autre, et cette image survit a l'arret de l'effet.
--   halo    = n    diffusion des zones claires, 0 a 1. LE POSTE LE PLUS CHER du
--                  lot : chaque cran est une passe de flou plein ecran. Plafonne
--                  volontairement a trois passes dans le moteur.
--   traits  = n    rehaussement des aretes, 0 a 1. Rend le monde dessine.
--   voile   = { r, g, b, a }  aplat de couleur par-dessus tout, alpha 0-255.
--                  C'est le fondu au noir, au blanc, au rouge.
--   surcouche = { "chemin/materiau", refraction }
--                  un materiau plaque sur toute l'image, qui peut la DEFORMER.
--                  La seule couche qui apporte une matiere plutot qu'un
--                  reglage : de l'eau, du verre, du grain. La refraction va de
--                  0 (simple calque) a ~0.1 (l'image ondule franchement).
--                  Un chemin qui n'existe pas donnerait un damier rose plein
--                  ecran : le moteur verifie et refuse plutot que d'afficher ca.
--
--   secousse = { amplitude, frequence }
--                  amplitude en DEGRES de tangage. 1 se sent, 4 bouscule,
--                  8 est une catastrophe. La frequence est le nombre
--                  d'oscillations par seconde.
--                  Le ROULIS n'est jamais touche : c'est lui qui donne la
--                  nausee, et aucun jeu qui se respecte n'y touche.
--   recul    = n   champ de vision ajoute, en degres. Positif = le monde
--                  s'ecarte (souffle), negatif = il se resserre (concentration).

ARK_FX.Presets = {

    -- ── LES COUPS ──────────────────────────────────────────────────────────

    -- Le coup qui compte. Volontairement tres court : sa force vient de sa
    -- brievete, pas de son amplitude. Si on le sent durer, il est rate.
    ["impact"] = {
        fadeIn = 0.02, hold = 0.04, fadeOut = 0.16, courbe = ARK_FX.COUP,
        couleur  = { contrast = 1.30, colour = 0.80, brightness = 0.02 },
        secousse = { amplitude = 2.2, frequence = 22 },
    },

    -- Le coup lourd : meme grammaire, une descente plus longue, et une trainee
    -- qui fait s'attarder l'image derriere le geste.
    ["impact_lourd"] = {
        fadeIn = 0.02, hold = 0.07, fadeOut = 0.30, courbe = ARK_FX.COUP,
        couleur  = { contrast = 1.45, colour = 0.65, brightness = 0.04 },
        trainee  = 0.35,
        secousse = { amplitude = 4.0, frequence = 18 },
        recul    = 3,
    },

    -- L'explosion. Le blanc monte avant la secousse : on est ebloui, puis
    -- bouscule. L'inverse ne se lit pas.
    ["souffle"] = {
        fadeIn = 0.05, hold = 0.10, fadeOut = 0.55, courbe = ARK_FX.COUP,
        couleur  = { brightness = 0.12, contrast = 1.20, colour = 0.55 },
        trainee  = 0.45,
        halo     = 0.5,
        secousse = { amplitude = 6.0, frequence = 14 },
        recul    = 6,
    },

    -- L'envol de la nuee papillon : l'image s'ouvre, comme une rafale douce.
    ["nuee_envol"] = {
        fadeIn = 0.14, hold = 0.12, fadeOut = 0.95, courbe = ARK_FX.DOUX,
        -- ni halo ni couleur : le ciel et l'herbe viraient au fluo (vu au banc le 25/12)
        secousse = { amplitude = 0.7, frequence = 9 },
        recul    = 7,
    },

    -- ── LE RESSENTI DU COMBAT ──────────────────────────────────────────────
    --
    -- Joues par le client lui-meme (ark_core/combat/cl_ressenti.lua) sur les
    -- coups recus et portes. Ils reviennent des dizaines de fois par combat :
    -- tout est bref et retenu, un reglage qu'on remarque finit par lasser.

    -- Coup recu : l'image se serre et rougit un instant, une secousse courte.
    ["coup_recu"] = {
        fadeIn = 0.02, hold = 0.03, fadeOut = 0.20, courbe = ARK_FX.COUP,
        couleur  = { contrast = 1.12, colour = 0.82, addr = 0.03 },
        secousse = { amplitude = 1.3, frequence = 24 },
    },

    -- Gros coup recu (au moins 8 % des PV d'un coup) : plus rouge, plus long,
    -- l'image se brouille et le champ s'ecarte sous le choc.
    ["coup_recu_lourd"] = {
        fadeIn = 0.02, hold = 0.06, fadeOut = 0.38, courbe = ARK_FX.COUP,
        couleur  = { contrast = 1.25, colour = 0.62, addr = 0.06, brightness = -0.02 },
        flou     = 0.18,
        secousse = { amplitude = 3.0, frequence = 18 },
        recul    = 2.5,
    },

    -- Coup porte : a peine un claquement de contraste, sans secousse. C'est le
    -- reticule qui confirme ; l'ecran ne tremble pas a chaque frappe donnee.
    ["touche"] = {
        fadeIn = 0.01, hold = 0.02, fadeOut = 0.10, courbe = ARK_FX.COUP,
        couleur = { contrast = 1.07, colour = 1.06 },
    },

    -- Critique porte : le champ se resserre d'un coup, comme un zoom de frappe.
    ["touche_critique"] = {
        fadeIn = 0.01, hold = 0.04, fadeOut = 0.22, courbe = ARK_FX.COUP,
        couleur  = { contrast = 1.16, colour = 1.10, brightness = 0.025 },
        secousse = { amplitude = 0.6, frequence = 30 },
        recul    = -2,
    },

    -- Coup de grace : le monde se vide de sa couleur une demi-seconde, le
    -- champ se resserre sur la victoire, puis tout revient.
    ["coup_de_grace"] = {
        fadeIn = 0.02, hold = 0.12, fadeOut = 0.55, courbe = ARK_FX.COUP,
        couleur  = { colour = 0.35, contrast = 1.22, brightness = 0.02 },
        secousse = { amplitude = 1.0, frequence = 20 },
        recul    = -4,
    },

    -- PV bas : la couleur s'en va doucement et reste partie tant qu'on est en
    -- danger. Pose avec une longue duree, coupe quand les PV remontent.
    ["blessure_grave"] = {
        fadeIn = 1.20, hold = 0, fadeOut = 0.90, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.55, contrast = 1.06, addr = 0.02, brightness = -0.02 },
    },

    -- ── LES ETATS ──────────────────────────────────────────────────────────

    -- Brulure. Le rouge se pose sur les hautes lumieres et la saturation monte :
    -- ca chauffe, ca ne saigne pas.
    ["brulure"] = {
        fadeIn = 0.40, hold = 0.60, fadeOut = 0.90, courbe = ARK_FX.DOUX,
        couleur = { addr = 0.09, addg = 0.015, contrast = 1.10, colour = 1.20 },
    },

    -- Electrocution. Bleu franc, contraste dur, saturation ecrasee, et une
    -- secousse rapide et serree : le corps se raidit, il ne tangue pas.
    ["electrocution"] = {
        fadeIn = 0.05, hold = 0.20, fadeOut = 0.35, courbe = ARK_FX.LINEAIRE,
        couleur  = { addb = 0.10, addg = 0.05, brightness = 0.05, contrast = 1.30, colour = 0.75 },
        secousse = { amplitude = 1.2, frequence = 40 },
    },

    -- Poison. Vert malade, image molle, tout ralentit.
    ["poison"] = {
        fadeIn = 1.20, hold = 2.00, fadeOut = 1.80, courbe = ARK_FX.DOUX,
        couleur = { addg = 0.07, addr = -0.02, colour = 0.55, contrast = 0.92 },
        flou    = 0.45,
    },

    -- Sous l'eau. Bleu, desature, adouci. Pas de secousse : l'eau porte.
    ["sous_l_eau"] = {
        fadeIn = 0.60, hold = 0, fadeOut = 0.80, courbe = ARK_FX.DOUX,
        couleur = { addb = 0.06, colour = 0.70, contrast = 0.90, brightness = -0.02 },
        flou    = 0.35,
    },

    -- Agonie. Le monde perd sa couleur AVANT de perdre sa lumiere — c'est
    -- l'ordre qui compte, l'inverse fait juste « ecran qui s'eteint ».
    ["agonie"] = {
        fadeIn = 1.50, hold = 0, fadeOut = 1.20, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.10, contrast = 1.15, brightness = -0.06, addr = 0.03 },
        flou    = 0.30,
    },

    -- ── L'ESPRIT ───────────────────────────────────────────────────────────

    -- Genjutsu. Le monde se vide de sa couleur et se met a se dessiner : les
    -- aretes ressortent, comme une illustration. C'est le seul preset ou les
    -- traits sont assumes — ailleurs ils font « filtre ».
    ["genjutsu"] = {
        fadeIn = 0.80, hold = 0, fadeOut = 1.00, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.20, contrast = 1.20, addr = 0.04, addb = 0.02 },
        traits  = 0.55,
        recul   = -5,
    },

    -- La concentration : le champ se resserre, le contraste monte d'un rien.
    -- Presque rien, et c'est le but : ca doit se sentir sans se voir.
    ["concentration"] = {
        fadeIn = 0.50, hold = 0, fadeOut = 0.60, courbe = ARK_FX.DOUX,
        couleur = { contrast = 1.08, colour = 1.12 },
        recul   = -8,
    },

    -- La charge de chakra : ca monte lentement, ca vibre de plus en plus.
    ["charge"] = {
        fadeIn = 1.00, hold = 0, fadeOut = 0.45, courbe = ARK_FX.DOUX,
        couleur  = { contrast = 1.10, colour = 1.15, brightness = 0.02 },
        halo     = 0.25,
        secousse = { amplitude = 0.5, frequence = 30 },
    },

    -- ── LES FONDUS ─────────────────────────────────────────────────────────

    ["fondu_noir"] = {
        fadeIn = 0.35, hold = 0, fadeOut = 0.55, courbe = ARK_FX.DOUX,
        voile = { 0, 0, 0, 255 },
    },
    ["fondu_blanc"] = {
        fadeIn = 0.08, hold = 0, fadeOut = 0.70, courbe = ARK_FX.COUP,
        voile = { 255, 255, 255, 230 },
    },
    ["fondu_sang"] = {
        fadeIn = 0.10, hold = 0.05, fadeOut = 0.80, courbe = ARK_FX.COUP,
        voile = { 120, 0, 0, 150 },
    },

    -- Le soin. Presque invisible, et il doit le rester : un soin qui teinte
    -- l'ecran en vert fluo, on le remarque une fois et on le deteste ensuite.
    ["soin"] = {
        fadeIn = 0.25, hold = 0.10, fadeOut = 0.70, courbe = ARK_FX.DOUX,
        couleur = { addg = 0.035, brightness = 0.025, colour = 1.10 },
    },

    -- ── LA MATIERE ─────────────────────────────────────────────────────────
    --
    -- Les couches qui ne corrigent pas l'image mais la TRANSFORMENT : le trait,
    -- la diffusion, la remanence, la refraction. Ce sont les plus spectaculaires
    -- et les plus faciles a rater — un trait trop marque et le jeu ressemble a
    -- un filtre de telephone. Elles sont ici a des valeurs qui se voient
    -- franchement : c'est fait pour etre regarde, puis baisse.

    -- Le monde devient un dessin. Le trait a fond, la couleur presque absente :
    -- il ne reste que la ligne. C'est l'effet le plus radical du catalogue.
    ["encre"] = {
        fadeIn = 0.45, hold = 0, fadeOut = 0.80, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.10, contrast = 1.40, brightness = 0.02 },
        traits  = 0.90,
    },

    -- La perception aiguisee : on ne voit plus les couleurs, on voit les
    -- CONTOURS. Pour tout ce qui detecte — pupilles, sens, reperage.
    ["perception"] = {
        fadeIn = 0.35, hold = 0, fadeOut = 0.50, courbe = ARK_FX.DOUX,
        couleur = { addb = 0.07, colour = 0.30, contrast = 1.18 },
        traits  = 0.60,
        recul   = -4,
    },

    -- Le souvenir : sepia, trait leger, image molle. Pour les retours en
    -- arriere et les cinematiques.
    ["souvenir"] = {
        fadeIn = 1.00, hold = 0, fadeOut = 1.20, courbe = ARK_FX.DOUX,
        couleur = { addr = 0.07, addg = 0.035, colour = 0.22, contrast = 1.06 },
        traits  = 0.32,
        flou    = 0.22,
    },

    -- L'eblouissement. Le halo a fond, tres court : on ne voit plus rien
    -- pendant un tiers de seconde, et ca revient.
    ["eblouissement"] = {
        fadeIn = 0.03, hold = 0.07, fadeOut = 0.55, courbe = ARK_FX.COUP,
        couleur = { brightness = 0.30, contrast = 0.85, colour = 0.30 },
        halo    = 1.0,
    },

    -- La surchauffe : le rouge deborde des sources lumineuses et l'air vibre.
    ["surchauffe"] = {
        fadeIn = 0.60, hold = 0.80, fadeOut = 1.00, courbe = ARK_FX.DOUX,
        couleur  = { addr = 0.13, brightness = 0.06, contrast = 1.15, colour = 1.15 },
        halo     = 0.85,
        secousse = { amplitude = 0.7, frequence = 26 },
    },

    -- La vitesse pure. La remanence a fond, le champ qui s'ouvre : pour les
    -- dashes et les deplacements instantanes.
    ["vitesse"] = {
        fadeIn = 0.04, hold = 0.10, fadeOut = 0.38, courbe = ARK_FX.COUP,
        couleur = { colour = 1.12, contrast = 1.06 },
        trainee = 0.85,
        flou    = 0.20,
        recul   = 9,
    },

    -- Le vertige : l'image traine, se brouille et se vide de sa couleur, avec
    -- une oscillation lente. C'est le seul effet volontairement desagreable.
    ["vertige"] = {
        fadeIn = 0.90, hold = 1.20, fadeOut = 1.50, courbe = ARK_FX.DOUX,
        couleur  = { colour = 0.45, contrast = 0.90, brightness = -0.03 },
        trainee  = 0.70,
        flou     = 0.55,
        secousse = { amplitude = 1.6, frequence = 3 },
    },

    -- La maladie (ark_maladie) : retenu, ponctuel, jamais permanent. Le voile du
    -- gaz est le seul a durer, et seulement tant qu'on reste dans la zone.
    ["maladie_gaz"] = {
        fadeIn = 2.0, hold = 2.0, fadeOut = 2.0, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.85, addg = 0.015, addb = 0.02 },
    },
    ["maladie_flou"] = {
        fadeIn = 0.8, hold = 1.0, fadeOut = 1.2, courbe = ARK_FX.DOUX,
        flou = 0.35,
    },
    ["maladie_secousse"] = {
        fadeIn = 0.05, hold = 0.25, fadeOut = 0.35, courbe = ARK_FX.COUP,
        secousse = { amplitude = 0.8, frequence = 9 },
    },
    ["maladie_nausee"] = {
        fadeIn = 0.8, hold = 1.0, fadeOut = 1.4, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.75, contrast = 0.95 },
        flou = 0.3,
        secousse = { amplitude = 0.7, frequence = 2.5 },
    },

    -- L'inhibiteur de chakra (ark_medical, cl_medical_inhibiteur). La PRISE :
    -- le liquide passe, la vue se voile de violet et se brouille un instant.
    ["inhibition_prise"] = {
        fadeIn = 1.20, hold = 1.00, fadeOut = 2.50, courbe = ARK_FX.DOUX,
        couleur  = { colour = 0.40, contrast = 0.90, brightness = -0.04, addr = 0.020, addb = 0.035 },
        flou     = 0.50,
        secousse = { amplitude = 0.9, frequence = 1.6 },
        recul    = -4,
    },
    -- L'ETAT : un monde terne et froid, a peine adouci, tant que le chakra est
    -- fige. La descente est LONGUE : c'est elle qui fait la dissipation.
    ["inhibition"] = {
        fadeIn = 4.00, hold = 0, fadeOut = 30.0, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.62, contrast = 0.94, addr = 0.008, addb = 0.018 },
        flou    = 0.10,
    },
    -- Le coup de fatigue qui revient de loin en loin : la tete tourne, l'image
    -- se brouille, sans la trainee (chere) du vertige de combat.
    ["inhibition_vertige"] = {
        fadeIn = 0.90, hold = 0.60, fadeOut = 1.60, courbe = ARK_FX.DOUX,
        couleur  = { colour = 0.55, brightness = -0.03 },
        flou     = 0.38,
        secousse = { amplitude = 0.8, frequence = 1.4 },
    },
    -- Le neutralisant : une bouffee chaude, le chakra se remet a circuler.
    ["chakra_retour"] = {
        fadeIn = 0.35, hold = 0.20, fadeOut = 1.80, courbe = ARK_FX.DOUX,
        couleur = { colour = 1.18, brightness = 0.035, addr = 0.012, addg = 0.018 },
        recul   = 3,
    },

    -- Le mirage : l'image elle-meme ondule. La seule surcouche du catalogue —
    -- le materiau vient du jeu de base, il est donc toujours la.
    ["mirage"] = {
        fadeIn = 0.70, hold = 0, fadeOut = 0.90, courbe = ARK_FX.DOUX,
        couleur   = { addb = 0.035, colour = 0.85, contrast = 1.05 },
        surcouche = { "effects/water_warp01", 0.05 },
    },

    -- Le monde interieur (salle du demon) : une lumiere sourde, un peu
    -- olive, comme devant la cage de Kurama. Tenu tant qu'on est dans la
    -- salle (ark_core/autorun/sh_ark_monde_interieur.lua), coupe a la sortie.
    ["monde_interieur"] = {
        fadeIn = 1.60, hold = 0, fadeOut = 1.20, courbe = ARK_FX.DOUX,
        couleur = { colour = 0.78, contrast = 1.07, brightness = -0.025, addr = 0.012, addg = 0.010 },
    },
}

-- ── LA TABLE D'ACCORD SERVEUR / CLIENT ─────────────────────────────────────
--
-- Le reseau ne transporte pas un nom, il transporte un NUMERO. Les deux cotes
-- doivent numeroter dans le meme ordre, et cet ordre ne peut pas dependre de
-- l'ordre de parcours d'une table Lua, qui n'est pas garanti. On trie.
ARK_FX.ParNumero = {}
ARK_FX.ParNom    = {}

do
    local noms = {}
    for nom in pairs(ARK_FX.Presets) do noms[#noms + 1] = nom end
    table.sort(noms)
    for i = 1, #noms do
        ARK_FX.ParNumero[i]    = noms[i]
        ARK_FX.ParNom[noms[i]] = i
    end
end

-- Assez de bits pour le catalogue, avec de la marge pour grandir.
ARK_FX.BITS_PRESET = 8

-- Duree totale d'un preset, en secondes.
function ARK_FX.Duree(nom)
    local p = ARK_FX.Presets[nom]
    if not p then return 0 end
    return (p.fadeIn or 0) + (p.hold or 0) + (p.fadeOut or 0)
end

