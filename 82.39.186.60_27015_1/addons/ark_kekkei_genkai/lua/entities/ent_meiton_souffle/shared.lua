-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_meiton_souffle/shared.lua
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

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Meiton Souffle"
ENT.Author = "Arkaia"
ENT.Category = "Arkaia | Meiton"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "OwnerPlayer")
    self:NetworkVar("Float", 0, "ConeLength")
    self:NetworkVar("Float", 1, "ConeAngle")
    self:NetworkVar("Float", 2, "ChakraStolen")
    self:NetworkVar("Float", 3, "TickInterval")
    self:NetworkVar("Float", 4, "TickDamage")
end

