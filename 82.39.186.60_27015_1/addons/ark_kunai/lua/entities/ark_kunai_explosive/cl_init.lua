-- oink.industries
-- lua source: addons/ark_kunai/lua/entities/ark_kunai_explosive/cl_init.lua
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

include("shared.lua")

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()

    if not IsValid(self.Particle) and self:GetVelocity():Length() > 100 then
        self.Particle = CreateParticleSystem(self, "arkaia_kunai_trail", PATTACH_ABSORIGIN_FOLLOW)
    end

    if IsValid(self.Particle) and self:GetVelocity():Length() < 100 then
        self.Particle:StopEmissionAndDestroyImmediately()
        self.Particle = nil
    end
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end
end

