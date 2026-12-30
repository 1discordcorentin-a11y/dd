-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_kami_wings/shared.lua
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
ENT.PrintName = "Kami Wings"
ENT.Spawnable = false
ENT.Category = "Ark | Kami"

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Duration")
    self:NetworkVar("Bool", 0, "LightMode")
    self:NetworkVar("Bool", 1, "bBlack")
end

