-- oink.industries
-- lua source: addons/ark_image/lua/entities/ark_image/shared.lua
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

ENT.Type           = "anim"
ENT.Base           = "base_anim"   -- entite visible : jamais base_entity
ENT.PrintName      = "Image Arkaïa"
ENT.Author         = "Arkaia"
ENT.Spawnable      = false          -- spawn uniquement via ARK_IMAGE serveur (valide)
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    -- Set une seule fois au spawn -> DTVar entite (replique au PVS, efficace).
    self:NetworkVar("String", 0, "ImgURL")
    self:NetworkVar("Float",  0, "ImgWidth")
    self:NetworkVar("Float",  1, "ImgHeight")
    self:NetworkVar("Entity", 0, "ImgOwner")
end

