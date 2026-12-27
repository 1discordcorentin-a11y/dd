-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_custom_aug/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("tfa_custom_aug") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "TFA Customs"
SWEP.Manufacturer = "Steyr" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "The Master MLG"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Aug"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 3			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 2			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "smg"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 62
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/marnal/armes/weapons/v_custom_aug.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/marnal/armes/weapons/w_custom_aug.mdl"	-- Weapon world model
SWEP.Base					= "tfa_3dscoped_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.UseHands = true

SWEP.Primary.Sound			= Sound("weapons/tfa_custom_aug/shoot.wav")		-- Script that calls the primary fire sound
SWEP.Primary.SilencedSound			= Sound("weapons/tfa_custom_aug/aug_suppressed_fp.wav")		
SWEP.Primary.RPM			= 700			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 330		-- Bullets you start with
SWEP.Primary.KickUp				= 0.275		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.125		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.086		-- Maximum up recoil (stock)
SWEP.Primary.StaticRecoilFactor = 0.68 --Amount of recoil to directly apply to EyeAngles. Enter what fraction or percentage (in decimal form) you want. This is also affected by a convar that defaults to 0.5.
SWEP.IronRecoilMultiplier = 0.65
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV = 70 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.MoveSpeed = 0.95 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed  * 0.93

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1
SWEP.Primary.NumShots	= 1		-- How many bullets to shoot per trigger pull
SWEP.Primary.Damage		= 45	-- Base damage per bullet
SWEP.Primary.Spread		= .0186	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .0075 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-3.005, -2, -0.182)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(4.762, -4.238, -0.717)
SWEP.RunSightsAng = Vector(-6.743, 46.284, 0)
SWEP.InspectPos = Vector(7.76, -2, 0.016)
SWEP.InspectAng = Vector(1, 37.277, 3.2)

SWEP.BlowbackEnabled = true --Enable Blowback?
SWEP.BlowbackVector = Vector(0.02,-1,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true --Shoot shells through blowback animations
SWEP.Blowback_Shell_Effect = "ShellEject"--Which shell effect to use
SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0 --The delay to actually eject things
SWEP.LuaShellEffect = "RifleShellEject" --The effect used for shell ejection; Defaults to that used for blowback

local ceedee = {}

SWEP.RTMaterialOverride = -1 --the number of the texture, which you subtract from GetAttachment

SWEP.RTOpaque = true

local g36
if surface then
	g36 = surface.GetTextureID("marnal/armes/lynx_auga1/32cc3afc/aug_cold_war_reticle") --the texture you vant to use
end
SWEP.Secondary.ScopeZoom = 7 --IMPORTANT BIT
SWEP.RTScopeAttachment = 0
SWEP.ScopeAngleTransforms = {}
SWEP.ScopeOverlayTransformMultiplier = 1
SWEP.ScopeOverlayTransforms = {0, 0}
SWEP.ScopeReticule = ("marnal/armes/lynx_auga1/32cc3afc/aug_cold_war_reticle")
SWEP.SelectiveFire		= true
SWEP.DisableBurstFire = true --Only auto/single?

SWEP.ViewModelBoneMods = {
        ["A_Suppressor"] = { scale = Vector(0.7, 0.7, 0.7), pos = Vector(0, 18.55, 3), angle = Angle(0, 180, 0) },
         ["ATTACH_Muzzle"] = { scale = Vector(0.7, 0.7, 0.7), pos = Vector(0, 18.55, 3), angle = Angle(0, 180, 0) },
	["ValveBiped.Bip01_R_Wrist"] = { scale = Vector(1, 1, 1), pos = Vector(-2.037, -4.631, -5.37), angle = Angle(0, 0, 0) }
}

	
SWEP.Attachments = {
	[2] = { offset = { 0, 0 }, atts = {"am_match", "am_magnum"}, order = 2 },
                [1] = { offset = { 0, 0 }, atts = {"ins2_br_supp"}, order = 1 }
}

SWEP.Offset = {
	Pos = {
		Up = 3.026,
		Right = 0.247,
		Forward = -7
	},
	Ang = {
		Up = 0,
		Right = -10.869,
		Forward = 180,
	},
	Scale = 1.1
} --Procedural world model animation, defaulted for CS:S purposes.


SWEP.VElements = {
	["RT_Scope"] = { type = "Model", model = "models/rtcircle.mdl", bone = "Aug_A1", rel = "", pos = Vector(0, 4.317, 4.531), angle = Angle(0, -90, 0), size = Vector(0.231, 0.231, 0.231), color = Color(255, 255, 255, 255), surpresslightning = false, material = "!tfa_rtmaterial", skin = 0, bodygroup = {} },
        ["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_suppressor_sec.mdl", bone = "A_Suppressor", rel = "", pos = Vector(2.23, -6.626, 2.029), angle = Angle(0, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
}

SWEP.WElements = {
	["ref"] = { type = "Model", model = SWEP.WorldModel, bone = "oof", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                ["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_sil_sec1.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(1.31, 0.6, 0.286), angle = Angle(-12, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false }
}

-- MARNAL MENU BEGIN
SWEP.Category = "Autres origines"
SWEP.SubCategory = "Fusils d'assaut"
-- MARNAL MENU END

