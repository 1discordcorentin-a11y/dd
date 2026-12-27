-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_ins2_ddm4v5.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
SWEP.Base				= "tfa_gun_base"
SWEP.Category				= "TFA Insurgency" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Manufacturer 			= "Daniel Defense, United States" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "YukiZ" --Author Tooltip
SWEP.Contact				= "" --Contact Info Tooltip
SWEP.Purpose				= "For Security, Law Enforcement and Personal Defense" --Purpose Tooltip
SWEP.Description				= "A Lighter, Stronger, Better Rifle" --Purpose Tooltip
SWEP.Instructions			= "" --Instructions Tooltip
SWEP.Spawnable				= (TFA and TFA.INS2) and true or false -- INSTALL SHARED PARTS
SWEP.AdminSpawnable			= true --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair			= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS 		        = false --Draw the crosshair in ironsights?
SWEP.PrintName				= "DDM4V5"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 2			-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos				= 10			-- Position in the slot
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 89			-- This controls how "good" the weapon is for autopickup.
SWEP.Type 				= "Long Barrel AR15 For Better Looking And Devastation"

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("TFA_INS2.DDM4V5.1") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound = Sound("TFA_INS2.DDM4V5.2") -- This is the sound of the weapon, when silenced.
SWEP.Primary.GLSound = Sound("TFA_INS2_M203.1")
SWEP.Primary.PenetrationMultiplier = 0.33 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = 34 -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = nil --Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize = 0 --Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = true -- Automatic/Semi Auto
SWEP.Primary.RPM = 800 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Semi = 450 -- RPM for semi-automatic or burst fire.  This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Burst = nil -- RPM for burst fire, overrides semi.  This is in Rounds Per Minute / RPM
SWEP.Primary.DryFireDelay = nil --How long you have to wait after firing your last shot before a dryfire animation can play.  Leave nil for full empty attack length.  Can also use SWEP.StatusLength[ ACT_VM_BLABLA ]
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = true
--Miscelaneous Sounds
SWEP.IronInSound = Sound("TFA_INS2.IronIn") --Sound to play when ironsighting in?  nil for default
SWEP.IronOutSound = Sound("TFA_INS2.IronOut") --Sound to play when ironsighting out?  nil for default
--Silencing
SWEP.CanBeSilenced = false --Can we silence?  Requires animations.
SWEP.Silenced = false --Silenced by default?
-- Selective Fire Stuff
SWEP.SelectiveFire = true --Allow selecting your firemode?
SWEP.DisableBurstFire = true --Only auto/single?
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
SWEP.Primary.KickUp = 0.18 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.175 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.124 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.75 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .0164 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .00232 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 1.95--How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.18 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 4.5--How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = 0.55 * (3280.84 * 16) -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 0.85 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 4 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.8 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.8 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 0.92 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed  * 0.8 --Multiply the player's movespeed by this when sighting.
--[[PROJECTILES]]--
SWEP.ProjectileEntity = nil --Entity to shoot
SWEP.ProjectileVelocity = 0 --Entity to shoot's velocity
SWEP.ProjectileModel = nil --Entity to shoot's model
--[[VIEWMODEL]]--
SWEP.ViewModel			= "models/marnal/armes/weapons/v_ddm4v5.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 70		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.VMPos = Vector(0, 0, -0.25) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
-- SWEP.VMPos = Vector(0,0,0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(-0,0,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CrouchPos    = Vector(-1, 0, -1.25)
SWEP.CrouchAng    = Vector(0, 0, -10)
SWEP.Bodygroups_V = nil --{
	--[0] = 1,
	--[1] = 4,
	--[2] = etc.
--}
--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/marnal/armes/weapons/w_ddm4v5.mdl" -- Weapon world model path
SWEP.Bodygroups_W = nil --{
--[0] = 1,
--[1] = 4,
--[2] = etc.
--}
SWEP.HoldType = "ar2" -- This is how others view you carrying the weapon. Options include:
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles
SWEP.Offset = {
	Pos = {
		Up = -1,
		Right = 0.9,
		Forward = 4
	},
	Ang = {
		Up = -8,
		Right = -8,
		Forward = 180
	},
	Scale = 0.9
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
SWEP.Secondary.UseACOG = false --Overlay option
SWEP.Secondary.UseMilDot = false --Overlay option
SWEP.Secondary.UseSVD = false --Overlay option
SWEP.Secondary.UseParabolic = false --Overlay option
SWEP.Secondary.UseElcan = false --Overlay option
SWEP.Secondary.UseGreenDuplex = false --Overlay option
if surface then
	SWEP.Secondary.ScopeTable = nil --[[
		{
			scopetex = surface.GetTextureID("scope/gdcw_closedsight"),
			reticletex = surface.GetTextureID("scope/gdcw_acogchevron"),
			dottex = surface.GetTextureID("scope/gdcw_acogcross")
		}
	]]--
end
--[SHOTGUN CODE]]--
SWEP.Shotgun = false --Enable shotgun style reloading.
SWEP.ShotgunEmptyAnim = false --Enable emtpy reloads on shotguns?
SWEP.ShotgunEmptyAnim_Shell = true --Enable insertion of a shell directly into the chamber on empty reload?
SWEP.ShellTime = .35 -- For shotguns, how long it takes to insert a shell.
--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(2.5, -1.6, 0)
SWEP.RunSightsAng = Vector(-24, 32, -16)
--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 70 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.

SWEP.IronSightsPos = Vector(-2.625, -2, -0.35)
SWEP.IronSightsAng = Vector(0.0, 0, 0)
SWEP.IronSightsReloadEnabled = false
SWEP.IronSightsReloadLock    = false

SWEP.IronSightsPos_NVPoint = Vector(-4.7, -2, 0)
SWEP.IronSightsAng_NVPoint = Vector(0, 0, -42)

SWEP.IronSightsPos_GL = Vector(-1.2, -3.5, -2.15)
SWEP.IronSightsAng_GL = Vector(2.831, 0.215, 0.05)

SWEP.IronSightsPos_Kobra = Vector(-2.63, -2, -0.1)
SWEP.IronSightsAng_Kobra = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_Kobra = 70

SWEP.IronSightsPos_EOTech = Vector(-2.63, -2, -0.2)
SWEP.IronSightsAng_EOTech = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_EOTech = 70

SWEP.IronSightsPos_RDS = Vector(-2.63, -2, -0.4)
SWEP.IronSightsAng_RDS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_RDS = 70

SWEP.IronSightsPos_2XRDS = Vector(-2.63, -1.5, -0.2)
SWEP.IronSightsAng_2XRDS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_2XRDS = 55

SWEP.IronSightsPos_C79 = Vector(-2.63, -1.5, -0.52)
SWEP.IronSightsAng_C79 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_C79 = 55

SWEP.IronSightsPos_MONOC = Vector(-2.63, -2, 0.12)
SWEP.IronSightsAng_MONOC = Vector(0, 0, 0)

SWEP.IronSightsPos_AIMOP = Vector(-2.625, -2, 0.2)
SWEP.IronSightsAng_AIMOP = Vector(0, 0, 0)

SWEP.IronSightsPos_MINI = Vector(-2.63, -2, -0.02)
SWEP.IronSightsAng_MINI = Vector(0, 0, 0)

SWEP.IronSightsPos_OPE = Vector(-2.63, -2, 0.15)
SWEP.IronSightsAng_OPE = Vector(0, 0, 0)

SWEP.IronSightsPos_LP = Vector(-2.625, -2, 0)
SWEP.IronSightsAng_LP = Vector(0, 0, 0)

SWEP.IronSightsPos_SOLO = Vector(-2.63, -2, 0.018)
SWEP.IronSightsAng_SOLO = Vector(0, 0, 0)

SWEP.IronSightsPos_VIP = Vector(-2.63, -2, -0.18)
SWEP.IronSightsAng_VIP = Vector(0, 0, 0)

SWEP.IronSightsPos_CORP = Vector(-2.63, -2, -0.23)
SWEP.IronSightsAng_CORP = Vector(0, 0, 0)

SWEP.IronSightsPos_PBX = Vector(-2.625, -2, -0.148)
SWEP.IronSightsAng_PBX = Vector(0, 0, 0)

SWEP.IronSightsPos_Thermal 			= Vector(-2.625, -2, -10.35)
SWEP.IronSightsAng_Thermal 			= Vector(0, 0, 0)
SWEP.Secondary.IronFOV_Thermal 		= 50

SWEP.IronSightsPos_RMRCanted = Vector(-4.06, -5, 0.53)
SWEP.IronSightsAng_RMRCanted = Vector(0, 0, -35)
--[[INSPECTION]]--
SWEP.InspectPos = Vector(10, -3.5, 1)
SWEP.InspectAng = Vector(36.34, 55, 39.937)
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
--[[HOLDTYPES]]--
SWEP.IronSightHoldTypeOverride = "" --This variable overrides the ironsights holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.
SWEP.SprintHoldTypeOverride = "" --This variable overrides the sprint holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.
--[[ANIMATION]]--

SWEP.StatusLengthOverride = {
	["base_reload"] = 60 / 30,
	["base_reload_empty"] = 68 / 30,
	["foregrip_reload"] = 60 / 30,
	["foregrip_reload_empty"] = 68 / 30,
    ["gl_reload"] = 60 / 30,
	["gl_reload_empty"] = 45 / 30,
	["glsetup_reload"] = 54 / 31,
} --Changes the status delay of a given animation; only used on reloads.  Otherwise, use SequenceLengthOverride or one of the others
SWEP.SequenceLengthOverride = {
	["foregrip_reload"] = 2.5,
	["foregrip_reload_empty"] = 3.2,
    ["gl_reload"] = 2.5,
	["gl_reload_empty"] = 3.2,
	["glsetup_reload"] = 3,
} --Changes both the status delay and the nextprimaryfire of a given animation
SWEP.SequenceRateOverride = {
	["base_reload"] = 1.45,
	["base_reload_empty"] = 1.55,
	["foregrip_reload"] = 1.45,
	["foregrip_reload_empty"] = 1.55,
    ["gl_reload"] = 1.45,
	["gl_reload_empty"] = 1.55,
	["glsetup_reload"] = 1.1,
} --Like above but changes animation length to a target
SWEP.SequenceRateOverrideScaled = {} --Like above but scales animation length rather than being absolute

SWEP.ProceduralHoslterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3
SWEP.ProceduralHolsterPos = Vector(3, 0, -5)
SWEP.ProceduralHolsterAng = Vector(-40, -30, 10)

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintBobMult = 0
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation
--MDL Animations Below
SWEP.IronAnimation = {
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "ACT_VM_PRIMARYATTACK_1", --Number for act, String/Number for sequence
                ["value_empty"] = "ACT_VM_PRIMARYATTACK_3",
	} --What do you think
}

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "ACT_VM_SPRINT", --Number for act, String/Number for sequence
		["is_idle"] = true,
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
--SWEP.LuaShellModel = "models/phunbase/shells/5_56x45mm.mdl"
SWEP.LuaShellScale = 0.3

--Tracer Stuff
SWEP.TracerName 		= nil 	--Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		= 3 	--0 disables, otherwise, 1 in X chance
--Impact Effects
SWEP.ImpactEffect = nil--Impact Effect
SWEP.ImpactDecal = nil--Impact Decal
--[[EVENT TABLE]]--
SWEP.EventTable = {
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
	["A_Suppressor"] = { scale = Vector(0.6, 0.6, 0.6), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
        ["A_Optic"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, -0) },
	["A_Underbarrel"] = { scale = Vector(1, 1, 1), pos = Vector(0, -1, 0), angle = Angle(0, 0, 0) },
	["A_Foregrip"] = { scale = Vector(0.4, 0.4, 0.4), pos = Vector(0, -0, 0.25), angle = Angle(0, 0, 0) },
        --["A_GL"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(-0.1, 0, 0), angle = Angle(0, 0, 0) },
                ["A_M320"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(-0.1, 0, 0), angle = Angle(0, 0, 0) },
                ["M320_Tube"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(-0.1, -0.5, 0), angle = Angle(0, 0, 0) },
        ["A_Laserflashlight"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(0.8, 1.2, -5.3), angle = Angle(0, 0, -90) }, 
}

SWEP.WorldModelBoneMods = {
	["ATTACH_Muzzle"] = { scale = Vector(.75, .75, .75), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_Laser"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 180) },
	["ATTACH_Foregrip"] = { scale = Vector(0.7, 0.7, 0.7), pos = Vector(1.74, -0.157, -0.403), angle = Angle(0, 0, 0) }, -- grip under the left hand
        ["ATTACH_GL"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }, 
}

SWEP.VElements = {
    ["sights_folded"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/a_carryhandle_ddm4v5.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.4, 0.4, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_suppressor_sec2.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
                ["foregrip"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_foregrip_ins2.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                ["gl"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/a_gl_m320.mdl", bone = "A_GL", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.75, 0.75, 0.75), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false},
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Stream", rel = "laser", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_rail.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },

	["dbal2_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/dbal2/dbal2.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(3, 1.6, 0), angle = Angle(180, 0, 90), size = Vector(0.425, 0.425, 0.425), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["mawl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/mawl/a_mawl_combo.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0.575, -1), angle = Angle(180, -90, 0), size = Vector(0.375, 0.375, 0.375), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["perst3_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/perst3/v_perst3.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.5, 0.1), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["perst4_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/perst4/v_perst4.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.65, 0.1), angle = Angle(-90, -90, 0), size = Vector(.6, .6, .6), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["ls321_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/LS321/v_ls321.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.5, 0.1), angle = Angle(0, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["la5_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/LA5/v_LA5.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.5, 0.1), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["anpeq15_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/peq15_blk/v_anpeq15_blk.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-6, 0.475, -1), angle = Angle(0, 0, 0), size = Vector(0.875, 0.875, 0.875), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["anpeq2_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/ANPEQ2/v_anpeq2.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.5, .1), angle = Angle(0, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["tbl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/TBL/TBL.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.55, 0), angle = Angle(0, 0, 90), size = Vector(.9, .9, .9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	
	
	["ar_stock_base"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/m4v5_stock.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = true },	
	["ar_stock_pdw"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_stock_pdw.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 7), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_stock_ctr"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_stock_ctr.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 7), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_stock_hk"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_stock_hk.mdl", bone = "body", rel = "",  pos = Vector(-0.04, 0.35, 7), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_stock_magpul_gen3"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_stock_magpul_gen3.mdl", bone = "body", rel = "",  pos = Vector(-0.04, 0.35, 7), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
	["ar_hand_base"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/m4v5_barrel.mdl", bone = "", rel = "", pos = Vector(0.4, 0, 0.8), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
	["ar_hand_siv_blk"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_hand_siv_blk.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_hand_ris"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_hand_ris_s.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_hand_moe_blk"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_hand_moe_blk.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_hand_12_25"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_hand_ii_95.mdl", bone = "body", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
	["ar_barrel_370"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_barrel_370.mdl", bone = "", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_barrel_457mm"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_barrel_457mm.mdl", bone = "", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
	["ar_gas_370"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_gas_370.mdl", bone = "", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_gas_457mm"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_gas_457mm.mdl", bone = "", rel = "", pos = Vector(-0.04, 0.35, 8.15), angle = Angle(90, 0, -90), size = Vector(1.08, 1.08, 1.08), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
	["ar_optic_base"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_optic_base.mdl", bone = "", rel = "", pos = Vector(-0.04, 0.5, 7.9), angle = Angle(90, 0, -90), size = Vector(1.12, 1.12, 1.12), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
		["ar_muzzle_mb"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_muzzle_mb.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, -0.5, 2.74), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_muzzle_hill"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_muzzle_hill.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, -0.5, 2.74), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_muzzle_6012"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_muzzle_6012.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, -0.5, 2.74), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_muzzle_kac"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_muzzle_kac.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, -0.5, 2.74), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["ar_muzzle_6012_2"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_muzzle_6012.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 2.6, 0.07), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_osprey"] = { type = "Model", model = "models/marnal/armes/upgrades/d22ffe1c/v_osprey.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 2.1, 0.15), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
		["sight_monocle"] =  { type = "Model", model = "models/weapons/mw/common/si_monocle.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_aimop"] =  { type = "Model", model = "models/weapons/mw/common/si_aimop.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_mini"] =  { type = "Model", model = "models/weapons/mw/common/si_mini.mdl", bone = "A_Optic", rel = "mw_rail", pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_operator"] =  { type = "Model", model = "models/weapons/mw/common/si_operator.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_lp945"] =  { type = "Model", model = "models/weapons/mw/common/si_lp945.mdl", bone = "A_Optic", rel = "mw_rail",pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_viper"] =  { type = "Model", model = "models/weapons/mw/common/si_viper.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_corp_combat"] =  { type = "Model", model = "models/weapons/mw/common/si_corp_combat.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_solozero"] =  { type = "Model", model = "models/weapons/mw/common/si_solozero.mdl", bone = "A_Optic", rel = "mw_rail", pos = Vector(0, -0.3, 0.4), angle = Angle(0, 0, 0), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["sight_pbx7"] =  { type = "Model", model = "models/weapons/mw/common/si_pbx7.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["scope_apx"] =  { type = "Model", model = "models/weapons/mw/common/si_apx5.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bonemerge = false, active = false, bodygroup = {} },
	["mw_rail"] = { type = "Model", model = "models/weapons/mw/common/si_mini_rail.mdl", bone = "A_Optic", rel = "",pos = Vector(0, 0.05, -1.5), angle = Angle(0, 0, 90), size = Vector(0.98, 0.98, 0.98), color = Color(255, 255, 255, 255), surpresslightning = false,active = false, material = "", skin = 0, bodygroup = {} },	

	["ar_fg_rk_1"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ar_fg_rk_1.mdl", bone = "A_Foregrips", rel = "", pos = Vector(0, -1.3, 17), angle = Angle(180, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false }	,
	
		["sight_thermal"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_thermal_lens"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal_lens.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },

	["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(-2, 1.5, 0.1), angle = Angle(0, 0, -90), size = Vector(1.3, 1.3, 1.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam_anpeq15_black"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Stream", rel = "laser_anpeq15_black", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_anpeq15_tan"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-5, 2.3, -1.7), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam_anpeq15_tan"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Stream", rel = "laser_anpeq15_tan", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },		
	
	["sight_rmr_canted"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/sights/reflex/v_canted_rmr.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0, 1.25), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_rmr_canted_lens"] = {type = "Quad", rel = "sight_rmr_canted", bone = "A_RenderReticle", pos = Vector(4, 1.385, 0.58), angle = Angle(90, 0, 0), size = 0.3, draw_func_outer = function(wep,p,a,s) TFA.EFTC.DrawHoloSight(wep, "marnal/armes/scopes/fd68088f/mrs/mrs_reticle_2", nil, p, a, s) end, active = false },
	
	["ak_dop_xhp35"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ak_dop_xhp35.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-7, 1.735, 0.2), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["ak_dop_tbl"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ak_dop_tbl.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-7, 1.735, 0.2), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["ak_dop_peq_15"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ak_dop_peq_15.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(-6, 1.735, 0.2), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["ak_dop_peq_2"] = { type = "Model", model = "models/weapons/m4a1_eft/upgrades/v_upgrades/ak_dop_peq_2.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(-6, 1.735, 0.2), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
}

SWEP.WElements = {
        ["sights_folded"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/w_flipupv5.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0,0), angle = Angle(0, 0, 0), size = Vector(1,1,1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true},
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_kobra.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_eotech.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_aimpoint.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_magaim.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_elcan.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_po.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_sil_sec1.mdl", bone = "ATTACH_Muzzle", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["foregrip"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_foregrip_sec2.mdl", bone = "ATTACH_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(12.874, -0.230, -0.505), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(12.874, -0.230, -0.505), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
                ["gl"] = { type = "Model", model = "models/marnal/armes/ddm4v5/b3e13ca3/w_gl_m320.mdl", bone = "ATTACH_GL", rel = "ref", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
}

SWEP.Attachments = {
	[1] = {atts = {}},	
	[2] = { offset = { 0, 0 }, atts = {"ins2_br_supp", "ins2_eft_osprey"}, order = 1 },
	[3] = { offset = { 0, 0 }, atts = {"ins2_br_heavy"}, order = 1 },
	[7] = { offset = { 0, 0 }, atts = {"ins2_si_kobra", "ins2_si_eotech", "ins2_si_rds", "ins2_si_2xrds", "ins2_si_c79"}, order = 2 },
	[6] = { atts = {}, }, -- canted RMR removed: its model is missing (ERROR)	
	[8] = { offset = { 0, 0 }, atts = {"ins2_fg_grip", "ins2_fg_m320", "ins2_fg_m320_smoke"}, order = 3 },
    [5] = { offset = { 0, 0 }, atts = {"ins2_ub_laser", "ins2_laser_anpeq15_black", "ins2_laser_anpeq15_tan"}, order = 4 },
	[11] = {atts = {}},
	[97] = { atts = {}, },
	[98] = { atts = {}, },
	[99] = { atts = {}, },
}

SWEP.AttachmentDependencies = {	
	["eft_ar_muzzle_hill"] = { "eft_ar_hand_moe_blk", "eft_ar_hand_12_25" },
	["eft_ar_muzzle_6012"] = { "eft_ar_hand_moe_blk","eft_ar_hand_12_25" },
	["eft_ar_muzzle_kac"] = {"eft_ar_hand_moe_blk", "eft_ar_hand_12_25"},	
	["eft_ar_muzzle_mb"] = { "eft_ar_hand_moe_blk", "eft_ar_hand_12_25"},
	["ins2_eft_osprey"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris"},	
	["ins2_eft_osprey"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris"},	
	["ins2_base_sight"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris", "eft_ar_hand_moe_blk", "eft_ar_hand_12_25"},	
	["eft_ar_dop_xhp35"] = { "eft_ar_hand_12_25","eft_ar_hand_ris" },	
	["eft_ar_dop_tbl"] = { "eft_ar_hand_12_25","eft_ar_hand_ris" },	
	["eft_ar_dop_peq_15"] = { "eft_ar_hand_12_25","eft_ar_hand_ris" },	
	["eft_ar_dop_peq_2"] = { "eft_ar_hand_12_25", "eft_ar_hand_ris"},		
	["300blk_mags"] = { "300blk_convert", },
	["devl_9x39_bp"] = { "9x39_convert", },
	["devl_9x39_spp"] = { "9x39_convert", },
	["devl_9x39_sp5"] = { "9x39_convert", },
	["devl_9x39_sp6"] = { "9x39_convert", },
	["devl_9x39_m90x"] = { "9x39_convert", },
	["devl_9x39_ap63"] = { "9x39_convert", },
	["devl_300blk_0-2"] = { "300blk_convert", },
	["devl_300blk_ap"] = { "300blk_convert", },
	["devl_300blk_fmj"] = { "300blk_convert", },
	["devl_300blk_hornady"] = { "300blk_convert", },
	["devl_300blk_sparta"] = { "300blk_convert", },
	["devl_300blk_subsonic"] = { "300blk_convert", },
	}

SWEP.AttachmentExclusions = {
	["ins2_br_supp"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris", "eft_ar_hand_moe_blk", "eft_ar_hand_12_25"  },
	["ins2_eft_osprey"] = {  "eft_ar_hand_moe_blk", "eft_ar_hand_12_25"  },
	["ins2_fg_grip"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris", "eft_ar_hand_moe_blk", "eft_ar_hand_12_25" },	
	["eft_ar_fg_kac"] = { "eft_ar_hand_siv_blk", "eft_ar_hand_ris", "eft_ar_hand_moe_blk", "eft_ar_hand_12_25" },	
	["r6s_muzzle_2"] = {  "eft_ar_hand_moe_blk", "eft_ar_hand_12_25" },
	["r6s_flashhider_2"] = { "eft_ar_hand_moe_blk", "eft_ar_hand_12_25" },	
	["eft_ar_hand_siv_blk"] = { "eft_ar_muzzle_mb", "eft_ar_muzzle_hill", "eft_ar_muzzle_6012", "eft_ar_muzzle_kac" },		
	["eft_ar_hand_ris"] = { "eft_ar_muzzle_mb", "eft_ar_muzzle_hill", "eft_ar_muzzle_6012", "eft_ar_muzzle_kac" },				
	["devl_300blk_0-2"] = { "9x39_convert" },
	["devl_300blk_ap"] = { "9x39_convert" },
	["devl_300blk_fmj"] = { "9x39_convert" },
	["devl_300blk_hornady"] = { "9x39_convert" },
	["devl_300blk_sparta"] = { "9x39_convert" },
	["devl_300blk_subsonic"] = { "9x39_convert" },
	["devl_9x39_ap63"] = { "300blk_convert" },
	["devl_9x39_bp"] = { "300blk_convert" },
	["devl_9x39_m90x"] = { "300blk_convert" },
	["devl_9x39_sp5"] = { "300blk_convert" },
	["devl_9x39_sp6"] = { "300blk_convert" },
	["devl_9x39_spp"] = { "300blk_convert" },
	["devl_556x45_fmj"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_hp"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_m855"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_m855a1"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_m856"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_m856a1"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_m995"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_mk255"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_sost"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_ssa_ap"] = { "300blk_convert", "3x39_convert" },
	["devl_556x45_warmage"] = { "300blk_convert", "3x39_convert" },
}

SWEP.LaserDistance = 500
SWEP.LaserSightModAttachment = 1
SWEP.LaserSightModAttachmentWorld = 7 -- "laser" attachment of the world model
SWEP.LaserDotISMovement = true
SWEP.AttachmentTableOverride = {
	["ins2_laser_anpeq15_black"] = {LaserSight_WElement = "laser_anpeq15_black", LaserSightAttachmentWorldName = "Laser", WElements = {laser = {active = false}, laser_anpeq15_black = {active = true}}},
	["ins2_laser_anpeq15_tan"] = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"},
	["ins2_ub_laser"] = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"},
	["eft_ar_hand_siv_blk"] = {
		["VElements"] = {
			["sights_folded"] = {
				["active"] = false
			},
			["ar_gas_370"] = {
				["active"] = true
			},
			["ar_barrel_370"] = {
				["active"] = true
			},
			["ar_muzzle_6012_2"] = {
				["active"] = true
			},
		},
	},
	["eft_ar_hand_ris"] = {
		["VElements"] = {
			["sights_folded"] = {
				["active"] = false
			},
			["ar_gas_370"] = {
				["active"] = true
			},
			["ar_barrel_370"] = {
				["active"] = true
			},
			["ar_muzzle_6012_2"] = {
				["active"] = true
			},
		},
	},
	["eft_ar_hand_moe_blk"] = {
		["VElements"] = {
			["sights_folded"] = {
				["active"] = false
			},
		},
	},
	["eft_ar_hand_12_25"] = {
		["VElements"] = {
			["sights_folded"] = {
				["active"] = false
			},
		},
	},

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
    ["CYCLEDELAY"] = true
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
            self.IronSightsPos = Vector(-2.625, -2, -0.35)
            self.IronSightsAng = Vector(0.0, 0, 0)
            self.IronSightsPos_Kobra = Vector(-2.63, -2, -0.1)
            self.IronSightsAng_Kobra = Vector(0, 0, 0)
            self.IronSightsPos_EOTech = Vector(-2.63, -2, -0.2)
            self.IronSightsAng_EOTech = Vector(0, 0, 0)
            self.IronSightsPos_RDS = Vector(-2.63, -2, -0.4)
            self.IronSightsAng_RDS = Vector(0, 0, 0)
            self.IronSightsPos_2XRDS = Vector(-2.63, -1.5, -0.2)
            self.IronSightsAng_2XRDS = Vector(0, 0, 0)
            self.IronSightsPos_C79 = Vector(-2.63, -1.5, -0.52)
            self.IronSightsAng_C79 = Vector(0, 0, 0)
            self.IronSightsPos_MONOC = Vector(-2.63, -2, 0.12)
            self.IronSightsAng_MONOC = Vector(0, 0, 0)
            self.IronSightsPos_AIMOP = Vector(-2.625, -2, 0.2)
            self.IronSightsAng_AIMOP = Vector(0, 0, 0)
            self.IronSightsPos_MINI = Vector(-2.63, -2, -0.02)
            self.IronSightsAng_MINI = Vector(0, 0, 0)
            self.IronSightsPos_OPE = Vector(-2.63, -2, 0.15)
            self.IronSightsAng_OPE = Vector(0, 0, 0)
            self.IronSightsPos_LP = Vector(-2.625, -2, 0)
            self.IronSightsAng_LP = Vector(0, 0, 0)
            self.IronSightsPos_SOLO = Vector(-2.63, -2, 0.018)
            self.IronSightsAng_SOLO = Vector(0, 0, 0)
            self.IronSightsPos_VIP = Vector(-2.63, -2, -0.18)
            self.IronSightsAng_VIP = Vector(0, 0, 0)
            self.IronSightsPos_CORP = Vector(-2.63, -2, -0.23)
            self.IronSightsAng_CORP = Vector(0, 0, 0)
            self.IronSightsPos_PBX = Vector(-2.625, -2, -0.148)
            self.IronSightsAng_PBX = Vector(0, 0, 0)			
		end 
    end 
end

	return BaseClass.Think2(self, ...)
end

------------[[THERMAL SCOPE]]------------
function SWEP:OnRemove(...)
	self.ClearThermals()

	return BaseClass.OnRemove(self, ...)
end

local DefMats = {}
local DefClrs = {}

-- A most likely futile attempt to make things faster
local pairs = pairs
local string = string
local render = render

local ColorTab = 
{
	[ "$pp_colour_addr" 	  ] = 0,
	[ "$pp_colour_addg" 	  ] = 0,
	[ "$pp_colour_addb"		  ] = 0,
	[ "$pp_colour_brightness" ] = 0,
	[ "$pp_colour_contrast"   ] = 1,
	[ "$pp_colour_colour" 	  ] = 0,
	[ "$pp_colour_mulr" 	  ] = 0,
	[ "$pp_colour_mulg" 	  ] = 0,
	[ "$pp_colour_mulb" 	  ] = 0,
}

-- This is where we replace the entities' materials
-- This is so unoptimized it's almost painful : (
local function XRayMat()

	for k,v in pairs( ents.GetAll() ) do
	
		if string.sub( (v:GetModel() or "" ), -3) == "mdl" then -- only affect models
		
			-- Inefficient, but not TOO laggy I hope
			local r = v:GetColor().r
			local g = v:GetColor().g
			local b = v:GetColor().b
			local a = v:GetColor().a
			if (a > 0) then
				
				local entmat = v:GetMaterial()

				if v:IsNPC() or v:IsPlayer() then -- It's alive!
					
						if not (r == 255 and g == 255 and b == 255 and a == 255) then -- Has our color been changed?
							DefClrs[ v ] = Color( r, g, b, a )  -- Store it so we can change it back later
							v:SetColor( 255, 255, 255, 255 ) -- Set it back to what it should be now
						end
						
						if entmat ~= "models/marnal/armes/weapons/iw4/attachments/thermal/living" then -- Has our material been changed?
							DefMats[ v ] = entmat -- Store it so we can change it back later
							v:SetMaterial( "models/marnal/armes/weapons/iw4/attachments/thermal/living" ) -- The xray matierals are designed to show through walls
						end
				end
			end
		
		end

	end
		
end


-- This is where we do the post-processing effects.
local function XRayFX() 

	-- Colormod
	DrawColorModify( ColorTab ) 
	
	-- Bloom
	DrawBloom(	0,  		-- Darken
 				1,			-- Multiply
 				1, 			-- Horizontal Blur
 				1, 			-- Vertical Blur
 				0, 			-- Passes
 				0, 			-- Color Multiplier
 				0, 			-- Red
 				0, 			-- Green
 				0 ) 		-- Blue
	
end 

function SWEP:ClearThermals()
hook.Remove( "RenderScene", "XRay_ApplyMats" )
hook.Remove( "RenderScreenspaceEffects", "XRay_RenderModify" )
		
		-- Set colors and materials back to normal
		for ent,mat in pairs( DefMats ) do
			if ent:IsValid() then
				ent:SetMaterial( MarnalPackChemins.Material(mat) )
			end
		end
		
		for ent,clr in pairs( DefClrs ) do
			if ent:IsValid() then
				ent:SetColor( clr.r, clr.g, clr.b, clr.a )
			end
		end
		
		-- Clean up our tables in place: DrawHUD calls this every frame.
		table.Empty( DefMats )
		table.Empty( DefClrs )
end

function SWEP:Think()
	BaseClass.Think(self)
	if stat == TFA.Enum.STATUS_HOLSTER then
		self.ClearThermals()
		issighting = false
		self:SetIronSightsRaw(false)
	end
end

-- Texture IDs, map name and map list never change: resolve them once, not every frame.
local JAV_NOISE, THERMAL_FRIENDLY, mymap
local hostilenpcmaps = {
	["gm_lasers"] = true,
	["gm_locals"] = true,
	["gm_raid"] = true,
	["gm_slam"] = true
}

function SWEP:DrawHUD()
-- Inspection Derma
self:DoInspectionDerma()
-- 3D2D Ammo
self:DrawHUDAmmo() --so it's swappable easily
JAV_NOISE = JAV_NOISE or surface.GetTextureID("models/marnal/armes/weapons/iw4/attachments/thermal/noise")
local SH = (ScrH()/200)
local SW = (ScrW()/200)
local ST = (SW*SH)
THERMAL_FRIENDLY = THERMAL_FRIENDLY or surface.GetTextureID("models/marnal/armes/weapons/iw4/attachments/thermal/flare")
if not mymap then
	mymap = game.GetMap()
end
	if self:GetIronSightsRaw() == true and self:GetStat("ThermalVision") and (self.IronSightsProgress > self:GetStat("ScopeOverlayThreshold")) and self:GetSprinting() == false and stat != TFA.Enum.STATUS_RELOADING and stat != TFA.Enum.STATUS_DRAW then
		hook.Add( "RenderScene", "XRay_ApplyMats", XRayMat ) -- We need to call this every frame in singleplayer, otherwise the server would make the materials reset
		hook.Add( "RenderScreenspaceEffects", "XRay_RenderModify", XRayFX )
		surface.SetDrawColor( 0, 255,0, 255 )
        surface.SetTexture(JAV_NOISE)
        surface.DrawTexturedRect( 0, 0, ScrW(),ScrH() )
		DrawMotionBlur( 0.2, 0.75, 0.01)
		
		--Friendly thermal dot
		for k,v in pairs( ents.GetAll() ) do
			if v:IsNPC() or v:IsPlayer() then
			
				local tarpos = v:GetPos() + v:OBBCenter()
				local post = tarpos:ToScreen()
				local SelfPos=self:GetPos()
				local Distz=((SelfPos.z)-(tarpos.z))
				local Dist = ((SelfPos)-(tarpos))
				local asqrd = ((Dist.y)^2)
				local bsqrd = ((Dist.x)^2)
				local csqrd = (asqrd+bsqrd)
				local Disttot = math.sqrt(csqrd)
				
				local fnd = {}
				fnd.start = self.Owner:GetShootPos()
				fnd.endpos = v:GetPos()
				fnd.filter = self.Owner
				fnd.mins = Vector( 1,1,1 ) 
				fnd.maxs = Vector( 1,1,1 )
				fnd.mask = MASK_SHOT_HULL
				local tr = util.TraceHull(fnd)
				
				if IsFriendEntityName(v:GetClass()) and not hostilenpcmaps[mymap] and IsValid(tr.Entity) then
					
					surface.SetDrawColor( 255, 255, 255, 255 * math.sin(CurTime() * 35) )
					surface.SetTexture(THERMAL_FRIENDLY)
					--print (post.x)
					--print (ST)
					--print (Disttot)
					surface.DrawTexturedRect((post.x - (ST*1.25)) ,(post.y - (ST*2.0)),(ST*2.5),(ST*2.5))
				end
			end
		end
	else
		self.ClearThermals()

	end

end

-- MARNAL MENU BEGIN
SWEP.Category = "Armes boutique"
SWEP.SubCategory = "Fusils d'assaut"
-- MARNAL MENU END

