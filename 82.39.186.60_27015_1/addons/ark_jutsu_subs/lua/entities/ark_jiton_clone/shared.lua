-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_clone/shared.lua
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
ENT.PrintName = "Jiton Clone"
ENT.Category = "Arkaia | Jiton"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Config = {
    Sides = 2,
    Model = "models/slayn/arkaia/arkaia_man_coat_hooded/arkaia_man_coat_hooded.mdl",
    Animations = {
        Run = "run_all",
        Attack = "swing_fist_r",
        Fall = "fall_idle"
    },
    PhysicsModel = "models/hunter/blocks/cube075x075x075.mdl",
    PuppetHealth = 100000,
    Speed = 250,
    Radius = 128
}

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Side")
    self:NetworkVar("Float", 0, "Stamp")
    self:NetworkVar("Vector", 0, "CursorPos")
    self:NetworkVar("Bool", 0, "IsOnGround")
    self:NetworkVar("Entity", 0, "Target")
end

function ENT:IsNPC()
    return true
end

