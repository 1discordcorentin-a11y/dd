-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_ins2_ultimax100/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("tfa_ins2_ultimax100") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "TFA Insurgency" --Category where you will find your weapons
SWEP.MuzzleAttachment			= "muzzle" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "shell" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.Manufacturer = "ST Kinetics, CIS" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "The Master MLG"
SWEP.Contact				= ""
SWEP.Purpose				= "The Ultimax 100 is a binationally methexic and snookingly bird-dogged Singapore, natheless, deuterothematically and heterophenomelogically American light machine gun due to its scripophilically, yet, tonomorphologically dactylographic superintendence being eleutheromaniacally and luctually, though, apotelesmatically freewheeled by L. James Sullivan whom precedentially had phatically given teetotalingly collitigant notice to and unencumberedly besteaded the profectitiously behighted compromization of the epithymetically conversed Stoner-63, the epænetick M16, and respectively oodles and oozles of coadunatively antiperistasic nécessaires and hoplologically licheous maculature  for weapons such as the M14, Mini-14, ETC. The Ultimax 100 is the ''glopnedly erethistic'' gesithcundman for the rather concretistically monovalent but secessionistically myrmidonian forth-issuing stratagematic tell-all for ''constant recoil''."
SWEP.Instructions				= ""
SWEP.PrintName				= "Ultimax 100"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 3			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 35		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "smg"		-- how others view you carrying the weapon
SWEP.Type = "Light Machine Gun"
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/marnal/armes/weapons/v_ultimax100_epic.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/marnal/armes/weapons/w_ins2_ultimax100.mdl"	-- Weapon world model
SWEP.Base				= "tfa_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.ShowWorldModel			= true
SWEP.UseHands = true

SWEP.DisableChambering  = false

SWEP.Primary.Sound			= Sound("TFA_INS2_ULTIMAX100.1")
SWEP.Primary.RPM			= 600		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= SWEP.Primary.ClipSize * 2 	-- Bullets you start with
SWEP.Primary.KickUp			= 0.485		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.365		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3125		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= true -- Automatic = true; Semi Auto = false
SWEP.Primary.StaticRecoilFactor = 0.215
SWEP.IronRecoilMultiplier = 0.255
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.DisableChambering = true
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets
SWEP.SelectiveFire		= false
SWEP.DisableBurstFire = false --Only auto/single?
SWEP.MoveSpeed = 0.865 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = 0.795 --Multiply the player's movespeed by this when sighting.

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode

SWEP.Primary.Damage		= 67.2555	-- Base damage per bullet
SWEP.Primary.Spread		= .0185	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .00655 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-2.2885, 3, 1.123)
SWEP.IronSightsAng = Vector(-0.45, -0.025, 0)
SWEP.RunSightsPos = Vector(3.759, -2.441, -1.086)
SWEP.RunSightsAng = Vector(-7.218, 23.392, -5.222)
SWEP.InspectPos = Vector(4.636, -4.203, -1.609)
SWEP.InspectAng = Vector(7.958, 19.565, 0)


SWEP.Offset = {
	Pos = {
		Up = -1.15,
		Right = 1.2,
		Forward = 2.495
	},
	Ang = {
		Up = 1.223,
		Right = 0,
		Forward = 180,
	},
	Scale = 1
} --Procedural world model animation, defaulted for CS:S purposes.

SWEP.VElements = {
        ["mag"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/v_ultimax100_mag.mdl", bone = "", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
        ["mag_drum"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/v_ultimax100_drum.mdl", bone = "", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }
}

SWEP.WElements = {
	["ref"] = { type = "Model", model = SWEP.WorldModel, bone = "oof", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                ["mag"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/w_ins2_ultimax100_mag.mdl", bone = "", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
                ["mag_drum"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/w_ins2_ultimax100_drum.mdl", bone = "", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }
}

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA

SWEP.VMPos = Vector(0, 0, 0)
SWEP.VMPos_Additive = false

SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0 --The delay to actually eject things
SWEP.LuaShellEffect = "RifleShellEject" --The effect used for shell ejection; Defaults to that used for blowback

SWEP.Attachments = {
                       [1] = { offset = { 0, 0 }, atts = {"ultimax100_drum"}, order = 1 },
                       [2] = { offset = { 0, 0 }, atts = {"ins2_br_heavy"}, order = 2 }
}

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "foregrip_sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}

-- MARNAL MENU BEGIN
SWEP.Category = "Autres origines"
SWEP.SubCategory = "Fusils mitrailleurs"
-- MARNAL MENU END

