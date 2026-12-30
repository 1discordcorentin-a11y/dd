-- oink.industries
-- lua source: addons/ark_craft/lua/entities/ark_craft_poste/shared.lua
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
--  ARK_CRAFT — LE POSTE DE TRAVAIL (base commune)
--
--  Les trois postes — l'établi, l'enclume, l'alambic — ne diffèrent que par leur
--  modèle et par l'écran qu'ils ouvrent. Tout le reste est ici : la pose, la
--  collision, le libellé au-dessus, la touche d'usage.
--
--  L'ENTITÉ EST CE QUI ANCRE L'ARTISANAT DANS LE MONDE. Sans elle, les écrans
--  s'ouvriraient par une commande console, de n'importe où, ce qui était le cas
--  du prototype livré : on forgeait un katana en pleine forêt. Le serveur
--  revérifie la présence du poste à CHAQUE fabrication, pas seulement à
--  l'ouverture — une porte qu'on ne contrôle qu'une fois est une porte ouverte.
-- ============================================================================

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.Author    = "Arkaïa"

-- LA BASE NE SE POSE PAS. Elle n'a pas de poste : la faire apparaître dans le
-- menu de création donnerait un meuble muet, sur lequel la touche d'usage ne
-- ferait rien et que personne ne saurait diagnostiquer.
ENT.Spawnable = false
ENT.Category  = "Arkaïa - Artisanat"

-- RENDU OPAQUE, LE DÉFAUT. La double passe n'avait de raison d'être que pour
-- le libellé flottant dessiné à la main dans `DrawTranslucent` ; il est
-- désormais posé par `ARK_LABEL3D`, qui dessine dans sa propre passe. La
-- garder ferait payer une seconde passe de rendu du meuble pour rien.
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.PrintName = "Poste de travail"

--- Ce que les entités dérivées renseignent.
ENT.ArkPoste  = nil                     -- "atelier" | "forge" | "alchimie"
ENT.ArkModele = "models/props_c17/FurnitureTable001a.mdl"
ENT.ArkLabel  = "Poste de travail"

function ENT:SetupDataTables()
end

