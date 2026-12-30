-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/sh_config.lua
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

-- LE JEU DU SOIR À CARTES (17/12/2026, demande de Slayn) : deux villages, de l'XP au combat, une carte à
-- choisir à chaque niveau, un retour immédiat au combat. Hors RP : rien n'est gagné ni perdu sur le personnage.
--
-- LE NOM DU JEU EST ICI ET NULLE PART AILLEURS. Les fichiers et les clés disent « battle » : ils ne changent pas.
-- 18/12/2026 : « L'Escarmouche », nom choisi par Slayn. Les cinq nations la tiennent au pays neutre pour régler
-- leurs rivalités sans guerre ; personne n'y meurt.

ARK_BATTLE = ARK_BATTLE or {}
local BN = ARK_BATTLE

BN.NOM      = "L'Escarmouche"
BN.COMMANDE = "/escarmouche"
BN.ALIAS    = { ["/escarmouche"] = true, ["/battle"] = true }    -- l'ancien mot marche encore
BN.ARTICLE  = "3857708681"           -- article Workshop public des images et des sons (17/12/2026)

BN.VILLAGES   = { "Konoha", "Kiri" }
BN.VILLAGE_ID = { Konoha = 1, Kiri = 2 }

-- fermé, attente des joueurs (introduction), combat, écran de fin
BN.PHASE = { FERME = 0, ATTENTE = 1, COMBAT = 2, BILAN = 3 }

BN.NET = {
    ACTION  = "ARK_Battle_Action",    -- joueur -> serveur : le seul message de jeu
    ETAT    = "ARK_Battle_Etat",      -- phase, temps, camps
    SCORE   = "ARK_Battle_Score",
    MOI     = "ARK_Battle_Moi",       -- mon niveau, mon XP, mes offres en attente
    OFFRE   = "ARK_Battle_Offre",     -- les trois cartes proposées
    CARTES  = "ARK_Battle_Cartes",    -- mes cartes
    EVT     = "ARK_Battle_Evt",       -- légendaire, série, élimination me concernant
    TABLEAU = "ARK_Battle_Tableau",
    FIN     = "ARK_Battle_Fin",
    POINTS  = "ARK_Battle_Points",    -- points et zones, au seul porteur de l'outil
}

-- ce que le joueur peut demander : une action, au plus un numéro d'offre et 1, 2 ou 3
BN.ACT = { REJOINDRE = 1, QUITTER = 2, CHOISIR = 3, RELANCER = 4, TOUCHE = 5, TABLEAU = 6, INTRO_VUE = 7, PRET = 8 }

BN.EVT = { LEGENDAIRE = 1, SERIE = 2, SERIE_FINIE = 3, ELIMINE = 4, ELIMINATION = 5, AIDE = 6, HORS_ZONE = 7, EVENEMENT = 8,
    TETE = 9, REVELE = 10, REFUS = 11, PRISE = 12, SON = 13, ANNONCE = 14 }

-- raretés : 1 commune, 2 rare, 3 épique, 4 légendaire, 5 interdite
BN.RARETES = { "commune", "rare", "épique", "légendaire", "interdite" }

-- { défaut, libellé au panel, min, max, pas } : même forme que le convoi
BN.REGLAGES = {
    battle_actif            = { 0,    "Escarmouche : jeu ouvert (0 = éteint, plus rien ne se lance)", 0, 1, 1 },
    battle_auto             = { 0,    "Escarmouche : départ automatique le dimanche 21 h 30", 0, 1, 1 },
    battle_pays_entier      = { 1,    "Escarmouche : tout le pays neutre est l'arène (y entrer = jouer, en sortir = quitter)", 0, 1, 1 },
    battle_attente          = { 15,   "Escarmouche : attente avant le départ (s)", 5, 300, 5 },
    battle_duree            = { 3600, "Escarmouche : durée au plus (s)", 300, 7200, 60 },
    battle_joueurs_min      = { 6,    "Escarmouche : inscrits au moins pour partir", 2, 40, 1 },
    -- 18/12/2026, Slayn : « Il faudrait que ça dure quand même 1 heure. Environ. » Partie équilibrée à 40 contre 40 et
    -- 20 à 27 retours au point par joueur et par heure (simulation, rythme vif) : 800 en 45 à 60 min ; plus lent, l'heure
    -- finit la partie. Un camp écrasé fait finir plus tôt.
    battle_objectif_joueur  = { 25,   "Escarmouche : éliminations à faire par joueur du plus grand camp", 2, 40, 1 },
    battle_objectif_min     = { 100,  "Escarmouche : objectif au moins", 5, 400, 5 },
    battle_objectif_max     = { 1000, "Escarmouche : objectif au plus", 20, 1000, 10 },
    -- 18/12/2026 : à 40 contre 40, sans rattrapage, un camp en sous-nombre au combat retombe un par un et la partie finit
    -- à 480 contre 45 en 20 min (simulation duree.py). Le joueur entouré de plus d'ennemis que d'alliés frappe plus fort
    -- et encaisse mieux, plein effet à deux contre un, sous les plafonds de toujours.
    battle_sursaut          = { 35,   "Escarmouche : en sous-nombre, bonus de dégâts et de résistance au plus (%)", 0, 45, 1 },
    battle_sursaut_rayon    = { 1500, "Escarmouche : rayon où l'on compte alliés et ennemis (u)", 300, 4000, 50 },
    battle_objectif_fige    = { 1200, "Escarmouche : l'objectif ne bouge plus après (s)", 60, 3600, 60 },
    battle_retour           = { 0.6,  "Escarmouche : temps avant le retour au combat (s)", 0, 5, 0.1 },
    battle_protection       = { 3,    "Escarmouche : protection au retour (s), coupée dès qu'on attaque", 0, 10, 0.5 },
    battle_pv_egal          = { 5000, "Escarmouche : vie ressentie égale pour tous les grades (0 = vie du grade)", 0, 20000, 250 },
    battle_retour_sur       = { 1500, "Escarmouche : point de retour sûr s'il n'a aucun ennemi à moins de (u)", 0, 6000, 100 },
    battle_rayon_retour     = { 300,  "Escarmouche : rayon protégé autour d'un point de retour (unités)", 0, 1000, 25 },
    battle_hors_zone        = { 5,    "Escarmouche : temps laissé hors de la zone (s)", 2, 20, 1 },
    battle_xp_aide          = { 40,   "Escarmouche : une aide vaut ce % d'une élimination", 0, 100, 5 },
    battle_xp_aide_delai    = { 10,   "Escarmouche : délai d'une aide (s)", 2, 30, 1 },
    battle_xp_soin_pv       = { 40,   "Escarmouche : PV soignés pour 1 XP", 5, 1000, 5 },
    battle_xp_soin_max      = { 40,   "Escarmouche : XP de soin au plus, par allié et par 30 s", 0, 500, 5 },
    -- 18/12/2026, Slayn : « au début, il faut qu'on gagne un peu plus d'XP… il faut qu'on gagne l'XP par rapport à ceux
    -- qu'on tue […] Tout ça doit être configurable depuis le panel équilibrage. »
    battle_xp_debut         = { 1.75, "Escarmouche : XP multipliée en début de partie", 1, 3, 0.05 },
    battle_xp_debut_niveau  = { 5,    "Escarmouche : niveau où le bonus de début commence à baisser (×1 au double)", 1, 30, 1 },
    -- 18/12/2026, Slayn : « quand tu fais un kill en genin… tu t'es donné pour le faire […] Il faut adapter… Selon comment
    -- c'est dur à tuer la personne. » Une élimination vaut une part du niveau en cours du tueur, selon l'écart de grade RP
    -- (grade de la victime moins le sien).
    battle_xp_ecart_grade_m2 = { 12,  "Escarmouche : élimination, victime 2 grades plus bas ou plus (% du niveau)", 0, 300, 1 },
    battle_xp_ecart_grade_m1 = { 25,  "Escarmouche : élimination, victime 1 grade plus bas (% du niveau)", 0, 300, 1 },
    battle_xp_ecart_grade_0  = { 40,  "Escarmouche : élimination, victime du même grade (% du niveau)", 0, 300, 1 },
    battle_xp_ecart_grade_p1 = { 70,  "Escarmouche : élimination, victime 1 grade plus haut (% du niveau)", 0, 300, 1 },
    battle_xp_ecart_grade_p2 = { 110, "Escarmouche : élimination, victime 2 grades plus haut (% du niveau)", 0, 300, 1 },
    battle_xp_ecart_grade_p3 = { 160, "Escarmouche : élimination, victime 3 grades plus haut (% du niveau)", 0, 400, 1 },
    battle_xp_ecart_grade_p4 = { 220, "Escarmouche : élimination, victime 4 grades plus haut ou plus (% du niveau)", 0, 500, 1 },
    battle_xp_ecart         = { 10,   "Escarmouche : XP en plus par niveau d'écart, victime plus haute (%)", 0, 50, 1 },
    battle_xp_ecart_max     = { 100,  "Escarmouche : XP en plus par niveau d'écart, victime plus haute, au plus (%)", 0, 300, 5 },
    battle_xp_victime_max   = { 3,    "Escarmouche : une élimination vaut au plus ce nombre de niveaux", 0.5, 5, 0.05 },
    battle_xp_serie         = { 20,   "Escarmouche : XP par élimination d'une série arrêtée", 0, 200, 5 },
    battle_xp_serie_max     = { 100,  "Escarmouche : série arrêtée, XP au plus", 0, 500, 5 },
    battle_xp_presence      = { 10,   "Escarmouche : XP par minute à se battre", 0, 200, 1 },
    -- Slayn, 18/12 : « ils se battent, mais ils font pas de kill final, donc […] ils prennent pas d'XP »
    battle_xp_degats        = { 25,   "Escarmouche : XP pour 1 000 dégâts sur un ennemi (comptés à vie égale)", 0, 500, 1 },
    battle_xp_degats_max    = { 120,  "Escarmouche : XP de dégâts au plus par minute", 0, 1000, 5 },
    battle_treve_avant      = { 10,   "Escarmouche : trêve annoncée avant la fin (s)", 0, 60, 1 },
    battle_treve            = { 60,   "Escarmouche : trêve entre les deux camps après la fin (s)", 0, 300, 5 },
    battle_calme_fin        = { 20,   "Escarmouche : mode combat fermé aux participants après la fin (s)", 0, 120, 5 },
    battle_xp_retard        = { 1.5,  "Escarmouche : XP multipliée 3 niveaux sous la médiane", 1, 3, 0.05 },
    battle_xp_petit_camp    = { 1.5,  "Escarmouche : XP multipliée au plus pour le camp le moins nombreux", 1, 3, 0.05 },
    -- une heure au lieu de 25 min : 2,4 fois plus d'XP par niveau, pour finir aux mêmes niveaux (15 au milieu, 25 en tête)
    battle_niveau_base      = { 200,  "Escarmouche : XP du premier niveau", 10, 1000, 5 },
    battle_niveau_pas       = { 30,   "Escarmouche : XP de plus à chaque niveau", 0, 200, 1 },
    battle_offre_delai      = { 20,   "Escarmouche : temps pour choisir une carte (s)", 5, 60, 1 },
    battle_offre_legendaires= { 2,    "Escarmouche : cartes légendaires au plus par joueur", 0, 10, 1 },
    battle_plafond_degats   = { 60,   "Escarmouche : dégâts donnés en plus, au plus (%)", 0, 200, 5 },
    battle_plafond_pacte    = { 100,  "Escarmouche : la même chose avec la carte Cœur de verre (%)", 0, 300, 5 },
    battle_plafond_resist   = { 45,   "Escarmouche : dégâts subis en moins, au plus (%)", 0, 80, 5 },
    battle_plafond_duel     = { 2.2,  "Escarmouche : force totale face à un joueur sans carte, au plus", 1, 5, 0.1 },
    battle_plafond_vitesse  = { 35,   "Escarmouche : vitesse en plus, au plus (%)", 0, 100, 5 },
    battle_plafond_recharge = { 40,   "Escarmouche : recharge plus courte, au plus (%)", 0, 60, 5 },
    battle_plafond_cout     = { 50,   "Escarmouche : chakra économisé, au plus (%)", 0, 90, 5 },
    battle_plafond_vol      = { 15,   "Escarmouche : vol de vie, au plus (%)", 0, 50, 1 },
    battle_plafond_regen    = { 2,    "Escarmouche : vie rendue par seconde, au plus (%)", 0, 10, 0.1 },
    battle_coup_unique      = { 60,   "Escarmouche : au-dessus de cette vie (%), jamais éliminé d'un seul coup", 0, 100, 5 },
    -- les récompenses : des équipements de l'artisanat et des ressources (matériaux, alliages), jamais d'épique
    battle_prix_equip_premier = { 1,  "Escarmouche : équipements au premier de chaque camp", 0, 5, 1 },
    battle_prix_equip_podium  = { 0,  "Escarmouche : équipements aux deuxième et troisième", 0, 5, 1 },
    battle_prix_palier_max    = { 2,  "Escarmouche : palier des équipements, au plus (1 à 4)", 1, 4, 1 },
    battle_prix_res_premier   = { 3,  "Escarmouche : ressources différentes au premier de chaque camp", 0, 10, 1 },
    battle_prix_res_podium    = { 2,  "Escarmouche : ressources différentes aux deuxième et troisième", 0, 10, 1 },
    battle_prix_res_tous      = { 1,  "Escarmouche : ressources différentes à ceux qui ont vraiment joué", 0, 10, 1 },
    battle_prix_qte_min       = { 2,  "Escarmouche : quantité d'une ressource, au moins", 1, 50, 1 },
    battle_prix_qte_max       = { 4,  "Escarmouche : quantité d'une ressource, au plus", 1, 50, 1 },
    battle_prix_rare          = { 15, "Escarmouche : chance qu'une ressource soit rare (%)", 0, 100, 5 },
    battle_minutes_min      = { 8,    "Escarmouche : minutes de jeu pour être récompensé", 1, 60, 1 },

    -- Les paliers de cartes (Slayn, 18/12) : niveaux 1 à 4 surtout communes et rares, 5 à 9 les épiques, 10 à 14 les
    -- légendaires, 15 et plus les interdites. Le poids d'une rareté dans l'offre, palier par palier.
    battle_palier2 = { 5,  "Escarmouche : niveau du palier 2 (épiques)", 2, 30, 1 },
    battle_palier3 = { 10, "Escarmouche : niveau du palier 3 (légendaires)", 3, 40, 1 },
    battle_palier4 = { 15, "Escarmouche : niveau du palier 4 (interdites)", 4, 50, 1 },
    battle_palier1_c = { 62, "Escarmouche : palier 1, poids des communes", 0, 100, 0.5 },
    battle_palier1_r = { 30, "Escarmouche : palier 1, poids des rares", 0, 100, 0.5 },
    battle_palier1_e = { 7,  "Escarmouche : palier 1, poids des épiques", 0, 100, 0.5 },
    battle_palier1_l = { 1,  "Escarmouche : palier 1, poids des légendaires", 0, 100, 0.5 },
    battle_palier1_i = { 0,  "Escarmouche : palier 1, poids des interdites", 0, 100, 0.5 },
    battle_palier2_c = { 35, "Escarmouche : palier 2, poids des communes", 0, 100, 0.5 },
    battle_palier2_r = { 30, "Escarmouche : palier 2, poids des rares", 0, 100, 0.5 },
    battle_palier2_e = { 28, "Escarmouche : palier 2, poids des épiques", 0, 100, 0.5 },
    battle_palier2_l = { 6,  "Escarmouche : palier 2, poids des légendaires", 0, 100, 0.5 },
    battle_palier2_i = { 1,  "Escarmouche : palier 2, poids des interdites", 0, 100, 0.5 },
    battle_palier3_c = { 20, "Escarmouche : palier 3, poids des communes", 0, 100, 0.5 },
    battle_palier3_r = { 24, "Escarmouche : palier 3, poids des rares", 0, 100, 0.5 },
    battle_palier3_e = { 28, "Escarmouche : palier 3, poids des épiques", 0, 100, 0.5 },
    battle_palier3_l = { 25, "Escarmouche : palier 3, poids des légendaires", 0, 100, 0.5 },
    battle_palier3_i = { 3,  "Escarmouche : palier 3, poids des interdites", 0, 100, 0.5 },
    battle_palier4_c = { 14, "Escarmouche : palier 4, poids des communes", 0, 100, 0.5 },
    battle_palier4_r = { 18, "Escarmouche : palier 4, poids des rares", 0, 100, 0.5 },
    battle_palier4_e = { 26, "Escarmouche : palier 4, poids des épiques", 0, 100, 0.5 },
    battle_palier4_l = { 27, "Escarmouche : palier 4, poids des légendaires", 0, 100, 0.5 },
    battle_palier4_i = { 15, "Escarmouche : palier 4, poids des interdites", 0, 100, 0.5 },
}

--- Un réglage : la valeur du panel, sinon celle d'ici.
function BN.R(cle)
    local d = BN.REGLAGES[cle]
    local v = tonumber(ARK_E and ARK_E(cle)) or d and d[1] or 0
    return d and math.Clamp(v, d[3], d[4]) or v
end

