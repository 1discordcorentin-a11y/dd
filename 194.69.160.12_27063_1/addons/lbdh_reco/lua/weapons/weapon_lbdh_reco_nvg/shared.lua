-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_nvg/shared.lua
-- Copie de weapon_rpw_binoculars_nvg, avec la désignation de cible.

if SERVER then
    AddCSLuaFile("shared.lua")
end

SWEP.Base                = "weapon_lbdh_reco_base"

-- Redéclarée ici volontairement : weapons.Register lit Category sur la
-- table brute, avant toute résolution de SWEP.Base. Sans cette ligne,
-- l'arme atterrit dans "Autre" au lieu de la catégorie du socle.
SWEP.Category            = "RP Weapons"

SWEP.Spawnable           = true
SWEP.AdminSpawnable      = true

SWEP.UseHands            = true
SWEP.ViewModel           = "models/weapons/c_nvbinoculars.mdl"
SWEP.WorldModel          = "models/weapons/w_nvbinoculars.mdl"

SWEP.HoldType            = "slam"
SWEP.HoldTypeRaised      = "camera"

SWEP.Zoom_Interval       = 1.5
SWEP.Zoom_Current        = 0
SWEP.Zoom_Min            = 1.5
SWEP.Zoom_Max            = 6
SWEP.Zoom_Delta          = 0.2

SWEP.HasNightVision      = true

SWEP.WalkSpeed           = 250
SWEP.RunSpeed            = 500
SWEP.WalkSpeedMod        = 250
SWEP.SpeedMult           = 0.6

