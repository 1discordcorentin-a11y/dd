-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/jutsu_yoton_zone/shared.lua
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
ENT.PrintName = "Yoton Zone de Cendre"
ENT.Author = "Arkaïa"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.Damage = 10
ENT.DamageRadius = 300
ENT.Duration = 6
ENT.TickRate = 0.8
ENT.SlowAmount = 0.6
ENT.SlowDuration = 1.5

