-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_multiclonage_clone/shared.lua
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
ENT.Base = "base_gmodentity"
ENT.PrintName = "Multiclonage Clone"
ENT.Author = "Arkaia"
ENT.Category = "Arkaia | Subjutsu"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.IsTargeteable = true

ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Player")
    self:NetworkVar("Float", 0, "CustomScale")
end

