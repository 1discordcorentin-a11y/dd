-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_med_crate/shared.lua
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
ENT.PrintName = "Carton de medicaments"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaia Medecin"
ENT.Spawnable = false   -- il n'apparait que par une commande de l'hopital

--- Ce que le carton contient est REPLIQUE : le client dessine l'etiquette avec,
--- sans un seul message reseau de plus.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ItemID")
    self:NetworkVar("String", 1, "Village")
    self:NetworkVar("Int",    0, "Quantite")
end

