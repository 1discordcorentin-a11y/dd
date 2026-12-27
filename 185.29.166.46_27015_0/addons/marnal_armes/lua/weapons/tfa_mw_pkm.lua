-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_mw_pkm.lua
SWEP.Base				= "tfa_gun_base"
SWEP.Category			= "TFA MW2019" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Manufacturer		= "Urzikstan Liberation Force,Al-Qatala,Waffenwerke Brünn" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "AidenTheZapperGuy,Helped by Dorian15" --Author Tooltip
SWEP.Contact			= "" --Contact Info Tooltip
SWEP.Purpose			= "Fully automatic light machine gun firing 7.62mm ammunition for high damage at a moderate fire rate." --Purpose Tooltip
SWEP.Instructions		= "" --Instructions Tooltip
SWEP.Spawnable			= true --Can you, as a normal user, spawn this?
SWEP.AdminSpawnable		= false --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair		= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS	= false --Draw the crosshair in ironsights?
SWEP.PrintName			= "PKM"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 3			-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos			= 70			-- Position in the slot
SWEP.AutoSwitchTo		= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom		= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 80			-- This controls how "good" the weapon is for autopickup.
SWEP.Type = "Light-Machine-Gun"

SWEP.MuzzleAttachment			= "muzzle_flash" 		-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "shell" 		-- Should be "2" for CSS models or "shell" for hl2 models
SWEP.MuzzleFlashEffect          = "tfa_muzzleflash_rifle"
SWEP.EjectionSmokeEnabled = true --Disable automatic ejection smoke

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("pkm_shot") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound = Sound("pkm_supp") -- This is the sound of the weapon, when silenced.
SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = (engine.ActiveGamemode() == "sandbox" and 49) or 49 -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = 0 --Autodetected if nil; this is the velocity kickback
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = true -- Automatic/Semi Auto
SWEP.Primary.RPM_Displayed = 700 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM = 700 -- This is in Rounds Per Minute / RPM
SWEP.Primary.DryFireDelay = nil --How long you have to wait after firing your last shot before a dryfire animation can play.  Leave nil for full empty attack length.  Can also use SWEP.StatusLength[ ACT_VM_BLABLA ]
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = false

--Miscelaneous Sounds
SWEP.IronInSound = Sound("weap_lm_pkilo.AdsUp") --Sound to play when ironsighting in?  nil for default
SWEP.IronOutSound = Sound("weap_lm_pkilo.AdsDown") --Sound to play when ironsighting out?  nil for default
--Silencing
SWEP.CanBeSilenced = false --Can we silence?  Requires animations.
SWEP.Silenced = false --Silenced by default?
-- Selective Fire Stuff
SWEP.SelectiveFire = true --Allow selecting your firemode?
SWEP.DisableBurstFire = true --Only auto/single?
SWEP.OnlyBurstFire = false --No auto, only burst/single?
--Ammo Related
SWEP.Primary.ClipSize = 100 -- This is the size of a clip
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 2	-- Bullets you start with
SWEP.Primary.Ammo = "ar2" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = true --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 0.35 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.325 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.2 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = .75 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .0330 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = 0.0021 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 2.75 --How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.36 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 5.10 --How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = (3248 * 16) -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 0.20 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 4 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.75 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.7 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 0.8 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed * 0.8 --Multiply the player's movespeed by this when sighting.
SWEP.IronSightTime = 0.45

--[[VIEWMODEL]]--
SWEP.ViewModel			= "models/marnal/armes/weapons/c_mw_pkm.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 70		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.VMPos = Vector(0, 0, 0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0, 0, 0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V       = {
	[0] = 0, -- weapon
	[1] = 0, -- barrel
	[2] = 0, -- stock
	[3] = 0, -- mag
	[4] = 0, --supp
}
SWEP.ViewModelBoneMods = {
}
--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/marnal/armes/weapons/w_mw_pkm.mdl" --Wmodel path
SWEP.Bodygroups_W      = {
	[0] = 0, -- weapon
	[1] = 0, -- barrel
	[2] = 0, -- stock
	[3] = 0, -- mag
	[4] = 0, --supp
}
SWEP.HoldType = "ar2" -- This is how others view you carrying the weapon. Options include:
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)
SWEP.SafetyPos = Vector(4.155, -0.487, -1.152)
SWEP.SafetyAng = Vector(-2.643, 27.211, 0.202)

SWEP.CrouchPos = Vector(-2.147, 0.561, -2.089)
SWEP.CrouchAng = Vector(0.699, 0.878, -15.897)

--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 75 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightsPos = Vector(-4.357, -5.161, 0.578)
SWEP.IronSightsAng = Vector(0, 0, 2.115)
SWEP.IronSightsReloadEnabled = true
SWEP.IronSightsReloadLock    = false

SWEP.IronSightsPos_Kobra = Vector(-4.357, -5.161, 0.478)
SWEP.IronSightsAng_Kobra = Vector(0, 0, 0)

SWEP.IronSightsPos_EOTech = Vector(-4.24, -2, 0.05)
SWEP.IronSightsAng_EOTech = Vector(0.3, 0, 3.789)

SWEP.IronSightsPos_RDS = Vector(-4.24, -2, 0.05)
SWEP.IronSightsAng_RDS = Vector(0.3, 0, 3.789)

SWEP.IronSightsPos_MONOC = Vector(-4.337, -2, 0.022)
SWEP.IronSightsAng_MONOC = Vector(0, 0, 1.9)

SWEP.IronSightsPos_AIMOP = Vector(-4.337, -2, 0.138)
SWEP.IronSightsAng_AIMOP = Vector(0, 0, 1.9)

SWEP.IronSightsPos_MINI = Vector(-4.347, -2, 0.383)
SWEP.IronSightsAng_MINI = Vector(0, 0, 1.9)

SWEP.IronSightsPos_OPE = Vector(-4.347, -2, 0.063)
SWEP.IronSightsAng_OPE = Vector(0, 0, 1.9)

SWEP.IronSightsPos_LP = Vector(-4.342, -2, 0.403)
SWEP.IronSightsAng_LP = Vector(0, 0, 1.9)

SWEP.IronSightsPos_VIP = Vector(-4.322, -2, -0.42)
SWEP.IronSightsAng_VIP = Vector(0, 0, 1.9)

SWEP.IronSightsPos_SOLO = Vector(-4.352, -2, 0.43)
SWEP.IronSightsAng_SOLO = Vector(0, 0, 1.9)

SWEP.IronSightsPos_CORP = Vector(-4.322, -2, -0.5)
SWEP.IronSightsAng_CORP = Vector(0, 0, 1.9)

SWEP.IronSightsPos_PBX = Vector(-4.317, -2, -0.36)
SWEP.IronSightsAng_PBX = Vector(0, 0, 1.9)

SWEP.IronSightsPos_2XRDS = Vector(-4.211, -2.442, -0.239)
SWEP.IronSightsAng_2XRDS = Vector(0, 0, 2)
SWEP.Secondary.IronFOV_2XRDS = 55

SWEP.IronSightsPos_C79 = Vector(-4.196, -2, -0.7)
SWEP.IronSightsAng_C79 = Vector(0, 0, 2)
SWEP.Secondary.IronFOV_C79 = 60

SWEP.IronSightsPos_PO4X = Vector(-4.158, -2, -0.12)
SWEP.IronSightsAng_PO4X = Vector(0, 0, 2)
SWEP.Secondary.IronFOV_PO4X = 55

--[[VIEWMODEL ANIMATION HANDLING]]--
SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.

--Shell eject override
SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0.01 --The delay to actually eject things
SWEP.LuaShellEffect = "RifleShellEject"
SWEP.LuaShellScale = 0.75

--[[EVENT TABLE]]--
SWEP.EventTable = {
	[ACT_VM_DRAW_DEPLOYED] = {
	    {time = 1 / 35, type = "sound", value = Sound("weap_lm_pkilo.FirstRaiseMovement")},
		{time = 20 / 35, type = "sound", value = Sound("weap_lm_pkilo.FirstRaiseStart")},
		{time = 30 / 30, type = "sound", value = Sound("weap_lm_mgolf34.FirstRaiseMovement")},
		{time = 35 / 30, type = "sound", value = Sound("weap_lm_pkilo.FirstRaiseCharge")},
		{time = 55 / 30, type = "sound", value = Sound("weap_lm_pkilo.FirstRaiseEnd")},		
	},
	[ACT_VM_DRAW] = {
	    {time = 1 / 30, type = "sound", value = Sound("weap_lm_pkilo.RaiseUp")},	
	},
	[ACT_VM_HOLSTER] = {
	    {time = 1 / 30, type = "sound", value = Sound("weap_lm_pkilo.Drop")},
	},
	[ACT_VM_FIDGET] = {
	    {time = 3 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect1")},
	    {time = 58 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect2")},
	    {time = 122 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect3")},
	},
	["menu_in"] = {
	    {time = 3 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect1")},
	},
	["menu_end"] = {
	    {time = 9 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect2")},
	    {time = 78 / 30, type = "sound", value = Sound("weap_lm_pkilo.Inspect3")},
	},
	[ACT_VM_RELOAD] = {
		{time = 1 / 30, type = "sound", value = Sound("weap_lm_pkilo.Start")},
		{time = 24 / 30, type = "sound", value = Sound("weap_lm_pkilo.Charge1")},
		{time = 58.5 / 30, type = "sound", value = Sound("weap_lm_pkilo.Open")},
		{time = 104 / 30, type = "sound", value = Sound("weap_lm_pkilo.MagOff")},
		{time = 149.5 / 30, type = "sound", value = Sound("weap_lm_pkilo.MagOn1")},
		{time = 163 / 30, type = "sound", value = Sound("weap_lm_pkilo.MagOn2")},
		{time = 170.5 / 30, type = "sound", value = Sound("weap_lm_pkilo.PlaceBelt")},
		{time = 203 / 30, type = "sound", value = Sound("weap_lm_pkilo.Close")},
		{time = 223 / 30, type = "sound", value = Sound("weap_lm_pkilo.Charge2")},
		{time = 240 / 30, type = "sound", value = Sound("weap_lm_pkilo.End")},		
		
    },	
	
}

SWEP.StatusLengthOverride = {
	[ACT_VM_RELOAD] = 204 / 30,
}

SWEP.SequenceLengthOverride = {
	[ACT_VM_RELOAD]  = 270 / 30,
}

SWEP.SequenceRateOverride = {
                [ACT_VM_PRIMARYATTACK]  = 26 / 30,
	[ACT_VM_PRIMARYATTACK_1]  = 40 / 30,
                [ACT_VM_RELOAD]  = 30 / 30,
}

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.Customize_Mode = TFA.Enum.LOCOMOTION_ANI
SWEP.SprintBobMult = 0
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation

--MDL Animations Below
SWEP.IronAnimation = {
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_PRIMARYATTACK_1, --Number for act, String/Number for sequence
	},
}

SWEP.SprintAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_in", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_in",
		["transition"] = true
	}, -- Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_loop", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_loop",
	},
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_out", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_out",
		["transition"] = true
	},
}

SWEP.CustomizeAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "menu_in", -- Number for act, String/Number for sequence
		["transition"] = true
	},
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "menu_loop", -- Number for act, String/Number for sequence
		["is_idle"] = true,
		["transition"] = true
	},
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "menu_end", -- Number for act, String/Number for sequence
		["transition"] = true
	}
}


SWEP.VElements = {
                ["sight_monocle"] = { type = "Model", model = "models/weapons/mw/common/si_monocle.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.3,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_aimop"] = { type = "Model", model = "models/weapons/mw/common/si_aimop.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_mini"] = { type = "Model", model = "models/weapons/mw/common/si_mini.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_operator"] = { type = "Model", model = "models/weapons/mw/common/si_operator.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_lp945"] = { type = "Model", model = "models/weapons/mw/common/si_lp945.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_solozero"] = { type = "Model", model = "models/weapons/mw/common/si_solozero.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_viper"] = { type = "Model", model = "models/weapons/mw/common/si_viper.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.3,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_corp_combat"] = { type = "Model", model = "models/weapons/mw/common/si_corp_combat.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_pbx7"] = { type = "Model", model = "models/weapons/mw/common/si_pbx7.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
                ["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_rail.mdl", bone = "tag_weapon", rel = "", pos = Vector(9.8, 0, -1.9), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_rail.mdl", bone = "tag_weapon", rel = "", pos = Vector(9.8, 0, -1.9), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(0,0,0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
}

SWEP.WElements = {
                ["sight_monocle"] = { type = "Model", model = "models/weapons/mw/common/si_monocle.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.3,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_aimop"] = { type = "Model", model = "models/weapons/mw/common/si_aimop.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_mini"] = { type = "Model", model = "models/weapons/mw/common/si_mini.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_operator"] = { type = "Model", model = "models/weapons/mw/common/si_operator.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_lp945"] = { type = "Model", model = "models/weapons/mw/common/si_lp945.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_solozero"] = { type = "Model", model = "models/weapons/mw/common/si_solozero.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(2.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "",bonemerge = false, skin = 0, bodygroup = {} },
	["sight_viper"] = { type = "Model", model = "models/weapons/mw/common/si_viper.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.3,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_corp_combat"] = { type = "Model", model = "models/weapons/mw/common/si_corp_combat.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["sight_pbx7"] = { type = "Model", model = "models/weapons/mw/common/si_pbx7.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(1.8,0,1.73), angle = Angle(-0, -90, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "j_upperreceiver_release", rel = "", pos = Vector(5, -0.101, 1.73), angle = Angle(-0, 0, 0), size = Vector(1.259, 1.259, 1.259), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
                ["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_rail.mdl", bone = "tag_weapon", rel = "", pos = Vector(9.8, 0, -1.9), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_rail.mdl", bone = "tag_weapon", rel = "", pos = Vector(9.8, 0, -1.9), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(0,0,0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
}

SWEP.Attachments = {
[1] = {offset = { 0, 0 }, atts = {"ins2_si_2xrds", "ins2_si_c79", "ins2_si_po4x"}, order = 1 },
    [2] = {offset = { 0, 0 }, atts = {"pkm_heavybarrel"}, order = 2 },
                [5] = { offset = { 0, 0 }, atts = {"ins2_ub_laser", "ins2_ub_flashlight"}, order = 4 },
	[6] = { offset = { 0, 0 }, atts = {"am_match", "am_magnum"}, order = 6 },
	[4] = { offset = { 0, 0 }, atts = {}, order = 4 },
	[3] = {offset = { 0, 0 },atts = {"pkm_extmag"}, order = 3 },
}
SWEP.CameraAttachmentScale = 1.5
SWEP.MuzzleAttachmentSilenced = "muzzle_flash2"
SWEP.LaserSightModAttachment = 1
SWEP.LaserSightModAttachmentWorld = 1

-- In third person the beam starts from the lens of the fitted laser
SWEP.AttachmentTableOverride = SWEP.AttachmentTableOverride or {}
SWEP.AttachmentTableOverride.ins2_ub_laser = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"}

SWEP.LaserDotISMovement = true

-- MARNAL MENU BEGIN
SWEP.Category = "Armes russes"
SWEP.SubCategory = "Fusils mitrailleurs"
-- MARNAL MENU END

-- MARNAL MUZZLE FIX BEGIN
-- Le modèle monde w_mw_pkm.mdl place muzzle_flash (1) et muzzle_flash2 (2) à l'origine
-- de l'os tag_weapon, au milieu de la boîte de culasse. En troisième personne et chez
-- les autres joueurs, le flash de bouche sortait donc de l'intérieur de l'arme.
-- On part du même os et on avance jusqu'au bout du canon mesuré sur le modèle :
-- canon standard x = 27,6, canon lourd x = 28,6, axe du canon z = 0,63.
-- La vue à la première personne (c_mw_pkm.mdl) est correcte et n'est pas touchée.
-- Si le modèle est corrigé un jour (attachment déjà décalé), ce bloc se désactive seul.
DEFINE_BASECLASS("tfa_gun_base")

SWEP.MarnalWorldMuzzleBone = "tag_weapon"
SWEP.MarnalWorldMuzzleOffsets = {
	[1] = Vector(27.7, 0, 0.63),
	[2] = Vector(28.6, 0, 0.64),
}

function SWEP:MarnalWorldMuzzle(att)
	if not CLIENT or self:IsFirstPerson() then return end

	local offset = self.MarnalWorldMuzzleOffsets[att]
	if not offset then return end

	local bone = self:LookupBone(self.MarnalWorldMuzzleBone)
	local matrix = bone and self:GetBoneMatrix(bone)
	if not matrix then return end

	local origin, angles = matrix:GetTranslation(), matrix:GetAngles()
	local current = self:GetAttachment(att)
	if current and WorldToLocal(current.Pos, angle_zero, origin, angles):LengthSqr() > 1 then return end

	return LocalToWorld(offset, angle_zero, origin, angles), angles
end

function SWEP:MuzzleFlashCustom(spv)
	local pos = self:MarnalWorldMuzzle(self:GetMuzzleAttachment())
	if not pos then return BaseClass.MuzzleFlashCustom(self, spv) end

	local retVal = hook.Run("TFA_MuzzleFlash", self)
	if retVal ~= nil then return retVal end

	local fx = EffectData()
	fx:SetOrigin(pos)
	fx:SetNormal(self:GetOwner():EyeAngles():Forward())
	fx:SetEntity(self)
	-- Attachment 0 : l'effet part de la position ci-dessus et non de l'attachment du modèle.
	fx:SetAttachment(0)

	local mzsil = self:GetStatL("MuzzleFlashEffectSilenced")
	if self:GetSilenced() and mzsil and mzsil ~= "" then
		TFA.Effects.Create(mzsil, fx)
	else
		TFA.Effects.Create(self:GetStatL("MuzzleFlashEffect", self.MuzzleFlashEffect or ""), fx)
	end
end

function SWEP:GetMuzzlePos(ignorepos)
	local pos, ang = self:MarnalWorldMuzzle(self:GetMuzzleAttachment())
	if pos then return {Pos = pos, Ang = ang} end

	return BaseClass.GetMuzzlePos(self, ignorepos)
end

function SWEP:GetTracerOrigin(...)
	local pos = self:MarnalWorldMuzzle(self:GetMuzzleAttachment())
	if pos then return pos end

	return BaseClass.GetTracerOrigin(self, ...)
end
-- MARNAL MUZZLE FIX END

