-- oink.industries
-- lua source: lua/weapons/m9k_css_p90.lua
-- Variables that are used on both client and server
SWEP.Gun = "m9k_css_p90" -- must be the name of your swep but NO CAPITALS!

SWEP.Category               = "CS:S Weapons"
SWEP.Author                 = ""
SWEP.Contact                = ""
SWEP.Purpose                = ""
SWEP.Instructions           = ""
SWEP.MuzzleAttachment       = "1" -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment   = "2" -- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName              = "FN P90" -- Weapon name (Shown on HUD)
SWEP.Slot                   = 2 -- Slot in the weapon selection menu
SWEP.SlotPos                = 75 -- Position in the slot
SWEP.DrawAmmo               = true -- Should draw the default HL2 ammo counter
SWEP.DrawCrosshair          = false -- set false if you want no crosshair
SWEP.XHair                  = false -- Used for returning crosshair after scope. Must be the same as DrawCrosshair
SWEP.Weight                 = 50 -- rank relative to other weapons. bigger is better
SWEP.AutoSwitchTo           = true -- Auto switch to if we pick it up
SWEP.AutoSwitchFrom         = true -- Auto switch from if you pick up a better weapon
SWEP.HoldType               = "rpg" -- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV           = 70
SWEP.ViewModelFlip          = true
SWEP.ViewModel              = "models/weapons/2_smg_p90.mdl" -- Weapon view model
SWEP.WorldModel             = "models/weapons/3_smg_p90.mdl" -- Weapon world model
SWEP.Base                   = "bobs_scoped_base"
SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true
SWEP.FiresUnderwater        = false

SWEP.Primary.Sound          = "Weapon_P90.1" -- Script that calls the primary fire sound
SWEP.Primary.RPM            = 500 -- This is in Rounds Per Minute
SWEP.Primary.ClipSize       = 50 -- Size of a clip
SWEP.Primary.DefaultClip    = 100 -- Bullets you start with
SWEP.Primary.KickUp         = .3 -- Maximum up recoil (rise)
SWEP.Primary.KickDown       = .2 -- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal = .3 -- Maximum up recoil (stock)
SWEP.Primary.Automatic      = true -- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo           = "smg1" -- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal piercing shotgun pellets

SWEP.SelectiveFire		= true

SWEP.Secondary.ScopeZoom      = 3
SWEP.Secondary.UseACOG        = false -- Choose one scope type
SWEP.Secondary.UseMilDot      = false -- I mean it, only one
SWEP.Secondary.UseSVD         = false -- If you choose more than one, your scope will not show up at all
SWEP.Secondary.UseParabolic   = false
SWEP.Secondary.UseElcan       = false
SWEP.Secondary.UseGreenDuplex = false
SWEP.Secondary.UseAimpoint    = true

SWEP.data                   = {} --The starting firemode
SWEP.data.ironsights        = 1
SWEP.ScopeScale 			= 0.7

SWEP.Primary.NumShots       = 1 -- How many bullets to shoot per trigger pull
SWEP.Primary.Damage         = 20 -- Base damage per bullet
SWEP.Primary.SpreadHip         = .025 -- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.SpreadIronSights   = .015 -- Ironsight accuracy, should be the same for shotguns

SWEP.IronSightsPos = Vector(2.049, -1.828, 0.782)
SWEP.IronSightsAng = Vector(0.089, 0, 0)
SWEP.SightsPos = Vector(2.049, -1.828, 0.782)
SWEP.SightsAng = Vector(0.089, 0, 0)
SWEP.RunSightsPos = Vector(-5.38, -3.35, 1.48)
SWEP.RunSightsAng = Vector(-17.362, -70, 0)

