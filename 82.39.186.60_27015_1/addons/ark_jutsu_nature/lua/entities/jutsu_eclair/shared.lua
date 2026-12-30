-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_eclair/shared.lua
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
ENT.PrintName = "Nuage orageux"
ENT.Author = "Arkaïa"

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.Damage = 30
ENT.Stun = 0.5
ENT.StrikeCount = 5
ENT.Radius = 300

