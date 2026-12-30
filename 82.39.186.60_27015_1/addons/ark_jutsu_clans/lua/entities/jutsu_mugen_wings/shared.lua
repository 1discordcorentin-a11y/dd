-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_mugen_wings/shared.lua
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
ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Ailes de Buken"
ENT.Category = "Ark Jutsu"
ENT.Spawnable = false

ENT.Damage = 25
ENT.MaxProjectile = 4
ENT.NumProjectile = 0
ENT.MaxAcceleration = 1
ENT.NumAcceleration = 0
ENT.Speed = 2000
ENT.MaxSpeed = 1800
ENT.DashVelocity = 700

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Stamp")
    self:NetworkVar("Float", 1, "Duration")
    self:NetworkVar("Float", 2, "NextProjectileTime")
    self:NetworkVar("Bool", 0, "IsDashing")
    self:SetNextProjectileTime(0)

    self:NetworkVarNotify("Duration", function(s, n, old, new)
        if SERVER then
            SafeRemoveEntityDelayed(self, new)
        end
    end)
end

