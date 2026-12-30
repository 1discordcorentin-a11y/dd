-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_clone_medecin/shared.lua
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

PrecacheParticleSystem("arkaia_floor_heal_add_4_copy_2")
PrecacheParticleSystem("arkaia_kakuzu_heal_parent_2")
PrecacheParticleSystem("arkaia_smoke_ayatsuri_3")
PrecacheParticleSystem("arkaia_inv_floor_2")

ENT.Type             = "anim"
ENT.Base             = "base_gmodentity"
ENT.PrintName        = "Clone Médecin"
ENT.Category         = "Arkaia | Médecin"
ENT.Spawnable        = false
ENT.AdminSpawnable   = false
ENT.RenderGroup      = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "CasterPlayer")
    self:NetworkVar("Bool",   0, "IsHealing")
    self:NetworkVar("Bool",   1, "IsMoving")
    self:NetworkVar("Entity", 1, "HealTarget1")
    self:NetworkVar("Entity", 2, "HealTarget2")
    self:NetworkVar("Float",  0, "HealPool")
    self:NetworkVar("Float",  1, "MaxHealPool")
end

