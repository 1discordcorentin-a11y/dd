-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hyuga_128/cl_init.lua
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
    self.Particle = CreateParticleSystem(self, "arkaia_hyuga_floor_particle_ground", PATTACH_ABSORIGIN_FOLLOW)
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
        self.Particle = nil
    end
end

function ENT:Draw() end

