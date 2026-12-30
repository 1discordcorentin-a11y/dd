-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ent_sdf_sakin_wave/cl_init.lua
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
    ParticleEffectAttach("arkaia_sakin_wave_size01_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:OnRemove()
    self:StopParticles()
end

function ENT:Draw() end

