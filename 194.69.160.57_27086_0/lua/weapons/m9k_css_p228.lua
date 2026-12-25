-- oink.industries
-- lua source: lua/weapons/m9k_css_p228.lua
-- Variables that are used on both client and server
SWEP.Gun = "m9k_css_p228" -- must be the name of your swep but NO CAPITALS!

SWEP.Category               = "CS:S Weapons"
SWEP.Author                 = ""
SWEP.Contact                = ""
SWEP.Purpose                = ""
SWEP.Instructions           = ""
SWEP.MuzzleAttachment       = "1" -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment   = "2" -- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName              = "P228" -- Weapon name (Shown on HUD)
SWEP.Slot                   = 1 -- Slot in the weapon selection menu
SWEP.SlotPos                = 44 -- Position in the slot
SWEP.DrawAmmo               = true -- Should draw the default HL2 ammo counter
SWEP.DrawCrosshair          = true -- set false if you want no crosshair
SWEP.Weight                 = 30 -- rank relative to other weapons. bigger is better
SWEP.AutoSwitchTo           = true -- Auto switch to if we pick it up
SWEP.AutoSwitchFrom         = true -- Auto switch from if you pick up a better weapon
SWEP.HoldType               = "pistol" -- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV           = 70
SWEP.ViewModelFlip          = true
SWEP.ViewModel              = "models/weapons/2_pist_p228.mdl" -- Weapon view model
SWEP.WorldModel             = "models/weapons/3_pist_p228.mdl" -- Weapon world model
SWEP.Base                   = "bobs_gun_base"
SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true
SWEP.FiresUnderwater        = false

SWEP.Primary.Sound          = "Weapon_P228.1" -- Script that calls the primary fire sound
SWEP.Primary.RPM            = 400 -- This is in Rounds Per Minute
SWEP.Primary.ClipSize       = 15 -- Size of a clip
SWEP.Primary.DefaultClip    = 45 -- Bullets you start with
SWEP.Primary.KickUp         = .3 -- Maximum up recoil (rise)
SWEP.Primary.KickDown       = .3 -- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal = .3 -- Maximum up recoil (stock)
SWEP.Primary.Automatic      = false -- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo           = "pistol" -- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal piercing shotgun pellets

SWEP.Secondary.IronFOV      = 55 -- How much you 'zoom' in. Less is more!

SWEP.data                   = {} --The starting firemode
SWEP.data.ironsights        = 1

SWEP.Primary.NumShots       = 1 -- How many bullets to shoot per trigger pull
SWEP.Primary.Damage         = 18 -- Base damage per bullet
SWEP.Primary.SpreadHip         = .023 -- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.SpreadIronSights   = .013 -- Ironsight accuracy, should be the same for shotguns

SWEP.IronSightsPos = Vector(2.519, 2.793, 1.399)
SWEP.IronSightsAng = Vector(0.115, 0.083, 0)
SWEP.SightsPos = Vector(2.519, 2.793, 1.399)
SWEP.SightsAng = Vector(0.115, 0.083, 0)
SWEP.RunSightsPos = Vector(-2.437, -6.748, -5.019)
SWEP.RunSightsAng = Vector(59.777, 0, 0)

