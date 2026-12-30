-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_bulle_eau/cl_init.lua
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

    ParticleEffectAttach("arkaia_suiton_bulle_3", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

-- Volontairement vide : le cube serveur ne doit pas se voir, mais l'entite doit
-- rester dans le leaf system pour etre interpolee (pas de SetNoDraw).
function ENT:Draw()
end

