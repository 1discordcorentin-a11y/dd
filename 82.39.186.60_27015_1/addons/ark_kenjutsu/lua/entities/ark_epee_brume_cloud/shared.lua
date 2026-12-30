-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ark_epee_brume_cloud/shared.lua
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

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Nuage de Brume Toxique"
ENT.Author = "Arkaia"
ENT.Category = "Arkaia | Kenjutsu"
ENT.Spawnable = false
ENT.CloudDamage = 70
ENT.CloudRadius = 300
ENT.TickRate = 1

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "CloudDuration")
    self:SetCloudDuration(10)
end

function ENT:OnRemove()
    if CLIENT and IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
        self.Particle = nil
    end
end

