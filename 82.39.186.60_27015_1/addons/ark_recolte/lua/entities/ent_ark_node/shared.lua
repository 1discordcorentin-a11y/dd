-- oink.industries
-- lua source: addons/ark_recolte/lua/entities/ent_ark_node/shared.lua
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

-- ============================================================================
--  ARK_RECOLTE — LE GISEMENT
--
--  Un décor qu'on peut exploiter : un rocher, un chêne, un puits. Il porte un
--  identifiant de ressource, un compteur de charges, et l'état « épuisé ».
--
--  TROIS VARIABLES RÉSEAU, PAS PLUS. Le reste — ce qu'on en tire, en combien de
--  temps, avec quel geste — se lit dans le registre partagé, des deux côtés,
--  à partir du seul identifiant. Envoyer la fiche complète de chaque gisement
--  à chaque joueur, sur une carte qui en porte trois cents, ce serait payer
--  toute la table de récolte trois cents fois pour rien.
-- ============================================================================

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Gisement"
ENT.Author    = "Arkaïa"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Ressource")
    self:NetworkVar("Int",    0, "Charges")
    self:NetworkVar("Bool",   0, "Epuise")
end

--- Ce qu'il y a à extraire ici. Rend `nil` si l'identifiant ne dit rien —
--- ce qui arrive quand une ressource a été retirée du jeu et qu'un gisement
--- sauvegardé la réclame encore.
function ENT:Gisement()
    return ARK_RECOLTE and ARK_RECOLTE.Gisement(self:GetRessource())
end

