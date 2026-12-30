-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_kibutsuji_cataclysme_meteor/shared.lua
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
ENT.PrintName = "Cataclysme — Soleil noir"
ENT.Category = "Jutsu - Kibutsuji"
ENT.Author = "Arkaïa"
ENT.Spawnable = false
ENT.AdminSpawnable = false

ENT.MeteorModel = "models/arkaia/slayn/975/doton_stone_goodorigin.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "MeteorSky")
    self:NetworkVar("Vector", 1, "MeteorTarget")
    self:NetworkVar("Float", 0, "MeteorSpellT0")
    self:NetworkVar("Float", 1, "MeteorCastDur")
    self:NetworkVar("Entity", 0, "MeteorFX")
end

