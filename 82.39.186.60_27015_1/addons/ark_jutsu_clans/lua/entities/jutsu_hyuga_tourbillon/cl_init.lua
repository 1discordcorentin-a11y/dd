-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hyuga_tourbillon/cl_init.lua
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

local PARTICLE_LIFETIME = 2.5
local PARTICLE_RESTART = 2.0

function ENT:Initialize()
    self.NextParticleRestart = 0
    self.ParticleStartTime = CurTime()

    self.Particle = CreateParticleSystem(self, "arkaia_0_tourbillon_divin", PATTACH_ABSORIGIN_FOLLOW)
end

-- Volontairement vide : le modele serveur ne doit pas se voir, mais l'entite
-- doit rester dans le leaf system pour etre interpolee (pas de SetNoDraw).
function ENT:Draw()
end

function ENT:Think()
    local t = CurTime()

    if t >= self.ParticleStartTime + PARTICLE_RESTART then

        if IsValid(self.Particle) then
            self.Particle:StopEmission()
        end

        self.Particle = CreateParticleSystem(self, "arkaia_0_tourbillon_divin", PATTACH_ABSORIGIN_FOLLOW)

        self.ParticleStartTime = t
    end

    self:NextThink(t + 0.1)
    return true
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
        self.Particle = nil
    end
end

