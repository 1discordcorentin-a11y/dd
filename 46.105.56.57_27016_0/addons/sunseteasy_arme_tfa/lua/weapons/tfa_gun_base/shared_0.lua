-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/shared.lua
SWEP.Category = "" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep.
SWEP.Author = ""
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Instructions = ""
SWEP.DrawCrosshair = true
SWEP.DrawCrosshairIronSights = false
SWEP.ViewModelFOV = 65
SWEP.ViewModelFlip = false
SWEP.Skin = 0 --Viewmodel skin
SWEP.Spawnable = false
SWEP.IsTFAWeapon = true

SWEP.LoopedReload = false
SWEP.LoopedReloadInsertAmount = 1
SWEP.ShotgunEmptyAnim = false
SWEP.ShotgunEmptyAnim_Shell = true
SWEP.ShotgunStartAnimShell = false --shotgun start anim inserts shell

SWEP.Secondary.IronSightsEnabled = true
SWEP.Secondary.ScopeZoom = 1
SWEP.Secondary.ScopeScreenScale = 0.392592592592592

SWEP.RegularMoveSpeedMultiplier = 1

SWEP.FireSoundAffectedByClipSize = true

SWEP.Primary.Damage = -1
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.NumShots = 1
SWEP.Primary.Force = -1
SWEP.Primary.Knockback = -1
SWEP.Primary.Recoil = 1
SWEP.Primary.RPM = 600
SWEP.Primary.RPM_Semi = -1
SWEP.Primary.RPM_Burst = -1
SWEP.Primary.StaticRecoilFactor = 0.5
SWEP.Primary.KickUp = 0.5
SWEP.Primary.KickDown = 0.5
SWEP.Primary.KickRight = 0.5
SWEP.Primary.KickHorizontal = 0.5
SWEP.Primary.DamageType = nil
SWEP.Primary.Ammo = "smg1"
SWEP.Primary.AmmoConsumption = 1
SWEP.Primary.Spread = 0
SWEP.Primary.DisplaySpread = true
SWEP.Primary.SpreadMultiplierMax = -1 --How far the spread can expand when you shoot.
SWEP.Primary.SpreadIncrement = -1 --What percentage of the modifier is added on, per shot.
SWEP.Primary.SpreadRecovery = -1 --How much the spread recovers, per second.
SWEP.Primary.SpreadRecoveryDelay = 0
SWEP.Primary.IronAccuracy = 0
SWEP.Primary.Range = -1--1200
SWEP.Primary.RangeFalloff = -1--0.5
SWEP.Primary.PenetrationMultiplier = 1
SWEP.Primary.DryFireDelay = nil

--[[Actual clientside values]]--

SWEP.DrawAmmo                       = true              -- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox              = false             -- Should draw the weapon info box
SWEP.BounceWeaponIcon               = false             -- Should the weapon icon bounce?

local sv_tfa_jamming = GetConVar("sv_tfa_jamming")
local sv_tfa_jamming_mult = GetConVar("sv_tfa_jamming_mult")
local sv_tfa_jamming_factor = GetConVar("sv_tfa_jamming_factor")
local sv_tfa_jamming_factor_inc = GetConVar("sv_tfa_jamming_factor_inc")

-- RP owners always like realism, so this feature might be something they like. Enable it for them!
TFA_AUTOJAMMING_ENABLED = string.find(engine.ActiveGamemode(), 'rp') or
	string.find(engine.ActiveGamemode(), 'roleplay') or
	string.find(engine.ActiveGamemode(), 'nutscript') or
	string.find(engine.ActiveGamemode(), 'serious') or
	TFA_ENABLE_JAMMING_BY_DEFAULT

SWEP.CanJam = tobool(TFA_AUTOJAMMING_ENABLED)

SWEP.JamChance = 0.04
SWEP.JamFactor = 0.06

SWEP.BoltAction = false --Unscope/sight after you shoot?
SWEP.BoltAction_Forced = false
SWEP.Scoped = false --Draw a scope overlay?
SWEP.ScopeOverlayThreshold = 0.875 --Percentage you have to be sighted in to see the scope.
SWEP.BoltTimerOffset = 0.25 --How long you stay sighted in after shooting, with a bolt action.
SWEP.ScopeScale = 0.5
SWEP.ReticleScale = 0.7

SWEP.MuzzleAttachment = "1"
SWEP.ShellAttachment = "2"

SWEP.MuzzleFlashEnabled = true
SWEP.MuzzleFlashEffect = nil
SWEP.MuzzleFlashEffectSilenced = "tfa_muzzleflash_silenced"
SWEP.CustomMuzzleFlash = true

SWEP.EjectionSmokeEnabled = true

SWEP.LuaShellEject = false
SWEP.LuaShellEjectDelay = 0
SWEP.LuaShellEffect = nil --Defaults to blowback

SWEP.SmokeParticle = nil --Smoke particle (ID within the PCF), defaults to something else based on holdtype

SWEP.StatusLengthOverride = {} --Changes the status delay of a given animation; only used on reloads.  Otherwise, use SequenceLengthOverride or one of the others
SWEP.SequenceLengthOverride = {} --Changes both the status delay and the nextprimaryfire of a given animation
SWEP.SequenceTimeOverride = {} --Like above but changes animation length to a target
SWEP.SequenceRateOverride = {} --Like above but scales animation length rather than being absolute

SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0, -1, 0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.BlowbackAllowAnimation = false

SWEP.ProceduralHolsterEnabled = nil
SWEP.ProceduralHolsterTime = 0.3
SWEP.ProceduralHolsterPosition = Vector(3, 0, -5)
SWEP.ProceduralHolsterAngle = Vector(-40, -30, 10)

SWEP.IsProceduralReloadBased = false --Do we reload using lua instead of a .mdl animation
SWEP.ProceduralReloadTime = 1 --Time to take when procedurally reloading, including transition in (but not out)

SWEP.Blowback_PistolMode_Disabled = {
	[ACT_VM_RELOAD] = true,
	[ACT_VM_RELOAD_EMPTY] = true,
	[ACT_VM_DRAW_EMPTY] = true,
	[ACT_VM_IDLE_EMPTY] = true,
	[ACT_VM_HOLSTER_EMPTY] = true,
	[ACT_VM_DRYFIRE] = true,
	[ACT_VM_FIDGET] = true,
	[ACT_VM_FIDGET_EMPTY] = true
}

SWEP.Blowback_Shell_Enabled = true
SWEP.Blowback_Shell_Effect = "ShellEject"

SWEP.Secondary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.AmmoConsumption = 0

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.Walk_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.Customize_Mode = TFA.Enum.LOCOMOTION_LUA -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintFOVOffset = 5
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation

SWEP.IronSightTime = 0.3
SWEP.IronSightsSensitivity = 1

SWEP.InspectPosDef = Vector(9.779, -11.658, -2.241)
SWEP.InspectAngDef = Vector(24.622, 42.915, 15.477)

SWEP.SprintViewModelPosition = Vector(0,0,0)
SWEP.SprintViewModelAngle = Vector(0,0,0)
SWEP.AllowSprintAttack = false --Shoot while sprinting?

SWEP.CrouchViewModelPosition = Vector(0, -1, -.5)
SWEP.CrouchViewModelAngle = Vector(0, 0, 0)

SWEP.Primary.RecoilLUT_IronSightsMult = 0.5
SWEP.Primary.RecoilLUT_AnglePunchMult = 0.25
SWEP.Primary.RecoilLUT_ViewPunchMult = 1

SWEP.EventTable = {}

SWEP.RTMaterialOverride = nil
SWEP.RTOpaque = false
SWEP.RTCode = nil--function(self) return end
SWEP.RTBGBlur = true

SWEP.ViewModelPosition = Vector(0,0,0)
SWEP.ViewModelAngle = Vector(0,0,0)
SWEP.CameraOffset = Angle(0, 0, 0)
SWEP.AdditiveViewModelPosition = true

SWEP.AllowIronSightsDoF = true

SWEP.Primary.DisplayFalloff = true

SWEP.IronAnimation = {
	--[[
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Idle_To_Iron", --Number for act, String/Number for sequence
		["value_empty"] = "Idle_To_Iron_Dry",
		["transition"] = true
	}, --Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Idle_Iron", --Number for act, String/Number for sequence
		["value_empty"] = "Idle_Iron_Dry"
	}, --Looping Animation
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Iron_To_Idle", --Number for act, String/Number for sequence
		["value_empty"] = "Iron_To_Idle_Dry",
		["transition"] = true
	}, --Outward transition
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Fire_Iron", --Number for act, String/Number for sequence
		["value_last"] = "Fire_Iron_Last",
		["value_empty"] = "Fire_Iron_Dry"
	} --What do you think
	]]--
}

SWEP.SprintAnimation = {
	--[[
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Idle_to_Sprint", --Number for act, String/Number for sequence
		["value_empty"] = "Idle_to_Sprint_Empty",
		["transition"] = true
	}, --Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Sprint_", --Number for act, String/Number for sequence
		["value_empty"] = "Sprint_Empty_",
		["is_idle"] = true
	},--looping animation
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "Sprint_to_Idle", --Number for act, String/Number for sequence
		["value_empty"] = "Sprint_to_Idle_Empty",
		["transition"] = true
	} --Outward transition
	]]--
}

SWEP.ShootAnimation = {--[[
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "shoot_loop_start", --Number for act, String/Number for sequence
		["value_is"] = "shoot_loop_iron_start"
	},
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "shoot_loop", --Number for act, String/Number for sequence
		["value_is"] = "shoot_loop_iron",
		["is_idle"] = true
	},
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "shoot_loop_end", --Number for act, String/Number for sequence
		["value_is"] = "shoot_loop_iron_end"
	}]]--
}

SWEP.FirstDeployEnabled = nil--Force first deploy enabled

--[[Dont edit under this unless you know what u r doing]]

SWEP.IronSightsProgress = 0
SWEP.CLIronSightsProgress = 0
SWEP.SprintProgress = 0
SWEP.WalkProgress = 0
SWEP.SpreadRatio = 0
SWEP.CrouchingRatio = 0
SWEP.SmokeParticles = {
	pistol = "tfa_ins2_weapon_muzzle_smoke",
	smg = "tfa_ins2_weapon_muzzle_smoke",
	grenade = "tfa_ins2_weapon_muzzle_smoke",
	ar2 = "tfa_ins2_weapon_muzzle_smoke",
	shotgun = "tfa_ins2_weapon_muzzle_smoke",
	rpg = "tfa_ins2_weapon_muzzle_smoke",
	physgun = "tfa_ins2_weapon_muzzle_smoke",
	crossbow = "tfa_ins2_weapon_muzzle_smoke",
	melee = "tfa_ins2_weapon_muzzle_smoke",
	slam = "tfa_ins2_weapon_muzzle_smoke",
	normal = "tfa_ins2_weapon_muzzle_smoke",
	melee2 = "tfa_ins2_weapon_muzzle_smoke",
	knife = "tfa_ins2_weapon_muzzle_smoke",
	duel = "tfa_ins2_weapon_muzzle_smoke",
	camera = "tfa_ins2_weapon_muzzle_smoke",
	magic = "tfa_ins2_weapon_muzzle_smoke",
	revolver = "tfa_ins2_weapon_muzzle_smoke",
	silenced = "tfa_ins2_weapon_muzzle_smoke"
}
--[[ SWEP.SmokeParticles = {
	pistol = "weapon_muzzle_smoke",
	smg = "weapon_muzzle_smoke",
	grenade = "weapon_muzzle_smoke",
	ar2 = "weapon_muzzle_smoke",
	shotgun = "weapon_muzzle_smoke_long",
	rpg = "weapon_muzzle_smoke_long",
	physgun = "weapon_muzzle_smoke_long",
	crossbow = "weapon_muzzle_smoke_long",
	melee = "weapon_muzzle_smoke",
	slam = "weapon_muzzle_smoke",
	normal = "weapon_muzzle_smoke",
	melee2 = "weapon_muzzle_smoke",
	knife = "weapon_muzzle_smoke",
	duel = "weapon_muzzle_smoke",
	camera = "weapon_muzzle_smoke",
	magic = "weapon_muzzle_smoke",
	revolver = "weapon_muzzle_smoke_long",
	silenced = "weapon_muzzle_smoke"
}--]]
--[[
SWEP.SmokeParticles = {
	pistol = "smoke_trail_controlled",
	smg = "smoke_trail_tfa",
	grenade = "smoke_trail_tfa",
	ar2 = "smoke_trail_tfa",
	shotgun = "smoke_trail_wild",
	rpg = "smoke_trail_tfa",
	physgun = "smoke_trail_tfa",
	crossbow = "smoke_trail_tfa",
	melee = "smoke_trail_tfa",
	slam = "smoke_trail_tfa",
	normal = "smoke_trail_tfa",
	melee2 = "smoke_trail_tfa",
	knife = "smoke_trail_tfa",
	duel = "smoke_trail_tfa",
	camera = "smoke_trail_tfa",
	magic = "smoke_trail_tfa",
	revolver = "smoke_trail_tfa",
	silenced = "smoke_trail_controlled"
}
]]--

SWEP.Inspecting = false
SWEP.InspectingProgress = 0
SWEP.LuaShellRequestTime = -1
SWEP.BobScale = 0
SWEP.SwayScale = 0
SWEP.BoltDelay = 1
SWEP.ProceduralHolsterProgress = 0
SWEP.BurstCount = 0
SWEP.DefaultFOV = 90
SWEP.m_WeaponDeploySpeed = 255

--[[ Localize Functions  ]]
local function l_Lerp(v, f, t)
	return f + (t - f) * v
end
local l_mathApproach = math.Approach
local l_CT = CurTime

-- SUNSET PERF 22/12/2026 : fonctions du moteur appelees sans passer par le __index Lua de l'entite (WEAPON : fonctions que
-- __index trouve en premier dans la meta Weapon, une arme ne peut pas les remplacer)
local ENTITY = FindMetaTable("Entity")
local WEAPON = FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

-- Stat lue directement dans les valeurs finales de l'arme (voir LECTURE DIRECTE dans stat.lua), sinon GetStatL
local function Stat(self, self2, nom, defaut)
	local v = self2.SunsetStatsL[nom]
	if v ~= nil then return v end

	return self2.GetStatL(self, nom, defaut)
end
--[[Frequently Reused Local Vars]]
local stat --Weapon status
local ct  = 0--Curtime, frametime, real frametime
local sp = game.SinglePlayer() --Singleplayer
local developer = GetConVar("developer")

--[[ MIROIR DES VARIABLES RESEAU, SERVEUR SEULEMENT (SUNSET PERF 22/12/2026)
	Une arme tenue lit ~40 variables reseau par tick et en ecrit ~10, presque toujours la meme valeur : chaque lecture est un
	appel au moteur, chaque ecriture deux. Le serveur est le seul a ecrire ces variables : leur valeur est gardee en Lua.
	- Get : la valeur gardee ;
	- Set : appelle les NetworkVarNotify comme avant, puis n'ecrit dans le moteur que si la valeur change (le moteur ignorait
	  deja une ecriture identique). La valeur est relue apres l'ecriture : meme arrondi (Float) et meme conversion (Int).
	Nombres et vrai/faux seulement (une entite peut etre supprimee, un vecteur peut etre modifie sur place). Chez les joueurs,
	rien ne change : le reseau et la prediction ecrivent ces variables sans passer par Lua.
	Ne pas ecrire ces variables par self.dt.X ou SetDTInt : le miroir ne le verrait pas (rien ne le fait dans nos addons).
]]
local MIROIR = {Bool = true, Float = true, Int = true}

local function sunset_miroir(self, typeIn, nom)
	if not MIROIR[typeIn] then return end

	local meta = istable(self.dt) and getmetatable(self.dt)
	if not istable(meta) or not isfunction(meta.__index) then return end

	local cle, donnees = debug.getupvalue(meta.__index, 1)
	local d = cle == "datatable" and istable(donnees) and donnees[nom]
	if not istable(d) or not isfunction(d.GetFunc) or not isfunction(d.SetFunc) or not istable(d.Notify) or not isnumber(d.index) then return end

	local self2 = GetTable(self)
	self2.SunsetDT = self2.SunsetDT or {}

	local valeurs, index, lire, ecrire, avertir = self2.SunsetDT, d.index, d.GetFunc, d.SetFunc, d.Notify
	valeurs[nom] = lire(self, index)

	self["Get" .. nom] = function()
		return valeurs[nom]
	end

	self["Set" .. nom] = function(_, valeur)
		local avant = valeurs[nom]

		if avertir[1] then
			for i = 1, #avertir do
				avertir[i](self, nom, avant, valeur)
			end
		elseif valeur == avant then
			return
		end

		ecrire(self, index, valeur)
		valeurs[nom] = lire(self, index)
	end
end

function SWEP:NetworkVarTFA(typeIn, nameIn)
	local self2 = GetTable(self)
	if not self2.TrackedDTTypes then
		self2.TrackedDTTypes = {
			Angle = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
			Bool = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
			Entity = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
			Float = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
			Int = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
			String = {0, 1, 2, 3},
			Vector = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31},
		}

		if istable(self2.dt) then
			local meta = getmetatable(self2.dt)

			if istable(meta) and isfunction(meta.__index) then
				local name, value = debug.getupvalue(meta.__index, 1)

				if name == "datatable" and istable(value) then
					for variableName, variableData in SortedPairs(value) do
						if istable(variableData) and isstring(variableData.typename) and isnumber(variableData.index) then
							local trackedData = self2.TrackedDTTypes[variableData.typename]

							if trackedData then
								table.RemoveByValue(trackedData, variableData.index)
							end
						end
					end
				end
			end
		end
	end

	if not self2.TrackedDTTypes[typeIn] then
		error("Variable type " .. typeIn .. " is invalid")
	end

	local gatherindex = table.remove(self2.TrackedDTTypes[typeIn], 1)

	if gatherindex then
		(self["NetworkVar_TFA"] or self["NetworkVar"])(self, typeIn, gatherindex, nameIn)
		if SERVER then sunset_miroir(self, typeIn, nameIn) end
		return
	end

	local get = self["GetNW2" .. typeIn]
	local set = self["SetNW2" .. typeIn]

	self["Set" .. nameIn] = function(_self, value)
		set(_self, nameIn, value)
	end

	self["Get" .. nameIn] = function(_self, def)
		return get(_self, nameIn, def)
	end

	if developer:GetBool() then
		print("[TFA Base] developer 1: Variable " .. nameIn .. " can not use DTVars due to " .. typeIn .. " index exhaust")
	end
end

--[[
Function Name:  SetupDataTables
Syntax: Should not be manually called.
Returns:  Nothing.  Simple sets up DTVars to be networked.
Purpose:  Networking.
]]
function SWEP:SetupDataTables()
	local self2 = GetTable(self)
	self2.TrackedDTTypes = nil
	self2.NetworkVar_TFA = self2.NetworkVar

	--self:NetworkVarTFA("Bool", "IronSights")
	self2.NetworkVarTFA(self, "Bool", "IronSightsRaw")
	self2.NetworkVarTFA(self, "Bool", "Sprinting")
	self2.NetworkVarTFA(self, "Bool", "Silenced")
	self2.NetworkVarTFA(self, "Bool", "ReloadLoopCancel")
	self2.NetworkVarTFA(self, "Bool", "Walking")
	self2.NetworkVarTFA(self, "Bool", "Customizing")

	self2.GetShotgunCancel = self2.GetReloadLoopCancel
	self2.SetShotgunCancel = self2.SetReloadLoopCancel

	self2.NetworkVarTFA(self, "Bool", "FlashlightEnabled")
	self2.NetworkVarTFA(self, "Bool", "Jammed")
	self2.NetworkVarTFA(self, "Bool", "FirstDeployEvent")
	self2.NetworkVarTFA(self, "Bool", "IsCyclingSafety")
	self2.NetworkVarTFA(self, "Bool", "SafetyCycleAnimated")
	self2.NetworkVarTFA(self, "Bool", "HasPlayedEmptyClick")

	self2.NetworkVarTFA(self, "Float", "StatusEnd")
	self2.NetworkVarTFA(self, "Float", "NextIdleAnim")
	self2.NetworkVarTFA(self, "Float", "NextLoopSoundCheck")
	self2.NetworkVarTFA(self, "Float", "JamFactor")
	self2.NetworkVarTFA(self, "Float", "EventTimer")
	self2.NetworkVarTFA(self, "Float", "LastGunFire")

	self2.NetworkVarTFA(self, "Int", "StatusRaw")
	self2.NetworkVarTFA(self, "Int", "FireMode")
	self2.NetworkVarTFA(self, "Int", "LastActivity")
	self2.NetworkVarTFA(self, "Int", "BurstCount")
	self2.NetworkVarTFA(self, "Int", "ShootStatus")
	self2.NetworkVarTFA(self, "Int", "EventStatus1")
	self2.NetworkVarTFA(self, "Int", "EventStatus2")
	self2.NetworkVarTFA(self, "Int", "EventStatus3")
	self2.NetworkVarTFA(self, "Int", "EventStatus4")
	self2.NetworkVarTFA(self, "Int", "EventStatus5")
	self2.NetworkVarTFA(self, "Int", "EventStatus6")
	self2.NetworkVarTFA(self, "Int", "EventStatus7")
	self2.NetworkVarTFA(self, "Int", "EventStatus8")

	self2.NetworkVarTFA(self, "Bool", "RecoilLoop")
	self2.NetworkVarTFA(self, "Bool", "RecoilThink")

	self2.NetworkVarTFA(self, "Float", "RecoilInProgress")
	self2.NetworkVarTFA(self, "Float", "RecoilInWait")
	self2.NetworkVarTFA(self, "Float", "RecoilLoopProgress")
	self2.NetworkVarTFA(self, "Float", "RecoilLoopWait")
	self2.NetworkVarTFA(self, "Float", "RecoilOutProgress")

	-- SUNSET 22/12/2026 : toujours refaites (avec les fonctions qui viennent d'etre creees)
	self2.get_event_status_lut = {}
	self2.set_event_status_lut = {}

	for i = 1, 8 do
		self2.get_event_status_lut[i] = self['GetEventStatus' .. i]
		self2.set_event_status_lut[i] = self['SetEventStatus' .. i]
	end

	self2.NetworkVarTFA(self, "Entity", "SwapTarget")

	self2.NetworkVarTFA(self, "Float", "SpreadRatio")
	self2.NetworkVarTFA(self, "Float", "IronSightsProgress")
	self2.NetworkVarTFA(self, "Float", "ProceduralHolsterProgress")
	self2.NetworkVarTFA(self, "Float", "InspectingProgress")
	self2.NetworkVarTFA(self, "Float", "JumpRatio")
	self2.NetworkVarTFA(self, "Float", "CrouchingRatio")

	self2.NetworkVarTFA(self, "Float", "ViewPunchBuild")
	self2.NetworkVarTFA(self, "Float", "ViewPunchP")
	self2.NetworkVarTFA(self, "Float", "ViewPunchY")

	self2.NetworkVarTFA(self, "Float", "SprintProgress")
	self2.NetworkVarTFA(self, "Float", "WalkProgress")
	self2.NetworkVarTFA(self, "Float", "LastVelocity")

	self2.NetworkVarTFA(self, "Int", "AnimCycle")

	self2.NetworkVarTFA(self, "Vector", "QueuedRecoil")

	-- SUNSET PERF 22/12/2026 : l'arme s'inscrit elle-meme quand elle a un recul en attente (hook TFAMove, common/bullet.lua)
	if SERVER then
		local ecrireFile = self2.SetQueuedRecoil
		local attente = self2.GetQueuedRecoil(self)
		TFA.SunsetReculs[self] = attente and not attente:IsZero() and true or nil

		self.SetQueuedRecoil = function(arme, recul)
			TFA.SunsetReculs[self] = not recul:IsZero() and true or nil
			ecrireFile(arme, recul)
		end
	end

	self2.NetworkVarTFA(self, "Float", "PrevRecoilAngleTime")
	self2.NetworkVarTFA(self, "Angle", "PrevRecoilAngle")

	self2.NetworkVarTFA(self, "Bool", "CustomizeUpdated")
	self2.NetworkVarTFA(self, "Bool", "IronSightsOldFinal")

	function self.NetworkVar(self2, typeIn, slotIn, nameIn)
		return self2:NetworkVarTFA(typeIn, nameIn)
	end

	self2.NetworkVarTFA(self, "Float", "StatusStart")
	self2.NetworkVarTFA(self, "Float", "LastSafetyShoot")

	self2.NetworkVarTFA(self, "Int", "LastSequence")
	self2.NetworkVarTFA(self, "Int", "DownButtons")
	self2.NetworkVarTFA(self, "Int", "LastPressedButtons")

	self2.NetworkVarTFA(self, "Float", "LastReloadPressed")

	self2.NetworkVarTFA(self, "Float", "LastIronSightsPressed")

	self2.GetStatus = self2.GetStatusRaw
	self2.GetIronSights = self2.GetIronSightsOldFinal
	self2.GetIronSightsDirect = self2.GetIronSightsOldFinal

	self2.NetworkVarTFA(self, "Bool", "IsFirstDeploy")
	self2.NetworkVarTFA(self, "Float", "LastDeployAnim")

	self2.AddNetworkVarWatchers(self)
	if CLIENT then
		self2.AddNetworkVarWatchersCL(self)
	end

	hook.Run("TFA_SetupDataTables", self)
end

function SWEP:AddNetworkVarWatchers()
	local self2 = GetTable(self)
	self2.NetworkVarNotify(self, "Customizing", self2.CustomizingUpdated)

	hook.Run("TFA_AddNetworkVarWatchers", self)
end

function SWEP:GetStatusProgress(unpredicted)
	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_IDLE then return 1 end
	local StatusStart = self2.GetStatusStart(self)

	if StatusStart <= 0 then return end
	local StatusEnd = self2.GetStatusEnd(self)

	if StatusStart > StatusEnd then return 1 end

	local time = unpredicted and (l_CT() + (self2.CurTimePredictionAdvance or 0)) or l_CT()
	if StatusStart >= time then return 0 end
	if StatusEnd <= time then return 1 end

	return (time - StatusStart) / (StatusEnd - StatusStart)
end

function SWEP:GetStatusProgressTime(unpredicted)
	local self2 = GetTable(self)
	if self2.GetStatus(self) == TFA.Enum.STATUS_IDLE then return 0 end
	local StatusStart = self2.GetStatusStart(self)

	if StatusStart <= 0 then return end
	local StatusEnd = self2.GetStatusEnd(self)

	if StatusStart > StatusEnd then return 0 end

	local time = unpredicted and (l_CT() + (self2.CurTimePredictionAdvance or 0)) or l_CT()
	if StatusEnd <= time then return 0 end

	return StatusEnd - time
end

function SWEP:SetStatus(statusIn, timeOn)
	local self2 = GetTable(self)
	self2.SetStatusRaw(self, statusIn)
	self2.SetStatusStart(self, l_CT())

	if timeOn ~= nil then
		self2.SetStatusEnd(self, timeOn)
	end
end

function SWEP:ScheduleStatus(statusIn, timeFor)
	local self2 = GetTable(self)
	self2.SetStatusRaw(self, statusIn)
	local time = l_CT()
	self2.SetStatusStart(self, time)
	self2.SetStatusEnd(self, time + timeFor)
end

function SWEP:ExtendStatus(timeFor)
	local self2 = GetTable(self)
	self2.SetStatusEnd(self, self2.GetStatusEnd(self) + timeFor)
end

function SWEP:ExtendStatusTo(timeFor)
	local self2 = GetTable(self)
	self2.SetStatusEnd(self, math.max(self2.GetStatusEnd(self), timeFor))
end

--[[
Function Name:  Initialize
Syntax: Should not be normally called.
Notes:   Called after actual SWEP code, but before deploy, and only once.
Returns:  Nothing.  Sets the intial values for the SWEP when it's created.
Purpose:  Standard SWEP Function
]]

local PistolHoldTypes = {
	["pistol"] = true,
	["357"] = true,
	["revolver"] = true
}
local MeleeHoldTypes = {
	["melee"] = true,
	["melee2"] = true,
	["knife"] = true
}

local patch_blacklist

do
	local string_sub = string.sub

	function patch_blacklist(input, structure_version)
		local target = {}

		for key in pairs(input) do
			target[TFA.RemapStatPath(key, TFA.LatestDataVersion, structure_version)] = true
		end

		table.Empty(input)

		setmetatable(input, {
			__index = target,
			__newindex = function(_, key, value)
				target[TFA.RemapStatPath(key, TFA.LatestDataVersion, structure_version)] = value
			end
		})

		return target
	end
end

function SWEP:Initialize()
	local self2 = GetTable(self)

	if self2.HasInitialized then
		ErrorNoHalt(debug.traceback("SWEP:Initialize was called out of order", 2) .. "\n")
		return
	end

	self2.HasInitialized = true

	--TFA.MigrateStructure(self, self2, self:GetClass(), true)

	hook.Run("TFA_PreInitialize", self)

	self2.DrawCrosshairDefault = self2.DrawCrosshair

	if not self2.BobScaleCustom or self2.BobScaleCustom <= 0 then
		self2.BobScaleCustom = 1
	end

	TFA.UnfoldBaseClass(self2.Primary)
	TFA.UnfoldBaseClass(self2.Secondary)

	TFA.UnfoldBaseClass(self2.Primary.PenetrationMaterials)

	TFA.UnfoldBaseClass(self2.AttachmentTableOverride)

	--[[for k, v in pairs(self2.AttachmentTableOverride) do
		if istable(v) and k ~= "BaseClass" then
			TFA.MigrateStructure(self, v, self:GetClass(), false)
		end
	end]]

	self2.Primary.BaseClass = nil
	self2.Secondary.BaseClass = nil

	if self2.Primary.DisplayIronSpread == nil then
		self2.Primary.DisplayIronSpread = self2.Primary.DisplaySpread
	end

	self2.Primary_TFA = table.Copy(self2.Primary)
	self2.Secondary_TFA = table.Copy(self2.Secondary)

	self2.BobScale = 0
	self2.SwayScaleCustom = 1
	self2.SwayScale = 0
	self2.SetSilenced(self, self2.Silenced or self2.DefaultSilenced)
	self2.Silenced = self2.Silenced or self2.DefaultSilenced
	self2.InitializeAnims(self)
	self2.InitializeMaterialTable(self)

	self2.RunAutoDetection(self)

	table.Merge(self2.Primary, self2.Primary_TFA)
	table.Merge(self2.Secondary, self2.Secondary_TFA)

	TFA.UnfoldBaseClass(self2.StatCache_Blacklist)
	self2.StatCache_Blacklist_Real = patch_blacklist(self2.StatCache_Blacklist, self2.TFADataVersion)

	TFA.UnfoldBaseClass(self2.Attachments)
	TFA.UnfoldBaseClass(self2.GetStatRaw(self, "ViewModelElements", TFA.LatestDataVersion))
	TFA.UnfoldBaseClass(self2.ViewModelBoneMods)
	TFA.UnfoldBaseClass(self2.EventTable)

	TFA.UnfoldBaseClass(self2.Blowback_PistolMode_Disabled)
	TFA.UnfoldBaseClass(self2.IronAnimation)
	TFA.UnfoldBaseClass(self2.SprintAnimation)
	TFA.UnfoldBaseClass(self2.ShootAnimation)
	TFA.UnfoldBaseClass(self2.SmokeParticles)

	self2.ClearStatCache(self)

	self2.InitAttachments(self)

	self2.WorldModelBodygroups = self2.GetStatRawL(self, "WorldModelBodygroups")
	self2.ViewModelBodygroups = self2.GetStatRawL(self, "ViewModelBodygroups")

	if not self2.GetStatRawL(self, "AimingDownSightsSpeedMultiplier") then
		self2.SetStatRawL(self, "AimingDownSightsSpeedMultiplier", self2.GetStatRawL(self, "RegularMoveSpeedMultiplier") * 0.8)
	end

	if isnumber(self2.GetStatL(self, "Skin")) then
		ENTITY.SetSkin(self, self2.GetStatL(self, "Skin"))
	end

	self2.ResetAnimCycle(self)
	self2.ResetFirstDeploy(self)

	self2.SetNextLoopSoundCheck(self, -1)
	self2.SetShootStatus(self, TFA.Enum.SHOOT_IDLE)

	if SERVER and ENTITY.GetOwner(self):IsNPC() then
		local seq = ENTITY.GetOwner(self):LookupSequence("shootp1")

		if MeleeHoldTypes[self2.DefaultHoldType or self2.HoldType] then
			if ENTITY.GetOwner(self):GetSequenceName(seq) == "shootp1" then
				self2.SetWeaponHoldType(self, "melee2")
			else
				self2.SetWeaponHoldType(self, "melee")
			end
		elseif PistolHoldTypes[self2.DefaultHoldType or self2.HoldType] then
			if ENTITY.GetOwner(self):GetSequenceName(seq) == "shootp1" then
				self2.SetWeaponHoldType(self, "pistol")
			else
				self2.SetWeaponHoldType(self, "smg")
			end
		else
			self2.SetWeaponHoldType(self, self2.DefaultHoldType or self2.HoldType)
		end

		if ENTITY.GetOwner(self):GetClass() == "npc_citizen" then
			ENTITY.GetOwner(self):Fire( "DisableWeaponPickup", "", 0 )
		end

		ENTITY.GetOwner(self):SetKeyValue("spawnflags", "256")

		return
	end

	hook.Run("TFA_Initialize", self)
end

function SWEP:NPCWeaponThinkHook()
	local self2 = GetTable(self)

	if not ENTITY.GetOwner(self):IsNPC() then
		hook.Remove("TFA_NPCWeaponThink", self)
		return
	end

	self2.Think(self)
end

--[[
Function Name:  Deploy
Syntax: self:Deploy()
Notes:  Called after self:Initialize().  Called each time you draw the gun.  This is also essential to clearing out old networked vars and resetting them.
Returns:  True/False to allow quickswitch.  Why not?  You should really return true.
Purpose:  Standard SWEP Function
]]

function SWEP:Deploy()
	local self2 = GetTable(self)
	hook.Run("TFA_PreDeploy", self)
	local ply = ENTITY.GetOwner(self)

	local IsPlayerOwned = IsValid(ply) and ply:IsPlayer()
	local IsNPCOwned = ply:IsNPC()

	self2.IsNPCOwned = IsNPCOwned

	if IsPlayerOwned then
		if IsValid(ply:GetViewModel()) then
			self2.OwnerViewModel = ply:GetViewModel()
		end

		if SERVER and self2.GetStatL(self, "FlashlightAttachment", 0) > 0 and ply:FlashlightIsOn() then
			if not self2.GetFlashlightEnabled(self) then
				self2.ToggleFlashlight(self, true)
			end

			ply:Flashlight(false)
		end

		if CLIENT then
			self2.ResetKeyBindHintAlpha(self)
		elseif sp then
			WEAPON.CallOnClient(self, "ResetKeyBindHintAlpha")
		end
	end

	ct = l_CT()

	if IsNPCOwned then
		local v = hook.Run("TFA_Deploy", self)

		if v ~= nil then return v end

		return true
	end -- why call deploy on npcs????

	if not self2.VMIV(self) then
		print("Invalid VM on owner: ")
		print(ply)

		return
	end

	if not self2.HasDetectedValidAnimations then
		self2.CacheAnimations(self)
	end

	local _, tanim, ttype = self2.ChooseDrawAnim(self)

	if sp then
		WEAPON.CallOnClient(self, "ChooseDrawAnim", "")
	end

	local len = self2.GetActivityLength(self, tanim, false, ttype)

	self2.ScheduleStatus(self, TFA.Enum.STATUS_DRAW, len)
	self2.SetFirstDeployEvent(self, true)

	WEAPON.SetNextPrimaryFire(self, ct + len)
	self2.SetIronSightsRaw(self, false)

	if not self2.GetStatL(self, "PumpAction") then
		self2.SetReloadLoopCancel(self,  false )
	end

	self2.SetBurstCount(self, 0)

	self2.SetIronSightsProgress(self, 0)
	self2.SetSprintProgress(self, 0)
	self2.SetInspectingProgress(self, 0)
	self2.SetProceduralHolsterProgress(self, 0)

	if self2.GetCustomizing(self) then
		self2.ToggleCustomize(self)
	end

	self2.DefaultFOV = TFADUSKFOV or ( IsValid(ply) and ply:GetFOV() or 90 )

	self2.ApplyViewModelModifications(self)
	WEAPON.CallOnClient(self, "ApplyViewModelModifications")

	local v = hook.Run("TFA_Deploy", self)

	if v ~= nil then return v end

	return true
end

--[[
Function Name:  Holster
Syntax: self:Holster( weapon entity to switch to )
Notes:  This is kind of broken.  I had to manually select the new weapon using ply:ConCommand.  Returning true is simply not enough.  This is also essential to clearing out old networked vars and resetting them.
Returns:  True/False to allow holster.  Useful for animations.
Purpose:  Standard SWEP Function
]]
function SWEP:Holster(target)
	local self2 = GetTable(self)

	local v = hook.Run("TFA_PreHolster", self, target)
	if v ~= nil then return v end

	if not IsValid(target) then
		self2.InspectingProgress = 0

		return true
	end

	if not IsValid(self) then return end
	ct = l_CT()
	stat = self2.GetStatus(self)

	if not TFA.Enum.HolsterStatus[stat] then
		if stat == TFA.Enum.STATUS_RELOADING_WAIT and WEAPON.Clip1(self) <= self2.GetStatL(self, "Primary.ClipSize") and (not self2.GetStatL(self, "Primary.DisableChambering")) and (not self2.GetStatL(self, "LoopedReload")) then
			self2.ResetFirstDeploy(self)

			if sp then
				WEAPON.CallOnClient(self, "ResetFirstDeploy", "")
			end
		end

		local success, tanim, ttype = self2.ChooseHolsterAnim(self)

		if IsFirstTimePredicted() then
			self2.SetSwapTarget(self, target)
		end

		self2.ScheduleStatus(self, TFA.Enum.STATUS_HOLSTER, success and self2.GetActivityLength(self, tanim, false, ttype) or (self2.GetStatL(self, "ProceduralHolsterTime") / self2.GetAnimationRate(self, ACT_VM_HOLSTER)))

		return false
	elseif stat == TFA.Enum.STATUS_HOLSTER_READY or stat == TFA.Enum.STATUS_HOLSTER_FINAL then
		self2.ResetViewModelModifications(self)

		if IsValid(target) and target:IsWeapon() and not target.IsTFAWeapon then
			if CLIENT then
				self2.ResetKeyBindHintAlpha(self, true)
			elseif sp then
				WEAPON.CallOnClient(self, "ResetKeyBindHintAlpha", "true")
			end
		end

		return true
	end
end

function SWEP:FinishHolster()
	local self2 = GetTable(self)

	self2.CleanParticles(self)

	local v2 = hook.Run("TFA_Holster", self)

	if ENTITY.GetOwner(self):IsNPC() then return end
	if v2 ~= nil then return v2 end

	if SERVER then
		local ent = self2.GetSwapTarget(self)
		self2.Holster(self, ent)

		if IsValid(ent) and ent:IsWeapon() then
			ENTITY.GetOwner(self):SelectWeapon(ent:GetClass())

			if ent.IsTFAWeapon then
				ent:ApplyViewModelModifications()
				ent:CallOnClient("ApplyViewModelModifications")
			end

			self2.OwnerViewModel = nil
		end
	end
end

--[[
Function Name:  OnRemove
Syntax: self:OnRemove()
Notes:  Resets bone mods and cleans up.
Returns:  Nil.
Purpose:  Standard SWEP Function
]]
function SWEP:OnRemove()
	local self2 = GetTable(self)

	if self2.CleanParticles then
		self2.CleanParticles(self)
	end

	if self2.ResetViewModelModifications then
		self2.ResetViewModelModifications(self)
	end

	return hook.Run("TFA_OnRemove", self)
end

--[[
Function Name:  OnDrop
Syntax: self:OnDrop()
Notes:  Resets bone mods and cleans up.
Returns:  Nil.
Purpose:  Standard SWEP Function
]]
function SWEP:OnDrop()
	local self2 = GetTable(self)

	if self2.CleanParticles then
		self2.CleanParticles(self)
	end

	-- if self2.ResetViewModelModifications then
	--  self:ResetViewModelModifications()
	-- end

	return hook.Run("TFA_OnDrop", self)
end

function SWEP:OwnerChanged() -- TODO: sometimes not called after switching weapon ???
	local self2 = GetTable(self)
	if not IsValid(ENTITY.GetOwner(self)) and self2.ResetViewModelModifications then
		self2.ResetViewModelModifications(self)
	end

	if SERVER then
		if self2.IsNPCOwned and (not IsValid(ENTITY.GetOwner(self)) or not ENTITY.GetOwner(self):IsNPC()) then
			WEAPON.SetClip1(self, WEAPON.GetMaxClip1(self))
			WEAPON.SetClip2(self, WEAPON.GetMaxClip2(self))
		end
	end
end

--[[
Function Name:  Think
Syntax: self:Think()
Returns:  Nothing.
Notes:  This is blank.
Purpose:  Standard SWEP Function
]]
function SWEP:Think()
	local self2 = GetTable(self)
	self2.CalculateRatios(self)

	if SERVER and ENTITY.GetOwner(self):IsNPC() then
		if self2.ThinkNPC then self2.ThinkNPC(self) end
		self2.Think2(self, false)
	end

	stat = self2.GetStatus(self)

	-- SUNSET PERF 21/12/2026 : fonctions de l'arme appelees depuis sa table (voir PlayerThink plus bas)
	if (not sp or SERVER) and not self2.GetFirstDeployEvent(self) then
		self2.ProcessEvents(self, sp or IsFirstTimePredicted())
	end

	-- backward compatibility
	self2.AnimCycle = self2.GetAnimCycle(self)

	if (not sp or SERVER) and ct > self2.GetNextIdleAnim(self) and (TFA.Enum.ReadyStatus[stat] or (stat == TFA.Enum.STATUS_SHOOTING and TFA.Enum.ShootLoopingStatus[self2.GetShootStatus(self)])) then
		self2.ChooseIdleAnim(self)
	end

	self2.ProcessLoopFire(self)
end

-- SUNSET PERF 29/10/2026 (Think2) : self:Methode() sur une arme passe par le __index Lua de
-- GMod (Weapon puis Entity, puis GetTable, un appel C) a chaque appel. Les fonctions de l'arme
-- (variables reseau, fonctions TFA) sont appelees directement depuis la table de l'arme,
-- self2.Methode(self) : meme fonction trouvee (la table de l'arme est ce que __index
-- consulte en dernier, et aucun de ces noms n'existe dans les meta Weapon/Entity), sans le
-- detour. Les vraies fonctions C (GetOwner, SetHoldType, EmitSound...) restent en self:.
function SWEP:PlayerThink(plyv, is_working_out_prediction_errors)
	local self2 = GetTable(self)

	if not self2.NullifyOIV(self) then return end

	self2.Think2(self, is_working_out_prediction_errors)
end

local sv_cheats = GetConVar("sv_cheats")
local host_timescale = GetConVar("host_timescale")

local function Clamp(a, b, c)
	if a < b then return b end
	if a > c then return c end
	return a
end

local Lerp = Lerp

function SWEP:ShouldPlaySafetyAnim()
	local self2 = GetTable(self)

	if self2.IsSafety(self) then
		return not self2.SprintProgressUnpredicted2 or self2.SprintProgressUnpredicted2 < 0.3
	end

	if not TFA.FriendlyEncounter then return false end
	return not self2.GetIronSights(self) and (self2.GetLastGunFire(self) + 1 < CurTime()) and (not self2.SprintProgressUnpredicted2 or self2.SprintProgressUnpredicted2 < 0.3)
end

local tickInterval = engine.TickInterval()

-- math.Approach(valeur, cible, (cible - valeur) * k), avec k >= 0 : meme resultat, sans les appels
local function Vers(valeur, cible, k)
	if k >= 1 then return cible end

	return valeur + (cible - valeur) * k
end

-- SUNSET PERF 22/12/2026 : tourne a chaque image chez le tireur. Meme calcul ; chaque variable de l'arme est lue une seule
-- fois, et la position de visee, une fois arrivee, n'est plus recalculee (une trentaine d'appels au moteur par image).
function SWEP:PlayerThinkCL(plyv)
	local self2 = GetTable(self)

	if not self2.NullifyOIV(self) then return end

	self2.SmokePCFLighting(self)

	if sp then
		self2.Think2(self, false)
	end

	local ft = RealFrameTime() * game.GetTimeScale() * (sv_cheats:GetBool() and host_timescale:GetFloat() or 1)

	if Stat(self, self2, "BlowbackEnabled") then
		if self2.BlowbackCurrent ~= 0 and (not self2.Blowback_PistolMode or WEAPON.Clip1(self) == -1 or WEAPON.Clip1(self) > 0.1 or self2.Blowback_PistolMode_Disabled[self2.GetLastActivity(self)] or self2.Blowback_PistolMode_Disabled[self2.GetLastSequence(self)] or self2.Blowback_PistolMode_Disabled[self2.GetLastSequenceString(self)]) then
			self2.BlowbackCurrent = l_mathApproach(self2.BlowbackCurrent, 0, self2.BlowbackCurrent * ft * 15)
		end

		if self2.BlowbackCurrentRoot ~= 0 then
			self2.BlowbackCurrentRoot = l_mathApproach(self2.BlowbackCurrentRoot, 0, self2.BlowbackCurrentRoot * ft * 15)
		end
	end

	local is = self2.GetIronSights(self)
	local spr = self2.GetSprinting(self)
	local walk = self2.GetWalking(self)
	local status = self2.GetStatus(self)
	local recharge = TFA.Enum.ReloadStatus[status]

	local ist = is and 1 or 0
	local ist2 = recharge and ist * .25 or ist

	local reloadBlendMult, reloadBlendMult2 = 1, 1

	if recharge or status == TFA.Enum.STATUS_RELOADING or status == TFA.Enum.STATUS_RELOADING_WAIT then
		if not Stat(self, self2, "LoopedReload") and (status == TFA.Enum.STATUS_RELOADING or status == TFA.Enum.STATUS_RELOADING_WAIT) and self2.ReloadAnimationEnd and self2.ReloadAnimationStart then
			local time = l_CT()
			local progress = Clamp((time - self2.ReloadAnimationStart) / (self2.ReloadAnimationEnd - self2.ReloadAnimationStart), 0, 1)

			reloadBlendMult = TFA.Cubic(math.max(
				Clamp(progress - 0.7, 0, 0.3) / 0.3,
				Clamp(0.1 - progress, 0, 0.1) / 0.1
			))

			reloadBlendMult2 = (1 + reloadBlendMult) / 2
		elseif recharge then
			reloadBlendMult = 0
			reloadBlendMult2 = 0.5
		end
	end

	local fidgetBlendMult = 1

	if status == TFA.Enum.STATUS_FIDGET then
		local progress = self2.GetStatusProgress(self, true)

		fidgetBlendMult = TFA.Cubic(math.max(
			Clamp(progress - 0.8, 0, 0.2) / 0.2,
			Clamp(0.1 - progress, 0, 0.1) / 0.1
		))
	end

	local sprt = spr and reloadBlendMult or 0
	local sprt2 = spr and (fidgetBlendMult * reloadBlendMult) or 0
	local sprt3 = spr and reloadBlendMult2 or 0

	local IronSightsPosition = self2.GetStatL(self, "IronSightsPosition", self2.SightsPos)

	if IronSightsPosition then
		local IronSightsAngle = self2.GetStatL(self, "IronSightsAngle", self2.SightsAng)

		if self2.SunsetViseePos ~= IronSightsPosition or self2.SunsetViseeAng ~= IronSightsAngle then
			local pos = self2.IronSightsPositionCurrent or Vector(IronSightsPosition)
			local ang = self2.IronSightsAngleCurrent or Vector(IronSightsAngle)
			self2.IronSightsPositionCurrent, self2.IronSightsAngleCurrent = pos, ang

			local k = ft * 11
			local px, py, pz = pos.x, pos.y, pos.z
			local ax, ay, az = ang.x, ang.y, ang.z
			local dx, dy, dz = IronSightsPosition.x - px, IronSightsPosition.y - py, IronSightsPosition.z - pz
			local ex, ey, ez = math.AngleDifference(ax, IronSightsAngle.x), math.AngleDifference(ay, IronSightsAngle.y), math.AngleDifference(az, IronSightsAngle.z)

			if math.abs(dx) + math.abs(dy) + math.abs(dz) + math.abs(ex) + math.abs(ey) + math.abs(ez) < 0.0001 then
				-- arrivee : on n'y touche plus tant que la position de visee de l'arme ne change pas
				self2.SunsetViseePos, self2.SunsetViseeAng = IronSightsPosition, IronSightsAngle
			else
				self2.SunsetViseePos, self2.SunsetViseeAng = nil, nil -- en route : l'ancienne position de visee n'est plus une arrivee
				pos.x = Lerp(k, px, px + dx)
				pos.y = Lerp(k, py, py + dy)
				pos.z = Lerp(k, pz, pz + dz)

				ang.x = Lerp(k, ax, ax - ex)
				ang.y = Lerp(k, ay, ay - ey)
				ang.z = Lerp(k, az, az - ez)
			end
		end
	end

	local adstransitionspeed
	if is then
		adstransitionspeed = math.min(12.5 / (Stat(self, self2, "IronSightTime") / 0.3), 1000)
	elseif spr or walk then
		adstransitionspeed = 7.5
	else
		adstransitionspeed = 12.5
	end

	local ply = ENTITY.GetOwner(self)
	local vitesseZ = (self2.LastUnpredictedVelocity or ply:GetVelocity()).z

	self2.JumpRatioUnpredicted = Vers(self2.JumpRatioUnpredicted or 0, math.min(math.abs(vitesseZ) / 500, 1), ft * 20)
	self2.CrouchingRatioUnpredicted = l_mathApproach(self2.CrouchingRatioUnpredicted or 0, self2.IsOwnerCrouching(self) and 1 or 0, ft / self2.ToCrouchTime)

	local isprogress, sprintprogress, inspectprogress = self2.GetIronSightsProgress(self), self2.GetSprintProgress(self), self2.GetInspectingProgress(self)
	local cust = self2.GetCustomizing(self) and 1 or 0
	local avance = tickInterval * TFA.TickDelta

	self2.IronSightsProgressPredicted = isprogress + (ist - isprogress) * adstransitionspeed * avance
	self2.SprintProgressPredicted = sprintprogress + (sprt - sprintprogress) * adstransitionspeed * avance
	self2.InspectingProgressPredicted = inspectprogress + (cust - inspectprogress) * 10 * avance

	local k = ft * adstransitionspeed
	local isUnpredicted2 = Vers(self2.IronSightsProgressUnpredicted2 or 0, ist, k * 0.4)

	self2.IronSightsProgressUnpredicted = Vers(self2.IronSightsProgressUnpredicted or 0, ist, k * 1.2)
	self2.IronSightsProgressUnpredicted2 = isUnpredicted2
	self2.IronSightsProgressUnpredicted3 = Vers(self2.IronSightsProgressUnpredicted3 or 0, ist2, k * 0.7)
	self2.SprintProgressUnpredicted = Vers(self2.SprintProgressUnpredicted or 0, sprt, k)
	self2.SprintProgressUnpredicted2 = Vers(self2.SprintProgressUnpredicted2 or 0, sprt2, k)
	self2.SprintProgressUnpredicted3 = Vers(self2.SprintProgressUnpredicted3 or 0, sprt3, k)

	if is and not self2.VM_IronPositionScore then
		self2.VM_IronPositionScore = Clamp(self2.GetStatL(self, "ViewModelPosition"):Distance(self2.IronSightsPositionCurrent or self2.GetStatL(self, "IronSightsPosition", self2.GetStat(self, "SightsPos", vector_origin))) / 7, 0, 1)
	elseif not is and self2.VM_IronPositionScore and isUnpredicted2 <= 0.08 then
		self2.VM_IronPositionScore = nil
	end

	if isUnpredicted2 >= 0.8 and not self2.VM_IsScopedIn then
		self2.VM_IsScopedIn = true
	--elseif self2.IronSightsProgressUnpredicted2 <= 0.1 and self2.VM_IsScopedIn then
	elseif isUnpredicted2 <= 0.15 then
		self2.VM_IsScopedIn = false
	end

	self2.CustomizingProgressUnpredicted = Vers(self2.CustomizingProgressUnpredicted or 0, cust, ft * 5)
	self2.WalkProgressUnpredicted = Vers(self2.WalkProgressUnpredicted or 0, walk and 1 or 0, k)

	local cyclesecu = status == TFA.Enum.STATUS_FIREMODE and self2.GetIsCyclingSafety(self)
	local safety = self2.SafetyProgressUnpredicted or 0
	local safetyAnim = self2.ShouldPlaySafetyAnim(self)

	if not cyclesecu then
		self2.SafetyProgressUnpredicted = Vers(safety, safetyAnim and (fidgetBlendMult * reloadBlendMult) or 0, k * 0.7)
	elseif not safetyAnim then
		self2.SafetyProgressUnpredicted = Vers(safety, 0, self2.GetSafetyCycleAnimated(self) and k * 1.1 or k)
	elseif not self2.GetSafetyCycleAnimated(self) then
		self2.SafetyProgressUnpredicted = Vers(safety, fidgetBlendMult * reloadBlendMult, k * 0.7)
	end
end

local UnPredictedCurTime = UnPredictedCurTime

--[[
Function Name:  Think2
Syntax: self:Think2().  Called from Think.
Returns:  Nothing.
Notes:  Essential for calling other important functions.
Purpose:  Standard SWEP Function
]]
function SWEP:Think2(is_working_out_prediction_errors)
	local self2 = GetTable(self)

	ct = l_CT()

	if not is_working_out_prediction_errors then
		if CLIENT then
			self2.CurTimePredictionAdvance = ct - UnPredictedCurTime()
		end

		if self2.LuaShellRequestTime > 0 and ct > self2.LuaShellRequestTime then
			self2.LuaShellRequestTime = -1
			self2.MakeShell(self)
		end

		if not self2.HasInitialized then
			self2.Initialize(self)
		end

		if not self2.HasDetectedValidAnimations then
			self2.CacheAnimations(self)
			self2.ChooseDrawAnim(self)
		end

		-- SUNSET PERF 29/10/2026 : InitAttachments commence par ce meme test (sur self., donc
		-- par __index) et ne fait rien d'autre une fois les accessoires prepares.
		if not self2.HasInitAttachments then
			self2.InitAttachments(self)
		end

		self2.ProcessBodygroups(self)

		self2.ProcessHoldType(self)
		self2.ReloadCV(self)
		self2.IronSightSounds(self)
		self2.ProcessLoopSound(self)
	end

	self2.ProcessFireMode(self)

	if (not sp or SERVER) and self2.GetFirstDeployEvent(self) then
		self2.ProcessEvents(self, sp or not is_working_out_prediction_errors)
	end

	--if is_working_out_prediction_errors then return end

	if not sp or SERVER then
		self2.IronSights(self)
	end

	self2.ProcessStatus(self)
end

SWEP.IronSightsReloadEnabled = false
SWEP.IronSightsReloadLock = true

function SWEP:IronSights()
	local self2 = GetTable(self)
	local owent = ENTITY.GetOwner(self)
	if not ENTITY.IsValid(owent) then return end

	ct = l_CT()
	stat = self2.GetStatus(self)

	local issighting = self2.GetIronSightsRaw(self)
	local old_iron_sights_final = self2.GetIronSightsOldFinal(self)

	-- SUNSET PERF 22/12/2026 : ne vise pas, ne visait pas, et rien ne vient de changer : tout ce qui suit rendrait faux, faux
	-- sans rien ecrire (LastBoltShoot, seul etat garde ici, ne bouge qu'au tir)
	if not issighting and not old_iron_sights_final and not self2.sprinting_updated and not self2.walking_updated
		and stat ~= TFA.Enum.STATUS_SHOOTING and not self2.LastBoltShoot and not self2.GetCustomizeUpdated(self) then
		return false, false
	end

	local issprinting = self2.GetSprinting(self)
	local iswalking = self2.GetWalking(self)
	local isplayer = owent:IsPlayer()

	if TFA.Enum.ReloadStatus[stat] and self2.GetStatL(self, "IronSightsReloadLock") then
		issighting = old_iron_sights_final
	end

	if issighting and isplayer and owent:InVehicle() and not owent:GetAllowWeaponsInVehicle() then
		issighting = false
		self2.SetIronSightsRaw(self, false)
	end

	-- self:SetLastSightsStatusCached(false)
	local userstatus = issighting

	if issprinting then
		issighting = false
	end

	if issighting and not TFA.Enum.IronStatus[stat] and (not self2.GetStatL(self, "IronSightsReloadEnabled") or not TFA.Enum.ReloadStatus[stat]) then
		issighting = false
	end

	if issighting and self2.IsSafety(self) then
		issighting = false
	end

	if stat == TFA.Enum.STATUS_FIREMODE and self2.GetIsCyclingSafety(self) then
		issighting = false
	end

	local isbolt = self2.GetStatL(self, "BoltAction")
	local isbolt_forced = self2.GetStatL(self, "BoltAction_Forced")
	if isbolt or isbolt_forced then
		if stat == TFA.Enum.STATUS_SHOOTING and not self2.LastBoltShoot then
			self2.LastBoltShoot = l_CT()
		end

		if self2.LastBoltShoot then
			if stat == TFA.Enum.STATUS_SHOOTING then
				if l_CT() > self2.LastBoltShoot + self2.GetStatL(self, "BoltTimerOffset") then
					issighting = false
				end
			else
				self2.LastBoltShoot = nil
			end
		end

		if (stat == TFA.Enum.STATUS_IDLE and self2.GetReloadLoopCancel(self, true)) or stat == TFA.Enum.STATUS_PUMP then
			issighting = false
		end
	end

	-- SUNSET PERF 28/10/2026 : les 4 modes ci-dessous (4 GetStatL par tick et par
	-- joueur arme) ne servent que si la visee, le sprint, la marche ou la
	-- personnalisation viennent de changer : sinon smi/spi/wmi/cmi sont faux et rien
	-- n'est fait.
	-- SUNSET PERF 29/10/2026 : dans ce cas, CustomizeUpdated vient d'etre lue a faux (dernier
	-- terme du test) et IronSightsOldFinal vaut deja issighting (premier terme faux) : les deux
	-- ecritures remettaient la meme valeur (aucun changement reseau, aucun NetworkVarNotify sur
	-- ces deux variables). On ne les fait plus ; l'etat des variables reste le meme.
	if not (old_iron_sights_final ~= issighting or self2.sprinting_updated or self2.walking_updated or self2.GetCustomizeUpdated(self)) then
		return userstatus, issighting
	end

	local sightsMode = self2.GetStatL(self, "Sights_Mode")
	local sprintMode = self2.GetStatL(self, "Sprint_Mode")
	local walkMode = self2.GetStatL(self, "Walk_Mode")
	local customizeMode = self2.GetStatL(self, "Customize_Mode")

	if old_iron_sights_final ~= issighting and sightsMode == TFA.Enum.LOCOMOTION_LUA then -- and stat == TFA.Enum.STATUS_IDLE then
		self2.SetNextIdleAnim(self, -1)
	end

	local smi = (sightsMode ~= TFA.Enum.LOCOMOTION_LUA)
		and old_iron_sights_final ~= issighting

	local spi = (sprintMode ~= TFA.Enum.LOCOMOTION_LUA)
		and self2.sprinting_updated

	local wmi = (walkMode ~= TFA.Enum.LOCOMOTION_LUA)
		and self2.walking_updated

	local cmi = (customizeMode ~= TFA.Enum.LOCOMOTION_LUA)
		and self2.GetCustomizeUpdated(self)

	self2.SetCustomizeUpdated(self, false)

	if
		(smi or spi or wmi or cmi) and
		(self2.GetStatus(self) == TFA.Enum.STATUS_IDLE or
			(self2.GetStatus(self) == TFA.Enum.STATUS_SHOOTING and self2.CanInterruptShooting(self)))
		and not self2.GetReloadLoopCancel(self)
	then
		local toggle_is = old_iron_sights_final ~= issighting

		if issighting and self2.GetSprinting(self) then
			toggle_is = true
		end

		local success, _ = self2.Locomote(self, toggle_is and (sightsMode ~= TFA.Enum.LOCOMOTION_LUA), issighting, spi, issprinting, wmi, iswalking, cmi, self2.GetCustomizing(self))

		if not success and (toggle_is and smi or spi or wmi or cmi) then
			self2.SetNextIdleAnim(self, -1)
		end
	end

	self2.SetIronSightsOldFinal(self, issighting)

	return userstatus, issighting
end

SWEP.is_sndcache_old = false

function SWEP:IronSightSounds()
	local self2 = GetTable(self)

	local is = self2.GetIronSights(self)

	if is ~= self2.is_sndcache_old and (SERVER or IsFirstTimePredicted()) then
		if hook.Run("TFA_IronSightSounds", self) == nil then
			if is then
				ENTITY.EmitSound(self, self2.GetStatL(self, "Secondary.IronSightsInSound", "TFA.IronIn"))
			else
				ENTITY.EmitSound(self, self2.GetStatL(self, "Secondary.IronSightsOutSound", "TFA.IronOut"))
			end
		end

		self2.is_sndcache_old = is
	end
end

local legacy_reloads_cv = GetConVar("sv_tfa_reloads_legacy")
local dryfire_cvar = GetConVar("sv_tfa_allow_dryfire")

SWEP.Primary.Sound_DryFire = Sound("Weapon_Pistol.Empty2") -- dryfire sound, played only once
SWEP.Primary.Sound_DrySafety = Sound("Weapon_AR2.Empty2") -- safety click sound
SWEP.Primary.Sound_Blocked = Sound("Weapon_AR2.Empty") -- underwater click sound
SWEP.Primary.Sound_Jammed = Sound("Default.ClipEmpty_Rifle") -- jammed click sound

SWEP.Primary.SoundHint_Fire = true
SWEP.Primary.SoundHint_DryFire = true

local function Dryfire(self, self2, reload)
	if not dryfire_cvar:GetBool() and reload then
		self:Reload(true)
	end

	if self2.GetHasPlayedEmptyClick(self) then return end

	self2.SetHasPlayedEmptyClick(self, true)

	if SERVER and self:GetStatL("Primary.SoundHint_DryFire") then
		sound.EmitHint(SOUND_COMBAT, self:GetPos(), 500, 0.2, self:GetOwner())
	end

	if self:GetOwner():IsNPC() or self:KeyPressed(IN_ATTACK) then
		local enabled, tanim, ttype = self:ChooseDryFireAnim()

		if enabled then
			self:SetNextPrimaryFire(l_CT() + self:GetStatL("Primary.DryFireDelay", self:GetActivityLength(tanim, true, ttype)))
			return
		end
	end

	if IsFirstTimePredicted() then
		self:EmitSound(self:GetStatL("Primary.Sound_DryFire"))
	end
end

function SWEP:CanPrimaryAttack()
	local attackKeyPressed = false
	if IsValid(ENTITY.GetOwner(self)) and ENTITY.GetOwner(self):IsPlayer() then
		attackKeyPressed = ENTITY.GetOwner(self):KeyPressed(IN_ATTACK)
	end

	local self2 = GetTable(self)

	local v = hook.Run("TFA_PreCanPrimaryAttack", self)

	if v ~= nil then
		return v
	end

	stat = self2.GetStatus(self)

	if not TFA.Enum.ReadyStatus[stat] and stat ~= TFA.Enum.STATUS_SHOOTING then
		if attackKeyPressed and self2.GetStatL(self, "LoopedReload") and TFA.Enum.ReloadStatus[stat] then
			self2.SetReloadLoopCancel(self, true)
		end

		return false
	end

	if self2.IsSafety(self) then
		if attackKeyPressed then
			if IsFirstTimePredicted() then
				ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_DrySafety"))

				if SERVER and self2.GetStatL(self, "Primary.SoundHint_DryFire") then
					sound.EmitHint(SOUND_COMBAT, ENTITY.GetPos(self), 200, 0.2, ENTITY.GetOwner(self))
				end
			end

			if l_CT() < self2.GetLastSafetyShoot(self) + 0.2 then
				self2.CycleSafety(self)
				-- self:SetNextPrimaryFire(l_CT() + 0.1)
			end

			self2.SetLastSafetyShoot(self, l_CT() + 0.2)
		end

		return false
	end

	if self2.GetSprintProgress(self) >= 0.1 and not self2.GetStatL(self, "AllowSprintAttack", false) then
		return false
	end

	if self2.GetStatL(self, "Primary.ClipSize") <= 0 and self2.Ammo1(self) < self2.GetStatL(self, "Primary.AmmoConsumption") then
		Dryfire(self, self2)
		return false
	end

	if self2.GetPrimaryClipSize(self, true) > 0 and WEAPON.Clip1(self) < self2.GetStatL(self, "Primary.AmmoConsumption") then
		Dryfire(self, self2, true)
		return false
	end

	if self2.GetStatL(self, "Primary.FiresUnderwater") == false and ENTITY.GetOwner(self):WaterLevel() >= 3 then
		WEAPON.SetNextPrimaryFire(self, l_CT() + 0.5)
		ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_Blocked"))
		return false
	end

	self2.SetHasPlayedEmptyClick(self, false)

	if l_CT() < WEAPON.GetNextPrimaryFire(self) then return false end

	local v2 = hook.Run("TFA_CanPrimaryAttack", self)

	if v2 ~= nil then
		return v2
	end

	if self2.CheckJammed(self) then
		if IsFirstTimePredicted() then
			ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_Jammed"))
		end

		local typev, tanim = self2.ChooseAnimation(self, "shoot1_empty")

		if typev ~= TFA.Enum.ANIMATION_SEQ then
			self2.SendViewModelAnim(self, tanim)
		else
			self2.SendViewModelSeq(self, tanim)
		end

		WEAPON.SetNextPrimaryFire(self, l_CT() + 1)

		return false
	end

	return true
end

function SWEP:EmitGunfireLoop()
	local self2 = GetTable(self)
	local tgtSound = self2.GetStatL(self, "Primary.LoopSound")

	if self2.GetSilenced(self) then
		tgtSound = self2.GetStatL(self, "Primary.LoopSoundSilenced", tgtSound)
	end

	if (not sp and SERVER) or not self2.IsFirstPerson(self) then
		tgtSound = self2.GetSilenced(self) and self2.GetStatL(self, "Primary.LoopSoundSilenced_World", tgtSound) or self2.GetStatL(self, "Primary.LoopSound_World", tgtSound)
	end

	if self2.GetNextLoopSoundCheck(self) < 0 or (l_CT() >= self2.GetNextLoopSoundCheck(self) and self2.LastLoopSound ~= tgtSound) then
		if self2.LastLoopSound ~= tgtSound and self2.LastLoopSound ~= nil then
			ENTITY.StopSound(self, self2.LastLoopSound)
		end

		self2.LastLoopSound = tgtSound
		self2.GunfireLoopIFTPHack = true

		self2.EmitSoundNet(self, tgtSound, nil, true)
	end

	self2.SetNextLoopSoundCheck(self, CurTime() + self2.GetFireDelay(self))
end

function SWEP:EmitGunfireSound(soundscript)
	self:EmitSoundNet(soundscript)
end

local sv_tfa_nearlyempty = GetConVar("sv_tfa_nearlyempty")

SWEP.LowAmmoSoundThreshold = 0.33

function SWEP:EmitLowAmmoSound()
	if not sv_tfa_nearlyempty:GetBool() then return end

	local self2 = GetTable(self)

	if not self2.FireSoundAffectedByClipSize then return end

	local clip1, maxclip1 = WEAPON.Clip1(self), WEAPON.GetMaxClip1(self)
	if clip1 <= 0 then return end

	local nextclip1 = clip1 - self2.GetStatL(self, "Primary.AmmoConsumption", 1)
	if self2.GetStatL(self, "IsAkimbo") then
		nextclip1 = nextclip1 - self2.GetAnimCycle(self)
	end

	local mult = nextclip1 / maxclip1
	if mult >= self2.LowAmmoSoundThreshold then return end

	local soundname = (nextclip1 <= 0) and self2.GetStatL(self, "LastAmmoSound", "") or self2.GetStatL(self, "LowAmmoSound", "")

	if soundname and soundname ~= "" then
		self2.GonnaAdjustVol = true
		self2.RequiredVolume = 1 - (mult / math.max(self2.LowAmmoSoundThreshold, 0.01))

		ENTITY.EmitSound(self, soundname)
	end
end

-- SUNSET PERF 22/12/2026 : noms des stats d'un tir, assembles une seule fois par table ("Primary", "Secondary"...)
local cles_tir = setmetatable({}, {__index = function(t, nom)
	local v = setmetatable({}, {__index = function(c, stat)
		local s = nom .. "." .. stat
		c[stat] = s
		return s
	end})
	t[nom] = v
	return v
end})

function SWEP:TriggerAttack(tableName, clipID)
	local self2 = GetTable(self)
	local ply = ENTITY.GetOwner(self)

	local second = clipID == 2
	local cle_suivant, cle_quand = second and "SetNextSecondaryFire" or "SetNextPrimaryFire", second and "GetNextSecondaryFire" or "GetNextPrimaryFire"
	local cle_corrige = second and "GetNextCorrectedSecondaryFire" or "GetNextCorrectedPrimaryFire"
	local cle_prendre = second and "TakeSecondaryAmmo" or "TakePrimaryAmmo"
	local cle_chargeur = second and "Clip2" or "Clip1"
	local cle = cles_tir[tableName] -- noms des stats deja assembles ("Primary.Sound"...)

	if TFA.Enum.ShootReadyStatus[self2.GetShootStatus(self)] then
		self2.SetShootStatus(self, TFA.Enum.SHOOT_IDLE)
	end

	if self2.GetStatRawL(self, "CanBeSilenced") and (ply.KeyDown and self2.KeyDown(self, IN_USE)) and (SERVER or not sp) and (ply.GetInfoNum and ply:GetInfoNum("cl_tfa_keys_silencer", 0) == 0) then
		local _, tanim, ttype = self2.ChooseSilenceAnim(self, not self2.GetSilenced(self))
		self2.ScheduleStatus(self, TFA.Enum.STATUS_SILENCER_TOGGLE, self2.GetActivityLength(self, tanim, true, ttype))

		return
	end

	self[cle_suivant](self, self2[cle_corrige](self, self2.GetFireDelay(self)))

	if self2.GetMaxBurst(self) > 1 then
		self2.SetBurstCount(self, math.max(1, self2.GetBurstCount(self) + 1))
	end

	if self2.GetStatL(self, "PumpAction") and self2.GetReloadLoopCancel(self) then return end

	self2.SetStatus(self, TFA.Enum.STATUS_SHOOTING, self[cle_quand](self))
	self2.ToggleAkimbo(self)
	self2.IncreaseRecoilLUT(self)

	local ifp = IsFirstTimePredicted()

	local _, tanim, ttype = self2.ChooseShootAnim(self, ifp)

	ply:SetAnimation(PLAYER_ATTACK1)

	if SERVER and self2.GetStatL(self, cle.SoundHint_Fire) then
		sound.EmitHint(bit.bor(SOUND_COMBAT, SOUND_CONTEXT_GUNFIRE), ENTITY.GetPos(self), self2.GetSilenced(self) and 500 or 1500, 0.2, ENTITY.GetOwner(self))
	end

	if self2.GetStatL(self, cle.Sound) and ifp and not (sp and CLIENT) then
		if ply:IsPlayer() and self2.GetStatL(self, cle.LoopSound) and self2.ShouldEmitGunfireLoop(self, tableName) then
			self2.EmitGunfireLoop(self)
		else
			local tgtSound = self2.GetStatL(self, cle.Sound)

			if self2.GetSilenced(self) then
				tgtSound = self2.GetStatL(self, cle.SilencedSound, tgtSound)
			end

			if (not sp and SERVER) or not self2.IsFirstPerson(self) then
				tgtSound = self2.GetSilenced(self) and self2.GetStatL(self, cle.SilencedSound_World, tgtSound) or self2.GetStatL(self, cle.Sound_World, tgtSound)
			end

			self2.EmitGunfireSound(self, tgtSound)
		end

		self2.EmitLowAmmoSound(self)
	end

	self2[cle_prendre](self, self2.GetStatL(self, cle.AmmoConsumption))

	if self[cle_chargeur](self) == 0 and self2.GetStatL(self, cle.ClipSize) > 0 then
		self[cle_suivant](self, math.max(self[cle_quand](self), l_CT() + (self2.GetStatL(self, cle.DryFireDelay, self2.GetActivityLength(self, tanim, true, ttype)))))
	end

	self2.SunsetRecul = nil
	self2.ShootBulletInformation(self)
	self2.UpdateJamFactor(self)

	-- SUNSET PERF 22/12/2026 : ShootBulletInformation vient de calculer le meme recul (ses entrees n'ont pas bouge)
	local CurrentRecoil, _ = self2.SunsetRecul

	if not CurrentRecoil then
		_, CurrentRecoil = self2.CalculateConeRecoil(self)
	end

	self2.Recoil(self, CurrentRecoil, ifp)

	-- shouldn't this be not required since recoil state is completely networked?
	if sp and SERVER then
		WEAPON.CallOnClient(self, "Recoil", "")
	end

	if self2.GetStatL(self, cle.MuzzleFlashEnabled, self2.GetStatL(self, "MuzzleFlashEnabled")) and (not self2.IsFirstPerson(self) or not self2.GetStatL(self, cle.AutoDetectMuzzleAttachment, self2.GetStatL(self, "AutoDetectMuzzleAttachment"))) then
		self2.ShootEffectsCustom(self)
	end

	if self2.GetStatL(self, cle.EjectionSmoke, self2.GetStatL(self, "EjectionSmoke")) and CLIENT and ply == LocalPlayer() and ifp and not self2.GetStatL(self, cle.LuaShellEject, self2.GetStatL(self, "LuaShellEject")) then
		self2.EjectionSmoke(self)
	end

	self2.DoAmmoCheck(self, clipID)

	-- Condition self:GetStatus() == TFA.Enum.STATUS_SHOOTING is always true?
	if self2.GetStatus(self) == TFA.Enum.STATUS_SHOOTING and self2.GetStatL(self, "PumpAction") then
		if self[cle_chargeur](self) == 0 and self2.GetStatL(self, "PumpAction.value_empty") then
			self2.SetReloadLoopCancel(self, true)
		elseif (self2.GetStatL(self, cle.ClipSize) < 0 or self[cle_chargeur](self) > 0) and self2.GetStatL(self, "PumpAction.value") then
			self2.SetReloadLoopCancel(self, true)
		end
	end

	self2.RollJamChance(self)
end

function SWEP:PrimaryAttack()
	local self2 = GetTable(self)
	local ply = ENTITY.GetOwner(self)
	if not IsValid(ply) then return end

	if not IsValid(self) then return end
	if ply:IsPlayer() and not self2.VMIV(self) then return end
	if not self2.CanPrimaryAttack(self) then return end

	self2.PrePrimaryAttack(self)

	if hook.Run("TFA_PrimaryAttack", self) then return end

	self2.TriggerAttack(self, "Primary", 1)

	self2.PostPrimaryAttack(self)
	hook.Run("TFA_PostPrimaryAttack", self)
end

function SWEP:PrePrimaryAttack()
	-- override
end

function SWEP:PostPrimaryAttack()
	-- override
end

function SWEP:CanSecondaryAttack()
	local attackKeyPressed = false
	if IsValid(ENTITY.GetOwner(self)) and ENTITY.GetOwner(self):IsPlayer() then
		attackKeyPressed = ENTITY.GetOwner(self):KeyPressed(IN_ATTACK2)
	end

	local self2 = GetTable(self)

	local v = hook.Run("TFA_PreCanSecondaryAttack", self)

	if v ~= nil then
		return v
	end

	if self2.IsSafety(self) then
		if attackKeyPressed then
			if IsFirstTimePredicted() then
				ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_DrySafety"))

				if SERVER and self2.GetStatL(self, "Primary.SoundHint_DryFire") then
					sound.EmitHint(SOUND_COMBAT, ENTITY.GetPos(self), 200, 0.2, ENTITY.GetOwner(self))
				end
			end

			if l_CT() < self2.GetLastSafetyShoot(self) + 0.2 then
				self2.CycleSafety(self)
			end

			self2.SetLastSafetyShoot(self, l_CT() + 0.2)
		end

		return false
	end

	if self2.GetSprintProgress(self) >= 0.1 and not self2.GetStatL(self, "AllowSprintAttack", false) then
		return false
	end

	if self2.GetStatL(self, "Secondary.ClipSize") <= 0 and self2.Ammo2(self) < self2.GetStatL(self, "Secondary.AmmoConsumption") then
		Dryfire(self, self2)
		return false
	end

	if self2.GetSecondaryClipSize(self, true) > 0 and WEAPON.Clip2(self) < self2.GetStatL(self, "Secondary.AmmoConsumption") then
		Dryfire(self, self2, true)
		return false
	end

	if self2.GetStatL(self, "Secondary.FiresUnderwater") == false and ENTITY.GetOwner(self):WaterLevel() >= 3 then
		WEAPON.SetNextSecondaryFire(self, l_CT() + 0.5)
		ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_Blocked"))
		return false
	end

	-- self2.SetHasPlayedEmptyClick(self, false)

	if l_CT() < WEAPON.GetNextSecondaryFire(self) then return false end

	local v2 = hook.Run("TFA_CanSecondaryAttack", self)

	if v2 ~= nil then
		return v2
	end

	if self2.CheckJammed(self) then
		if IsFirstTimePredicted() then
			ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.Sound_Jammed"))
		end

		local typev, tanim = self2.ChooseAnimation(self, "shoot2_empty")

		if typev ~= TFA.Enum.ANIMATION_SEQ then
			self2.SendViewModelAnim(self, tanim)
		else
			self2.SendViewModelSeq(self, tanim)
		end

		WEAPON.SetNextPrimaryFire(self, l_CT() + 1)

		return false
	end

	return true -- override
end

function SWEP:SecondaryAttack()
	local self2 = GetTable(self)
	if not self2.CanSecondaryAttack(self) then return end

	self2.PreSecondaryAttack(self)

	if hook.Run("TFA_SecondaryAttack", self) then return end

	if not self2.GetStatL(self, "Secondary.IronSightsEnabled", false) and self2.AltAttack and ENTITY.GetOwner(self):IsPlayer() then
		self2.AltAttack(self)
	end

	self2.PostSecondaryAttack(self)
	hook.Run("TFA_PostSecondaryAttack", self)
end

function SWEP:PreSecondaryAttack()
	-- override
end

function SWEP:PostSecondaryAttack()
	-- override
end

function SWEP:GetLegacyReloads()
	return legacy_reloads_cv:GetBool()
end

do
	local bit_band = bit.band

	function SWEP:KeyDown(keyIn)
		return bit_band(GetTable(self).GetDownButtons(self), keyIn) == keyIn
	end

	function SWEP:KeyPressed(keyIn)
		return bit_band(GetTable(self).GetLastPressedButtons(self), keyIn) == keyIn
	end
end

if SERVER and sp then
	util.AddNetworkString("tfa_reload_blending")
elseif CLIENT and sp then
	net.Receive("tfa_reload_blending", function()
		local self = net.ReadEntity()
		if not IsValid(self) then return end
		self.ReloadAnimationStart = net.ReadDouble()
		self.ReloadAnimationEnd = net.ReadDouble()
	end)
end

function SWEP:Reload(released)
	local self2 = GetTable(self)

	self2.PreReload(self, released)

	if hook.Run("TFA_PreReload", self, released) then return end

	local isplayer = ENTITY.GetOwner(self):IsPlayer()
	local vm = self2.VMIV(self)

	if isplayer and not vm then return end

	if not self2.IsJammed(self) then
		if self2.Ammo1(self) <= 0 then return end
		if self2.GetStatL(self, "Primary.ClipSize") < 0 then return end
	end

	if not released and not self2.GetLegacyReloads(self) then return end
	if self2.GetLegacyReloads(self) and not dryfire_cvar:GetBool() and not self2.KeyDown(self, IN_RELOAD) then return end
	if self2.KeyDown(self, IN_USE) then return end

	ct = l_CT()
	stat = self2.GetStatus(self)

	if self2.GetStatL(self, "PumpAction") and self2.GetReloadLoopCancel(self) then
		if stat == TFA.Enum.STATUS_IDLE then
			self2.DoPump(self)
		end
	elseif TFA.Enum.ReadyStatus[stat] or (stat == TFA.Enum.STATUS_SHOOTING and self2.CanInterruptShooting(self)) or self2.IsJammed(self) then
		if WEAPON.Clip1(self) < self2.GetPrimaryClipSize(self) or self2.IsJammed(self) then
			if hook.Run("TFA_Reload", self) then return end
			self2.SetBurstCount(self, 0)

			if self2.GetStatL(self, "LoopedReload") then
				local _, tanim, ttype = self2.ChooseShotgunReloadAnim(self)

				if self2.GetStatL(self, "ShotgunStartAnimShell") then
					self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START_EMPTY)
				elseif self2.ShotgunEmptyAnim then
					local _, tg = self2.ChooseAnimation(self, "reload_empty")
					local action = tanim

					if type(tg) == "string" and tonumber(tanim) and tonumber(tanim) > 0 and isplayer then
						if ttype == TFA.Enum.ANIMATION_ACT then
							action = vm:GetSequenceName(vm:SelectWeightedSequenceSeeded(tanim, self2.GetSeedIrradical(self)))
						else
							action = vm:GetSequenceName(tanim)
						end
					end

					if action == tg and self2.GetStatL(self, "ShotgunEmptyAnim_Shell") then
						self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START_EMPTY)
					else
						self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START)
					end
				else
					self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START)
				end

				self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, true, ttype))
				--self:SetNextPrimaryFire(ct + self:GetActivityLength( tanim, false ) )
			else
				local _, tanim, ttype = self2.ChooseReloadAnim(self)

				self2.SetStatus(self, TFA.Enum.STATUS_RELOADING)

				if self2.GetStatL(self, "IsProceduralReloadBased") then
					self2.SetStatusEnd(self, ct + self2.GetStatL(self, "ProceduralReloadTime"))
				else
					self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, true, ttype))
					WEAPON.SetNextPrimaryFire(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
				end

				if CLIENT then
					self2.ReloadAnimationStart = ct
					self2.ReloadAnimationEnd = ct + self2.GetActivityLength(self, tanim, false, ttype)
				elseif sp then
					net.Start("tfa_reload_blending", true)
					net.WriteEntity(self)
					net.WriteDouble(ct)
					net.WriteDouble(ct + self2.GetActivityLength(self, tanim, false, ttype))
					net.Broadcast()
				end
			end

			ENTITY.GetOwner(self):SetAnimation(PLAYER_RELOAD)

			if self2.GetStatL(self, "Primary.ReloadSound") and IsFirstTimePredicted() then
				ENTITY.EmitSound(self, self2.GetStatL(self, "Primary.ReloadSound"))
			end

			self2.ResetAnimCycle(self)

			WEAPON.SetNextPrimaryFire(self,  -1 )
		elseif released or self2.KeyPressed(self, IN_RELOAD) then--if self:GetOwner():KeyPressed(IN_RELOAD) or not self:GetLegacyReloads() then
			self2.CheckAmmo(self)
		end
	end

	self2.PostReload(self, released)

	hook.Run("TFA_PostReload", self)
end

function SWEP:PreReload(released)
	-- override
end

function SWEP:PostReload(released)
	-- override
end

function SWEP:Reload2(released)
	local self2 = GetTable(self)

	local isplayer = ENTITY.GetOwner(self):IsPlayer()
	local vm = self2.VMIV(self)

	if isplayer and not vm then return end

	if self2.Ammo2(self) <= 0 then return end
	if self2.GetStatL(self, "Secondary.ClipSize") < 0 then return end
	if not released and not self2.GetLegacyReloads(self) then return end
	if self2.GetLegacyReloads(self) and not dryfire_cvar:GetBool() and not self2.KeyDown(self, IN_RELOAD) then return end
	if self2.KeyDown(self, IN_USE) then return end

	ct = l_CT()
	stat = self2.GetStatus(self)

	if self2.GetStatL(self, "PumpAction") and self2.GetReloadLoopCancel(self) then
		if stat == TFA.Enum.STATUS_IDLE then
			self2.DoPump(self)
		end
	elseif TFA.Enum.ReadyStatus[stat] or ( stat == TFA.Enum.STATUS_SHOOTING and self2.CanInterruptShooting(self) ) then
		if WEAPON.Clip2(self) < self2.GetSecondaryClipSize(self) then
			if self2.GetStatL(self, "LoopedReload") then
				local _, tanim, ttype = self2.ChooseShotgunReloadAnim(self)

				if self2.ShotgunEmptyAnim  then
					local _, tg = self2.ChooseAnimation(self, "reload_empty")
					local action = tanim

					if type(tg) == "string" and tonumber(tanim) and tonumber(tanim) > 0 and isplayer then
						if ttype == TFA.Enum.ANIMATION_ACT then
							action = vm:GetSequenceName(vm:SelectWeightedSequenceSeeded(tanim, self2.GetSeedIrradical(self)))
						else
							action = vm:GetSequenceName(tanim)
						end
					end

					if action == tg and self2.GetStatL(self, "ShotgunEmptyAnim_Shell") then
						self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START_EMPTY)
					else
						self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START)
					end
				else
					self2.SetStatus(self, TFA.Enum.STATUS_RELOADING_LOOP_START)
				end

				self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, true, ttype))
				--self:SetNextPrimaryFire(ct + self:GetActivityLength( tanim, false ) )
			else
				local _, tanim, ttype = self2.ChooseReloadAnim(self)

				self2.SetStatus(self, TFA.Enum.STATUS_RELOADING)

				if self2.GetStatL(self, "IsProceduralReloadBased") then
					self2.SetStatusEnd(self, ct + self2.GetStatL(self, "ProceduralReloadTime"))
				else
					self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, true, ttype))
					WEAPON.SetNextPrimaryFire(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
				end

				if CLIENT then
					self2.ReloadAnimationStart = ct
					self2.ReloadAnimationEnd = ct + self2.GetActivityLength(self, tanim, false, ttype)
				end
			end

			ENTITY.GetOwner(self):SetAnimation(PLAYER_RELOAD)

			if self2.GetStatL(self, "Secondary.ReloadSound") and IsFirstTimePredicted() then
				ENTITY.EmitSound(self, self2.GetStatL(self, "Secondary.ReloadSound"))
			end

			WEAPON.SetNextPrimaryFire(self,  -1 )
		elseif released or self2.KeyPressed(self, IN_RELOAD) then--if self:GetOwner():KeyPressed(IN_RELOAD) or not self:GetLegacyReloads() then
			self2.CheckAmmo(self)
		end
	end
end

function SWEP:DoPump()
	if hook.Run("TFA_Pump", self) then return end

	local self2 = GetTable(self)
	local _, tanim, activityType = self2.PlayAnimation(self, self2.GetStatL(self, "PumpAction"))

	self2.ScheduleStatus(self, TFA.Enum.STATUS_PUMP, self2.GetActivityLength(self, tanim, true, activityType))
	WEAPON.SetNextPrimaryFire(self, l_CT() + self2.GetActivityLength(self, tanim, false, activityType))
	self2.SetNextIdleAnim(self, math.max(self2.GetNextIdleAnim(self), l_CT() + self2.GetActivityLength(self, tanim, false, activityType)))
end

function SWEP:LoadShell()
	if hook.Run("TFA_LoadShell", self) then return end

	local self2 = GetTable(self)
	local _, tanim, ttype = self2.ChooseReloadAnim(self)

	if self2.GetActivityLength(self, tanim, true, ttype) < self2.GetActivityLength(self, tanim, false, ttype) then
		self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, true, ttype))
	else
		local sht = self2.GetStatL(self, "LoopedReloadInsertTime")
		if sht then sht = sht / self2.GetAnimationRate(self, ACT_VM_RELOAD) end
		self2.SetStatusEnd(self, ct + ( sht or self2.GetActivityLength(self, tanim, true, ttype)))
	end

	return TFA.Enum.STATUS_RELOADING_LOOP
end

function SWEP:CompleteReload()
	if hook.Run("TFA_CompleteReload", self) then return end

	local self2 = GetTable(self)
	local maxclip = self2.GetPrimaryClipSizeForReload(self, true)
	local curclip = WEAPON.Clip1(self)
	local amounttoreplace = math.min(maxclip - curclip, self2.Ammo1(self))
	self2.TakePrimaryAmmo(self, amounttoreplace * -1)
	self2.TakePrimaryAmmo(self, amounttoreplace, true)
	self2.SetJammed(self, false)
end

function SWEP:CheckAmmo()
	if hook.Run("TFA_CheckAmmo", self) then return end

	local self2 = GetTable(self)

	if self2.GetIronSights(self) or self2.GetSprinting(self) then return end

	--if self2.NextInspectAnim == nil then
	--  self2.NextInspectAnim = -1
	--end

	if ENTITY.GetOwner(self).GetInfoNum and ENTITY.GetOwner(self):GetInfoNum("cl_tfa_keys_inspect", 0) > 0 then
		return
	end

	if (self2.GetActivityEnabled(self, ACT_VM_FIDGET) or self2.InspectionActions) and self2.GetStatus(self) == TFA.Enum.STATUS_IDLE then--and CurTime() > self2.NextInspectAnim then
		local _, tanim, ttype = self2.ChooseInspectAnim(self)
		self2.ScheduleStatus(self, TFA.Enum.STATUS_FIDGET, self2.GetActivityLength(self, tanim, false, ttype))
	end
end

local cv_strip = GetConVar("sv_tfa_weapon_strip")

function SWEP:DoAmmoCheck(clipID)
	if ENTITY.GetOwner(self):IsNPC() then return end
	if clipID == nil then clipID = 1 end
	local self2 = GetTable(self)

	if IsValid(self) and SERVER and cv_strip:GetBool() and self["Clip" .. clipID](self) == 0 and self["Ammo" .. clipID](self) == 0 then
		timer.Simple(.1, function()
			if SERVER and IsValid(self) and self:OwnerIsValid() then
				self:GetOwner():StripWeapon(self2.ClassName)
			end
		end)
	end
end

--[[
Function Name:  AdjustMouseSensitivity
Syntax: Should not normally be called.
Returns:  SWEP sensitivity multiplier.
Purpose:  Standard SWEP Function
]]

local fovv
local sensval
local sensitivity_cvar, sensitivity_fov_cvar, sensitivity_speed_cvar
if CLIENT then
	sensitivity_cvar = GetConVar("cl_tfa_scope_sensitivity")
	sensitivity_fov_cvar = GetConVar("cl_tfa_scope_sensitivity_autoscale")
	sensitivity_speed_cvar = GetConVar("sv_tfa_scope_gun_speed_scale")
end

function SWEP:AdjustMouseSensitivity()
	sensval = 1

	local self2 = GetTable(self)
	if self2.GetIronSights(self) then
		sensval = sensval * sensitivity_cvar:GetFloat() / 100

		if sensitivity_fov_cvar:GetBool() then
			fovv = self2.GetStatL(self, "Secondary.OwnerFOV") or 70
			sensval = sensval * TFA.CalculateSensitivtyScale( fovv, nil, 1 )
		else
			sensval = sensval
		end

		if sensitivity_speed_cvar:GetFloat() then
			-- weapon heaviness
			sensval = sensval * self2.GetStatL(self, "AimingDownSightsSpeedMultiplier")
		end
	end

	local visee = self2.GetIronSightsProgress(self)

	if visee ~= 0 then
		sensval = sensval * l_Lerp(visee, 1, self2.GetStatL(self, "IronSightsSensitivity"))
	end

	return sensval
end

--[[
Function Name:  TranslateFOV
Syntax: Should not normally be called.  Takes default FOV as parameter.
Returns:  New FOV.
Purpose:  Standard SWEP Function
]]

local cv_fov_sprintmult = GetConVar("sv_tfa_fov_sprintmod")

-- SUNSET PERF 22/12/2026 : le moteur demande le champ de vision 5 fois par image. Les six stats lues ici (et la correction de la
-- lunette) sont gardees tant que les stats de l'arme n'ont pas change, et reprises deux fois par seconde ; la visee, la course et le
-- recul de la vue sont relus a chaque appel, comme avant.
local tStatsFOV = {"Secondary.OwnerFOV", "SprintFOVOffset", "Secondary.OwnerFOVUseThreshold", "Scoped"}
local tStatsFOVSeuil = {"Secondary.OwnerFOV", "SprintFOVOffset", "Secondary.OwnerFOVUseThreshold", "Scoped", "Secondary.OwnerFOVThreshold", "ScopeOverlayThreshold"}

local function StatsFOV(self, self2, t)
	self2.CorrectScopeFOV(self)

	local s = self2.SunsetStFOV

	if not s then
		s = {}
		self2.SunsetStFOV = s
	end

	s.seuil = nil

	if self2.GetStatL(self, "Secondary.OwnerFOVUseThreshold", self2.GetStatL(self, "Scoped")) then
		s.seuil = math.min(self2.GetStatL(self, "Secondary.OwnerFOVThreshold", self2.GetStatL(self, "ScopeOverlayThreshold")), 0.999999)
	end

	s.mult = math.min(self2.GetStatL(self, "Secondary.OwnerFOV") / 90, 1)
	s.course = self2.GetStatL(self, "SprintFOVOffset", 5)
	s.gen, s.fin = self2.SunsetStatsL, t + 0.5

	-- une stat donnee par une fonction ou par un hook peut changer a tout moment : rien n'est garde (les seuils ne sont lus que
	-- s'ils servent : une stat jamais lue n'est dans aucune des deux tables)
	local lues = s.seuil and tStatsFOVSeuil or tStatsFOV

	for i = 1, #lues do
		local nom = lues[i]

		if s.gen[nom] == nil and self2.SunsetVidesL[nom] == nil then
			s.fin = 0
			break
		end
	end

	return s
end

function SWEP:TranslateFOV(fov)
	local self2 = GetTable(self)

	self2.LastTranslatedFOV = fov

	local retVal = hook.Run("TFA_PreTranslateFOV", self, fov)

	if retVal then return retVal end

	local s, t = self2.SunsetStFOV, RealTime()

	if not s or t >= s.fin or s.gen ~= self2.SunsetStatsL then
		s = StatsFOV(self, self2, t)
	end

	local ironprog = self2.IronSightsProgressPredicted or self2.GetIronSightsProgress(self)
	local threshold = s.seuil

	if threshold then
		ironprog = ironprog < threshold and 0 or math.max(ironprog - threshold, 0) / (1 - threshold)
	end

	local nfov = l_Lerp(ironprog, fov, fov * s.mult)

	local ret = nfov
	if cv_fov_sprintmult:GetBool() then
		ret = l_Lerp(self2.SprintProgressPredicted or self2.GetSprintProgress(self), nfov, nfov + s.course)
	end

	if not self2.IsMelee and self2.OwnerIsValid(self) then
		local vp, vy, vr = ENTITY.GetOwner(self):GetViewPunchAngles():Unpack()

		ret = ret + math.abs(vp) / 4 + math.abs(vy) / 4 + math.abs(vr) / 4
	end

	ret = hook.Run("TFA_TranslateFOV", self, ret) or ret

	return ret
end

function SWEP:GetPrimaryAmmoType()
	return self:GetStatL("Primary.Ammo") or ""
end

function SWEP:ToggleInspect()
	if ENTITY.GetOwner(self):IsNPC() then return false end -- NPCs can't look at guns silly

	local self2 = GetTable(self)

	if (self2.GetSprinting(self) or self2.GetIronSights(self) or self2.GetStatus(self) ~= TFA.Enum.STATUS_IDLE) and not self2.GetCustomizing(self) then return end

	self2.SetCustomizing(self, not self2.GetCustomizing(self))
	self2.Inspecting = self2.GetCustomizing(self)
	self2.SetCustomizeUpdated(self, true)

	--if self2.Inspecting then
	--  gui.EnableScreenClicker(true)
	--else
	--  gui.EnableScreenClicker(false)
	--end

	return self2.GetCustomizing(self)
end

SWEP.ToggleCustomize = SWEP.ToggleInspect

function SWEP:GetIsInspecting()
	return self:GetCustomizing()
end

function SWEP:CustomizingUpdated(_, old, new)
	local self2 = GetTable(self)
	if old ~= new and self2._inspect_hack ~= new then
		self2._inspect_hack = new

		if new then
			self2.OnCustomizationOpen(self)
		else
			self2.OnCustomizationClose(self)
		end
	end
end

function SWEP:OnCustomizationOpen()
	-- override
	-- example:
	--[[
		if CLIENT then surface.PlaySound("ui/buttonclickrelease.wav") end
	]]
end

function SWEP:OnCustomizationClose()
	-- override
end

function SWEP:CanBeJammed()
	return self.CanJam and WEAPON.GetMaxClip1(self) > 0 and sv_tfa_jamming:GetBool()
end

-- Use this to increase/decrease factor added based on ammunition/weather conditions/etc
function SWEP:GrabJamFactorMult()
	return 1 -- override
end

function SWEP:UpdateJamFactor()
	local self2 = GetTable(self)
	if not self2.CanBeJammed(self) then return self end
	self2.SetJamFactor(self, math.min(100, self2.GetJamFactor(self) + self2.JamFactor * sv_tfa_jamming_factor_inc:GetFloat() * self2.GrabJamFactorMult(self)))
	return self
end

function SWEP:IsJammed()
	local self2 = GetTable(self)
	if not self2.CanBeJammed(self) then return false end
	return self2.GetJammed(self)
end

function SWEP:NotifyJam()
	local ply = ENTITY.GetOwner(self)

	if IsValid(ply) and ply:IsPlayer() and IsFirstTimePredicted() and (not ply._TFA_LastJamMessage or ply._TFA_LastJamMessage < RealTime()) then
		ply:PrintMessage(HUD_PRINTCENTER, "#tfa.msg.weaponjammed")
		ply._TFA_LastJamMessage = RealTime() + 4
	end
end

function SWEP:CheckJammed()
	local self2 = GetTable(self)
	if not self2.IsJammed(self) then return false end
	self2.NotifyJam(self)
	return true
end

function SWEP:RollJamChance()
	local self2 = GetTable(self)
	if not self2.CanBeJammed(self) then return false end
	if self2.IsJammed(self) then return true end

	local chance = self2.GetJamChance(self)
	local roll = util.SharedRandom('tfa_base_jam', math.max(0.002711997795105, math.pow(chance, 1.19)), 1, l_CT())

	if roll <= chance * sv_tfa_jamming_mult:GetFloat() then
		self2.SetJammed(self, true)

		if IsFirstTimePredicted() then
			self2.NotifyJam(self)
		end

		return true
	end

	return false
end

function SWEP:GrabJamChanceMult()
	return 1 -- override
end

function SWEP:GetJamChance()
	-- you can safely override this with your own logic if you desire
	local self2 = GetTable(self)
	if not self2.CanBeJammed(self) then return 0 end
	return self2.GetJamFactor(self) * sv_tfa_jamming_factor:GetFloat() * (self2.JamChance / 100) * self2.GrabJamChanceMult(self)
end

SWEP.FlashlightSoundToggleOn = Sound("HL2Player.FlashLightOn")
SWEP.FlashlightSoundToggleOff = Sound("HL2Player.FlashLightOff")

function SWEP:ToggleFlashlight(toState)
	local self2 = GetTable(self)
	if toState == nil then
		toState = not self2.GetFlashlightEnabled(self)
	end

	self2.SetFlashlightEnabled(self, toState)
	self2.EmitSoundNet(self, self2.GetStatL(self, "FlashlightSoundToggle" .. (toState and "On" or "Off")))
end

-- source engine save load
function SWEP:OnRestore()
	local self2 = GetTable(self)
	self2.BuildAttachmentCache(self)

	self2.InitializeAnims(self)
	self2.InitializeMaterialTable(self)

	self2.IconFix(self)
	self2.RemoveEmptyRTCode(self)

	do -- attempt to restore attachments; weapons DO have owner so we don't need the precautions
		local OldFD = self2.GetIsFirstDeploy(self)

		self2.SetIsFirstDeploy(self, true) -- so extmag attachments don't unload the clip
		self2.IsFirstDeploy = true
		for attName, sel in pairs(self2.AttachmentCache or {}) do
			if sel then
				local att = TFA.Attachments.Atts[attName]

				if att and att.Attach then
					att:Attach(self)
				end
			end
		end
		self2.SetIsFirstDeploy(self, OldFD)
		self2.IsFirstDeploy = OldFD
	end
end

-- lua autorefresh / weapons.Register
function SWEP:OnReloaded()
	-- queue to next game frame since gmod is a fucking idiot
	timer.Simple(0, function()
		if not self:IsValid() then return end

		local baseclassSelf = table.Copy(baseclass.Get(self:GetClass()))
		if not baseclassSelf then return end

		local self2 = self:GetTable()

		self2.Primary_TFA.RangeFalloffLUTBuilt = nil
		self2.Primary.RangeFalloffLUTBuilt = nil

		--TFA.MigrateStructure(self, baseclassSelf, self:GetClass(), true)
		--TFA.MigrateStructure(self, self2, self:GetClass(), true)

		if istable(baseclassSelf.Primary) then
			self2.Primary_TFA = table.Copy(baseclassSelf.Primary)
			TFA.UnfoldBaseClass(baseclassSelf.Primary)
		end

		if istable(baseclassSelf.Secondary) then
			self2.Secondary_TFA = table.Copy(baseclassSelf.Secondary)
			TFA.UnfoldBaseClass(baseclassSelf.Secondary)
		end

		self2.StatCache_Blacklist = baseclassSelf.StatCache_Blacklist
		TFA.UnfoldBaseClass(self2.StatCache_Blacklist)

		if self2.StatCache_Blacklist_Real then
			table.Merge(self2.StatCache_Blacklist, self2.StatCache_Blacklist_Real)
		end

		self2.StatCache_Blacklist_Real = patch_blacklist(self2.StatCache_Blacklist, self2.TFADataVersion)

		self2.event_table_warning = false
		self2.event_table_built = false

		self2.AutoDetectMuzzle(self)
		self2.AutoDetectDamage(self)
		self2.AutoDetectDamageType(self)
		self2.AutoDetectForce(self)
		self2.AutoDetectPenetrationPower(self)
		self2.AutoDetectKnockback(self)
		self2.AutoDetectSpread(self)
		self2.AutoDetectRange(self)
		self2.IconFix(self)
		self2.RemoveEmptyRTCode(self)
		self2.ClearStatCache(self)
	end)
end

function SWEP:ProcessLoopSound()
	if sp and not SERVER then return end
	-- SUNSET PERF 29/10/2026 : NextLoopSoundCheck lue une fois (avant : deux fois de suite, rien
	-- ne l'ecrit entre les deux), appels directs (voir PlayerThink)
	local self2 = GetTable(self)
	local nextcheck = self2.GetNextLoopSoundCheck(self)
	if nextcheck < 0 or ct < nextcheck or self2.GetStatus(self) == TFA.Enum.STATUS_SHOOTING then return end

	self2.SetNextLoopSoundCheck(self, -1)

	local tgtSound = self2.GetStatL(self, "Primary.LoopSound")

	if self2.GetSilenced(self) then
		tgtSound = self2.GetStatL(self, "Primary.LoopSoundSilenced", tgtSound)
	end

	if tgtSound then
		self2.StopSoundNet(self, tgtSound)
	end

	if (not sp and SERVER) or not self2.IsFirstPerson(self) then
		tgtSound = self2.GetSilenced(self) and self2.GetStatL(self, "Primary.LoopSoundSilenced_World", tgtSound) or self2.GetStatL(self, "Primary.LoopSound_World", tgtSound)

		if tgtSound then
			self2.StopSoundNet(self, tgtSound)
		end
	end

	tgtSound = self2.GetStatL(self, "Primary.LoopSoundTail")

	if self2.GetSilenced(self) then
		tgtSound = self2.GetStatL(self, "Primary.LoopSoundTailSilenced", tgtSound)
	end

	if (not sp and SERVER) or not self2.IsFirstPerson(self) then
		tgtSound = self2.GetSilenced(self) and self2.GetStatL(self, "Primary.LoopSoundTailSilenced_World", tgtSound) or self2.GetStatL(self, "Primary.LoopSoundTail_World", tgtSound)
	end

	if tgtSound and (SERVER or self2.GunfireLoopIFTPHack) then
		self2.EmitSoundNet(self, tgtSound, nil, true)
		self2.GunfireLoopIFTPHack = false
	end
end

function SWEP:ProcessLoopFire()
	if sp and not IsFirstTimePredicted() then return end
	local self2 = GetTable(self)
	if (self2.GetStatus(self) == TFA.Enum.STATUS_SHOOTING ) then
		if TFA.Enum.ShootLoopingStatus[self2.GetShootStatus(self)] then
			self2.SetShootStatus(self, TFA.Enum.SHOOT_LOOP)
		end
	else --not shooting
		if (not TFA.Enum.ShootReadyStatus[self2.GetShootStatus(self)]) then
			if ( self2.GetShootStatus(self) ~= TFA.Enum.SHOOT_CHECK ) then
				self2.SetShootStatus(self, TFA.Enum.SHOOT_CHECK) --move to check first
			else --if we've checked for one more tick that we're not shooting
				self2.SetShootStatus(self, TFA.Enum.SHOOT_IDLE) --move to check first

				if TFA.Enum.ReadyStatus[self2.GetStatus(self)] then
					self2.PlayAnimation(self, self2.GetStatL(self, "ShootAnimation.out")) --exit

					-- force flip walking and sprinting flags when needed
					if self2.GetWalking(self) then
						self2.walking_updated = true
					end
					if self2.GetSprinting(self) then
						self2.sprinting_updated = true
					end
				end
			end
		end
	end
end

