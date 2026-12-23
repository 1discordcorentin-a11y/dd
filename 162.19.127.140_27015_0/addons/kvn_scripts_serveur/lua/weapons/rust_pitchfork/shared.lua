-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/rust_pitchfork/shared.lua
SWEP.Base = "rust_throwable_melee_base"
SWEP.Category = "TFA Rust Weapons"
SWEP.Spawnable = true
SWEP.AdminSpawnable = false

SWEP.Author = "Darky"
SWEP.PrintName = "Pitchfork"

SWEP.ViewModel = "models/weapons/darky_m/rust/c_pitchfork.mdl"
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/darky_m/rust/w_pitchfork.mdl"
SWEP.HoldType = "crossbow"
SWEP.IronSightHoldTypeOverride = "melee" 

SWEP.ViewModelFOV = 60
SWEP.Weight = 100

SWEP.Type = "Throwable Melee Weapon"

SWEP.SwingHitAnimation = ACT_VM_SWINGHIT

SWEP.Idle_Mode = TFA.Enum.IDLE_LUA




SWEP.Primary.Damage = 40
SWEP.DamageType = DMG_CRUSH 
SWEP.Primary.NumShots	= 1
SWEP.Primary.Automatic			= true
SWEP.Primary.RPM				= 40
SWEP.FiresUnderwater = true
SWEP.Primary.PenetrationMultiplier = 1
SWEP.Primary.Force = 1
SWEP.AllowSprintAttack = true
SWEP.ImpactDecal = "Impact.Concrete"

SWEP.EventTable = {}

SWEP.Primary.ProjectileModel = "models/weapons/darky_m/rust/w_pitchfork.mdl"
SWEP.Primary.ProjectileVelocity = 1000
SWEP.Primary.ProjectileSpin = 0
SWEP.Primary.ProjectileStartAng = 13


SWEP.Primary.ProjectileStickType = 2

SWEP.SoundMats = {
	[MAT_DEFAULT]		= Sound("darky_rust.spear-strike-muted"),
	[MAT_WOOD]			= Sound("darky_rust.spear-strike-muted"),
	[MAT_ALIENFLESH]	= Sound("darky_rust.spear-strike-soft"),
	[MAT_BLOODYFLESH]	= Sound("darky_rust.spear-strike-soft"),
	[MAT_FLESH]			= Sound("darky_rust.spear-strike-soft"),
}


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
		["len"] = 24 * 3.8,
		["dir"] = Vector(0, 0, 0),
		["dmg"] = SWEP.Primary.Damage,
		["dmgtype"] = DMG_CRUSH,
		["delay"] = 0.45,
		["spr"] = true,
		["snd"] = Sound("darky_rust.spear-attack"),
		["snd_delay"] = 0.15,
		["viewpunch"] = Angle(-1, 0.5, 0),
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


