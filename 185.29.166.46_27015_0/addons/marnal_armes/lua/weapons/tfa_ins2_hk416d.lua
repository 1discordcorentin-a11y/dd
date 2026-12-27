-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_ins2_hk416d.lua
SWEP.Base					= "tfa_gun_base"
SWEP.Category				= "TFA Insurgency" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Manufacturer 			= "Heckler & Koch" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author					= "ZACKS" --Author Tooltip
SWEP.Contact				= "" --Contact Info Tooltip
SWEP.Purpose				= "" --Purpose Tooltip
SWEP.Instructions			= "" --Instructions Tooltip
SWEP.Spawnable				= (TFA and TFA.INS2) and true or false -- INSTALL SHARED PARTS
SWEP.AdminSpawnable			= true --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair			= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS 		= false --Draw the crosshair in ironsights?
SWEP.PrintName				= "HK 416D"		-- Weapon name (Shown on HUD)
SWEP.Slot					= 2			-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos				= 73			-- Position in the slot
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight					= 40			-- This controls how "good" the weapon is for autopickup.
SWEP.Type 					= "AR"

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("TFA_INS2.HK416.fp") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound = Sound("TFA_INS2.HK416.tp") -- This is the sound of the weapon, when silenced.
SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = 35 -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = nil --Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize = 0 --Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = true -- Automatic/Semi Auto
SWEP.Primary.RPM = 800 -- This is in Rounds Per Minute / RPM
SWEP.FiresUnderwater = false

--Miscelaneous Sounds
SWEP.IronInSound = Sound("TFA_INS2.IronIn") --Sound to play when ironsighting in?  nil for default
SWEP.IronOutSound = Sound("TFA_INS2.IronOut") --Sound to play when ironsighting out?  nil for default
SWEP.Primary.GLSound = Sound("TFA_INS2_M203.1")
--Silencing
SWEP.CanBeSilenced = false --Can we silence?  Requires animations.
SWEP.Silenced = false --Silenced by default?
-- Selective Fire Stuff
SWEP.SelectiveFire = true --Allow selecting your firemode?
SWEP.DisableBurstFire = false --Only auto/single?
SWEP.OnlyBurstFire = false --No auto, only burst/single?
SWEP.DefaultFireMode = "" --Default to auto or whatev
SWEP.FireModeName = nil --Change to a text value to override it
--Ammo Related
SWEP.Primary.ClipSize = 30 -- This is the size of a clip
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 4 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo = "ar2" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = false --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 0.3 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.2 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.1 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.3 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .019 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .005 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 3 --How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.35 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 3 --How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = 0.4 * (3280.84 * 16) -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 0.8 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 4 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.65 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.8 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 0.87 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed  * 0.8 --Multiply the player's movespeed by this when sighting.
--[[PROJECTILES]]--
SWEP.ProjectileEntity = nil --Entity to shoot
SWEP.ProjectileVelocity = 0 --Entity to shoot's velocity
SWEP.ProjectileModel = nil --Entity to shoot's model
--[[VIEWMODEL]]--
SWEP.ViewModel			= "models/marnal/armes/tfa_416/e6e20a04/v_ins2_hk416d.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 70		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.VMPos = Vector(0.5,-0.5,0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
-- SWEP.VMPos = Vector(0,0,0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0,0,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V = nil
--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/marnal/armes/tfa_416/e6e20a04/w_ins2_hk416d.mdl" -- Weapon world model path
SWEP.Bodygroups_W = nil
SWEP.HoldType = "ar2" -- This is how others view you carrying the weapon. Options include:
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles
SWEP.Offset = {
	Pos = {
		Up = -0.2,
		Right = 1,
		Forward = 4
	},
	Ang = {
		Up = 0,
		Right = -8,
		Forward = 180
	},
	Scale = 1
} --Procedural world model animation, defaulted for CS:S purposes.

SWEP.ThirdPersonReloadDisable = false --Disable third person reload?  True disables.
--[[SCOPES]]--
SWEP.IronSightsSensitivity = 1 --Useful for a RT scope.  Change this to 0.25 for 25% sensitivity.  This is if normal FOV compenstaion isn't your thing for whatever reason, so don't change it for normal scopes.
SWEP.BoltAction = false --Unscope/sight after you shoot?
SWEP.Scoped = false --Draw a scope overlay?
SWEP.ScopeOverlayThreshold = 0.875 --Percentage you have to be sighted in to see the scope.
SWEP.BoltTimerOffset = 0.25 --How long you stay sighted in after shooting, with a bolt action.
SWEP.ScopeScale = 0.5 --Scale of the scope overlay
SWEP.ReticleScale = 0.7 --Scale of the reticle overlay
--GDCW Overlay Options.  Only choose one.
SWEP.Secondary.ScopeTable = nil
--[[SHOTGUN CODE]]--
SWEP.Shotgun = false --Enable shotgun style reloading.
SWEP.ShotgunEmptyAnim = false --Enable emtpy reloads on shotguns?
SWEP.ShotgunEmptyAnim_Shell = true --Enable insertion of a shell directly into the chamber on empty reload?
--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(0.402, -2.412, 0)
SWEP.RunSightsAng = Vector(-13.367, 37.99, -19.698)
--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 70 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightsPos = Vector(-2.642, 0, -0.1)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.IronSightsPos_Kobra = Vector(-2.63, 0, -0.32)
SWEP.IronSightsAng_Kobra = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_Kobra = 70

SWEP.IronSightsPos_EOTech = Vector(-2.63, 0, -0.34)
SWEP.IronSightsAng_EOTech = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_EOTech = 70

SWEP.IronSightsPos_RDS = Vector(-2.63, 0, -0.56)
SWEP.IronSightsAng_RDS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_RDS = 70

SWEP.IronSightsPos_2XRDS = Vector(-2.628, 1, -0.568)
SWEP.IronSightsAng_2XRDS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_2XRDS = 55

SWEP.IronSightsPos_C79 = Vector(-2.628, 1, -0.696)
SWEP.IronSightsAng_C79 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_C79 = 55

SWEP.IronSightsPos_PO4X = Vector(-2.565, 1, -0.225)
SWEP.IronSightsAng_PO4X = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_PO4X = 55

--SWEP.IronSightsPos_MONOC = Vector(-2.63, -2, 0.12)
--SWEP.IronSightsAng_MONOC = Vector(0, 0, 0)

--SWEP.IronSightsPos_AIMOP = Vector(-2.625, -2, 0.2)
--SWEP.IronSightsAng_AIMOP = Vector(0, 0, 0)

--SWEP.IronSightsPos_MINI = Vector(-2.63, -2, -0.02)
--SWEP.IronSightsAng_MINI = Vector(0, 0, 0)

--SWEP.IronSightsPos_OPE = Vector(-2.63, -2, 0.15)
--SWEP.IronSightsAng_OPE = Vector(0, 0, 0)

--SWEP.IronSightsPos_LP = Vector(-2.625, -2, 0)
--SWEP.IronSightsAng_LP = Vector(0, 0, 0)

--SWEP.IronSightsPos_SOLO = Vector(-2.63, -2, 0.018)
--SWEP.IronSightsAng_SOLO = Vector(0, 0, 0)

--SWEP.IronSightsPos_VIP = Vector(-2.63, -2, -0.18)
--SWEP.IronSightsAng_VIP = Vector(0, 0, 0)

SWEP.IronSightsPos_CORP = Vector(-2.63, -1, -0.36)
SWEP.IronSightsAng_CORP = Vector(0, 0, 0)

SWEP.IronSightsPos_PBX = Vector(-2.627, -1, -0.265)
SWEP.IronSightsAng_PBX = Vector(0, 0, 0)

SWEP.IronSightsPos_GL = Vector(-1.15, 0, -2.4)
SWEP.IronSightsAng_GL = Vector(5, 0 ,0)

SWEP.IronSightsPos_Thermal 			= Vector(-2.625, -2, -10.35)
SWEP.IronSightsAng_Thermal 			= Vector(0, 0, 0)
SWEP.Secondary.IronFOV_Thermal 		= 50

SWEP.IronSightsPos_NVPoint = Vector(-4.7, -2, 0)
SWEP.IronSightsAng_NVPoint = Vector(0, 0, -42)
--[[CROUCHING]]--
SWEP.CrouchPos = Vector(0, 1, -1.25)
SWEP.CrouchAng = Vector(0, 0, -15)

--[[INSPECTION]]--
SWEP.InspectPos = Vector(4.8, -2.211, -2.211)
SWEP.InspectAng = Vector(15.477, 24.622, 0)
--[[VIEWMODEL ANIMATION HANDLING]]--
SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.
--[[VIEWMODEL BLOWBACK]]--
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-2,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true --Shoot shells through blowback animations
SWEP.Blowback_Shell_Effect = "RifleShellEject"--Which shell effect to use
--[[VIEWMODEL PROCEDURAL ANIMATION]]--
SWEP.DoProceduralReload = false--Animate first person reload using lua?
SWEP.ProceduralReloadTime = 1 --Procedural reload time?

SWEP.StatusLengthOverride = {
	["base_reload"] = 88 / 30,
	["base_reloadempty"] = 108 / 30,
	["foregrip_reload"] = 60 / 30,
	["foregrip_reloadempty"] = 81 / 30,
    ["gl_reload"] = 60 / 30,
	["gl_reloadempty"] = 81 / 30,
	["glsetup_reload"] = 77 / 31,
} --Changes the status delay of a given animation; only used on reloads.  Otherwise, use SequenceLengthOverride or one of the others
SWEP.SequenceLengthOverride = {
	["foregrip_reload"] = 88 / 30,
	["foregrip_reloadempty"] = 101 / 30,
    ["gl_reload"] = 88 / 30,
	["gl_reloadempty"] = 101 / 30,
	["glsetup_reload"] = 103 / 31,
} --Changes both the status delay and the nextprimaryfire of a given animation
SWEP.SequenceRateOverride = {
	["base_reload"] = 1.4,
	["base_reloadempty"] = 1.3,
	["foregrip_reload"] = 1.4,
	["foregrip_reloadempty"] = 1.3,
    ["gl_reload"] = 1.4,
	["gl_reloadempty"] = 1.3,
} --Like above but changes animation length to a target
SWEP.SequenceRateOverrideScaled = {} --Like above but scales animation length rather than being absolute

SWEP.ProceduralHoslterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3

SWEP.IronSightHoldTypeOverride = "" --This variable overrides the ironsights holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.
SWEP.SprintHoldTypeOverride = "" --This variable overrides the sprint holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintBobMult = 0
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation

SWEP.IronAnimation = {
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_PRIMARYATTACK_1, --Number for act, String/Number for sequence
		["value_empty"] = ACT_VM_PRIMARYATTACK_3
	} --What do you think
}


SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "base_sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}
--[[EFFECTS]]--
--Attachments
SWEP.MuzzleAttachment			= "muzzle" 		-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "shell" 		-- Should be "2" for CSS models or "shell" for hl2 models
SWEP.MuzzleFlashEnabled = true --Enable muzzle flash
SWEP.MuzzleAttachmentRaw = nil --This will override whatever string you gave.  This is the raw attachment number.  This is overridden or created when a gun makes a muzzle event.
SWEP.AutoDetectMuzzleAttachment = false --For multi-barrel weapons, detect the proper attachment?
SWEP.MuzzleFlashEffect = nil --Change to a string of your muzzle flash effect.  Copy/paste one of the existing from the base.
SWEP.SmokeParticle = nil --Smoke particle (ID within the PCF), defaults to something else based on holdtype; "" to disable
SWEP.EjectionSmokeEnabled = false --Disable automatic ejection smoke
--Shell eject override
SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0 --The delay to actually eject things
SWEP.LuaShellEffect = "RifleShellEject" --The effect used for shell ejection; Defaults to that used for blowback
--Tracer Stuff
SWEP.TracerName 		= nil 	--Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		= 3 	--0 disables, otherwise, 1 in X chance
--Impact Effects
SWEP.ImpactEffect = nil--Impact Effect
SWEP.ImpactDecal = nil--Impact Decal
--[[EVENT TABLE]]--

local m_C = math.Clamp

function SWEP:UpdateBeltBG(vm, addAmmo)
	local limit = vm:GetBodygroupCount(vm:FindBodygroupByName("Belt")) - 1

	local target = self:Clip1()

	if addAmmo then
		target = self:Clip1() + self:Ammo1()
	end

	self.Bodygroups_V["Belt"] = m_C(target, 0, limit)
end

function SWEP:UpdateBeltBGOffScreen(vm)
	self:UpdateBeltBG(vm, true)
end

SWEP.EventTable = {
	["glsetup_reload"] = {
		{time = 2 / 30, type = "sound", value = Sound("TFA_INS2.GLBeginReload")},
		{time = 0 / 30, type = "sound", value = Sound("TFA_INS2_M203.OpenBarrel")},
		{time = 26 / 30, type = "sound", value = Sound("TFA_INS2_M203.GrenadeDrop")},
		{time = 40 / 30, type = "sound", value = Sound("TFA_INS2_M203.GrenadeIn")},
		{time = 70 / 30, type = "sound", value = Sound("TFA_INS2_M203.CloseBarrel")},
		{time = 80 / 30, type = "sound", value = Sound("TFA_INS2.Holster")},
	},
}
--[[RENDER TARGET]]--
SWEP.RTMaterialOverride = nil -- Take the material you want out of print(LocalPlayer():GetViewModel():GetMaterials()), subtract 1 from its index, and set it to this.
SWEP.RTOpaque = false -- Do you want your render target to be opaque?
SWEP.RTCode = nil--function(self) return end --This is the function to draw onto your rendertarget
--[[AKIMBO]]--
SWEP.Akimbo = false --Akimbo gun?  Alternates between primary and secondary attacks.
SWEP.AnimCycle = 0 -- Start on the right
--[[ATTACHMENTS]]--

SWEP.ViewModelBoneMods = {
	["A_Foregrip"] = { scale = Vector(0.4, 0.4, 0.4), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_LaserFlashlight"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Optic"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Suppressor"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_GL"] = { scale = Vector(0.7, 0.7, 0.7), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
}

SWEP.WorldModelBoneMods = {
	["ATTACH_Foregrip"] = { scale = Vector(.75, .75, .75), pos = Vector(2.641, 2.052, -0.809), angle = Angle(10, 7, 0) }, -- grip under the left hand
	["ATTACH_Laser"] = { scale =  Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_GL"] = { scale = Vector(.7, .7, .7), pos = Vector(-0.5, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_ModKit"] = { scale = Vector(.85, .85, .85), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
}

SWEP.VElements = {
    ["sights_folded"] = { type = "Model", model = "models/marnal/armes/upgrades/a0fc7afd/a_carryhandle_m4.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.245, 0.159), angle = Angle(0, -90, 0), size = Vector(0.611, 0.611, 0.611), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true},
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	
	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_suppressor_sec2.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
	["suppressor_osprey"] = { type = "Model", model = "models/marnal/armes/upgrades/d22ffe1c/v_osprey.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 2.1, 0.15), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },	
	
	["foregrip"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_foregrip_sec.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["gl"] = { type = "Model", model = "models/marnal/armes/upgrades/a0fc7afd/a_gl_m203.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false},
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 180), size = Vector(0.76, 0.76, 0.76), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(-1, -0.5, -0.75), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	
	["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1.3, 1.3, 1.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam_anpeq15_black"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Stream", rel = "laser_anpeq15_black", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_anpeq15_tan"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam_anpeq15_tan"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Stream", rel = "laser_anpeq15_tan", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	
	["sight_monocle"] =  { type = "Model", model = "models/weapons/mw/common/si_monocle.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_aimop"] =  { type = "Model", model = "models/weapons/mw/common/si_aimop.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_mini"] =  { type = "Model", model = "models/weapons/mw/common/si_mini.mdl", bone = "A_Optic", rel = "mw_rail", pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_operator"] =  { type = "Model", model = "models/weapons/mw/common/si_operator.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_lp945"] =  { type = "Model", model = "models/weapons/mw/common/si_lp945.mdl", bone = "A_Optic", rel = "mw_rail",pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_viper"] =  { type = "Model", model = "models/weapons/mw/common/si_viper.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_corp_combat"] =  { type = "Model", model = "models/weapons/mw/common/si_corp_combat.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_solozero"] =  { type = "Model", model = "models/weapons/mw/common/si_solozero.mdl", bone = "A_Optic", rel = "mw_rail", pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_pbx7"] =  { type = "Model", model = "models/weapons/mw/common/si_pbx7.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["scope_apx"] =  { type = "Model", model = "models/weapons/mw/common/si_apx5.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["mw_rail"] = { type = "Model", model = "models/weapons/mw/common/si_mini_rail.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },

	["sight_thermal"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_thermal_lens"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal_lens.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },	
	
	["optic_shield"] = { type = "Model", model = "models/auditor/r6s/stuff/scar-cqc/attach_rifle-shield.mdl", bone = "A_Optic", rel = "", pos = Vector(-0.1, -1, 6.2), angle = Angle(90, 0, 90), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },		
}

SWEP.WElements = {
    ["sights_folded"] = { type = "Model", model = "models/marnal/armes/upgrades/a0fc7afd/a_carryhandle_m4.mdl", bone = "optic", rel = "", pos = Vector(-5, -3.2, 7), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = true},
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_kobra.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_eotech.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_aimpoint.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1.5, 1.5, 1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_elcan.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
    ["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_magaim.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_sil_sec2.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["foregrip"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_foregrip_sec1.mdl", bone = "ATTACH_Foregrip", rel = "", pos = Vector(2, -1, -2.3), angle = Angle(0, -6, -90), size = Vector(0.7, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["gl"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_m203.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(-4, 1, 1), angle = Angle(180, 180, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(-4, 1, 1), angle = Angle(180, 180, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_elcan.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_po.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	
	["optic_shield"] = { type = "Model", model = "models/auditor/r6s/stuff/scar-cqc/attach_rifle-shield.mdl", bone = "optic", rel = "", pos = Vector(15, 0, 5.5), angle = Angle(6, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
}

SWEP.Attachments = {
	[1] = {atts = {"ins2_br_supp", "ins2_eft_osprey"}},
	[2] = { offset = { 0, 0 }, atts = {"ins2_br_heavy"},},
	[3] = {atts = {"ins2_si_kobra", "ins2_si_eotech", "ins2_si_rds", "ins2_si_2xrds", "ins2_si_c79", "ins2_si_po4x"}},
	[4] = {atts = {"ins2_fg_grip", "ins2_fg_m320", "ins2_fg_m320_smoke"}},
	[5] = {atts = {"ins2_ub_laser", "ins2_laser_anpeq15_black", "ins2_laser_anpeq15_tan"}},
	[6] = { atts = {}, },	
	[99] = {atts = {"am_match", "am_magnum"}},
}
SWEP.AttachmentDependencies = {
	["r6s_optic_shield"] = {"ins2_fg_grip"}
}
SWEP.AttachmentExclusions = {}

SWEP.MuzzleAttachmentSilenced = 1

SWEP.LaserSightModAttachment = 1
SWEP.LaserSightModAttachmentWorld = 4

-- In third person the beam starts from the lens of the fitted laser
SWEP.AttachmentTableOverride = SWEP.AttachmentTableOverride or {}
SWEP.AttachmentTableOverride.ins2_ub_laser = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"}
SWEP.AttachmentTableOverride.ins2_laser_anpeq15_black = {LaserSight_WElement = "laser_anpeq15_black", LaserSightAttachmentWorldName = "Laser", WElements = {laser = {active = false}, laser_anpeq15_black = {active = true}}}
SWEP.AttachmentTableOverride.ins2_laser_anpeq15_tan = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"}

SWEP.LaserDotISMovement = true

SWEP.RiotShield = false
SWEP.RiotShieldCone = 20 --Think of the player's view direction as being the middle of a sector, with the sector's angle being this
SWEP.RiotShieldMaximum = (engine.ActiveGamemode() == "zombiesurvival" and 0.1) or 0.0 --Multiply damage by this for a maximumly effective block
SWEP.RiotShieldImpact = "KILLING_FLOOR2.G18Riot.RiotShieldImpact"
SWEP.RiotShieldCanDeflect = true
SWEP.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 24) or 500
SWEP.RiotShieldDamageTypes = {
	DMG_SLASH,DMG_CLUB,DMG_BULLET
}

DEFINE_BASECLASS( SWEP.Base )

SWEP.StatCache_Blacklist = {
    ["IronSightsPos_RMRCanted"] = true,
    ["IronSightsAng_RMRCanted"] = true,
	["IronSightsPos_MONOC"] = true,
    ["IronSightsAng_MONOC"] = true,
    ["IronSightsPos_AIMOP"] = true,
    ["IronSightsAng_AIMOP"] = true,
    ["IronSightsPos_TA11D"] = true,
    ["IronSightsAng_TA11D"] = true,
    ["IronSightsPos_GL"] = true,
    ["IronSightsAng_GL"] = true,
    ["IronSightsPos_MINI"] = true,
    ["IronSightsAng_MINI"] = true,
    ["IronSightsPos_OPE"] = true,
    ["IronSightsAng_OPE"] = true,
    ["IronSightsPos_LP"] = true,
    ["IronSightsAng_LP"] = true,
    ["IronSightsPos_SOLO"] = true,
    ["IronSightsAng_SOLO"] = true,
    ["IronSightsPos_VIP"] = true,
    ["IronSightsAng_VIP"] = true,
    ["IronSightsPos_LP"] = true,
    ["IronSightsAng_LP"] = true,
    ["IronSightsPos_CORP"] = true,
    ["IronSightsAng_CORP"] = true,
    ["IronSightsPos_PBX"] = true,
    ["IronSightsAng_PBX"] = true,
    ["IronSightsPos_Kobra"] = true,
    ["IronSightsAng_Kobra"] = true,
    ["IronSightsPos_EOTech"] = true,
    ["IronSightsAng_EOTech"] = true,
    ["IronSightsPos_RDS"] = true,
    ["IronSightsAng_RDS"] = true,
    ["IronSightsPos_2XRDS"] = true,
    ["IronSightsAng_2XRDS"] = true,
    ["IronSightsPos_C79"] = true,
    ["IronSightsAng_C79"] = true,
    ["IronSightsPos_PO4X"] = true,
    ["IronSightsAng_PO4X"] = true,
    ["IronSightsPos_Mosin"] = true,
    ["IronSightsAng_Mosin"] = true,
    ["IronSightsPos_MX4"] = true,
    ["IronSightsAng_MX4"] = true,	
    ["IronSightsPos"] = true,
    ["IronSightsAng"] = true,
    ["Secondary.IronFOV"] = true,
    ["SCOPING"] = true,
    ["CYCLEDELAY"] = true,
	["Secondary.IronFOV_MX4"] = true,	
}

SWEP.CurrentSightState = 1

function SWEP:Think2(...)

    if self.Owner:KeyPressed(IN_USE) and self:GetIronSights() then 
		if (!self.editSightTrigger) then
			self.editSightTrigger = true
			timer.Simple(0.5, function()
				if IsValid(self) then self.editSightTrigger = false end
			end)
		else
        if self.CurrentSightState == 1 then 
            self.CurrentSightState = 2
			self.IronSightsPos_MONOC = self.IronSightsPos_NVPoint
			self.IronSightsAng_MONOC = self.IronSightsAng_NVPoint	
			self.IronSightsPos_AIMOP = self.IronSightsPos_NVPoint
			self.IronSightsAng_AIMOP = self.IronSightsAng_NVPoint	
			self.IronSightsPos_MINI = self.IronSightsPos_NVPoint
			self.IronSightsAng_MINI = self.IronSightsAng_NVPoint	
			self.IronSightsPos_OPE = self.IronSightsPos_NVPoint
			self.IronSightsAng_OPE = self.IronSightsAng_NVPoint	
			self.IronSightsPos_LP = self.IronSightsPos_NVPoint
			self.IronSightsAng_LP = self.IronSightsAng_NVPoint	
			self.IronSightsPos_SOLO = self.IronSightsPos_NVPoint
			self.IronSightsAng_SOLO = self.IronSightsAng_NVPoint	
			self.IronSightsPos_VIP = self.IronSightsPos_NVPoint
			self.IronSightsAng_VIP = self.IronSightsAng_NVPoint	
			self.IronSightsPos_CORP = self.IronSightsPos_NVPoint
			self.IronSightsAng_CORP = self.IronSightsAng_NVPoint	
			self.IronSightsPos_PBX = self.IronSightsPos_NVPoint
			self.IronSightsAng_PBX = self.IronSightsAng_NVPoint	
			self.IronSightsPos_Kobra = self.IronSightsPos_NVPoint
			self.IronSightsAng_Kobra = self.IronSightsAng_NVPoint	
			self.IronSightsPos_EOTech = self.IronSightsPos_NVPoint
			self.IronSightsAng_EOTech = self.IronSightsAng_NVPoint	
			self.IronSightsPos_RDS = self.IronSightsPos_NVPoint
			self.IronSightsAng_RDS = self.IronSightsAng_NVPoint	
			self.IronSightsPos_2XRDS = self.IronSightsPos_NVPoint
			self.IronSightsAng_2XRDS = self.IronSightsAng_NVPoint	
			self.IronSightsPos_C79 = self.IronSightsPos_NVPoint
			self.IronSightsAng_C79 = self.IronSightsAng_NVPoint	
			self.IronSightsPos_PO4X = self.IronSightsPos_NVPoint
			self.IronSightsAng_PO4X = self.IronSightsAng_NVPoint	
			self.IronSightsPos = self.IronSightsPos_NVPoint
			self.IronSightsAng = self.IronSightsAng_NVPoint	
            self.IronSightsPos_Mosin = self.IronSightsPos_NVPoint
            self.IronSightsAng_Mosin = self.IronSightsAng_NVPoint	
            self.IronSightsPos_MX4 = self.IronSightsPos_NVPoint
            self.IronSightsAng_MX4 = self.IronSightsAng_NVPoint			
        else 
            self.CurrentSightState = 1
            self.IronSightsPos = Vector(-2.642, 0, -0.1)
            self.IronSightsAng = Vector(0, 0, 0)
            self.IronSightsPos_Kobra = Vector(-2.63, 0, -0.32)
            self.IronSightsAng_Kobra = Vector(0, 0, 0)
            self.IronSightsPos_EOTech = Vector(-2.63, 0, -0.34)
            self.IronSightsAng_EOTech = Vector(0, 0, 0)
            self.IronSightsPos_RDS = Vector(-2.63, 0, -0.56)
            self.IronSightsAng_RDS = Vector(0, 0, 0)
            self.IronSightsPos_2XRDS = Vector(-2.628, 1, -0.568)
            self.IronSightsAng_2XRDS = Vector(0, 0, 0)
            self.IronSightsPos_C79 = Vector(-2.628, 1, -0.696)
            self.IronSightsAng_C79 = Vector(0, 0, 0)
            self.IronSightsPos_PO4X = Vector(-2.565, 1, -0.225)
            self.IronSightsAng_PO4X = Vector(0, 0, 0)
            self.IronSightsPos_CORP = Vector(-2.63, -1, -0.36)
            self.IronSightsAng_CORP = Vector(0, 0, 0)
            self.IronSightsPos_PBX = Vector(-2.627, -1, -0.265)
            self.IronSightsAng_PBX = Vector(0, 0, 0)
		end 
    end 
end

if self:GetIronSights() then
		self.RiotShieldCone = 30
		self.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 24) or 500
	else
		self.RiotShieldCone = 20
		self.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 15) or 40
end

	return BaseClass.Think2(self, ...)
end

SWEP.AttInteractions = {
	["zoom_switch"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, 
		["value"] = "",
		["enabled"] = true 
	}
}

-- Optional external thermal base removed; only mounted TFA accessories are offered.

-- MARNAL MENU BEGIN
SWEP.Category = "Armes allemandes"
SWEP.SubCategory = "Fusils d'assaut"
-- MARNAL MENU END

