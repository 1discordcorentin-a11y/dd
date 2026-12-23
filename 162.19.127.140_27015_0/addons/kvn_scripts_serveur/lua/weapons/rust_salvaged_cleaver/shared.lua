-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/rust_salvaged_cleaver/shared.lua
SWEP.Base = "rust_throwable_melee_base"
SWEP.Category = "TFA Rust Weapons"
SWEP.Spawnable = true
SWEP.AdminSpawnable = false

SWEP.Author = "Darky"
SWEP.PrintName = "Salvaged Cleaver"

SWEP.ViewModel = "models/weapons/darky_m/rust/c_salvaged_Cleaver.mdl"
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/darky_m/rust/w_salvaged_Cleaver.mdl"
SWEP.HoldType = "knife"
SWEP.IronSightHoldTypeOverride = "melee" 

SWEP.ViewModelFOV = 60
SWEP.Weight = 100

SWEP.Type = "Throwable Melee Weapon"

SWEP.SwingHitAnimation = ACT_VM_SWINGHIT

SWEP.Idle_Mode = TFA.Enum.IDLE_LUA




SWEP.Primary.Damage		= 60
SWEP.DamageType = DMG_CLUB 
SWEP.Primary.NumShots	= 1
SWEP.Primary.Automatic			= true
SWEP.Primary.RPM				= 30
SWEP.FiresUnderwater = true
SWEP.Primary.PenetrationMultiplier = 1
SWEP.Primary.Force = 10
SWEP.AllowSprintAttack = true

SWEP.EventTable = {}

SWEP.Primary.ProjectileModel = "models/weapons/darky_m/rust/w_salvaged_Cleaver.mdl"
SWEP.Primary.ProjectileVelocity = 1900
SWEP.Primary.ProjectileSpin = 900
SWEP.Primary.ProjectileStartAng = -45


SWEP.Primary.ProjectileStickType = 1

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
		["act"] = ACT_VM_MISSLEFT,
		["len"] = 16 * 4,
		["dir"] = Vector(0, 0, 0),
		["dmg"] = SWEP.Primary.Damage,
		["dmgtype"] = DMG_CLUB,
		["delay"] = 0.5,
		["spr"] = true,
		["snd"] = Sound("darky_rust.2handed-cleaver-attack"),
		["snd_delay"] = 0.5,
		["viewpunch"] = Angle(-1, 1.5, 0),
		["end"] = 60/SWEP.Primary.RPM,
		["hull"] = 16,
		["direction"] = "L",
		["hitflesh"] = "",
		["hitworld"] = "",
		["combotime"] = 0,
		["callback"] = function(tbl, wep, tr)
			if tr.Hit then
				wep:SendViewModelAnim(ACT_VM_HITLEFT)
			end
		end,
	},
	
	{
		["act"] = ACT_VM_MISSCENTER,
		["len"] = 16 * 4,
		["dir"] = Vector(0, 0, 0),
		["dmg"] = SWEP.Primary.Damage,
		["dmgtype"] = DMG_CLUB,
		["delay"] = 0.5,
		["spr"] = true,
		["snd"] = Sound("darky_rust.2handed-cleaver-attack"),
		["snd_delay"] = 0.5,
		["viewpunch"] = Angle(-1, 1.5, 0),
		["end"] = 60/SWEP.Primary.RPM,
		["hull"] = 16,
		["direction"] = "F",
		["hitflesh"] = "",
		["hitworld"] = "",
		["combotime"] = 0,
		["callback"] = function(tbl, wep, tr)
			if tr.Hit then
				wep:SendViewModelAnim(ACT_VM_HITCENTER)
			end
		end,
	},

	{
		["act"] = ACT_VM_MISSRIGHT,
		["len"] = 16 * 4,
		["dir"] = Vector(0, 0, 0),
		["dmg"] = SWEP.Primary.Damage,
		["dmgtype"] = DMG_CLUB,
		["delay"] = 0.5,
		["spr"] = true,
		["snd"] = Sound("darky_rust.2handed-cleaver-attack"),
		["snd_delay"] = 0.5,
		["viewpunch"] = Angle(-1, 1.5, 0),
		["end"] = 60/SWEP.Primary.RPM,
		["hull"] = 16,
		["direction"] = "R",
		["hitflesh"] = "",
		["hitworld"] = "",
		["combotime"] = 0,
		["callback"] = function(tbl, wep, tr)
			if tr.Hit then
				wep:SendViewModelAnim(ACT_VM_HITRIGHT)
			end
		end,
	},
	
}

SWEP.AllowSprintAttack = false
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-20, 0, 0)


SWEP.SoundMats = {
	[MAT_DEFAULT]		= Sound("darky_rust.2handed-cleaver-strike"),
	[MAT_WOOD]			= Sound("darky_rust.2handed-cleaver-strike-soft"),
	[MAT_ALIENFLESH]	= Sound("darky_rust.2handed-cleaver-strike-soft"),
	[MAT_BLOODYFLESH]	= Sound("darky_rust.2handed-cleaver-strike-soft"),
	[MAT_FLESH]			= Sound("darky_rust.2handed-cleaver-strike-soft"),
}



