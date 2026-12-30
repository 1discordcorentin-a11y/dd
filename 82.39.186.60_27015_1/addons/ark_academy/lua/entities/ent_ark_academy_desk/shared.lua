-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_desk/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Bureau du professeur (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

--- Une seule classe, deux bureaux. Le role est REPLIQUE : l'etiquette au sol
--- doit dire « Direction » ou « Professeur » sans qu'on ait a interroger le
--- serveur pour l'afficher.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Role")   -- "direction" | "professeur"
end

function ENT:EstDirection()
    return self:GetRole() == "direction"
end

