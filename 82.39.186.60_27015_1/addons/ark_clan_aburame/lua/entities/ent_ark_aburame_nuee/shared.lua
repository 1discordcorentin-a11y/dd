-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/entities/ent_ark_aburame_nuee/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN ABURAME : porteur de la nuee de l'essaim vivant. Entite invisible, sans collision, que le serveur cale sur
-- le lanceur a chaque tic. Elle porte la fin et le rayon de la nuee (variables reseau de l'entite) : c'est son
-- arrivee chez un client, meme en cours de route, qui y fait naitre la nuee (cl_init.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Nuee de kikaichu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "Fin")
    self:NetworkVar("Float", 2, "Rayon")
end

