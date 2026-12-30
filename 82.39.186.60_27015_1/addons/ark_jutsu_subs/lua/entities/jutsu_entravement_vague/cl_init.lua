-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_entravement_vague/cl_init.lua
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
    timer.Simple(0.1, function()
        if not IsValid(self) then return end
        ParticleEffectAttach("arkaia_water_wave_scale_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    end)
end

function ENT:Draw()
end

function ENT:OnRemove()
    self:StopParticles()
end

