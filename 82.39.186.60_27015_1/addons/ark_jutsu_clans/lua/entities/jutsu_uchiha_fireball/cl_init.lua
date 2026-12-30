-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_fireball/cl_init.lua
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

    self:SetRenderBounds(Vector(-500, -500, -500), Vector(500, 500, 500))
    self:SetRenderBoundsWS(self:GetPos() - Vector(500, 500, 500), self:GetPos() + Vector(500, 500, 500))

    self.Particle = CreateParticleSystem(self, "arkaia_fire_ball_geant_2", PATTACH_ABSORIGIN_FOLLOW, 0)
end

function ENT:Think()

    if not self.Particle or not IsValid(self.Particle) then
        self.Particle = CreateParticleSystem(self, "arkaia_fire_ball_geant_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    end
end

function ENT:Draw()
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end
end

