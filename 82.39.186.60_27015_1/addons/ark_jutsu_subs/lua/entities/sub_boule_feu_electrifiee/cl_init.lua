-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/sub_boule_feu_electrifiee/cl_init.lua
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

    self.ParticleA = CreateParticleSystem(self, "arkaia_fire_ball_geant_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    self.ParticleB = CreateParticleSystem(self, "arkaia_0_raiton_fireball_shuriken", PATTACH_ABSORIGIN_FOLLOW, 0)
    self.ParticleC = CreateParticleSystem(self, "arkaia_electricite_boule_2", PATTACH_ABSORIGIN_FOLLOW, 0)
end

function ENT:Think()
    if not self.ParticleA or not IsValid(self.ParticleA) then
        self.ParticleA = CreateParticleSystem(self, "arkaia_fire_ball_geant_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    end
    if not self.ParticleB or not IsValid(self.ParticleB) then
        self.ParticleB = CreateParticleSystem(self, "arkaia_0_raiton_fireball_shuriken", PATTACH_ABSORIGIN_FOLLOW, 0)
    end
    if not self.ParticleC or not IsValid(self.ParticleC) then
        self.ParticleC = CreateParticleSystem(self, "arkaia_electricite_boule_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    end
end

function ENT:Draw()
end

function ENT:OnRemove()
    if IsValid(self.ParticleA) then
        self.ParticleA:StopEmissionAndDestroyImmediately()
    end
    if IsValid(self.ParticleB) then
        self.ParticleB:StopEmissionAndDestroyImmediately()
    end
    if IsValid(self.ParticleC) then
        self.ParticleC:StopEmissionAndDestroyImmediately()
    end
end

