-- oink.industries
-- lua source: lua/weapons/kpvhmg/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("jorge_chaingun") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "KPV 14.5 HMG HandHeld" --Category where you will find your weapons
SWEP.Author			    	= "Stanstar22 and Obantr"
SWEP.Contact				= ""
SWEP.Purpose				= "Destroy Light Armored Targets"
SWEP.Instructions			= "Uses 14.5mm B32 Armor Piercing Shells to destroy its target."
SWEP.PrintName				= "KPV 14.5 HMG HandHeld"		-- Weapon name (Shown on HUD)	
SWEP.Slot					= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 0			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= true	-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 30		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "shotgun"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 65
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/h3chaingun_view.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/jgun.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base					= "jorge_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater 		= true
SWEP.ViewModelBoneMods = {
	["barrel"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}


SWEP.Primary.Sound				= Sound("fire.single")		-- Script that calls the primary fire sound
SWEP.Primary.RPM				= 600			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 100--250		-- Size of a clip
SWEP.Primary.DefaultClip		= 500		-- Bullets you start with
SWEP.Primary.KickUp				= 0.55--0.55		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3--0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.1--0.1		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets

SWEP.SelectiveFire			= true

SWEP.Secondary.IronFOV			= 65	-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights	= 1

SWEP.Primary.Damage		= 200	-- Base damage per bullet
SWEP.Primary.Spread		= .010	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .010 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-2.664, -4.422, 0.688)
SWEP.SightsAng = Vector(-0.145, 0.009, 0)
SWEP.RunSightsPos = Vector(0.201, 0, 0.402)
SWEP.RunSightsAng = Vector(-7.739, 28.843, 0)

SWEP.WElements = {
	["halochain"] = { type = "Model", model = "models/jgun.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(24.416, 0, 4.675), angle = Angle(180, -90, 10.519), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.VElements = {
	["chaingun_view"] = { type = "Model", model = "models/jgun.mdl", bone = "main", rel = "", pos = Vector(9.869, 0, 0), angle = Angle(90, -90, 0), size = Vector(0.699, 0.699, 0.699), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
