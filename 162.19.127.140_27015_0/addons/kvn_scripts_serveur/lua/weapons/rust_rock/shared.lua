-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/rust_rock/shared.lua
SWEP.Base = "rust_throwable_melee_base"
SWEP.Category = "TFA Rust Weapons"
SWEP.Spawnable = true
SWEP.AdminSpawnable = false

SWEP.Author = "Darky"
SWEP.PrintName = "Rock"

SWEP.ViewModel = "models/weapons/darky_m/rust/c_rock2.mdl"
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/darky_m/rust/w_rock.mdl"
SWEP.HoldType = "slam"
SWEP.IronSightHoldTypeOverride = "melee" 

SWEP.SoundMats = {
	[MAT_DEFAULT]		= Sound("darky_rust.rock-strike-1"),
	[MAT_WOOD]			= Sound("darky_rust.hammer_impact_wood"),
	[MAT_ALIENFLESH]	= Sound("darky_rust.rock-strike-2"),
	[MAT_BLOODYFLESH]	= Sound("darky_rust.rock-strike-3"),
	[MAT_FLESH]			= Sound("darky_rust.rock-strike-4"),
}

SWEP.ViewModelFOV = 60
SWEP.Weight = 100

SWEP.Type = "Throwable Melee Weapon"

SWEP.SwingHitAnimation = ACT_VM_SWINGHIT

SWEP.Idle_Mode = TFA.Enum.IDLE_LUA

SWEP.IronInSound = nil


SWEP.Primary.Damage		= 35
SWEP.DamageType = DMG_CLUB 
SWEP.Primary.NumShots	= 1
SWEP.Primary.Automatic			= true
SWEP.Primary.RPM				= 48
SWEP.FiresUnderwater = true
SWEP.Primary.PenetrationMultiplier = 1
SWEP.Primary.Force = 10
SWEP.AllowSprintAttack = true

SWEP.EventTable = {}

SWEP.Primary.ProjectileModel = "models/weapons/darky_m/rust/w_rock.mdl"
SWEP.Primary.ProjectileVelocity = 1000
SWEP.Primary.ProjectileSpin = 900
SWEP.Primary.ProjectileStartAng = -45


SWEP.Primary.ProjectileStickType = 0

SWEP.IronAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "throw",
		["value_empty"] = "throw",
		["delay_to_shoot"] = 0.2
	},	
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "throw_hold",
		["value_empty"] = "throw_hold",
		["is_idle"] = true
	},
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "throw_cancel",
		["value_empty"] = "throw_cancel",
	},	
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ,
		["value"] = "throw_out",
		["delay_to_shoot"] = 0.5,
		["delay_after_shoot"] = 0
	}
}

SWEP.Primary.Attacks = {
	{
		["act"] = ACT_VM_SWINGMISS,
		["len"] = 16 * 3.8,
		["dir"] = Vector(0, 0, 0),
		["dmg"] = SWEP.Primary.Damage,
		["dmgtype"] = DMG_CRUSH,
		["delay"] = 0.53,
		["spr"] = true,
		["snd"] = Sound("darky_rust.rock-attack"),
		["snd_delay"] = 0.05,
		["viewpunch"] = Angle(-1, 1.5, 0),
		["end"] = 60/SWEP.Primary.RPM,
		["hull"] = 16,
		["direction"] = "F",
		["hitflesh"] = "",
		["hitworld"] = "",
		["combotime"] = 0
	}
}

SWEP.AllowSprintAttack = false
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-20, 0, 0)





