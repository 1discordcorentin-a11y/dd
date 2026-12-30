-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_sabaku_shukaku_hand/shared.lua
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
ENT.PrintName = "Shukaku Hands"
ENT.Author    = "Arkaïa"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Model    = "models/arkaia/slayn/83/gaarahand.mdl"
ENT.Duration = 3

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "TargetEntity")
    self:NetworkVar("Float",  0, "HandDuration")
end

