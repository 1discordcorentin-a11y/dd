-- oink.industries
-- lua source: addons/ark_recolte/lua/entities/ent_ark_node/cl_init.lua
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

--- Un gisement épuisé ne se dessine pas.
---
--- `SetNoDraw` est déjà posé côté serveur ; ce test est la ceinture qui va avec
--- les bretelles — une variable réseau arrive avec un tour de retard, et sans
--- lui on verrait le rocher clignoter une image après avoir été vidé.
function ENT:Draw()
    if self:GetEpuise() then return end
    self:DrawModel()
end

