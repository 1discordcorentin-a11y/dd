-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_vintage/shared.lua
-- Copie de weapon_rpw_binoculars_vintage, avec la désignation de cible.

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

SWEP.ANIMPOSTDELAY       = 0.1

SWEP.UseHands            = true
SWEP.ViewModel           = "models/weapons/c_binoculars_ger.mdl"
SWEP.WorldModel          = "models/weapons/w_binoculars_ger.mdl"

SWEP.HoldType            = "slam"
SWEP.HoldTypeRaised      = "camera"

SWEP.Zoom_Interval       = 2.5
SWEP.Zoom_Current        = 0
SWEP.Zoom_Min            = 2.5
SWEP.Zoom_Max            = 5
SWEP.Zoom_Delta          = 0.1

SWEP.HasNightVision      = false

SWEP.WalkSpeed           = 250
SWEP.RunSpeed            = 500
SWEP.WalkSpeedMod        = 250
SWEP.SpeedMult           = 0.6

