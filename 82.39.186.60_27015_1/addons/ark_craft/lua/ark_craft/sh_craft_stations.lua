-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_stations.lua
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

-- ============================================================================
--  ARK_CRAFT — LES TROIS POSTES DE TRAVAIL
--
--  Ce fichier dit ce qu'on POSE à chaque poste et comment ça s'apparie. Il ne
--  résout rien — c'est `sv_craft_resolve.lua` qui juge, et il lit ceci.
--
--  Il est partagé parce que l'écran a besoin des mêmes bornes que le serveur :
--  combien d'emplacements, quels réglages existent, quelles valeurs sont
--  acceptables. Une seule déclaration, donc aucun moyen que les deux divergent
--  — et surtout, aucun moyen que l'écran propose quelque chose que le serveur
--  refusera ensuite sans savoir dire pourquoi.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.POSTES = ARK_CRAFT.POSTES or {}

local P = ARK_CRAFT.POSTES

-- ── L'atelier ───────────────────────────────────────────────────────────────
--
--  Neuf cases, et la POSITION compte. Une recette dessinée en haut à gauche
--  n'est pas la même chose décalée d'une case — c'est plus dur que le jeu dont
--  ça s'inspire, qui recadre la forme, et c'est ce que demande la spec §8 :
--  « mauvaise case = échec de reconnaissance ».
--
--  L'amélioration n'a pas d'onglet : on pose l'équipement au CENTRE (case 5,
--  soit B2) et le bouton change de nom tout seul.
P.atelier = {
    nom          = "Atelier",
    pose         = "grille",
    cases        = 9,
    case_equip   = 5,
    appariement  = "position",
    reglages     = {},
    -- La case centrale est la seule qui accepte un équipement, et l'empilement
    -- n'existe qu'en amélioration : en fabrication, une unité par case.
    empile_si    = "amelioration",
}

-- ── La forge ────────────────────────────────────────────────────────────────
--
--  Des emplacements nommés, et deux réglages. `metal1` et `metal2` ne sont PAS
--  interchangeables : mettre le cuivre à la place de l'étain donne autre chose,
--  ou rien.
P.forge = {
    nom          = "Forge",
    pose         = "slots",
    slots        = { "metal1", "metal2", "combustible", "additif" },
    slot_equip   = "equipement",
    slot_bonus   = "bonus",          -- l'huile de forge, hors signature de recette
    appariement  = "position",
    -- L'ORDRE EST DÉCLARÉ, pas déduit. Les réglages voyagent sur le fil les uns
    -- après les autres : les parcourir avec `pairs` ferait écrire le client
    -- dans un ordre et lire le serveur dans un autre, au gré du hachage — un
    -- bug qui ne se voit pas en test et qui frappe au hasard en production.
    reglages_ordre = { "temperature", "travail" },
    reglages     = {
        temperature = { "Faible", "Moyenne", "Forte" },
        travail     = { "Fondre", "Lame", "Plaque", "Pièce" },
    },
    -- Ce qu'il faut au minimum pour que le bouton s'allume. Sans ça, un clic
    -- sur une paillasse vide compterait comme une tentative ratée.
    minimum      = { "metal1", "combustible" },
    bonus_res    = "huile_de_forge",
    bonus_points = 10,
}

-- ── L'alchimie ──────────────────────────────────────────────────────────────
--
--  Une base, un catalyseur, et trois ingrédients dont l'ORDRE EST LIBRE. C'est
--  la seule différence de fond avec la forge : on mélange, on n'assemble pas.
--  Deux fois la même herbe dans deux fioles, ça fait deux herbes.
P.alchimie = {
    nom          = "Alchimie",
    pose         = "slots",
    slots        = { "base", "catalyseur" },
    libres       = { "ing1", "ing2", "ing3" },
    appariement  = "melange",
    reglages_ordre = { "chauffe", "duree" },
    reglages     = {
        chauffe = { "Froide", "Douce", "Forte" },
        duree   = { "Courte", "Moyenne", "Longue" },
    },
    minimum      = { "base", "ing1" },   -- l'un OU l'autre suffit, cf. resolve
    minimum_ou   = true,
}

-- ── Les règles de réussite ──────────────────────────────────────────────────
--
--  Toutes les valeurs passent par le panneau d'équilibrage : la spec les veut
--  réglables (§12 « configurable »), et un taux de réussite qui oblige à
--  redémarrer le serveur ne se règle jamais.

ARK_CRAFT.REGLES = {
    -- LA FABRICATION NE RATE PLUS (30/09/2026, decision de Slayn : le systeme
    -- etait trop complique pour les joueurs). Elle ratait une fois sur cinq et
    -- perdait alors la moitie des ingredients — y compris les recettes de base
    -- qui declaraient `taux = 100`, que la regle ignorait. Une recette complete
    -- reussit toujours ; seule l'AMELIORATION garde un tirage (ci-dessous).

    -- Amélioration : les trois taux de la spec §9, par palier visé.
    amelioration    = { [2] = 80, [3] = 55, [4] = 35 },
    -- Ce qu'on perd en ratant une amélioration. L'équipement, lui, ne bouge
    -- jamais : c'est une règle non négociable de la spec.
    ame_perte       = { [2] = 25, [3] = 40, [4] = 60 },

    -- La maîtrise. La spec §13 dit « légèrement meilleures » : deux points de
    -- réussite tous les dix niveaux, cinq paliers au plus, soit dix points au
    -- bout du compte. Un artisan chevronné rate moins ses AMELIORATIONS (la
    -- fabrication, elle, ne rate plus).
    maitrise_pas    = 10,        -- niveaux par palier
    maitrise_max    = 5,         -- paliers
    maitrise_gain   = 2,         -- points de réussite par palier
    maitrise_perte  = 3,         -- points de perte en moins par palier

    -- L'expérience. Elle ne tombe que sur une réussite (spec §13).
    xp_fabrication  = 40,
    xp_amelioration = 60,
    -- La courbe : le prototype laissait le seuil à 500 pour toujours, soit
    -- douze fabrications par niveau, indéfiniment. Ici il monte.
    xp_base         = 400,
    xp_croissance   = 120,       -- ajouté au seuil à chaque niveau
    niveau_max      = 50,

    -- ── LES PALIERS DE NIVEAU ───────────────────────────────────────────────
    --
    --  Depuis le 16 septembre 2026, toutes les recettes se lisent dans le
    --  menu ; c'est le NIVEAU DU METIER qui ouvre leur fabrication. Le tirage
    --  « une chance d'apprendre une recette a la montee de niveau » n'existe
    --  plus : `decouverte_chance` reste declaree pour ne pas casser le panneau
    --  d'equilibrage, mais rien ne la lit sur le chemin du jeu.
    decouverte_chance = 15,

    --  Le niveau qu'il faut avoir pour fabriquer un palier. Le palier 1 n'en
    --  a pas : il est ouvert dès le premier niveau. T2 au niveau 5 (pas 10),
    --  T3 au 10, T4 au 20.
    --
    --  UNE RECETTE SANS PALIER COMPTE COMME PALIER 1. Les quarante-et-une
    --  recettes intermédiaires du livre (acier renforcé, fibre tressée…) n'en
    --  déclarent pas : ce sont les briques de base, elles doivent être
    --  accessibles tout de suite.
    decouverte_palier2 = 5,
    decouverte_palier3 = 10,
    decouverte_palier4 = 20,

    -- ── LA PRÉCISION DES INDICES ────────────────────────────────────────────
    --
    --  Un artisan débutant sent que « quelque chose ne va pas ». Un maître
    --  nomme l'ingrédient qui gêne. Ces trois seuils disent à partir de quand
    --  on passe d'un degré au suivant ; en dessous du premier, c'est le degré
    --  général.
    --
    --  Ils sont séparés des seuils de palier À DESSEIN : ouvrir un palier et
    --  gagner en clairvoyance sont deux progressions différentes, et les
    --  coller ferait qu'un seul curseur bouge les deux.
    indice_degre2 = 5,       -- distinguer mauvais ingrédient / mal placé
    indice_degre3 = 10,      -- nommer, et dire dans quel sens corriger
    indice_degre4 = 20,      -- révéler une case, un réglage, une quantité

    -- ── LE CARNET DE RECHERCHE ──────────────────────────────────────────────
    --
    --  Une piste avance quand on essaie des choses DIFFERENTES près d'elle.
    --  Répéter la même combinaison n'apprend rien à personne.
    carnet_seuil1 = 1,       -- première tentative proche : indice général
    carnet_seuil2 = 3,       -- la famille de l'erreur
    carnet_seuil3 = 5,       -- l'indice précis
    carnet_seuil4 = 8,       -- la révélation partielle

    --  CE QUI COMPTE COMME « PROCHE ». En dessous, la tentative n'ouvre aucune
    --  piste : sans ce plancher, poser trois brindilles au hasard créerait une
    --  piste vers la recette la moins éloignée, et le carnet se remplirait de
    --  fantômes.
    carnet_proximite = 50,   -- % d'ingrédients communs, au minimum

    --  LES BORNES. Aucune table de joueur ne doit pouvoir grossir sans fin :
    --  c'est le joueur lui-même qui l'alimente, une tentative à la fois.
    carnet_max_pistes      = 24,   -- pistes ouvertes par métier
    carnet_max_signatures  = 24,   -- tentatives retenues par piste
}

--- La valeur réglée, ou celle d'origine.
function ARK_CRAFT.Regle(cle, defaut)
    local v = ARK_E and ARK_E("craft_" .. cle .. "_lv1")
    v = tonumber(v)
    if v == nil then return defaut end
    return v
end

--- Combien de paliers de maîtrise à ce niveau de métier.
function ARK_CRAFT.Maitrise(niveau)
    local R = ARK_CRAFT.REGLES
    local pas = math.max(1, ARK_CRAFT.Regle("maitrise_pas", R.maitrise_pas))
    local maxi = ARK_CRAFT.Regle("maitrise_max", R.maitrise_max)
    return math.min(maxi, math.floor((tonumber(niveau) or 0) / pas))
end

--- Le seuil d'expérience d'un niveau donné.
function ARK_CRAFT.SeuilXP(niveau)
    local R = ARK_CRAFT.REGLES
    local base = ARK_CRAFT.Regle("xp_base", R.xp_base)
    local pente = ARK_CRAFT.Regle("xp_croissance", R.xp_croissance)
    return math.floor(base + pente * math.max(0, (tonumber(niveau) or 1) - 1))
end

--- Le palier d'une recette. Sans mention, c'est le premier.
---
--- Les quarante-et-une recettes intermédiaires du livre n'ont pas de `palier` :
--- le champ n'existe que sur les améliorations et sur les équipements T1. Les
--- traiter comme palier 1 est le seul choix qui les rende atteignables.
---
--- L'ALCHIMIE PORTE LES SIENS A COTE. Ses vingt-quatre recettes n'ont aucun
--- `palier` dans le livre ; `sv_craft_paliers.lua` les déclare sans toucher aux
--- combinaisons. Cette table est SERVEUR : sur le client, la fonction retombe
--- sur le premier palier, ce qui n'a aucune conséquence — le client ne décide
--- jamais de ce qui est fabricable.
function ARK_CRAFT.PalierRecette(recette)
    if not recette then return 1 end

    local dit = tonumber(recette.palier)
    if dit then return math.max(1, dit) end

    local table_alch = ARK_CRAFT.PALIERS_ALCHIMIE
    if table_alch and recette.id then
        local p = tonumber(table_alch[recette.id])
        if p then return math.max(1, p) end
    end

    return 1
end

--- Le niveau qu'il faut pour toucher à une recette. L'inverse de `PalierMax`.
---
--- C'est ce nombre qui s'affiche sur une recette connue mais verrouillée :
--- « Recette verrouillée — niveau 10 requis ». Il se lit dans les mêmes
--- réglages, donc les deux ne peuvent pas diverger.
function ARK_CRAFT.NiveauRequis(recette)
    local R = ARK_CRAFT.REGLES
    local p = ARK_CRAFT.PalierRecette(recette)

    -- IL REND TOUJOURS UN NOMBRE, MEME SI LES REGLES SONT INCOMPLETES.
    --
    --  `ARK_EQ` remplace les regles a chaud : une cle absente de la table
    --  poussee rendait `nil`, et `niveau < requis` levait « attempt to compare
    --  number with nil » — au milieu d'une fabrication, cote serveur. Le verrou
    --  de palier est sur le chemin critique : il ne peut pas dependre d'une
    --  table complete.
    --
    --  Les trois nombres de secours sont ceux de `REGLES` : si tout tombe, le
    --  verrou garde le comportement d'origine au lieu de s'ouvrir en grand.
    if p >= 4 then return tonumber(ARK_CRAFT.Regle("decouverte_palier4",
                                    R and R.decouverte_palier4)) or 20 end
    if p >= 3 then return tonumber(ARK_CRAFT.Regle("decouverte_palier3",
                                    R and R.decouverte_palier3)) or 10 end
    if p >= 2 then return tonumber(ARK_CRAFT.Regle("decouverte_palier2",
                                    R and R.decouverte_palier2)) or 5 end
    return 1
end

--- Le palier le plus haut qu'un artisan de ce niveau peut découvrir.
---
--- LES SEUILS SE LISENT DU HAUT VERS LE BAS. Écrits dans l'autre sens, un
--- niveau 20 sortirait au premier `if` et rendrait 2.
--- Le nom du métier d'un poste, tel que le joueur le lit.
ARK_CRAFT.NOM_METIER = { atelier = "Artisan", forge = "Forgeron", alchimie = "Alchimiste" }

--- Le texte du verrou de niveau, le MEME cote serveur (refus) et cote client
--- (bouton grise) : « Niveau 5 en Forgeron requis — votre niveau : 3 ».
function ARK_CRAFT.TexteVerrou(poste, requis, niveau)
    local metier = ARK_CRAFT.NOM_METIER[poste]
        or (ARK_CRAFT.POSTES[poste] and ARK_CRAFT.POSTES[poste].nom) or tostring(poste)
    return string.format("Niveau %d en %s requis — votre niveau : %d",
        tonumber(requis) or 1, metier, tonumber(niveau) or 1)
end

function ARK_CRAFT.PalierMax(niveau)
    local R = ARK_CRAFT.REGLES
    niveau = tonumber(niveau) or 1

    if niveau >= ARK_CRAFT.Regle("decouverte_palier4", R.decouverte_palier4) then return 4 end
    if niveau >= ARK_CRAFT.Regle("decouverte_palier3", R.decouverte_palier3) then return 3 end
    if niveau >= ARK_CRAFT.Regle("decouverte_palier2", R.decouverte_palier2) then return 2 end
    return 1
end

--- Les chances de réussite d'une recette, en pourcentage, pour un artisan de ce
--- niveau. Une FABRICATION reussit toujours : 100. Une amelioration rend une
--- valeur entre 1 et 100 (taux du palier + maitrise + huile).
function ARK_CRAFT.Chances(recette, niveau, bonus)
    -- (30/09/2026) PLUS AUCUN TIRAGE : les AMELIORATIONS ne ratent plus non plus
    -- (decision de Slayn). Les taux par palier restent declares au panel, sans effet.
    -- 19/12/2026 : l'ancien calcul, qui ne tournait plus, est dans l'historique git.
    return 100
end

--- Le DETAIL des chances, pour que l'écran puisse le montrer.
---
--- « Base : 55 % · Maîtrise : +4 · Huile : +10 · Total : 69 % »
---
--- LE BONUS DE MAITRISE NE DOIT PLUS ETRE SILENCIEUX. Il existe depuis le
--- début — deux points tous les dix niveaux — mais rien ne le disait au joueur :
--- il voyait un total et ne savait pas d'où il venait. Un bonus invisible n'en
--- est pas un, et un joueur qui ne comprend pas ses chances soupçonne le hasard.
---
--- Les trois parts se calculent ici, avec la MEME formule que `Chances` : deux
--- calculs séparés finiraient par ne plus dire la même chose, et c'est le total
--- affiché qui aurait tort.
---
--- @return table { base, maitrise, bonus, total }
function ARK_CRAFT.DetailChances(recette, niveau, bonus)
    -- une fabrication n'a pas de chances a detailler : elle reussit
    -- (30/09/2026) PLUS AUCUN TIRAGE : les AMELIORATIONS ne ratent plus non plus
    -- (decision de Slayn). Les taux par palier restent declares au panel, sans effet.
    -- 19/12/2026 : l'ancien calcul, qui ne tournait plus, est dans l'historique git.
    return { base = 100, maitrise = 0, bonus = 0, total = 100 }
end

--- La part du coût perdue quand ça rate, en pourcentage. Une fabrication ne
--- rate pas : 0.
function ARK_CRAFT.Perte(recette, niveau)
    -- (30/09/2026) Rien ne rate plus : rien n'est perdu.
    -- 19/12/2026 : l'ancien calcul, qui ne tournait plus, est dans l'historique git.
    return 0
end

