-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_cristal/shared.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Shoton Crystal Projectile"
ENT.Author = "Arkaia"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Shooter")
    self:NetworkVar("Float", 0, "Damage")
    self:NetworkVar("Float", 1, "StunTime")
    self:NetworkVar("Vector", 0, "MoveDir")
    self:NetworkVar("Float", 2, "Speed")
    self:NetworkVar("Float", 3, "LifeTime")
    self:NetworkVar("Float", 4, "TurnRate")
    self:NetworkVar("Float", 5, "DetectRadius")
end

ENT.DefaultSpeed = 3000
ENT.DefaultLife = 1.2
ENT.DefaultTurnRate = 420
ENT.DefaultDetectRadius = 200

