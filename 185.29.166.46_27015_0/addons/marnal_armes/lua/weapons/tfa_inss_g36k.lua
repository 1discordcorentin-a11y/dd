-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_inss_g36k.lua
SWEP.Base = "tfa_gun_base" -- Marnal: installed TFA base only
SWEP.Category				= "TFA Insurgency" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Manufacturer = "Heckler & Koch, Germany" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Description = "Developed As The Short Carbine Variant And Also Retained The Ability To Attach AG36 Grenade Launcher"
SWEP.Author				= "YukiZ" --Author Tooltip
SWEP.Contact				= "" --Contact Info Tooltip
SWEP.Purpose				= "Mid Range Combats That The Full Size Couldn't Handle" --Purpose Tooltip
SWEP.Instructions				= "" --Instructions Tooltip
SWEP.Spawnable				= (TFA and TFA.INS2) and true or false -- INSTALL SHARED PARTS
SWEP.AdminSpawnable			= true --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair			= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS = false --Draw the crosshair in ironsights?
SWEP.PrintName				= "G36K"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 2			-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos				= 73			-- Position in the slot
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 30			-- This controls how "good" the weapon is for autopickup.
SWEP.Type                                                              = "The Epic Rifle As Same As HK416"

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("TFA_INSS.G36K.1") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound = Sound("TFA_INSS.G36K.2") -- This is the sound of the weapon, when silenced.
SWEP.Primary.GLSound = Sound("TFA_INS2_M203.1")
SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = 34 -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = nil --Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize = 0 --Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = true -- Automatic/Semi Auto
SWEP.Primary.RPM = 750 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Semi = 550 -- RPM for semi-automatic or burst fire.  This is in Rounds Per Minute / RPM
SWEP.Primary.DryFireDelay = nil --How long you have to wait after firing your last shot before a dryfire animation can play.  Leave nil for full empty attack length.  Can also use SWEP.StatusLength[ ACT_VM_BLABLA ]
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = false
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
SWEP.DefaultFireMode = "Automatic" --Default to auto or whatev
SWEP.FireModeName = nil --Change to a text value to override it
SWEP.FireModes = {"Automatic", "Single"}
--Ammo Related
SWEP.Primary.ClipSize = 30 -- This is the size of a clip
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 4 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo = "ar2" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = false --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 0.198 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.191 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.1 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.75 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .023 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .00195 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 2.1--How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.2 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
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
SWEP.MoveSpeed = 0.9 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed * 0.8 --Multiply the player's movespeed by this when sighting.
--[[PROJECTILES]]--
SWEP.ProjectileEntity = nil --Entity to shoot
SWEP.ProjectileVelocity = 0 --Entity to shoot's velocity
SWEP.ProjectileModel = nil --Entity to shoot's model
--[[VIEWMODEL]]--
SWEP.ViewModel			= "models/marnal/armes/weapons/v_inss_g36k.mdl" --Viewmodel path
--SWEP.ViewModel			= "models/marnal/armes/weapons/decompiled 0.71/compiled 0.71/models/weapons/v_inss_g36k.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 70		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.VMPos = Vector(-0.5,0,0.8) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0,0,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
--SWEP.VMPos = Vector(-16.5,-30,0.8) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
--SWEP.VMAng = Vector(0,-110,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CrouchPos    = Vector(-1.5, 0, -0.2)
SWEP.CrouchAng    = Vector(0, 0, -10)
SWEP.Bodygroups_V = nil --{
	--[0] = 1,
	--[1] = 4,
	--[2] = etc.
--}
--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/marnal/armes/weapons/g36k/w_m4a1.mdl" -- Weapon world model path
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
		Up = -1.25,
		Right = 1,
		Forward = 4.85
	},
	Ang = {
		Up = 0,
		Right = -12,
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
--[[SHOTGUN CODE]]--
SWEP.Shotgun = false --Enable shotgun style reloading.
SWEP.ShotgunEmptyAnim = false --Enable emtpy reloads on shotguns?
SWEP.ShotgunEmptyAnim_Shell = true --Enable insertion of a shell directly into the chamber on empty reload?
SWEP.ShellTime = .35 -- For shotguns, how long it takes to insert a shell.
--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(1.5, 0, 4)
SWEP.RunSightsAng = Vector(-20, 0, 10)
SWEP.SafetyPos = Vector(7, -6, -1)
SWEP.SafetyAng = Vector(-12, 54, -12)
--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 80 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightsPos = Vector(-3.225, -3, 1.04)
SWEP.IronSightsAng = Vector(-0.0, -0.00, 0)
SWEP.IronSightsReloadEnabled = true
SWEP.IronSightsReloadLock    = false

SWEP.IronSightsPos_GL = Vector(-1.76, -3, 1.14)
SWEP.IronSightsAng_GL = Vector(-3.5, 1.00, -3)

SWEP.IronSightsPos_553 = Vector(-3.24, 0, 0.262)
SWEP.IronSightsAng_553 = Vector(0,0,0)
SWEP.Secondary.IronFOV_553 = 80

SWEP.IronSightsPos_XPS3 = Vector(-3.24, 0, 0.47)
SWEP.IronSightsAng_XPS3 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_XPS3 = 80

SWEP.IronSightsPos_EXPS3 = Vector(-3.24, 0, -0.15)
SWEP.IronSightsAng_EXPS3 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_EXPS3 = 80

SWEP.IronSightsPos_UH1 = Vector(-3.24, 0, -0.12)
SWEP.IronSightsAng_UH1 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_UH1 = 80

SWEP.IronSightsPos_1P87 = Vector(-3.24, 0, -0.4)
SWEP.IronSightsAng_1P87 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_1P87 = 80

SWEP.IronSightsPos_HS401G5 = Vector(-3.24, 0, 0.12)
SWEP.IronSightsAng_HS401G5 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_HS401G5 = 80

SWEP.IronSightsPos_M4 = Vector(-3.235, 0, 0.33)
SWEP.IronSightsAng_M4 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_M4 = 80

SWEP.IronSightsPos_OKP7 = Vector(-3.099, 0, 0.43)
SWEP.IronSightsAng_OKP7 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_OKP7 = 80

SWEP.IronSightsPos_SRS = Vector(-3.24, 0, -0.13)
SWEP.IronSightsAng_SRS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_SRS = 80

SWEP.IronSightsPos_MRS = Vector(-3.23, 0, 0.05)
SWEP.IronSightsAng_MRS = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_MRS = 80

SWEP.IronSightsPos_PILAD = Vector(-3.24, 0, 0.08)
SWEP.IronSightsAng_PILAD = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_PILAD = 80

SWEP.IronSightsPos_COBRA = Vector(-3.24, 0, -0.27)
SWEP.IronSightsAng_COBRA = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_COBRA = 80

SWEP.IronSightsPos_PK06 = Vector(-3.24, 0, 0.49)
SWEP.IronSightsAng_PK06 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_PK06 = 80

SWEP.IronSightsPos_FF3 = Vector(-3.24, 0, 0.78)
SWEP.IronSightsAng_FF3 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_FF3 = 80

SWEP.IronSightsPos_T1 = Vector(-3.24, 0, 0.7)
SWEP.IronSightsAng_T1 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_T1 = 80

SWEP.IronSightsPos_RMR = Vector(-3.242, 0, -0.18)
SWEP.IronSightsAng_RMR = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_RMR = 80

SWEP.IronSightsPos_ROMEO = Vector(-3.24, 0, -0.05)
SWEP.IronSightsAng_ROMEO = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_ROMEO = 80

SWEP.IronSightsPos_DP = Vector(-3.24, 0, 0.5)
SWEP.IronSightsAng_DP = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_DP = 80

SWEP.IronSightsPos_ELCAN = Vector(-3.23, -2, -0.07)
SWEP.IronSightsAng_ELCAN = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_ELCAN = 65
SWEP.Secondary.ScopeZoom_ELCAN = 4

--SWEP.IronSightsPos_PS320 = Vector(-2.49, -0.5, 0.425)
--SWEP.IronSightsAng_PS320 = Vector(0, 0, 0)
--SWEP.Secondary.ScopeZoom_PS320 = 6

SWEP.IronSightsPos_HAMR = Vector(-3.233, -2, -0.17)
SWEP.IronSightsAng_HAMR = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_HAMR = 65

SWEP.IronSightsPos_BRAVO4 = Vector(-3.231, -2, 0.069)
SWEP.IronSightsAng_BRAVO4 = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_BRAVO4 = 65

SWEP.IronSightsPos_PRISM = Vector(-3.233, -2, -0.13)
SWEP.IronSightsAng_PRISM = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_PRISM = 70

SWEP.IronSightsPos_PRISM2X = Vector(-3.233, -2, 0.268)
SWEP.IronSightsAng_PRISM2X = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_PRISM2X = 70

SWEP.IronSightsPos_TA01NSN = Vector(-3.23, -2, -0.07)
SWEP.IronSightsAng_TA01NSN = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_TA01NSN = 65

SWEP.IronSightsPos_TA11D = Vector(-3.232, -2, -0.16)
SWEP.IronSightsAng_TA11D = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_TA11D = 65

SWEP.IronSightsPos_VUDU = Vector(-3.286, -2, 0.24)
SWEP.IronSightsAng_VUDU = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_VUDU = 65
SWEP.Secondary.ScopeZoom_VUDU = 1

SWEP.IronSightsPos_REAPIR = Vector(-3.234, -1, -0.065)
SWEP.IronSightsAng_REAPIR = Vector(0, 0, 0)

SWEP.IronSightsPos_VULCAN = Vector(-3.235, -3, -0.229)
SWEP.IronSightsAng_VULCAN = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_VULCAN = 65

SWEP.Secondary.IronFOV_Reflex = 46
SWEP.IronViewModelFOV_Reflex = 75
SWEP.IronSightsPos_Reflex = Vector(-3.235, -2, 0.5)
SWEP.IronSightsAng_Reflex = Vector(0, 0, 0)

SWEP.Secondary.IronFOV_AssaultScope = 13
SWEP.IronViewModelFOV_AssaultScope = 87
SWEP.IronSightsPos_AssaultScope = Vector(-3.235, 0, 0.5)
SWEP.IronSightsAng_AssaultScope = Vector(0, 0, 0)

SWEP.IronSightsPos_RMRCanted = Vector(-4.68, -1.5, 0.88)
SWEP.IronSightsAng_RMRCanted = Vector(0, 0, -34)

SWEP.IronSightsPos_NVPoint = Vector(-5.8, 2.5, 0.5)
SWEP.IronSightsAng_NVPoint = Vector(0, 0, -40)

--[[INSPECTION]]--
SWEP.InspectPos = Vector(8, -5.5, 2)
SWEP.InspectAng = Vector(36, 55, 40)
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
	["base_reload"] = 94 / 35.1,
	["base_reloadempty"] = 120 / 35.36,
	["foregrip_reload"] = 94 / 35.1,
	["foregrip_reloadempty"] = 120 / 35.86,
                ["gl_reload"] = 94 / 35.1,
	["gl_reloadempty"] = 120 / 35.86,
} --Changes the status delay of a given animation; only used on reloads.  Otherwise, use SequenceLengthOverride or one of the others

SWEP.SequenceLengthOverride = {
	["foregrip_reload"] = 3.2,
	["foregrip_reloadempty"] = 3.6,
    ["gl_reload"] = 3,
	["gl_reloadempty"] = 3.6,
} --Changes both the status delay and the nextprimaryfire of a given animation

SWEP.SequenceRateOverride = {
	["base_reload"] = 1.3,
	["base_reloadempty"] = 1.35,
	["base_ready"] = 1.35,
	["foregrip_reload"] = 1.3,
	["foregrip_reloadempty"] = 1.35,
	["gl_reload"] = 1.3,
	["gl_reloadempty"] = 1.35,	
} --Like above but changes animation length to a target
SWEP.SequenceRateOverrideScaled = {} --Like above but scales animation length rather than being absolute

SWEP.ProceduralHoslterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3
SWEP.ProceduralHolsterPos = Vector(3, 0, -5)
SWEP.ProceduralHolsterAng = Vector(-40, -30, 10)

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintBobMult = 0
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation
--MDL Animations Below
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
SWEP.LuaShellScale = 0.3
--Tracer Stuff
SWEP.TracerName 		= nil 	--Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		= 3 	--0 disables, otherwise, 1 in X chance
--Impact Effects
SWEP.ImpactEffect = nil--Impact Effect
SWEP.ImpactDecal = nil--Impact Decal
--[[EVENT TABLE]]--
--example:
--SWEP.EventTable = {
--	[ACT_VM_RELOAD] = {
--		{ ["time"] = 0.1, ["type"] = "lua", ["value"] = function( wep, viewmodel ) end, ["client"] = true, ["server"] = true},
--		{ ["time"] = 0.1, ["type"] = "sound", ["value"] = Sound("x") }
--	}
--}
--[[RENDER TARGET]]--
SWEP.RTMaterialOverride = nil -- Take the material you want out of print(LocalPlayer():GetViewModel():GetMaterials()), subtract 1 from its index, and set it to this.
SWEP.RTOpaque = false -- Do you want your render target to be opaque?
SWEP.RTCode = nil--function(self) return end --This is the function to draw onto your rendertarget
--[[AKIMBO]]--
SWEP.Akimbo = false --Akimbo gun?  Alternates between primary and secondary attacks.
SWEP.AnimCycle = 0 -- Start on the right

SWEP.ChosenReticle = {}
DEFINE_BASECLASS( SWEP.Base )

local function drawFuncUni()
	if TFA.EFT and TFA.EFT.DrawHoloSight then
		local drawFunc = TFA.EFT.DrawHoloSight

		return function(wep, p, a, s)
			local reticles = wep:GetStat("SwitchableReticles", {})
			if #reticles <= 0 then return end

			local activeelem = wep:GetStat("EFT_SightVElement")
			if not activeelem then return end

			local result = reticles[wep.ChosenReticle[activeelem] or 1]
			if not result then return end

			drawFunc(wep, result, activeelem, p, a, s)
		end
	end

	return nil
end

function SWEP:CycleReticle()
	local tbl = self:GetStat("SwitchableReticles", {})
	if #tbl <= 0 then return end

	local activeelem = self:GetStat("EFT_SightVElement")
	if not activeelem then return end

	if not self.ChosenReticle[activeelem] then
		self.ChosenReticle[activeelem] = 1
	end

	self.ChosenReticle[activeelem] = self.ChosenReticle[activeelem] + 1

	if self.ChosenReticle[activeelem] > #tbl then
		self.ChosenReticle[activeelem] = 1
	end

	self:EmitSound("TFA_EFT.FlashlightOn")
end

function SWEP:CycleFireMode(...)
	if self:GetIronSights() and self:GetStat("SwitchableReticles") then
		self:CallOnClient("CycleReticle")

		self:SetStatus(TFA.GetStatus("firemode"))
		self:SetStatusEnd(CurTime() + 0.25)

		return
	end

	return BaseClass.CycleFireMode(self, ...)
end

--[[ATTACHMENTS]]--

SWEP.ViewModelBoneMods = {
	["A_Optic"] = { scale = Vector(1,1,1), pos = Vector(0, 0, -0), angle = Angle(0, 0, 0) },
	["A_Suppressor"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(-0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Foregrip"] = { scale = Vector(0.3, 0.3, 0.3), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
                ["A_LaserFlashlight"] = { scale = Vector(1,1,1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
                ["A_GL"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },           
                ["b_wpn_gl_round"] = { scale = Vector(0.98, 0.98, 0.98), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
                ["b_wpn_gl_casing"] = { scale = Vector(0.98, 0.98, 0.98), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
}

SWEP.WorldModelBoneMods = {
	["ATTACH_Muzzle"] = { scale = Vector(.75, .75, .75), pos = Vector(-1, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_Laser"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ATTACH_Foregrip"] = { scale = Vector(.75, .75, .75), pos = Vector(1.492, -0.135, 0.083), angle = Angle(0, 0, 0) }, -- grip under the left hand
                ["ATTACH_GL"] = { scale = Vector(0.8, 0.8, 0.8), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }, 
}

SWEP.VElements = {
                ["barrel"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/a_standard4_g36k.mdl", bone = "A_Underbarrel", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
                ["rail"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/a_standard5_g36k.mdl", bone = "A_Underbarrel", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["foregrip"] = { type = "Model", model = "models/marnal/armes/foregrip/a_foregrip_sec.mdl", bone = "A_Foregrips", rel = "", pos = Vector(0, -0.035, -0.8), angle = Angle(0, 90, 0), size = Vector(0.5, 0.5, 0.5), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                ["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0.5), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,	
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,	
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,	
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },	
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },	
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },	
	["suppressor"] = { type = "Model", model = "models/marnal/armes/suppressors/a_suppressor_sec.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-1, -1, -1), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
	
                ["gl"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/a_standard6_g36k.mdl", bone = "A_Underbarrel", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
				
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_rail.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-0, 0, 0), angle = Angle(0, 0, 180), size = Vector(0.76, 0.76, 0.76), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(0, -0, -0.0), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
   ["laser_anpeq15_m952v"] = { type = "Model", model = "models/weapons/insurgency_sandstorm/upgrades/sandstorm_flashlight_laser_rail.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(1.8,1.2,1), angle = Angle(0, 0, 180), size = Vector(1,1,1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_beam_anpeq15_m952v"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_Beam", rel = "laser", pos = Vector(-0, -1.75, 0.57), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
                ["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_rail.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 180), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
				
	["dbal2_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/dbal2/dbal2.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.5, -0.04, -0.1), angle = Angle(0, 180, 90), size = Vector(0.45, 0.45, 0.45), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["perst4_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/perst4/v_perst4.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.5, -0.2, 0), angle = Angle(-90, 0, 90), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },				
    ["perst3_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/perst3/v_perst3.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(1.5, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["ls321_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/LS321/v_ls321.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(1.5, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["la5_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/LA5/v_LA5.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(1.2, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["anpeq2_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/ANPEQ2/v_anpeq2.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(1.2, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["tbl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/TBL/TBL.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(1.2, 0, 0), angle = Angle(0, 0, 90), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_beam_dbal2"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "",  pos = Vector(-1, -0.6, -0.6), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_perst4"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(-1, -0.6, 0.7), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_perst3"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.5, -0.5, -01), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_ls321"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "",pos = Vector(-1, -0.6, 0.4), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_anpeq15"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-1, -0.4, -0.7), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_anpeq2"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-1, -0.6, -0.6), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	["laser_beam_tbl"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(-1, -0.7, 0), angle = Angle(0, 0, 180), size = Vector(2, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },		
	
	
	["flashlight_2irs"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/2IRS/2IRS.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_dbalpl"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/DBALPL/DBALPL.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_gl21"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/GL21/GL21.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_x400"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/X400/X400.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["flashlight_2u"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/2U/2U.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, 0.7, 0), angle = Angle(0, 0, -90), size = Vector(1.025, 1.025, 1.025), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_xc1"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/XC1/XC1.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_lastac"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/LASTAC2/LASTAC2.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["flashlight_xhp35"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/XHP35/XHP35.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.4, 2.2, 0), angle = Angle(0, 0, -90), size = Vector(0.75, 0.75, 0.75), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },

	["devl_lantac"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/muzzles/lantac/lantac.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, -0.5, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },	
		["suppressor_monster556"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/monster556/v_monster556.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_monster556_smol"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/monster556smol/v_monster556_smol.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_nt4"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/nt4/v_nt4.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["suppressor_osprey"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/osprey/v_osprey.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	["devl_hybrid46"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/hybrid46/hybrid46.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	
		
	["mod3_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/MOD3/v_mod3.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["bgv_foregrip_blk"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/BGV-MK46/v_bgv_blk.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["bgv_foregrip_fde"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/BGV-MK46/v_bgv_fde.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["bgv_foregrip_fg"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/BGV-MK46/v_bgv_fg.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk0_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/RK-0/v_rk0.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk1_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/RK-1/v_rk1.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk2_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/RK-2/v_rk2.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk4_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/RK-4/v_rk4.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk5_foregrip"] = { type = "Model", model = "models/marnal/armes/rk-5/f929922b/v_rk5.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rvg_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/RVG/v_rvg.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["shift_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/SHIFT/v_shift.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0.5, 0), angle = Angle(0, -90, 0), size = Vector(0.5, 0.5, 0.5), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["uvg_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/uvg/v_uvg.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["vpg_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/VPG/v_vpg.mdl", bone = "", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["cqr_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/CQR/v_cqr.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.1, 0.3, 0), angle = Angle(0, 90, 0), size = Vector(0.33, 0.33, 0.33), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	
	["afg_foregrip_blk"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_blk.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.1, 2.3, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["afg_foregrip_fde"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_fde.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.1, 2.3, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["afg_foregrip_od"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_fg.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.1, 2.3, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["afg_foregrip_fg"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_od.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.1, 2.3, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["mlok_foregrip_blk"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/M-LOK_AFG/v_mlok_blk.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 2, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["mlok_foregrip_fde"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/M-LOK_AFG/v_mlok_fde.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 2, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["mlok_foregrip_od"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/M-LOK_AFG/v_mlok_od.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 2, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["mlok_foregrip_sg"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/M-LOK_AFG/v_mlok_sg.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 2, 0), angle = Angle(0, 90, 0), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["cobra_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/COBRA/v_cobra.mdl", bone = "A_Foregrip", rel = "",pos = Vector(0.1, 2, 0), angle = Angle(0, 90, 0), size = Vector(0.3, 0.3, 0.3) , color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	
	["sight_553"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/553/v_553.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.2, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_553_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_553") or nil,
	["sight_xps3"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/xps3/v_xps3.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.2, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_xps3_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_xps3") or nil,
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_po4x24_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_exps3-2"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/EXPS3-2/v_exps3.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_exps3-2_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_exps3-2") or nil,
	["sight_uh1"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/UH1/v_uh1.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_uh1_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_uh1") or nil,
	["sight_1p87"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/1P87/v_1p87.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_1p87_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_1p87") or nil,
	["sight_hs401g5"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/HS401G5/v_hs401g5.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.16, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_hs401g5_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_hs401g5") or nil,
	["sight_m4"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMP_M4/v_m4.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.08, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_m4_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_m4") or nil,
	["sight_okp7"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/OKP7/v_okp7.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.1, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_okp7_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_okp7") or nil,
	["sight_srs"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/SRS/v_srs.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_srs_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_srs") or nil,
	["sight_mrs"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/MRS/v_mrs.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_mrs_lens"] = {type = "Quad", rel = "sight_mrs", bone = "A_RenderReticle", pos = Vector(0, 0, 0), angle = Angle(90, 0, 0), size = 0.45, draw_func_outer = drawFuncUni(), active = false},
	["sight_pilad"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/PILAD/v_pilad.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, -0.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_pilad_lens"] = {type = "Quad", rel = "sight_pilad", bone = "A_RenderReticle", pos = Vector(10.5, 0, 0), angle = Angle(90, 0, 0), size = 0.65, draw_func_outer = drawFuncUni(), active = false},
	["sight_cobra"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COBRA/v_ekp.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, 1), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_cobra_lens"] = {type = "Quad", rel = "sight_cobra", bone = "A_RenderReticle", pos = Vector(10.5, 0, 0), angle = Angle(90, 0, 0), size = 0.65, draw_func_outer = drawFuncUni(), active = false},
	["sight_pk06"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/PK06/v_pk06.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, -0.75), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_pk06_lens"] = {type = "Quad", rel = "sight_pk06", bone = "A_RenderReticle", pos = Vector(10.5, 0, 0), angle = Angle(90, 0, 0), size = 0.45, draw_func_outer = drawFuncUni(), active = false},
	["sight_ff3"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/FF3/v_ff3.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, -1), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_ff3_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_ff3") or nil,
	["sight_dp"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/DP/v_dp.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, -1), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_dp_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_dp") or nil,
	["sight_t1"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/T1/v_t1.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.05, -0.75), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_t1_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_t1") or nil,
	["sight_rmr"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/RMR/v_rmr.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, -0.5), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_rmr_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_rmr") or nil,
	["sight_romeo"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/ROMEO/v_romeo.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, -0.5), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["sight_romeo_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_romeo") or nil,
	--["scope_ps320"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/PS320/v_ps320.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_elcan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/ELCAN/v_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, 1.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_elcan_tan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/ELCAN/fde/v_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, 1.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_hamr"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/HAMR/v_hamr.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["hamr_dp"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/COMPACT/DP/v_dp.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 2, 0.6), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["hamr_dp_lens"] = {type = "Quad", rel = "hamr_dp", bone = "A_RenderReticle", pos = Vector(5, 0, 0), angle = Angle(90, 0, 0), size = 0.35, draw_func_outer = drawFuncUni(), active = false},	
	["scope_bravo4"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/BRAVO4/v_bravo4.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.035, 1.75), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_prism"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/PRISM/v_prism.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.1, 1.5), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_prism2x"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/PRISM2X/v_prism2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.06, 0), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_ta01nsn"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/TA01NSN/v_ta01nsn.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, 1), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_ta01nsn_tan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/TA01NSN/fde/v_ta01nsn.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.07, 1), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_ta11d"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/TA11D/v_ta11d.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.08, 1.5), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["scope_vudu"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/sights/optic/v_eotech_vudu.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, -0.05, 0.25), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	
		["scope_vulcan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/SPECIAL/VULCAN/v_vulcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.1, 0), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
		["scope_reapir"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/SPECIAL/REAP-IR/v_reapir.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.1, 0), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
		

	["optic_shield"] = { type = "Model", model = "models/auditor/r6s/stuff/scar-cqc/attach_rifle-shield.mdl", bone = "A_Optic", rel = "", pos = Vector(-0.1, -1.8, 9.2), angle = Angle(90, 0, 90), size = Vector(0.96, 0.96, 0.96), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },		
}

SWEP.WElements = {
	["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_laser_sec.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["rk_foregrip"] = { type = "Model", model = "models/marnal/armes/rk-5/f929922b/v_rk5.mdl", bone = "ATTACH_Foregrip", rel = "", pos = Vector(0, 0.15, 0), angle = Angle(0, 0, -90), size = Vector(0.37, 0.37, 0.37), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_kobra.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_eotech.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_aimpoint.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_magaim.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_elcan.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_po4x"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_po.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_sil_sec1.mdl", bone = "ATTACH_Muzzle", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["foregrip"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_foregrip_sec2.mdl", bone = "ATTACH_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/w_laser_sec.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                ["gl"] = { type = "Model", model = "models/marnal/armes/weapons/upgrades/w_gl_m320.mdl", bone = "ATTACH_GL", rel = "ref", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },

}

SWEP.Attachments = {
	[1] = { offset = { 0, 0 }, atts = {"ins2_br_supp"}, order = 1 },
	[2] = { atts = {"ins2_br_heavy"}, },	
	[3] = { offset = { 0, 0 }, atts = {}, order = 2 },
	
	[4] = { offset = { 0, 0 }, atts = {"ins2_fg_grip", "inss_fg_ag36", "inss_fg_ag36_smoke", "eft_fg_rk5"}, order = 3 },
	
	[5] = { offset = { 0, 0 }, atts = {"ins2_ub_laser"}, order = 4 },
	[6] = { atts = {"ins2_ub_flashlight"},  },	
}

SWEP.AttachmentDependencies = {}
SWEP.AttachmentExclusions = { 
	["inss_anpeq15_m952v"] = { "inss_fg_ag36"},
	["r6s_optic_shield"] = { "ins2_ub_laser","devl_ld_dbal2", "devl_ld_perst4", "eft_ld_perst3", "eft_ld_ls321", "eft_ld_la5", "eft_ld_anpeq2", "eft_ld_tbl","ins2_ub_flashlight", "eft_fl_2irs", "eft_fl_dbalpl", "eft_fl_gl21", "eft_fl_x400", "eft_fl_xc1", "eft_fl_lastac2", "eft_fl_wf501b", "eft_fl_xhp35hi"},
	["inss_fg_ag36"] = { "ins2_ub_flashlight", "eft_fl_2irs", "eft_fl_dbalpl", "eft_fl_gl21", "eft_fl_x400", "eft_fl_xc1", "eft_fl_lastac2", "eft_fl_wf501b", "eft_fl_xhp35hi"},
	["inss_fg_ag36_smoke"] = { "ins2_ub_flashlight", "eft_fl_2irs", "eft_fl_dbalpl", "eft_fl_gl21", "eft_fl_x400", "eft_fl_xc1", "eft_fl_lastac2", "eft_fl_wf501b", "eft_fl_xhp35hi"},
}

SWEP.AttachmentTableOverride = {
	["devl_ld_dbal2"] = {
		["VElements"] = {
			["laser_beam_dbal2"] = {
				["active"] = true
			},
		},
	},
	["devl_ld_perst4"] = {
		["VElements"] = {
			["laser_beam_perst4"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_perst3"] = {
		["VElements"] = {
			["laser_beam_perst3"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_ls321"] = {
		["VElements"] = {
			["laser_beam_ls321"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_la5"] = {
		["VElements"] = {
			["laser_beam_anpeq15"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_anpeq15"] = {
		["VElements"] = {
			["laser_beam_anpeq15"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_anpeq15_blk"] = {
		["VElements"] = {
			["laser_beam_anpeq15"] = {
				["active"] = true
			},
		},
	},
	["eft_ld_anpeq2"] = {
		["VElements"] = {
			["laser_beam_anpeq2"] = {
				["active"] = true
			},
		},
	},	
	["eft_ld_tbl"] = {
		["VElements"] = {
			["laser_beam_tbl"] = {
				["active"] = true
			},
		},
	},	
}

SWEP.MuzzleAttachmentSilenced = 1

SWEP.LaserSightModAttachment = 1
SWEP.LaserSightModAttachmentWorld = 7 -- "laser" attachment of the world model
-- from that attachment to the lens of the small laser
SWEP.LaserAttachmentWorldOffset = {Pos = Vector(1.35, -1.15, 0), Ang = Angle(0, 0, 0)}
SWEP.LaserDotISMovement = true

SWEP.RiotShield = false
SWEP.RiotShieldCone = 15 --Think of the player's view direction as being the middle of a sector, with the sector's angle being this
SWEP.RiotShieldMaximum = (engine.ActiveGamemode() == "zombiesurvival" and 0.1) or 0.0 --Multiply damage by this for a maximumly effective block
SWEP.RiotShieldImpact = "KILLING_FLOOR2.G18Riot.RiotShieldImpact"
SWEP.RiotShieldCanDeflect = true
SWEP.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 24) or 500
SWEP.RiotShieldDamageTypes = {
	DMG_SLASH,DMG_CLUB,DMG_BULLET
}


DEFINE_BASECLASS( SWEP.Base )

SWEP.StatCache_Blacklist = {
    ["IronSightsPos_ELCAN"] = true,
    ["IronSightsAng_ELCAN"] = true,
    ["IronSightsPos_PS320"] = true,
    ["IronSightsAng_PS320"] = true,
    ["IronSightsPos_TA11D"] = true,
    ["IronSightsAng_TA11D"] = true,
    ["IronSightsPos_GL"] = true,
    ["IronSightsAng_GL"] = true,
    ["IronSightsPos_EXPS3"] = true,
    ["IronSightsAng_EXPS3"] = true,
    ["IronSightsPos_UH1"] = true,
    ["IronSightsAng_UH1"] = true,
    ["IronSightsPos_MRS"] = true,
    ["IronSightsAng_MRS"] = true,
    ["IronSightsPos_1P87"] = true,
    ["IronSightsAng_1P87"] = true,
    ["IronSightsPos_PILAD"] = true,
    ["IronSightsAng_PILAD"] = true,
    ["IronSightsPos_510C"] = true,
    ["IronSightsAng_510C"] = true,
    ["IronSightsPos_T1"] = true,
    ["IronSightsAng_T1"] = true,
    ["IronSightsPos_M4"] = true,
    ["IronSightsAng_M4"] = true,
    ["IronSightsPos_HS401G5"] = true,
    ["IronSightsAng_HS401G5"] = true,
    ["IronSightsPos_COBRA"] = true,
    ["IronSightsAng_COBRA"] = true,
    ["IronSightsPos_OKP7"] = true,
    ["IronSightsAng_OKP7"] = true,
    ["IronSightsPos_PK06"] = true,
    ["IronSightsAng_PK06"] = true,
    ["IronSightsPos_ROMEO"] = true,
    ["IronSightsAng_ROMEO"] = true,
    ["IronSightsPos_RMR"] = true,
    ["IronSightsAng_RMR"] = true,
    ["IronSightsPos_RMRCanted"] = true,
    ["IronSightsAng_RMRCanted"] = true,
    ["IronSightsPos_NIGHTFORCE"] = true,
    ["IronSightsAng_NIGHTFORCE"] = true,
    ["IronSightsPos_VUDU"] = true,
    ["IronSightsAng_VUDU"] = true,
	["Secondary.IronFOV_VUDU"] = true,
	["Secondary.IronFOV_NIGHTFORCE"] = true,
    ["IronSightsPos_MRO"] = true,
    ["IronSightsAng_MRO"] = true,
    ["IronSightsPos_TA01NSN"] = true,
    ["IronSightsAng_TA01NSN"] = true,
    ["IronSightsPos_HAMR"] = true,
    ["IronSightsAng_HAMR"] = true,
    ["IronSightsPos_PRISM"] = true,
    ["IronSightsAng_PRISM"] = true,
    ["IronSightsPos_BRAVO4"] = true,
    ["IronSightsAng_BRAVO4"] = true,
    ["IronSightsPos_REAPIR"] = true,
    ["IronSightsAng_REAPIR"] = true,
    ["IronSightsPos_VULCAN"] = true,
    ["IronSightsAng_VULCAN"] = true,
    ["IronSightsPos_PRISM2X"] = true,
    ["IronSightsAng_PRISM2X"] = true,
    ["IronSightsPos_SRS"] = true,
    ["IronSightsAng_SRS"] = true,
    ["IronSightsPos_553"] = true,
    ["IronSightsAng_553"] = true,
    ["IronSightsPos_XPS3"] = true,
    ["IronSightsAng_XPS3"] = true,
    ["Secondary.IronFOV_ELCAN"] = true, 
    ["IronSightsPos"] = true,
    ["IronSightsAng"] = true,
    ["Secondary.IronFOV"] = true,
    ["SCOPING"] = true,
    ["CYCLEDELAY"] = true,
    ["IronSightsPos_DP"] = true,
    ["IronSightsAng_DP"] = true,
    ["IronSightsPos_FF3"] = true,
    ["IronSightsAng_FF3"] = true,	
}

DEFINE_BASECLASS( SWEP.Base )

SWEP.CurrentSightState = 1
SWEP.CurrentZoomState = 1
 
function SWEP:Think2(...)
 
	if self.Owner:KeyPressed(IN_WALK) and self:GetIronSights() then 
        if self.CurrentZoomState == 1 then
            self.CurrentZoomState = 2
			self:ClearStatCache()
			self.Secondary.ScopeZoom_ELCAN = 4
			self.Secondary.ScopeZoom_VUDU = 6
			self.Secondary.ScopeZoom_PS320 = 6
			self:PlayAnimation(self.AttInteractions.zoom_switch)
        else 
            self.CurrentZoomState = 1
			self:ClearStatCache()
			self.Secondary.ScopeZoom_ELCAN = 1
			self.Secondary.ScopeZoom_VUDU = 1
			self.Secondary.ScopeZoom_PS320 = 1
			self:PlayAnimation(self.AttInteractions.zoom_switch)
		end 
    end  
 
   if self.Owner:KeyPressed(IN_USE) and self:GetIronSights() then 
		if (!self.editSightTrigger) then
			self.editSightTrigger = true
			timer.Simple(0.5, function()
				if IsValid(self) then self.editSightTrigger = false end
			end)
		else
        if self.CurrentSightState == 1 then 
            self.CurrentSightState = 2  
            self.IronSightsPos_ELCAN = Vector(-3.23, -2, -1.16)
			self.IronSightsPos = self.IronSightsPos_NVPoint
			self.IronSightsAng = self.IronSightsAng_NVPoint	
			self.IronSightsPos_EXPS3 = self.IronSightsPos_NVPoint
			self.IronSightsAng_EXPS3 = self.IronSightsAng_NVPoint
			self.IronSightsPos_XPS3 = self.IronSightsPos_NVPoint
			self.IronSightsAng_XPS3 = self.IronSightsAng_NVPoint
			self.IronSightsPos_UH1 = self.IronSightsPos_NVPoint
			self.IronSightsAng_UH1 = self.IronSightsAng_NVPoint
			self.IronSightsPos_PS320 = self.IronSightsPos_NVPoint
			self.IronSightsAng_PS320 = self.IronSightsAng_NVPoint
			self.IronSightsPos_TA01NSN = self.IronSightsPos_NVPoint
			self.IronSightsAng_TA01NSN = self.IronSightsAng_NVPoint
			self.IronSightsPos_REAPIR = self.IronSightsPos_NVPoint
			self.IronSightsAng_REAPIR = self.IronSightsAng_NVPoint
			self.IronSightsPos_VULCAN = self.IronSightsPos_NVPoint
			self.IronSightsAng_VULCAN = self.IronSightsAng_NVPoint
			self.IronSightsPos_PILAD = self.IronSightsPos_NVPoint
			self.IronSightsAng_PILAD = self.IronSightsAng_NVPoint
			self.IronSightsPos_M4 = self.IronSightsPos_NVPoint
			self.IronSightsAng_M4 = self.IronSightsAng_NVPoint
			self.IronSightsPos_HS401G5 = self.IronSightsPos_NVPoint
			self.IronSightsAng_HS401G5 = self.IronSightsAng_NVPoint
			self.IronSightsPos_HAMR = Vector(-3.24, -2, -1.57)
            self.IronSightsAng_HAMR = Vector(0, 0, 0)			
			self.IronSightsPos_BRAVO4 = self.IronSightsPos_NVPoint
			self.IronSightsAng_BRAVO4 = self.IronSightsAng_NVPoint
			self.IronSightsPos_PRISM = self.IronSightsPos_NVPoint
			self.IronSightsAng_PRISM = self.IronSightsAng_NVPoint
			self.IronSightsPos_PRISM2X = self.IronSightsPos_NVPoint
			self.IronSightsAng_PRISM2X = self.IronSightsAng_NVPoint
			self.IronSightsPos_PK06 = self.IronSightsPos_NVPoint
			self.IronSightsAng_PK06 = self.IronSightsAng_NVPoint
			self.IronSightsPos_553 = self.IronSightsPos_NVPoint
			self.IronSightsAng_553 = self.IronSightsAng_NVPoint
			self.IronSightsPos_510C = self.IronSightsPos_NVPoint
			self.IronSightsAng_510C = self.IronSightsAng_NVPoint
			self.IronSightsPos_1P87 = self.IronSightsPos_NVPoint
			self.IronSightsAng_1P87 = self.IronSightsAng_NVPoint
			self.IronSightsPos_COBRA = self.IronSightsPos_NVPoint
			self.IronSightsAng_COBRA = self.IronSightsAng_NVPoint
			self.IronSightsPos_OKP7 = self.IronSightsPos_NVPoint
			self.IronSightsAng_OKP7 = self.IronSightsAng_NVPoint
			self.IronSightsPos_T1 = self.IronSightsPos_NVPoint
			self.IronSightsAng_T1 = self.IronSightsAng_NVPoint
			self.IronSightsPos_MRO = self.IronSightsPos_NVPoint
			self.IronSightsAng_MRO = self.IronSightsAng_NVPoint
			self.IronSightsPos_MRS = self.IronSightsPos_NVPoint
			self.IronSightsAng_MRS = self.IronSightsAng_NVPoint
			self.IronSightsPos_SRS = self.IronSightsPos_NVPoint
			self.IronSightsAng_SRS = self.IronSightsAng_NVPoint
			self.IronSightsPos_RMR = self.IronSightsPos_NVPoint
			self.IronSightsAng_RMR = self.IronSightsAng_NVPoint
			self.IronSightsPos_ROMEO = self.IronSightsPos_NVPoint
			self.IronSightsAng_ROMEO = self.IronSightsAng_NVPoint
			self.IronSightsPos_TA01NSN = self.IronSightsPos_NVPoint
            self.IronSightsAng_TA01NSN = self.IronSightsAng_NVPoint
            self.IronSightsPos_TA11D = self.IronSightsPos_NVPoint
            self.IronSightsAng_TA11D = self.IronSightsAng_NVPoint
			self.IronSightsPos_VUDU = self.IronSightsPos_NVPoint
			self.IronSightsAng_VUDU = self.IronSightsAng_NVPoint
			self.IronSightsPos_DP = self.IronSightsPos_NVPoint
			self.IronSightsAng_DP = self.IronSightsAng_NVPoint			
			self.IronSightsPos_FF3 = self.IronSightsPos_NVPoint
			self.IronSightsAng_FF3 = self.IronSightsAng_NVPoint	
        else 
            self.CurrentSightState = 1
            self.IronSightsPos = Vector(-3.225, -3, 1.04)
            self.IronSightsAng = Vector(-0.0, -0.00, 0)
            self.IronSightsPos_553 = Vector(-3.24, 0, 0.262)
            self.IronSightsAng_553 = Vector(0,0,0)
            self.IronSightsPos_XPS3 = Vector(-3.24, 0, 0.47)
            self.IronSightsAng_XPS3 = Vector(0, 0, 0)
            self.IronSightsPos_EXPS3 = Vector(-3.24, 0, -0.15)
            self.IronSightsAng_EXPS3 = Vector(0, 0, 0)
            self.IronSightsPos_UH1 = Vector(-3.24, 0, -0.12)
            self.IronSightsAng_UH1 = Vector(0, 0, 0)
            self.IronSightsPos_1P87 = Vector(-3.24, 0, -0.4)
            self.IronSightsAng_1P87 = Vector(0, 0, 0)
            self.IronSightsPos_HS401G5 = Vector(-3.24, 0, 0.12)
            self.IronSightsAng_HS401G5 = Vector(0, 0, 0)
            self.IronSightsPos_M4 = Vector(-3.235, 0, 0.33)
            self.IronSightsAng_M4 = Vector(0, 0, 0)
            self.IronSightsPos_OKP7 = Vector(-3.099, 0, 0.43)
            self.IronSightsAng_OKP7 = Vector(0, 0, 0)
            self.IronSightsPos_SRS = Vector(-3.24, 0, -0.13)
            self.IronSightsAng_SRS = Vector(0, 0, 0)
            self.IronSightsPos_MRS = Vector(-3.23, 0, 0.05)
            self.IronSightsAng_MRS = Vector(0, 0, 0)
            self.IronSightsPos_PILAD = Vector(-3.24, 0, 0.08)
            self.IronSightsAng_PILAD = Vector(0, 0, 0)
            self.IronSightsPos_COBRA = Vector(-3.24, 0, -0.27)
            self.IronSightsAng_COBRA = Vector(0, 0, 0)
            self.IronSightsPos_PK06 = Vector(-3.24, 0, 0.49)
            self.IronSightsAng_PK06 = Vector(0, 0, 0)
            self.IronSightsPos_FF3 = Vector(-3.24, 0, 0.78)
            self.IronSightsAng_FF3 = Vector(0, 0, 0)
            self.IronSightsPos_T1 = Vector(-3.24, 0, 0.7)
            self.IronSightsAng_T1 = Vector(0, 0, 0)
            self.IronSightsPos_RMR = Vector(-3.242, 0, -0.18)
            self.IronSightsAng_RMR = Vector(0, 0, 0)
            self.IronSightsPos_ROMEO = Vector(-3.24, 0, -0.05)
            self.IronSightsAng_ROMEO = Vector(0, 0, 0)
            self.IronSightsPos_DP = Vector(-3.24, 0, 0.5)
            self.IronSightsAng_DP = Vector(0, 0, 0)
            self.IronSightsPos_ELCAN = Vector(-3.23, -2, -0.07)
            self.IronSightsAng_ELCAN = Vector(0, 0, 0)
            self.IronSightsPos_HAMR = Vector(-3.233, -2, -0.17)
            self.IronSightsAng_HAMR = Vector(0, 0, 0)
            self.IronSightsPos_BRAVO4 = Vector(-3.231, -2, 0.069)
            self.IronSightsAng_BRAVO4 = Vector(0, 0, 0)
            self.IronSightsPos_PRISM = Vector(-3.233, -2, -0.13)
            self.IronSightsAng_PRISM = Vector(0, 0, 0)
            self.IronSightsPos_PRISM2X = Vector(-3.233, -2, 0.268)
            self.IronSightsAng_PRISM2X = Vector(0, 0, 0)
            self.IronSightsPos_TA01NSN = Vector(-3.23, -2, -0.07)
            self.IronSightsAng_TA01NSN = Vector(0, 0, 0)
            self.IronSightsPos_TA11D = Vector(-3.232, -2, -0.16)
            self.IronSightsAng_TA11D = Vector(0, 0, 0)
            self.IronSightsPos_VUDU = Vector(-3.286, -2, 0.24)
            self.IronSightsAng_VUDU = Vector(0, 0, 0)
            self.IronSightsPos_REAPIR = Vector(-3.234, -1, -0.065)
            self.IronSightsAng_REAPIR = Vector(0, 0, 0)
            self.IronSightsPos_VULCAN = Vector(-3.235, -3, -0.229)
            self.IronSightsAng_VULCAN = Vector(0, 0, 0)					
		end 
    end 
end

if self:GetIronSights() then
		self.RiotShieldCone = 30
		self.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 24) or 500
	else
		self.RiotShieldCone = 15
		self.RiotShieldDamageCap = (engine.ActiveGamemode() == "sandbox" and 15) or 40
end
 
    return BaseClass.Think2(self, ...)
end

SWEP.AttInteractions = {
	["zoom_switch"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, 
		["value"] = nil,
		["enabled"] = true 
	}
}

-- MARNAL MENU BEGIN
SWEP.Category = "Armes allemandes"
SWEP.SubCategory = "Fusils d'assaut"
-- MARNAL MENU END

