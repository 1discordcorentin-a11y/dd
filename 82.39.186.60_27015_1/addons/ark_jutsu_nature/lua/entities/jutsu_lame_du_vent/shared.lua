-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_lame_du_vent/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Lame du Vent"
ENT.Author = "Arkaïa"

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.HitboxScale     = 15
ENT.MaxDistance     = 4000
ENT.Lifetime        = 5
ENT.Damage          = 30
ENT.ProjectileSpeed = 1650
ENT.KnockbackForce  = 150
ENT.Model           = "models/arkaia/slayn/399/taiton_wind04_wind.mdl"

