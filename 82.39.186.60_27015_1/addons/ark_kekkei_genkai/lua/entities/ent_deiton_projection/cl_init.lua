-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_deiton_projection/cl_init.lua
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
    ParticleEffectAttach("arkaia_10_fire_tiger_projectile_add_meiton_new_deiton", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Draw() end

function ENT:OnRemove()
    self:StopParticles()
end

