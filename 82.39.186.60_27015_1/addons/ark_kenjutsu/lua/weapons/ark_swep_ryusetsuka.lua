-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_ryusetsuka.lua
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
--  RYŪSETSUKA (竜雪華) — LA FLEUR DE NEIGE DU DRAGON
--
--  Une lame blanche gravée de kanjis rouges. Le chakra Fûton qu'elle porte
--  soulève la neige : le vent tranche, la neige entrave.
--
--  LE MODÈLE S'APPELLE `dragontail`, ET CE N'EST PAS UNE ERREUR. C'est le nom
--  qu'il porte dans le pack livré ; le renommer voudrait dire réécrire les
--  chemins internes du .mdl et de ses matériaux. On garde donc le fichier tel
--  quel et c'est ici que le nom de l'arme est posé.
--
--  TOUT LE COMPORTEMENT VIT AILLEURS : les dégâts, la portée, le combo et les
--  deux coups spéciaux sont dans `sh_sword_config.lua`, sous la même clé de
--  classe. Ce fichier ne déclare que ce que GMod exige d'une arme.

AddCSLuaFile()

SWEP.Base      = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Ryūsetsuka"
SWEP.WorldModel = "models/toshi/arkaia/kr/dragontail.mdl"
SWEP.Spawnable = true

-- Repli seulement : la valeur qui fait foi est `damage` dans la configuration,
-- que le panneau d'équilibrage peut changer en jeu. Celle-ci ne sert que si la
-- configuration n'est pas encore chargée quand l'arme sort.
SWEP.Damage = 175

SWEP.AlwaysUseHandOffsetCSM = true

