-- oink.industries
-- lua source: lua/weapons/9k38_igla/shared.lua
SWEP.Base				= "tfa_gun_base"
SWEP.Category				= "Krazy's TFA Weapons" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Manufacturer = "KB Mashinostroyeniya" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "Krazy" --Author Tooltip
SWEP.Contact				= "http://steamcommunity.com/profiles/76561198161775645" --Contact Info Tooltip
SWEP.Purpose				= "Portable surface-to-air missile launcher. Launches homing fire-and-forget missiles. Different missiles can be utilized with this launcher." --Purpose Tooltip
SWEP.Instructions				= "" --Instructions Tooltip
SWEP.Spawnable				= true --Can you, as a normal user, spawn this?
SWEP.AdminSpawnable			= true --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair			= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS = false --Draw the crosshair in ironsights?
SWEP.PrintName				= "9k38 Igla"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 4				-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos				= 73			-- Position in the slot
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 30			-- This controls how "good" the weapon is for autopickup.
SWEP.Type = "Heavy Weapon"

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = nil -- This is the sound of the weapon, when you shoot.
SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = 500-- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = 1 --Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize = 0 --Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = false -- Automatic/Semi Auto
SWEP.Primary.RPM = 120 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Displayed = 15 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Semi = nil -- RPM for semi-automatic or burst fire.  This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Burst = nil -- RPM for burst fire, overrides semi.  This is in Rounds Per Minute / RPM
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = false
SWEP.AllowViewAttachment = true
--Miscelaneous Sounds
SWEP.IronInSound = "" --Sound to play when ironsighting in?  nil for default
SWEP.IronOutSound = "" --Sound to play when ironsighting out?  nil for default
--Silencing
SWEP.CanBeSilenced = false --Can we silence?  Requires animations.
SWEP.Silenced = false --Silenced by default?
-- Selective Fire Stuff
SWEP.SelectiveFire = false --Allow selecting your firemode?
SWEP.DisableBurstFire = false --Only auto/single?
SWEP.OnlyBurstFire = false --No auto, only burst/single?
SWEP.DefaultFireMode = "" --Default to auto or whatev
SWEP.FireModeName = "Single Shot Launcher" --Change to a text value to override it
--Ammo Related
SWEP.Primary.ClipSize = 1 -- This is the size of a clip
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 2 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo = "rpg_round" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = true --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 0.8 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.8 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.2 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.2 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .02 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .04 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 5--How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 1.5 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 8--How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = 8856 -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 1 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 2 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.5 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.5 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 0.75 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed * 0.15 --Multiply the player's movespeed by this when sighting.
--[[PROJECTILES]]--
--[[VIEWMODEL]]--
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.ViewModel			= "models/krazy/weapons/igla_v.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 50		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.
SWEP.VMPos = Vector(0,0,0)
SWEP.VMAng = Vector(0, 0, 0)
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V = nil --{
	--[0] = 1,
	--[1] = 4,
	--[2] = etc.
--}
--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/krazy/weapons/igla_w.mdl" -- Weapon world model path
SWEP.Bodygroups_W = nil --{
--[0] = 1,
--[1] = 4,
--[2] = etc.
--}
SWEP.HoldType = "rpg" -- This is how others view you carrying the weapon. Options include:
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles
SWEP.Offset = {
	Pos = {
		Up = 0,
		Right = 0,
		Forward = 0
	},
	Ang = {
		Up = 0,
		Right = 0,
		Forward = 0
	},
	Scale = 1
} --Procedural world model animation, defaulted for CS:S purposes.
SWEP.ThirdPersonReloadDisable = false --Disable third person reload?  True disables.
--[[SCOPES]]--
SWEP.IronSightsSensitivity = 1 --Useful for a RT scope.  Change this to 0.25 for 25% sensitivity.  This is if normal FOV compenstaion isn't your thing for whatever reason, so don't change it for normal scopes.
SWEP.BoltAction = false --Unscope/sight after you shoot?
SWEP.Scoped = false --Draw a scope overlay?
SWEP.ScopeOverlayThreshold = 0.98 --Percentage you have to be sighted in to see the scope.
SWEP.BoltTimerOffset = 0.25 --How long you stay sighted in after shooting, with a bolt action.
SWEP.ScopeScale = 0.6 --Scale of the scope overlay
SWEP.ReticleScale = 0.5 --Scale of the reticle overlay
--GDCW Overlay Options.  Only choose one.
SWEP.Secondary.UseACOG = false --Overlay option
SWEP.Secondary.UseMilDot = false --Overlay option
SWEP.Secondary.UseSVD = false --Overlay option
SWEP.Secondary.UseParabolic = false --Overlay option
SWEP.Secondary.UseElcan = false --Overlay option
SWEP.Secondary.UseGreenDuplex = false --Overlay option
if surface then
	SWEP.Secondary.ScopeTable =
		{
			ScopeMaterial = Material("models/krazy/igla/igla_scope_overlay", "smooth"),
			ScopeBorder = color_black,
			--dottex = surface.GetTextureID("scope/gdcw_acogcross")
		}
	
end
--[[SHOTGUN CODE]]--
SWEP.Shotgun = false --Enable shotgun style reloading.
SWEP.ShellTime = .35 -- For shotguns, how long it takes to insert a shell.
--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(0, 0, -0.633)
SWEP.RunSightsAng = Vector(-8.99, 0, -5.029)

--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 80 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightTime = 1
SWEP.IronSightsPos = Vector(-3.593, -0.612, 0.955)
SWEP.IronSightsAng = Vector(-1.278, -0.885, 0.589)
SWEP.IronSightsPos_Thermal = Vector(-2.481, -5.571, 2.68)
SWEP.IronSightsAng_Thermal = Vector(2.213, -0.87, -0.772)
--[[INSPECTION]]--
SWEP.InspectPos = Vector(2.572, -3.086, -1.93)
SWEP.InspectAng = Vector(25.677, 22.743, 0)
--[[VIEWMODEL ANIMATION HANDLING]]--
SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.
--[[VIEWMODEL BLOWBACK]]--
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-3,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true --Shoot shells through blowback animations
SWEP.Blowback_Shell_Effect = "ShellEject"--Which shell effect to use
--[[VIEWMODEL PROCEDURAL ANIMATION]]--
SWEP.DoProceduralReload = false--Animate first person reload using lua?
SWEP.ProceduralReloadTime = 1 --Procedural reload time?
--[[HOLDTYPES]]--
SWEP.IronSightHoldTypeOverride = "" --This variable overrides the ironsights holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.
SWEP.SprintHoldTypeOverride = "" --This variable overrides the sprint holdtype, choosing it instead of something from the above tables.  Change it to "" to disable.
--[[ANIMATION]]--

SWEP.StatusLengthOverride = {
	[ACT_VM_RELOAD] = 5
} --Changes the status delay of a given animation; only used on reloads.  Otherwise, use SequenceLengthOverride or one of the others
SWEP.SequenceLengthOverride = {1
} --Changes both the status delay and the nextprimaryfire of a given animation
SWEP.SequenceRateOverride = {1} --Like above but changes animation length to a target
SWEP.SequenceRateOverrideScaled = {
	[ACT_VM_PRIMARYATTACK] = 1.5,
	[ACT_VM_PRIMARYATTACK_1] = 1.5
} --Like above but scales animation length rather than being absolute

SWEP.ProceduralHoslterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3
SWEP.ProceduralHolsterPos = Vector(3, 0, -5)
SWEP.ProceduralHolsterAng = Vector(-40, -30, 10)

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation
--MDL Animations Below
SWEP.IronAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "base_idle",
		["value_empty"] = "empty_idle"
	},
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_PRIMARYATTACK, --Number for act, String/Number for sequence
	} --What do you think
}

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value_empty"] = "sprint_empty",
		["value"] = "sprint",
		["is_idle"] = true
	}
}
--[[EFFECTS]]--
--Attachments
SWEP.MuzzleAttachment			= "1" 		-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "2" 		-- Should be "2" for CSS models or "shell" for hl2 models
SWEP.MuzzleFlashEnabled = false --Enable muzzle flash
SWEP.MuzzleAttachmentRaw = nil --This will override whatever string you gave.  This is the raw attachment number.  This is overridden or created when a gun makes a muzzle event.
SWEP.AutoDetectMuzzleAttachment = false --For multi-barrel weapons, detect the proper attachment?
SWEP.MuzzleFlashEffect = nil --Change to a string of your muzzle flash effect.  Copy/paste one of the existing from the base.
SWEP.SmokeParticle = nil --Smoke particle (ID within the PCF), defaults to something else based on holdtype; "" to disable
--Shell eject override
SWEP.LuaShellEject = false --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0 --The delay to actually eject things
SWEP.LuaShellEffect = "ShellEject" --The effect used for shell ejection; Defaults to that used for blowback
--Tracer Stuff
SWEP.TracerName 		= nil 	--Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		= 0 	--0 disables, otherwise, 1 in X chance
--Impact Effects
SWEP.ImpactEffect = nil--Impact Effect
SWEP.ImpactDecal = nil--Impact Decal
--[[EVENT TABLE]]--
SWEP.EventTable = {} --Event Table, used for custom events when an action is played.  This can even do stuff like playing a pump animation after shooting.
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
--[[ATTACHMENTS]]--
SWEP.VElements = nil --Export from SWEP Creation Kit.  For each item that can/will be toggled, set active=false in its individual table
SWEP.WElements = nil --Export from SWEP Creation Kit.  For each item that can/will be toggled, set active=false in its individual table
SWEP.Attachments = nil
SWEP.AttachmentDependencies = {}--{["si_acog"] = {"bg_rail"}}
SWEP.AttachmentExclusions = {}--{ ["si_iron"] = {"bg_heatshield"} }
--[[MISC INFO FOR MODELERS]]--
--[[

Used Animations (for modelers):

ACT_VM_DRAW - Draw
ACT_VM_DRAW_EMPTY - Draw empty
ACT_VM_DRAW_SILENCED - Draw silenced, overrides empty

ACT_VM_IDLE - Idle
ACT_VM_IDLE_SILENCED - Idle empty, overwritten by silenced
ACT_VM_IDLE_SILENCED - Idle silenced

ACT_VM_PRIMARYATTACK - Shoot
ACT_VM_PRIMARYATTACK_EMPTY - Shoot last chambered bullet
ACT_VM_PRIMARYATTACK_SILENCED - Shoot silenced, overrides empty
ACT_VM_PRIMARYATTACK_1 - Shoot ironsights, overriden by everything besides normal shooting
ACT_VM_DRYFIRE - Dryfire

ACT_VM_RELOAD - Reload / Tactical Reload / Insert Shotgun Shell
ACT_SHOTGUN_RELOAD_START - Start shotgun reload, unless ACT_VM_RELOAD_EMPTY is there.
ACT_SHOTGUN_RELOAD_FINISH - End shotgun reload.
ACT_VM_RELOAD_EMPTY - Empty mag reload, chambers the new round.  Works for shotguns too, where applicable.
ACT_VM_RELOAD_SILENCED - Silenced reload, overwrites all


ACT_VM_HOLSTER - Holster
ACT_VM_HOLSTER_SILENCED - Holster empty, overwritten by silenced
ACT_VM_HOLSTER_SILENCED - Holster silenced

]]--
DEFINE_BASECLASS( SWEP.Base )

SWEP.VElements = {
}

SWEP.MuzzleAttachmentSilenced = 3
SWEP.LaserSightModAttachment = 1

sound.Add( {
	name = "igla_tracking",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitch = { 100 },
	sound = "igla/seeking.wav"
} )
sound.Add(soundData)

sound.Add( {
	name = "scopehum",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitch = { 100 },
	sound = "igla/scope_hum.wav"
} )
sound.Add(soundData)

sound.Add( {
	name = "igla_locked",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitch = { 100 },
	sound = "igla/locked.wav"
} )
sound.Add(soundData)


hook.Add("Initialize","createjavelinconvar",function()
	if ConVarExists( "javelin_targets" ) == false then
		CreateConVar("javelin_targets", 0) 
	end
end)

SWEP.LockedEnt = nil
SWEP.BeepDelay = CurTime()
SWEP.CheckPosDelay = CurTime()
SWEP.HitPos = nil
SWEP.LOCKD = 0
SWEP.Locking = false
SWEP.JavHUD = false
SWEP.IronIn = false	
SWEP.TempEnt = nil
SWEP.LockSpeed = 2
SWEP.LockRadius = 10
SWEP.ThermalScope = false
-- List of missiles that can be used. These variables are important for coding the attachments.
SWEP.HeavyMissile = false
SWEP.HeatSeekingMissile = true
SWEP.PassiveRadarMissile = false
SWEP.ActiveRadarMissile = false

--Passive Radar Missile Table
function SWEP:Equip(NewOwner)
	if self.Owner.Passives == nil then self.Owner.Passives = {} end
	if self.Owner.LaserGuidedMissiles == nil then self.Owner.LaserGuidedMissiles = {} end
end

function SWEP:ShootBullet()
if SERVER then
	if IsValid(self.LockedEnt) then
		local TargetPos=self.LockedEnt:GetPos()
		self:TakePrimaryAmmo(1)
		self:FireMissile()
		self.Owner:StopSound( "scopehum" )
		self.Owner:EmitSound("igla/motor_fire.wav")
		if !self:GetStat("PassiveRadarMissile") then
			self.Owner:StopSound( "igla_tracking" )
			self.Owner:StopSound( "igla_locked" )
			self.Locking = false
			self.LockedEnt = nil
			self.TempEnt = nil
		end
	else
		self.Owner:StopSound( "scopehum" )
		self.Owner:EmitSound("igla/motor_fire.wav")
		self:FireMissile()
		if !self:GetStat("PassiveRadarMissile") then
			self.Owner:StopSound( "igla_tracking" )
			self.Owner:StopSound( "igla_locked" )
			self.Locking = false
			self.LockedEnt = nil
			self.TempEnt = nil
		end
	end
end

end

function SWEP:OnRemove()
	self.Owner:StopSound( "scopehum" )
	self.Owner:StopSound( "igla_tracking" )
	self.Owner:StopSound( "igla_locked" )
end

function SWEP:FireMissile()
	if self:GetStat("ActiveRadarMissile") then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		local SelfPos=self.Owner:GetShootPos()+self:GetUp()*-4+self:GetForward()*40+self:GetRight()*30
		local TargPos=self.LockedEnt
		local Vec=(SelfPos)
		local Dir=Vec:GetNormalized()
		Dir=(Dir+Vector(0,0,.5)):GetNormalized()
		local Spred=self.ShotSpread
		--fire round
		local Miss=ents.Create("ent_igla_radar_active")
		Miss.HLOwner = self.Owner
		Miss.ParentLauncher=self.Owner
		Miss:SetNetworkedEntity("Owenur",self.Entity)
		Miss:SetPos(SelfPos-self:GetRight()*30)
		local Ang=Dir:Angle()
		local eye=self.Owner:EyeAngles()
		local PosAng=self:GetAttachment(1)
		local phys = Miss:GetPhysicsObject()
		local angl = self:EyeAngles()
		Ang:RotateAroundAxis(Ang:Up(),90)
		Miss:SetAngles(Angle(0,angl.y+90,angl.x))
		Miss.InitialAng=(Angle(0,angl.y+90,angl.x-10.8))
		Miss.Target=self.LockedEnt -- go get em tiger
		Miss:Spawn()
		Miss:Activate()
		table.insert( self.Owner.Passives, Miss )
		constraint.NoCollide(self.Entity,Miss)
		self.FiredAtCurrentTarget=true
		self.NextNoMovementCheckTime=CurTime()+5
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
	end
	if self:GetStat("PassiveRadarMissile") then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		local SelfPos=self.Owner:GetShootPos()+self:GetUp()*-4+self:GetForward()*40+self:GetRight()*30
		local TargPos=self.LockedEnt
		local Vec=(SelfPos)
		local Dir=Vec:GetNormalized()
		Dir=(Dir+Vector(0,0,.5)):GetNormalized()
		local Spred=self.ShotSpread
		--fire round
		local Miss=ents.Create("ent_igla_radar_passive")
		Miss.HLOwner = self.Owner
		Miss.ParentLauncher=self.Owner
		Miss:SetNetworkedEntity("Owenur",self.Entity)
		Miss:SetPos(SelfPos-self:GetRight()*30)
		local Ang=Dir:Angle()
		local eye=self.Owner:EyeAngles()
		local PosAng=self:GetAttachment(1)
		local phys = Miss:GetPhysicsObject()
		local angl = self:EyeAngles()
		Ang:RotateAroundAxis(Ang:Up(),90)
		Miss:SetAngles(Angle(0,angl.y+90,angl.x))
		Miss.InitialAng=(Angle(0,angl.y+90,angl.x-10.8))
		Miss.Target=self.LockedEnt -- go get em tiger
		Miss:Spawn()
		Miss:Activate()
		table.insert( self.Owner.Passives, Miss )
		constraint.NoCollide(self.Entity,Miss)
		self.FiredAtCurrentTarget=true
		self.NextNoMovementCheckTime=CurTime()+5
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
	end
	if self:GetStat("HeavyMissile") then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		local SelfPos=self.Owner:GetShootPos()+self:GetUp()*-4+self:GetForward()*40+self:GetRight()*30
		local TargPos=self.LockedEnt
		local Vec=(SelfPos)
		local Dir=Vec:GetNormalized()
		Dir=(Dir+Vector(0,0,.5)):GetNormalized()
		local Spred=self.ShotSpread
		--fire round
		local Miss=ents.Create("ent_igla_heatseeking_heavy")
		Miss.HLOwner = self.Owner
		Miss.ParentLauncher=self.Owner
		Miss:SetNetworkedEntity("Owenur",self.Entity)
		Miss:SetPos(SelfPos-self:GetRight()*30)
		local Ang=Dir:Angle()
		local eye=self.Owner:EyeAngles()
		local PosAng=self:GetAttachment(1)
		local phys = Miss:GetPhysicsObject()
		local angl = self:EyeAngles()
		Ang:RotateAroundAxis(Ang:Up(),90)
		Miss:SetAngles(Angle(0,angl.y+90,angl.x))
		Miss.InitialAng=(Angle(0,angl.y+90,angl.x-10.8))
		Miss:Spawn()
		Miss:Activate()
		table.insert( self.Owner.LaserGuidedMissiles, Miss )
		constraint.NoCollide(self.Entity,Miss)
		self:resetstat()
		self.FiredAtCurrentTarget=true
		self.NextNoMovementCheckTime=CurTime()+5
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
	end
	if self:GetStat("HeatSeekingMissile") then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		local SelfPos=self.Owner:GetShootPos()+self:GetUp()*-4+self:GetForward()*40+self:GetRight()*30
		local TargPos=self.LockedEnt
		local Vec=(SelfPos)
		local Dir=Vec:GetNormalized()
		Dir=(Dir+Vector(0,0,.5)):GetNormalized()
		local Spred=self.ShotSpread
		--fire round
		local Miss=ents.Create("ent_igla_heatseeking")
		Miss.HLOwner = self.Owner
		Miss.ParentLauncher=self.Owner
		Miss:SetNetworkedEntity("Owenur",self.Entity)
		Miss:SetPos(SelfPos-self:GetRight()*30)
		local Ang=Dir:Angle()
		local eye=self.Owner:EyeAngles()
		local PosAng=self:GetAttachment(1)
		local phys = Miss:GetPhysicsObject()
		local angl = self:EyeAngles()
		Ang:RotateAroundAxis(Ang:Up(),90)
		Miss:SetAngles(Angle(0,angl.y+90,angl.x))
		Miss.InitialAng=(Angle(0,angl.y+90,angl.x-10.8))
		Miss.Target=self.LockedEnt -- go get em tiger
		Miss:Spawn()
		Miss:Activate()
		constraint.NoCollide(self.Entity,Miss)
		self:resetstat()
		self.FiredAtCurrentTarget=true
		self.NextNoMovementCheckTime=CurTime()+5
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
		local effectd=EffectData()
		effectd:SetScale(1)
		util.Effect("eff_jack_turretmuzzlelight",effectd,true,true)
	end
end

function SWEP:Think2()
	BaseClass.Think2(self)
	if self:GetIronSightsRaw() == true and self.IronIn == false and (self.IronSightsProgress > self:GetStat("ScopeOverlayThreshold")) then 
		self.IronIn = true
		self.JavHUD = true
		if IsFirstTimePredicted() and self.Weapon:Clip1() == 1 and (self:GetStat("PassiveRadarMissile") or self:GetStat("HeatSeekingMissile")) then
			if self:GetStat("ThermalScope") then
				self.Owner:EmitSound("scopehum")
			else
				self.Owner:EmitSound("igla/AA_Tracking_".. math.random(1,3) ..".wav")
				self.Owner:EmitSound("igla_tracking")
			end
		end
	end
	if self.IronIn == true and self:GetIronSightsRaw() == false then
		self.IronIn = false
		self.LockedEnt = nil
		self.HitPos = nil
		self.LOCKD = 0
		self.Locking = false
		self.JavHUD = false
		self.Owner:StopSound( "scopehum" )
		self.Owner:StopSound( "igla_tracking" )
		self.Owner:StopSound( "igla_locked" )
	end
	
	if (self.JavHUD == true and self.Weapon:Clip1() == 1 and (self:GetStat("PassiveRadarMissile") or self:GetStat("HeatSeekingMissile"))) or (self.JavHUD == true and self.Weapon:Clip1() == 0 and self:GetStat("PassiveRadarMissile")) then
		self:IglaTargeting()
	end
	
	if self:GetSprinting() == true then 
		self:resetstat()
		self.JavHUD = false
		self.Owner:StopSound( "scopehum" )
		self.Owner:StopSound( "igla_tracking" )
		self.Owner:StopSound( "igla_locked" )
	end
	if not self.Owner:Alive() then
		self.Owner:StopSound( "scopehum" )
		self.Owner:StopSound( "igla_tracking" )
		self.Owner:StopSound( "igla_locked" )
	end
	if !IsValid(self.LockedEnt) and self.LOCKD >=4 then
		self.LOCKD = 0
		self.Owner:StopSound( "igla_locked" )
	end
	
	if !IsValid(self.TempEnt) and self.LOCKD >=0 and self.LOCKD < 4 then
		self.LOCKD = 0
	end
	
	local Owner = self.Owner
	
	if self:GetStat("HeavyMissile") then
		local Tar = {}
		Tar.start = self.Owner:GetShootPos()
		Tar.endpos = self.Owner:GetShootPos() + ( self.Owner:GetAimVector() * 10^8 )
		Tar.filter = self.Owner
		Tar.mins = Vector( 1,1,1 ) 
		Tar.maxs = Vector( 1,1,1 ) 
		Tar.mask = MASK_SHOT_HULL
		local tr = util.TraceHull(Tar)
		local tr = util.TraceHull( Tar )
		local StartPos = self.Owner:GetShootPos()
		local EndPos = tr.HitPos
		
		if self.Owner:Alive() and self.Owner:IsValid() then
			if SERVER then
				for k, v in pairs( Owner.LaserGuidedMissiles ) do
					if IsValid( v ) then
						v.Target = EndPos
					end				
				end
			end	
		end
	end
	
	if self.Owner:Alive() and self.Owner:IsValid() and self:GetStat("PassiveRadarMissile") then
		if SERVER then
			for k, v in pairs( Owner.Passives ) do
				if IsValid( v ) then
					v.Target = self.LockedEnt
				end				
			end
		end	
	end
	
	if self:GetStat("HeatSeekingMissile") then
		self.LockSpeed = 2
		self.LockRadius = 10
	elseif self:GetStat("HeavyMissile") then
		self.LockSpeed = 3
		self.LockRadius = 10
	elseif self:GetStat("PassiveRadarMissile") then
		self.LockSpeed = 1
		self.LockRadius = 8
	elseif self:GetStat("ActiveRadarMissile") then
		self.LockSpeed = 2
		self.LockRadius = 10	
	end
end

function SWEP:IglaTargeting()	
	local Tar = {}
	Tar.start = self.Owner:GetShootPos()
	Tar.endpos = self.Owner:GetShootPos() + ( self.Owner:GetAimVector() * 10^8 )
	Tar.filter = self.Owner
	Tar.mins = Vector( 1,1,1 ) 
	Tar.maxs = Vector( 1,1,1 ) 
	Tar.mask = MASK_SHOT_HULL
	local tr = util.TraceHull(Tar)
	local SelfPos=self:GetPos()
	local Pos=SelfPos
	local StartPos = self.Owner:GetShootPos()
	if IsValid(tr.Entity) and self:GetSprinting() == false then
		if 	tr.Entity:IsNPC() and 
			(tr.Entity:GetClass() == "npc_helicopter" or 
			tr.Entity:GetClass() == "npc_combinegunship" or 
			tr.Entity:GetClass() == "npc_manhack" or 
			tr.Entity:GetClass() == "npc_combineapc") then
			self.NPCOverride = true
		else
			self.NPCOverride = false
		end
		
		if ( tr.Entity:IsValid() and !tr.Entity:IsPlayer() and !tr.Entity:IsNPC() and self.NPCOverride == false and tr.Entity:GetClass() != "ent_igla_radar_passive" )or self.NPCOverride == true then
			if self.LOCKD == 0 and self.BeepDelay <= CurTime() then
				self.TempEnt = tr.Entity
				tempent = tr.Entity
				valident = tr.Entity
				self.BeepDelay = CurTime() + self.LockSpeed
				self.LOCKD = self.LOCKD + 1
			end
		end
		
	end
	
		if self.LOCKD > 0 and IsValid(self.TempEnt) then
			if self.LOCKD < 3 and self.BeepDelay <= CurTime() then
				local EndPosTempEnt = self.TempEnt:GetPos()
				local Entx = (EndPosTempEnt.x - StartPos.x)^2
				local Enty = (EndPosTempEnt.y - StartPos.y)^2
				local Entz = (EndPosTempEnt.z - StartPos.z)^2
				self.BeepDelay = CurTime() + self.LockSpeed
				self.LOCKD = self.LOCKD + 1
			end
				
			if self.LOCKD == 3 then
				self.BeepDelay = CurTime() + 0.1	
				self.LOCKD = self.LOCKD + 1	
				self.LockedEnt = self.TempEnt
				local TargetPos=self.LockedEnt:GetPos()
				if !self:GetStat("ThermalScope") then
					self.Owner:EmitSound("igla_locked")
				end
			end
				
		end
		
	if self.LOCKD > 0 then
		if IsValid(self.LockedEnt) then
			local sub = (self.LockedEnt:GetPos() - StartPos)
			local toEnt = sub:GetNormalized()
			local Ang = math.acos( math.Clamp( self.Owner:GetAimVector():Dot( toEnt ) ,-1,1) ) * (180 / math.pi)
			
			if Ang > self.LockRadius then
				self:resetstat()
				if !self:GetStat("ThermalScope") then
					self.Owner:StopSound("igla_locked")
				end
			end
		end
	if self.LOCKD > 0 and IsValid(self.TempEnt) then
		local sub = (self.TempEnt:GetPos() - StartPos)
		local toEnt = sub:GetNormalized()
		local Ang = math.acos( math.Clamp( self.Owner:GetAimVector():Dot( toEnt ) ,-1,1) ) * (180 / math.pi)				
			if Ang > self.LockRadius  then
				self:resetstat()
			end
		end			
	end
	
end

function SWEP:resetstat()
	self.LockedEnt = nil
	self.HitPos = nil
	self.LOCKD = 0
	self.Locking = false
end

SWEP.Attachments = {
	[1] = { offset = { 0, 0 }, atts = { "igla_scope" }, order = 1 },
	[2] = { offset = { 0, 0 }, atts = { "igla_heavy", "igla_passive_radar", "igla_active_radar" }, order = 2 }
}

------------[[THERMAL SCOPE]]------------
SWEP.ThermalVision = false

DEFINE_BASECLASS( SWEP.Base )

function SWEP:OnRemove()
	self.ClearThermals()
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

				if v:IsNPC() or v:IsPlayer() or v:IsVehicle() or v.LFS or string.match(string.lower(v:GetClass()), "wac") != nil or v.Drone then -- It's alive!
					
						if not (r == 255 and g == 255 and b == 255 and a == 255) then -- Has our color been changed?
							DefClrs[ v ] = Color( r, g, b, a )  -- Store it so we can change it back later
							v:SetColor( 255, 255, 255, 255 ) -- Set it back to what it should be now
						end
						
						if entmat ~= "models/krazy/igla/living" then -- Has our material been changed?
							DefMats[ v ] = entmat -- Store it so we can change it back later
							v:SetMaterial( "models/krazy/igla/living" ) -- The xray matierals are designed to show through walls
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
				ent:SetMaterial( mat )
			end
		end
		
		for ent,clr in pairs( DefClrs ) do
			if ent:IsValid() then
				ent:SetColor( clr.r, clr.g, clr.b, clr.a )
			end
		end
		
		-- Clean up our tables- we don't need them anymore.
		DefMats = {}
		DefClrs = {}
end

function SWEP:DrawHUD()
-- Inspection Derma
self:DoInspectionDerma()
-- 3D2D Ammo
self:DrawHUDAmmo() --so it's swappable easily
local SS = (ScrH()/900)
local SQUARE = surface.GetTextureID( "models/krazy/igla/target_square")
local DIAMOND = surface.GetTextureID( "models/krazy/igla/target_diamond")

local ownr = LocalPlayer()
local SS = (ScrH()/15000)
local TS = (ScrH()/1000)
local SW = (ScrW()/4)

if self:GetIronSightsRaw() == true and (self.IronSightsProgress > self:GetStat("ScopeOverlayThreshold")) and self:GetSprinting() == false and stat != TFA.Enum.STATUS_RELOADING and stat != TFA.Enum.STATUS_DRAW and self:GetStat("ThermalScope") then
		hook.Add( "RenderScene", "XRay_ApplyMats", XRayMat ) -- We need to call this every frame in singleplayer, otherwise the server would make the materials reset
		hook.Add( "RenderScreenspaceEffects", "XRay_RenderModify", XRayFX )
		--surface.SetDrawColor( 0, 255,0, 255 )
        --surface.SetTexture(JAV_NOISE)
        --surface.DrawTexturedRect( 0, 0, ScrW(),ScrH() )
		local crclr = (ScrW()) * (self.LockRadius/100)
		if self:GetStat("HeatSeekingMissile") then
			surface.DrawCircle(ScrW()/2, ScrH()/2, crclr, 0, 0, 0, 255)
		elseif self:GetStat("HeavyMissile") then
			surface.DrawCircle(ScrW()/2, ScrH()/2, crclr, 255, 0, 0, 255)
		elseif self:GetStat("PassiveRadarMissile") then
			surface.DrawCircle(ScrW()/2, ScrH()/2, crclr, 0, 0, 255, 255)
		elseif self:GetStat("ActiveRadarMissile") then
			surface.DrawCircle(ScrW()/2, ScrH()/2, crclr, 0, 255, 0, 255)
		end
		
		DrawMotionBlur( 0.2, 0.75, 0.01)
		if (self.LOCKD == 0 and self.Weapon:Clip1() == 1 and self:GetStat("HeatSeekingMissile")) then
			surface.SetDrawColor( 0, 0, 0, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
			
			surface.SetDrawColor( 0, 0, 0, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
		end
		
		if self:GetStat("HeavyMissile") then
			surface.SetDrawColor( 255, 0, 0, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
			
			surface.SetDrawColor( 255, 0, 0, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
		end
		
		if (self.LOCKD == 0 and self.Weapon:Clip1() == 1 and self:GetStat("PassiveRadarMissile")) or (self.JavHUD == true and self.Weapon:Clip1() == 0 and self:GetStat("PassiveRadarMissile") and self.LOCKD == 0) then
			surface.SetDrawColor( 0, 0, 255, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
			
			surface.SetDrawColor( 0, 0, 255, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
		end	
		
		if self:GetStat("ActiveRadarMissile") and self.Weapon:Clip1() == 1 then
			surface.SetDrawColor( 0, 255, 0, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
			
			surface.SetDrawColor( 0, 255, 0, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( SW, 0,ScrW()/2,ScrH())
		end
		
		--Friendly thermal dot
		for k,v in pairs( ents.GetAll() ) do
			if v:IsNPC() or v:IsPlayer() or v.LFS or v:IsValid() then
			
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
				
			end
		end
	else
		self.ClearThermals()
		self:resetstat()
		self.JavHUD = false
		self.Owner:StopSound( "scopehum" )

	end
	
    if self.JavHUD == true then
        local Tar = {}
        Tar.start = self.Owner:GetShootPos()
        Tar.endpos = self.Owner:GetShootPos() + ( self.Owner:GetAimVector() * 100^10 )
        Tar.filter = self.Owner
        Tar.mins = Vector( -15,-15,-15 )
        Tar.maxs = Vector( 15,15,15 )
        Tar.mask = MASK_SHOT_HULL
        local tr = util.TraceHull( Tar )	
		--State where target is LOCKED
		if (self.LOCKD >= 3 and self.Weapon:Clip1() == 1 and IsValid(self.LockedEnt)) or (IsValid(self.LockedEnt) and self.Weapon:Clip1() == 0 and self:GetStat("PassiveRadarMissile") and self.LOCKD >= 3) then
			local pos = ( self.LockedEnt:GetPos() + Vector(0,0,16 ) ):ToScreen()
			
			local pos = ( self.LockedEnt:GetPos() + Vector(0,0,16 ) ):ToScreen()
			local tly = ScrH()/250
			local tly2 = ScrH()/200
			local tlx = ScrW()/153.6
			local tlx2 = ScrW()/307.2
			
			local targx = pos.x - ScrW()/2
			local targy = pos.y - ScrH()/2
			
			local target = {}
			target.start = self.Owner:GetShootPos()
			target.endpos = self.LockedEnt:GetPos()
			
			target.filter = self.Owner
			target.mins = Vector( 1,1,1 ) 
			target.maxs = Vector( 1,1,1 )
			target.mask = MASK_SHOT_HULL
			local trtarg = util.TraceHull(target)
			
		if self:GetStat("HeatSeekingMissile") then
			surface.SetDrawColor( 0, 0, 0, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
			surface.SetDrawColor( 0, 0, 0, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
		end
		
		if self:GetStat("PassiveRadarMissile") then
			surface.SetDrawColor( 0, 0, 255, 255 )
			surface.SetTexture(DIAMOND)
			surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
			surface.SetDrawColor( 0, 0, 255, 255 )
			surface.SetTexture(SQUARE)
			surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
		end
		
        end
		
		//local tly = ScrH()/120
		//local tly2 = ScrH()/36
		//local tlx = ScrW()/51.20
		//local tlx2 = ScrW()/102.4
		
		
		
		-- Locking Lines
		if self.LOCKD >=1 and self.LOCKD < 3 and self.Weapon:Clip1() == 1 and IsValid(self.TempEnt) or (self.LOCKD >=1 and self.LOCKD < 3 and self.Weapon:Clip1() == 0 and self:GetStat("PassiveRadarMissile") and IsValid(self.TempEnt)) then
			local pos = ( self.TempEnt:GetPos() + Vector(0,0,16 ) ):ToScreen()
			local tly = ScrH()/240
			local tly2 = ScrH()/72
			local tlx = ScrW()/100
			local tlx2 = ScrW()/150
			--Simple clock to create blinking effect
			local clk = math.sin(CurTime() * 30) 
			local clkval = 0
			if clk > 0.2 then
				clkval = 255
			else
				clkval = 0
			end
			if self:GetStat("HeatSeekingMissile") then
				surface.SetDrawColor( Color( 0,0,0, clkval ))
				surface.SetTexture(SQUARE)
				surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
			end
			if self:GetStat("PassiveRadarMissile") then
				surface.SetDrawColor( Color( 0,0,255, clkval ))
				surface.SetTexture(SQUARE)
				surface.DrawTexturedRect( pos.x - 1000*TS / 2,pos.y - 900*TS / 2, 1000*TS, 900*TS)
			end
			
        end

		local ownr = LocalPlayer()
	else
		self.Owner:DrawViewModel( true )
		self.JavHUD = false
    end


    
end

function SWEP:OnRemove()
	self:StopSound( "scopehum" )
	self.Owner:StopSound( "igla_tracking" )
	self.Owner:StopSound( "igla_locked" )
	self.Locking = false
	self:ClearThermals()
	self:resetstat()
end
