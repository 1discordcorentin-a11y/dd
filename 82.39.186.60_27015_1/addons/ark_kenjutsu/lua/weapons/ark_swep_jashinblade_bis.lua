-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_jashinblade_bis.lua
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

-- Copie de la Lame de Jashin, autre worldmodel. Toute la logique (dégâts, combo,
-- capacité) vient de la base ark_swep_base_kenjutsu + de ARK_SWORD_CONFIG (par classe),
-- donc ce fichier ne fait que déclarer le modèle. Stats/capacité indépendantes au panel.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Lame de Jashin (Bis)"
SWEP.WorldModel = "models/fire_model/arkaia/armes/jashin_bis.mdl"
SWEP.Spawnable = true
SWEP.Damage = 35

