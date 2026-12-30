-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hyuga_hands/cl_init.lua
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

local PFX_HAND = "arkaia_paume_agile"

local function ApplyPfxTint(pfx, rgb255)
    if not IsValid(pfx) or not pfx.SetControlPoint then return end
    if not rgb255 or rgb255:LengthSqr() < 0.01 then return end
    pfx:SetControlPoint(1, Vector(rgb255.x / 255, rgb255.y / 255, rgb255.z / 255))
end

function ENT:SpawnHandParticle()
    local pfx = CreateParticleSystem(self, PFX_HAND, PATTACH_ABSORIGIN_FOLLOW, 0)
    if IsValid(pfx) then
        ApplyPfxTint(pfx, self:GetParticleTint())
    end
    return pfx
end

function ENT:Initialize()
end

function ENT:Think()

    if not self.ParticleReady then
        self.ParticleReady = true
        self.Particle = self:SpawnHandParticle()
    elseif not self.Particle or not IsValid(self.Particle) then
        self.Particle = self:SpawnHandParticle()
    end
end

function ENT:Draw()
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end
end

