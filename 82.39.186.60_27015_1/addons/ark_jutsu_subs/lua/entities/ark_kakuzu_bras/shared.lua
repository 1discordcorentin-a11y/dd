-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_kakuzu_bras/shared.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Bras de Kakuzu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Stamp")
    self:NetworkVar("Float", 1, "Duration")
    self:NetworkVar("Int", 0, "PlayTickR")
    self:NetworkVar("Int", 1, "AttackSeqR")
    self:NetworkVar("Int", 2, "PlayTickL")
    self:NetworkVar("Int", 3, "AttackSeqL")
    self:NetworkVar("Float", 2, "AttackEndR")
    self:NetworkVar("Float", 3, "AttackEndL")
end

