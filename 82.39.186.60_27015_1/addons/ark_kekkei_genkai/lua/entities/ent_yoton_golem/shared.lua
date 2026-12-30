-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_yoton_golem/shared.lua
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
ENT.Base = "base_anim"
ENT.PrintName = "Yoton Golem de Lave"
ENT.Author = "Arkaïa"
ENT.Spawnable = false

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.Damage = 100
ENT.Duration = 10

