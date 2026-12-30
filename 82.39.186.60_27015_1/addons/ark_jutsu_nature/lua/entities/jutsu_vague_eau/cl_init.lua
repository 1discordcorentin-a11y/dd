-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_vague_eau/cl_init.lua
﻿-- ───────────────────────────────────────────────────────────────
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

include("shared.lua")

function ENT:Initialize()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    self.WaterAura = CreateParticleSystem(owner, "arkaia_water_aura_armure_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    if IsValid(self.WaterAura) then
        self.WaterAura:StartEmission()
    end
end

function ENT:OnRemove()
    if IsValid(self.WaterAura) then
        self.WaterAura:StopEmission()
    end
    self.WaterAura = nil
end

function ENT:Draw() end

