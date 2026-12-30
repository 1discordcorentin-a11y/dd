-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_deiton_dragon/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Dragon de Boue"
ENT.Author    = "Arkaïa"

AddCSLuaFile()

ENT.Spawnable    = false
ENT.Duration     = 10
ENT.Radius       = 600
ENT.TickDamage   = 25
ENT.TickInterval = 0.4
ENT.SlowPercent  = 0.40

