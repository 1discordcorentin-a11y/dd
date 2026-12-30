-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ark_flag_capture/shared.lua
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
ENT.PrintName = "Drapeau de Faction"
ENT.Author = "Arkaïa"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Category = "Arkaïa - Drapeaux"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "FlagName")
    self:NetworkVar("String", 1, "OwnerFaction")
    self:NetworkVar("String", 2, "CapturingFaction")
    self:NetworkVar("Float", 0, "CaptureProgress")
    self:NetworkVar("Bool", 0, "IsContested")
    self:NetworkVar("Float", 1, "ProtectedUntil")
    -- opération en cours (sv_flag_operations) : 0 aucune, 1 préparation, 2 capture
    self:NetworkVar("Int", 0, "OpPhase")
    self:NetworkVar("Float", 2, "OpFin")
end

