-- oink.industries
-- lua source: addons/ark_items/lua/entities/ark_resource_node/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Resource Node"

-- PLUS POSABLE AU MENU Q.
--
--  L'ancienne recolte est mise de cote (voir `ark_nodes_persist.lua`). Le
--  moteur balaie `lua/entities/` tout seul : couper le chargeur ne suffit pas,
--  la fiche se charge quand meme et c'est elle qui doit dire non. La CLASSE
--  reste, pour qu'un noeud deja pose ne devienne pas un fantome.
ENT.Spawnable = false
ENT.Category = "Arkaia"

function ENT:SetupDataTables()
    self:NetworkVar("Int",   0, "SpawnedItemID")
    self:NetworkVar("Float", 0, "NextRespawn")
end

function ENT:IsEmpty()
    return self:GetSpawnedItemID() == 0
end

