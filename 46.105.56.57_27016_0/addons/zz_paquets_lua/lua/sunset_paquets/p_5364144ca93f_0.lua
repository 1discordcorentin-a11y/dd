-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_5364144ca93f.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_npc_weaponmenu.lua",[=[
-- AI Options
if CLIENT then
	hook.Add("PopulateMenuBar", "NPCOptions_MenuBar_TFA", function(menubarV)
		local m = menubarV:AddOrGetMenu("#menubar.npcs")
		local wpns = m:AddSubMenu("#tfa.menubar.npcs.weapon")
		wpns:SetDeleteSelf(false)

		wpns:AddCVar("#menubar.npcs.defaultweapon", "gmod_npcweapon", "")
		wpns:AddCVar("#menubar.npcs.noweapon", "gmod_npcweapon", "none")
		wpns:AddSpacer()

		local weaponCats = {}

		for _, wep in pairs(weapons.GetList()) do
			if wep and wep.Spawnable and weapons.IsBasedOn(wep.ClassName, "tfa_gun_base") then
				local cat = wep.Category or "Other"
				weaponCats[cat] = weaponCats[cat] or {}

				table.insert(weaponCats[cat], {
					["class"] = wep.ClassName,
					["title"] = wep.PrintName or wep.ClassName
				})
			end
		end

		local catKeys = table.GetKeys(weaponCats)
		table.sort(catKeys, function(a, b) return a < b end)

		for _, k in ipairs(catKeys) do
			local v = weaponCats[k]
			local wpnSub = wpns:AddSubMenu(k)
			wpnSub:SetDeleteSelf(false)
			table.SortByMember(v, "title", true)

			for _, b in ipairs(v) do
				wpnSub:AddCVar(b.title, "gmod_npcweapon", b.class)
			end
		end
	end)
else
	local npcWepList = list.GetForEdit("NPCUsableWeapons")

	hook.Add("PlayerSpawnNPC", "TFACheckNPCWeapon", function(plyv, npcclassv, wepclassv)
		if type(wepclassv) ~= "string" or wepclassv == "" then return end

		if not npcWepList[wepclassv] then -- do not copy the table
			local wep = weapons.GetStored(wepclassv)

			if wep and (wep.Spawnable and not wep.AdminOnly) and weapons.IsBasedOn(wep.ClassName, "tfa_gun_base") then
				npcWepList[wepclassv] = {
					["class"] = wep.ClassName,
					["title"] = wep.PrintName or wep.ClassName
				}
			end
		end
	end)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_nzombies.lua",[=[
TFA.NZombies = TFA.NZombies or {}

if TFA.NZombies.Patch == nil then
	TFA.NZombies.Patch = true --Change this if you need to
end

local cv_melee_scaling, cv_melee_basefactor, cv_melee_berserkscale
local nzombies = string.lower(engine.ActiveGamemode() or "") == "nzombies"

if nZombies or NZombies or NZ then
	nzombies = true
end

if nzombies then
	cv_melee_scaling = CreateConVar("sv_tfa_nz_melee_scaling", "1", {FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED}, "0.5x means if zombies have 4x health, melee does 2x damage")
	cv_melee_basefactor = CreateConVar("sv_tfa_nz_melee_multiplier", "0.65", {FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED}, "Base damage scale for TFA Melees.")
	cv_melee_berserkscale = CreateConVar("sv_tfa_nz_melee_immunity", "0.67", {FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED}, "Take X% damage from zombies while you're melee.")
	--cv_melee_juggscale = CreateConVar("sv_tfa_nz_melee_juggernaut", "1.5", {FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED}, "Do X% damage to zombies while you're jug.")
	hook.Add("TFA_AnimationRate","NZBase",function(wep,act,rate)
		if wep:OwnerIsValid() and wep:GetOwner().HasPerk and wep:GetOwner():HasPerk("speed") and wep.SpeedColaActivities[ act ] then
			rate = rate * wep.SpeedColaFactor
		end
		if wep:OwnerIsValid() and wep:GetOwner().HasPerk and wep:GetOwner():HasPerk("dtap") and wep.DTapActivities[ act ] then
			rate = rate * wep.DTapSpeed
		end
		if wep:OwnerIsValid() and wep:GetOwner().HasPerk and wep:GetOwner():HasPerk("dtap2") and wep.DTapActivities[ act ] then
			rate = rate * wep.DTap2Speed
		end
		return rate
	end)
	hook.Add("TFA_Deploy","NZBase",function(wep)
		local pap = wep:GetPaP()
		wep.OldPaP = pap
		local spd2 = wep:OwnerIsValid() and wep:GetOwner().HasPerk and wep:GetOwner():HasPerk("speed")
		if pap and pap ~= wep.OldPaP then
			if AddPackAPunchName and wep.NZPaPName and not wep.HasAddedNZName then
				AddPackAPunchName( wep.ClassName, wep.NZPaPName )
				wep.HasAddedNZName = true
			end
			if wep.NZPaPName and wep:GetPaP() then
				wep.PrintName = wep.NZPaPName
				wep:SetNW2String("PrintName",wep.NZPaPName)
			end
			local pn = wep:GetNW2String("PrintName")
			if pn and pn ~= "" then
				wep.PrintName = pn
			end
			wep:ClearStatCache()
			timer.Simple(0.1,function()
				if IsValid(wep) then
					wep:ClearStatCache()
				end
			end)
		end
		if spd2 ~= wep.OldSpCola then
			wep:ClearStatCache()
		end
		wep.OldSpCola = spd2
	end)
	hook.Add("TFA_Initialize", "NZBase", function(wep)
		timer.Simple(0.1, function() -- timers for everything YAY
			if not IsValid(wep) then return end

			wep.Primary_TFA.Ammo = game.GetAmmoName(wep:GetPrimaryAmmoType())
			wep:ClearStatCache("Primary.Ammo")
		end)
	end)
end
--[[
local function SpreadFix()

	local GAMEMODE = gmod.GetGamemode() or GAMEMODE
	if not GAMEMODE then return end

	print("[TFA] Patching NZombies")
	if TFA.NZombies.Patch then return end

	local ghosttraceentities = {
		["wall_block"] = true,
		["invis_wall"] = true,
		["player"] = true
	}

	function GAMEMODE:EntityFireBullets(ent, data)
		-- Fire the PaP shooting sound if the weapon is PaP'd
		--print(wep, wep.pap)
		if ent:IsPlayer() and IsValid(ent:GetActiveWeapon()) then
			local wep = ent:GetActiveWeapon()
			if wep.pap and ( not wep.IsMelee ) and ( not wep.IsKnife ) then
				wep:EmitSound("nz/effects/pap_shoot_glock20.wav", 105, 100)
			end
		end

		if ent:IsPlayer() and ent:HasPerk("dtap2") then
			data.Num = data.Num * 2
		end

		-- Perform a trace that filters out entities from the table above
		local tr = util.TraceLine({
			start = data.Src,
			endpos = data.Src + (data.Dir * data.Distance),
			filter = function(entv)
				if ghosttraceentities[entv:GetClass()] and not entv:IsPlayer() then
					return true
				else
					return false
				end
			end
		})

		--PrintTable(tr)
		-- If we hit anything, move the source of the bullets up to that point
		if IsValid(tr.Entity) and tr.Fraction < 1 then
			local tr2 = util.TraceLine({
				start = data.Src,
				endpos = data.Src + (data.Dir * data.Distance),
				filter = function(entv)
					if ghosttraceentities[entv:GetClass()] then
						return false
					else
						return true
					end
				end
			})

			data.Src = tr2.HitPos - data.Dir * 5

			return true
		end

		if ent:IsPlayer() and ent:HasPerk("dtap2") then return true end
	end
end
]]
--
local function MeleeFix()
	hook.Add("EntityTakeDamage", "TFA_MeleeScaling", function(target, dmg)
		if not TFA.NZombies.Patch then return end
		if not nzRound then return end
		local ent = dmg:GetInflictor()

		if not ent:IsWeapon() and ent:IsPlayer() then
			ent = ent:GetActiveWeapon()
		end

		if not IsValid(ent) or not ent:IsWeapon() then return end

		if ent.IsTFAWeapon and (dmg:IsDamageType(DMG_CRUSH) or dmg:IsDamageType(DMG_CLUB) or dmg:IsDamageType(DMG_SLASH)) then
			local scalefactor = cv_melee_scaling:GetFloat()
			local basefactor = cv_melee_basefactor:GetFloat()
			dmg:ScaleDamage(((nzRound:GetZombieHealth() - 75) / 75 * scalefactor + 1) * basefactor)
			--if IsValid(ent:GetOwner()) and ent:GetOwner():IsPlayer() and ent:GetOwner():HasPerk("jugg") then
			--	dmg:ScaleDamage(cv_melee_juggscale:GetFloat())
			--end
		end
	end)

	hook.Add("EntityTakeDamage", "TFA_MeleeReceiveLess", function(target, dmg)
		if not TFA.NZombies.Patch then return end

		if target:IsPlayer() and target.GetActiveWeapon then
			local wep = target:GetActiveWeapon()

			if IsValid(wep) and wep.IsTFAWeapon and (wep.IsKnife or wep.IsMelee or wep.Primary.Reach) then
				dmg:ScaleDamage(cv_melee_berserkscale:GetFloat())
			end
		end
	end)

	hook.Add("EntityTakeDamage", "TFA_MeleePaP", function(target, dmg)
		if not TFA.NZombies.Patch then return end
		local ent = dmg:GetInflictor()

		if IsValid(ent) then
			local wep

			if ent:IsPlayer() then
				wep = ent:GetActiveWeapon()
			elseif ent:IsWeapon() then
				wep = ent
			end

			if IsValid(wep) and wep.IsTFAWeapon and (wep.Primary.Attacks or wep.IsMelee or wep.Primary.Reach) and wep:GetPaP() then
				dmg:ScaleDamage(2)
			end
		end
	end)
end

local function NZPatch()
	if not TFA.NZombies.Patch then return end
	nzombies = string.lower(engine.ActiveGamemode() or "") == "nzombies"

	if nZombies or NZombies or NZ or NZombies then
		nzombies = true
	end

	if nzombies then
		--SpreadFix()
		MeleeFix()
	end
end

hook.Add("InitPostEntity", "TFA_NZPatch", NZPatch)
NZPatch()]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_particles.lua",[=[
TFA.Particles = TFA.Particles or {}
TFA.Particles.FlareParts = {}
TFA.Particles.VMAttachments = {}

TFA.Particles.PCFParticles = TFA.Particles.PCFParticles or {}

TFA.Particles.PCFParticles["tfa_muzzle_rifle"] = "tfa_muzzleflashes"
TFA.Particles.PCFParticles["tfa_muzzle_sniper"] = "tfa_muzzleflashes"
TFA.Particles.PCFParticles["tfa_muzzle_energy"] = "tfa_muzzleflashes"
TFA.Particles.PCFParticles["tfa_muzzle_energy"] = "tfa_muzzleflashes"
TFA.Particles.PCFParticles["tfa_muzzle_gauss"] = "tfa_muzzleflashes"

-- TFA.Particles.PCFParticles["weapon_muzzle_smoke_long"] = "csgo_fx"
-- TFA.Particles.PCFParticles["weapon_muzzle_smoke"] = "csgo_fx"

TFA.Particles.PCFParticles["tfa_ins2_weapon_muzzle_smoke"] = "tfa_ins2_muzzlesmoke"
TFA.Particles.PCFParticles["tfa_ins2_weapon_shell_smoke"] = "tfa_ins2_shellsmoke"
TFA.Particles.PCFParticles["tfa_bullet_smoke_tracer"] = "tfa_ballistics"
TFA.Particles.PCFParticles["tfa_bullet_fire_tracer"] = "tfa_ballistics"
TFA.Particles.PCFParticles["tfa_ins2_shell_eject"] = "tfa_ins2_ejectionsmoke"

--legacy
TFA.Particles.PCFParticles["smoke_trail_tfa"] = "tfa_smoke"
TFA.Particles.PCFParticles["smoke_trail_controlled"] = "tfa_smoke"

TFA.Particles.SmokeLightingMin = Vector(0.15, 0.15, 0.15)
TFA.Particles.SmokeLightingMax = Vector(0.75, 0.75, 0.75)
TFA.Particles.SmokeLightingClamp = 1

local addedparts = {}
local cachedparts = {}

function TFA.Particles.Initialize()
	for k, v in pairs(TFA.Particles.PCFParticles) do
		if not addedparts[v] then
			game.AddParticles("particles/" .. v .. ".pcf")
			addedparts[v] = true
		end

		if not cachedparts[k] and not string.find(k, "DUMMY") then
			PrecacheParticleSystem(k)
			cachedparts[k] = true
		end
	end
end

hook.Add("InitPostEntity", "TFA.Particles.Initialize", TFA.Particles.Initialize)
TFA.Particles.Initialize()
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_small_entities.lua",[=[
-- This file contain aliases/slight modifications which do not deserve their own Lua file

weapons.Register({
	Base = "tfa_nade_base",
	AllowUnderhanded = true,
}, "tfa_cssnade_base")

weapons.Register({
	Base = "tfa_gun_base",
	Shotgun = true,
}, "tfa_shotty_base")

weapons.Register({
	Base = "tfa_gun_base",
}, "tfa_akimbo_base")

if SERVER then
	AddCSLuaFile("tfa/3dscoped_base.lua")
end

local SWEP_ = include("tfa/3dscoped_base.lua")
local SWEP = table.Copy(SWEP_)
SWEP.Secondary = {}

SWEP.Secondary.UseACOG = false
SWEP.Secondary.UseMilDot = false
SWEP.Secondary.UseSVD = false
SWEP.Secondary.UseParabolic = false
SWEP.Secondary.UseElcan = false
SWEP.Secondary.UseGreenDuplex = false
SWEP.RTScopeFOV = 6
SWEP.RTScopeAttachment = 3 --Anchor the scope shadow to this
SWEP.Scoped = false
SWEP.BoltAction = false
SWEP.ScopeLegacyOrientation = false --used to align with eyeangles instead of vm angles
SWEP.ScopeAngleTransforms = {}
--{"P",1} --Pitch, 1
--{"Y",1} --Yaw, 1
--{"R",1} --Roll, 1
SWEP.ScopeOverlayTransforms = {0, 0}
SWEP.ScopeOverlayTransformMultiplier = 0.8
SWEP.RTMaterialOverride = 1
SWEP.IronSightsSensitivity = 1
SWEP.ScopeShadow = nil
SWEP.ScopeReticule = nil
SWEP.ScopeDirt = nil
SWEP.ScopeReticule_CrossCol = false
SWEP.ScopeReticule_Scale = {1, 1}
--[[End of Tweakable Parameters]]--
SWEP.Scoped_3D = true
SWEP.BoltAction_3D = false

SWEP.Base = "tfa_bash_base"

weapons.Register(SWEP, "tfa_3dbash_base")

SWEP = table.Copy(SWEP_)
SWEP.Secondary = {}

SWEP.Secondary.UseACOG = false
SWEP.Secondary.UseMilDot = false
SWEP.Secondary.UseSVD = false
SWEP.Secondary.UseParabolic = false
SWEP.Secondary.UseElcan = false
SWEP.Secondary.UseGreenDuplex = false
SWEP.RTScopeFOV = 6
SWEP.RTScopeAttachment = 3
SWEP.Scoped = false
SWEP.BoltAction = false
SWEP.ScopeLegacyOrientation = false --used to align with eyeangles instead of vm angles
SWEP.ScopeAngleTransforms = {}
--{"P",1} --Pitch, 1
--{"Y",1} --Yaw, 1
--{"R",1} --Roll, 1
SWEP.ScopeOverlayTransforms = {0, 0}
SWEP.ScopeOverlayTransformMultiplier = 0.8
SWEP.RTMaterialOverride = 1
SWEP.IronSightsSensitivity = 1
SWEP.ScopeShadow = nil
SWEP.ScopeReticule = nil
SWEP.ScopeDirt = nil
SWEP.ScopeReticule_CrossCol = false
SWEP.ScopeReticule_Scale = {1, 1}
--[[End of Tweakable Parameters]]--
SWEP.Scoped_3D = true
SWEP.BoltAction_3D = false

SWEP.Base = "tfa_gun_base"

weapons.Register(SWEP, "tfa_3dscoped_base")

weapons.Register({
	Base = "tfa_gun_base",

	Secondary = {
		UseACOG = false,
		UseMilDot = false,
		UseSVD = false,
		UseParabolic = false,
		UseElcan = false,
		UseGreenDuplex = false,
	},

	Scoped = true,
	BoltAction = false,
}, "tfa_scoped_base")

local ammo = {
	["357"] = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "357",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/357ammo.mdl",
		AmmoCount = 25,
		AmmoType = "357",
		DrawText = true,
		TextColor = Color(225, 225, 225, 255),
		TextPosition = Vector(5, 0, 7.5),
		TextAngles = Vector(42, 90, 0),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 50,
	},

	ar2 = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "Assault Ammo",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/BoxMRounds.mdl",
		AmmoCount = 100,
		AmmoType = "ar2",
		DrawText = true,
		TextColor = Color(5, 5, 5, 255),
		TextPosition = Vector(2, 1.5, 13.4),
		TextAngles = Vector(90, 90, 90),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 35,
		Text = "Assault Ammo",
	},

	buckshot = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "Buckshot",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/BoxBuckshot.mdl",
		AmmoCount = 20,
		AmmoType = "buckshot",
		DrawText = true,
		TextColor = Color(225, 225, 225, 255),
		TextPosition = Vector(2, 3.54, 3),
		TextAngles = Vector(0, 90, 90),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 40,
		Text = "Buckshot",
	},

	pistol = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "Pistol Rounds",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/BoxSRounds.mdl",
		AmmoCount = 100,
		AmmoType = "pistol",
		DrawText = true,
		TextColor = Color(255, 255, 255, 255),
		TextPosition = Vector(2, 1.5, 11.6),
		TextAngles = Vector(90, 90, 90),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 40,
		Text = "Pistol Rounds",
	},

	smg = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "SMG Rounds",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/BoxSRounds.mdl",
		AmmoCount = 100,
		AmmoType = "smg1",
		DrawText = true,
		TextColor = Color(255, 255, 255, 255),
		TextPosition = Vector(2, 1.5, 11.6),
		TextAngles = Vector(90, 90, 90),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 20,
		Text = "SMG Rounds",
	},

	smg1_grenade = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "SMG Grenade",
		Category = "TFA Ammunition",

		Spawnable = true,
		AdminSpawnable = true,

		MyModel = "models/items/tfa/ar2_grenade.mdl",

		AmmoType = "SMG1_Grenade",
		AmmoCount = 1,

		DamageThreshold = 15,
	},

	smg1_grenade_large = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "SMG Grenades",
		Category = "TFA Ammunition",

		Spawnable = true,
		AdminSpawnable = true,

		MyModel = "models/items/tfa/boxar2grenades.mdl",

		AmmoType = "SMG1_Grenade",
		AmmoCount = 5,

		DamageThreshold = 55,
	},

	sniper_rounds = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "Sniper Ammo",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/sniper_round_box.mdl",
		AmmoCount = 30,
		AmmoType = "SniperPenetratedRound",
		DrawText = true,
		TextColor = Color(185, 25, 25, 255),
		TextPosition = Vector(1, -1.45, 2.1),
		TextAngles = Vector(90, 0, 0),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 80,
		Text = "Sniper Rounds",
		TextScale = 0.5,
	},

	winchester = {
		Type = "anim",
		Base = "tfa_ammo_base",
		PrintName = "Winchester Ammo",
		Category = "TFA Ammunition",
		Spawnable = true,
		AdminSpawnable = true,
		Class = "",
		MyModel = "models/Items/sniper_round_box.mdl",
		AmmoCount = 50,
		AmmoType = "AirboatGun",
		DrawText = true,
		TextColor = Color(185, 25, 25, 255),
		TextPosition = Vector(1, -1.45, 1.5),
		TextAngles = Vector(90, 0, 0),
		ShouldDrawShadow = true,
		ImpactSound = "Default.ImpactSoft",
		Damage = 30,
		Text = ".308",
	}
}

for ammoclass, ENT in pairs(ammo) do
	scripted_ents.Register(ENT, "tfa_ammo_" .. ammoclass)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_snd_timescale.lua",[=[
local sv_cheats_cv = GetConVar("sv_cheats")
local host_timescale_cv = GetConVar("host_timescale")
local ts

local en_cvar = GetConVar("sv_tfa_soundscale")

-- SUNSET PERF 22/12/2026 : appele a chaque son du jeu, serveur et joueurs. Les champs de l'arme sont lus dans sa table, et la
-- vitesse du temps (4 lectures moteur, presque toujours 1) est relue une fois par instant. Meme resultat.
local GetTable = FindMetaTable("Entity").GetTable
local CurTime, GetTimeScale = CurTime, game.GetTimeScale
local instant = -1

hook.Add("EntityEmitSound", "zzz_TFA_EntityEmitSound", function(soundData)
	local ent = soundData.Entity
	local modified
	local weapon

	if ent:IsWeapon() then
		weapon = ent
	elseif ent:IsNPC() or ent:IsPlayer() then
		weapon = ent:GetActiveWeapon()
	end

	local t = weapon and IsValid(weapon) and GetTable(weapon)

	if t and (t.GonnaAdjuctPitch or t.GonnaAdjustVol) and t.IsTFAWeapon then
		if t.GonnaAdjuctPitch then
			soundData.Pitch = soundData.Pitch * t.RequiredPitch
			t.GonnaAdjuctPitch = false
			modified = true
		end

		if t.GonnaAdjustVol then
			soundData.Volume = soundData.Volume * t.RequiredVolume
			t.GonnaAdjustVol = false
			modified = true
		end
	end

	if not en_cvar then return modified end

	local maintenant = CurTime()

	if maintenant ~= instant then
		instant = maintenant
		ts = 1

		if en_cvar:GetBool() then
			ts = GetTimeScale()

			if sv_cheats_cv:GetBool() then
				ts = ts * host_timescale_cv:GetFloat()
			end

			if engine.GetDemoPlaybackTimeScale then
				ts = ts * engine.GetDemoPlaybackTimeScale()
			end
		end
	end

	if ts ~= 1 then
		soundData.Pitch = math.Clamp(soundData.Pitch * ts, 0, 255)
		return true
	end

	return modified
end)
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_soundscripts.lua",[=[
sound.Add({
	name = "Weapon_Bow.1",
	channel = CHAN_STATIC,
	volume = 1.0,
	sound = {"weapons/tfbow/fire1.wav", "weapons/tfbow/fire2.wav", "weapons/tfbow/fire3.wav"}
})

sound.Add({
	name = "Weapon_Bow.boltpull",
	channel = CHAN_USER_BASE + 11,
	volume = 1.0,
	sound = {"weapons/tfbow/pull1.wav", "weapons/tfbow/pull2.wav", "weapons/tfbow/pull3.wav"}
})

sound.Add({
	name = "TFA.NearlyEmpty",
	channel = CHAN_USER_BASE + 15,
	volume = 1,
	pitch = 100,
	level = 65,
	sound = "weapons/tfa/lowammo.wav"
})

sound.Add({
	name = "TFA.Bash",
	channel = CHAN_USER_BASE + 14,
	volume = 1.0,
	sound = {
		")weapons/tfa/melee1.wav",
		")weapons/tfa/melee2.wav",
		")weapons/tfa/melee3.wav",
		")weapons/tfa/melee4.wav",
		")weapons/tfa/melee5.wav",
		")weapons/tfa/melee6.wav"
	},
	pitch = {97, 103}
})

sound.Add({
	name = "TFA.BashWall",
	channel = CHAN_USER_BASE + 14,
	volume = 1.0,
	sound = {
		")weapons/tfa/melee_hit_world1.wav",
		")weapons/tfa/melee_hit_world2.wav",
		")weapons/tfa/melee_hit_world3.wav"
	},
	pitch = {97, 103}
})

sound.Add({
	name = "TFA.BashFlesh",
	channel = CHAN_USER_BASE + 14,
	volume = 1.0,
	sound = {
		")weapons/tfa/melee_hit_body1.wav",
		")weapons/tfa/melee_hit_body2.wav",
		")weapons/tfa/melee_hit_body3.wav",
		")weapons/tfa/melee_hit_body4.wav",
		")weapons/tfa/melee_hit_body5.wav",
		")weapons/tfa/melee_hit_body6.wav"
	},
	pitch = {97, 103}
})

sound.Add({
	name = "TFA.IronIn",
	channel = CHAN_USER_BASE + 13,
	volume = 1.0,
	sound = {"weapons/tfa/ironin.wav"},
	pitch = {97, 103}
})

sound.Add({
	name = "TFA.IronOut",
	channel = CHAN_USER_BASE + 13,
	volume = 1.0,
	sound = {"weapons/tfa/ironout.wav"},
	pitch = {97, 103}
})

sound.Add({
	name = "Weapon_Pistol.Empty2",
	channel = CHAN_USER_BASE + 11,
	volume = 1.0,
	level = 80,
	sound = {"weapons/pistol/pistol_empty.wav"},
	pitch = {97, 103}
})

sound.Add({
	name = "Weapon_AR2.Empty2",
	channel = CHAN_USER_BASE + 11,
	volume = 1.0,
	level = 80,
	sound = {"weapons/ar2/ar2_empty.wav"},
	pitch = {97, 103}
})

sound.Add({
	name = "TFA.LowAmmo",
	channel = CHAN_USER_BASE + 15,
	volume = 1.0,
	level = 75,
	pitch = 100,
	sound = ")weapons/tfa/lowammo_indicator_automatic.wav"
})
sound.Add({
	name = "TFA.LowAmmo_Dry",
	channel = CHAN_USER_BASE + 15,
	volume = 1.0,
	level = 75,
	pitch = 100,
	sound = ")weapons/tfa/lowammo_dry_automatic.wav"
})

local ammos = {
	["Handgun"] = "handgun",
	["Shotgun"] = "shotgun",
	["AutoShotgun"] = "shotgun_auto",
	["MachineGun"] = "mg",
	["AssaultRifle"] = "ar",
	["DMR"] = "dmr",
	["Revolver"] = "revolver",
	["Sniper"] = "sr",
	["SMG"] = "smg",
	["SciFi"] = "scifi",
	["GL"] = "gl",
}
for k,v in pairs(ammos) do
	sound.Add({
		name = "TFA.LowAmmo." .. k, -- "TFA.LowAmmo.Handgun"
		channel = CHAN_USER_BASE + 15,
		volume = 1.0,
		level = 75,
		pitch = 100,
		sound = ")weapons/tfa/lowammo_indicator_" .. v .. ".wav"
	})
	sound.Add({
		name = "TFA.LowAmmo." .. k .. "_Dry", -- "TFA.LowAmmo.Handgun_Dry"
		channel = CHAN_USER_BASE + 15,
		volume = 1.0,
		level = 75,
		pitch = 100,
		sound = ")weapons/tfa/lowammo_dry_" .. v .. ".wav"
	})
end]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_sunset_accessoires.lua",[=[
-- SUNSET CUSTOM 25/09/2026 : accessoires payants (viseurs, silencieux, poignees...).
-- Regles (demande du user) : 500 $ par accessoire pose, rien n'est sauvegarde :
-- a la mort, l'arme du respawn est neuve et il faut repayer.
--
--  * Le paiement se fait UNIQUEMENT ici, cote serveur, appele par la reception
--    du message TFA_Attachment_Set (tfa_attachments.lua, marque SUNSET CUSTOM) :
--    c'est le seul chemin par lequel un joueur pose un accessoire.
--  * Un accessoire paye reste acquis sur CETTE arme : le retirer puis le
--    remettre ne recoute rien, jusqu'a ce que l'arme disparaisse (mort,
--    changement de metier, rangement dans l'inventaire...).
--  * Les accessoires deja montes quand le joueur recoit l'arme sont offerts.
--  * La remise automatique des accessoires sauvegardes par TFA (sqlite du
--    client) est coupee (common/attachments.lua) : chaque arme recue les aurait
--    redemandes, donc fait payer, sans que le joueur ait rien clique.
--  * /drop DarkRP : l'arme au sol garde ses accessoires, celui qui la ramasse
--    les recupere ; pas si elle tombe a la mort du joueur.
--
-- Rachat automatique (case a cocher du menu, par arme) : le joueur choisit de
-- racheter a chaque respawn la configuration de cette arme. Le client ne fait
-- que transmettre son choix (garde dans data/tfa_sunset/rachat.json) ; le
-- serveur retient la config a chaque pose, puis au respawn pose et debite
-- lui-meme, tout ou rien (pas assez d'argent = rien n'est rachete).

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.AccPrix = 500
-- accessoires offerts (id TFA => true), ex. ["ins2_si_rmr"] = true
S.AccGratuits = {}
S.AccNet = "TFASunset_Accessoires"
S.RachatNet = "TFASunset_Rachat"

-- limites des messages du rachat (un message net ne depasse pas 64 Ko)
local MAX_CLASSES, MAX_PLACES, MAX_LONG = 48, 24, 64

-- accessoire par defaut d'un emplacement (remis par TFA quand on vide la place)
local function EstDefaut(wep, attn)
	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and slot.default == attn then return true end
	end

	return false
end

-- prix a payer pour poser attn sur wep (0 = gratuit)
function S.AccCout(wep, attn)
	if not IsValid(wep) or not isstring(attn) or attn == "" then return 0 end
	if S.AccGratuits[attn] then return 0 end
	if wep.SunsetAccPayes and wep.SunsetAccPayes[attn] then return 0 end
	if wep.IsAttached and wep:IsAttached(attn) then return 0 end
	if EstDefaut(wep, attn) then return 0 end

	return S.AccPrix
end

-- configuration complete de l'arme : { ["1"] = "acog", ["2"] = "" (vide) }
function S.AccLoadout(wep)
	local atts = {}

	for cat, slot in pairs(IsValid(wep) and wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) and #slot.atts > 0 then
			atts[tostring(cat)] = slot.sel and slot.atts[slot.sel] or ""
		end
	end

	return atts
end

-- prix du rachat de cette configuration sur une arme neuve de la meme classe
-- (les accessoires montes d'origine sont offerts)
function S.AccPrixLoadout(wep, atts)
	if not IsValid(wep) then return 0 end

	local origine = wep.SunsetAccOrigine
	local total = 0

	for _, attn in pairs(atts or {}) do
		if isstring(attn) and attn ~= "" and not S.AccGratuits[attn] and not EstDefaut(wep, attn) then
			local offert

			if origine then
				offert = origine[attn]
			else
				-- rien de change sur l'arme : tout ce qui est monte est d'origine
				offert = wep.IsAttached and wep:IsAttached(attn)
			end

			if not offert then
				total = total + S.AccPrix
			end
		end
	end

	return total
end

function S.Dollars(v)
	return string.Replace(string.Comma(math.floor(v)), ",", " ") .. " $"
end

local function Nom(attn)
	local att = TFA.Attachments and TFA.Attachments.Atts[attn]

	return att and (att.Name or att.ShortName) or attn
end

S.AccNom = Nom

local function NomArme(wep)
	return wep.PrintName or wep:GetClass()
end

-- liste « cle -> valeur » d'une configuration
local function EcrireAtts(atts)
	local cats = table.GetKeys(atts or {})
	local n = math.min(#cats, MAX_PLACES)
	net.WriteUInt(n, 8)

	for i = 1, n do
		net.WriteString(tostring(cats[i]))
		net.WriteString(tostring(atts[cats[i]]))
	end
end

-- nil si le message est hors limites
local function LireAtts()
	local n = net.ReadUInt(8)
	if n > MAX_PLACES then return end

	local atts = {}

	for i = 1, n do
		local cat, attn = net.ReadString(), net.ReadString()
		if #cat > 4 or #attn > MAX_LONG then return end

		atts[cat] = attn
	end

	return atts
end

if SERVER then
	util.AddNetworkString(S.AccNet)
	util.AddNetworkString(S.RachatNet)

	local function log(msg)
		MsgC(Color(255, 157, 43), "[Accessoires] ", color_white, tostring(msg) .. "\n")
	end

	-- accessoires acquis sur cette arme ; au premier appel, ce qui est deja
	-- monte (d'origine ou recupere avec l'arme) est compte comme acquis
	local function Payes(wep)
		local p = wep.SunsetAccPayes
		if p then return p end

		p = {}

		for attn, cat in pairs(wep.AttachmentCache or {}) do
			if cat then p[attn] = true end
		end

		wep.SunsetAccPayes = p
		wep.SunsetAccOrigine = table.Copy(p)
		return p
	end

	S.AccPayes = Payes

	local function EcrireSet(set)
		local list = table.GetKeys(set or {})
		local n = math.min(#list, 255)
		net.WriteUInt(n, 8)

		for i = 1, n do
			net.WriteString(list[i])
		end
	end

	-- acquis + montes d'origine + message a afficher (vide = aucun)
	local function Envoyer(ply, wep, texte, ok)
		net.Start(S.AccNet)
		net.WriteEntity(wep)
		EcrireSet(wep.SunsetAccPayes)
		EcrireSet(wep.SunsetAccOrigine)
		net.WriteString(texte or "")
		net.WriteBool(ok == true)
		net.Send(ply)
	end

	-- limite de debit : un prereglage envoie plusieurs demandes d'un coup,
	-- au-dela de 40 par seconde c'est du spam
	local function Spam(ply)
		local now = SysTime()

		if not ply.SunsetAccFen or now - ply.SunsetAccFen > 1 then
			ply.SunsetAccFen, ply.SunsetAccNb = now, 0
		end

		ply.SunsetAccNb = ply.SunsetAccNb + 1
		return ply.SunsetAccNb > 40
	end

	--[[------------------------------------------------------------------
		Rachat automatique : ply.SunsetRachat[classe] = configuration
	--------------------------------------------------------------------]]
	local function Conf(ply)
		ply.SunsetRachat = ply.SunsetRachat or {}
		return ply.SunsetRachat
	end

	local function EnvoyerConf(ply, classe)
		local atts = Conf(ply)[classe]

		net.Start(S.RachatNet)
		net.WriteString(classe)
		net.WriteBool(atts ~= nil)
		EcrireAtts(atts)
		net.Send(ply)
	end

	-- config retenue = celle de l'arme apres chaque changement du joueur
	local function MajConf(ply, wep)
		local classe = wep:GetClass()
		local conf = ply.SunsetRachat

		if conf and conf[classe] then
			conf[classe] = S.AccLoadout(wep)
			EnvoyerConf(ply, classe)
		end
	end

	local function Racheter(ply, wep, essai)
		if not IsValid(ply) or not IsValid(wep) or not wep.IsTFAWeapon or wep:GetOwner() ~= ply then return end

		local atts = ply.SunsetRachat and ply.SunsetRachat[wep:GetClass()]
		if not atts then return end

		-- arme deja touchee : deja rachetee, accessoires changes a la main,
		-- ou recuperee avec ses accessoires par /drop
		if wep.SunsetRachatFait or wep.SunsetAccPayes then return end

		-- accessoires de TFA pas encore prets : on reessaie un peu plus tard
		if not wep.HasInitAttachments then
			if essai < 10 then
				timer.Simple(0.5, function() Racheter(ply, wep, essai + 1) end)
			end

			return
		end

		wep.SunsetRachatFait = true

		local payes = Payes(wep)
		local retirer, poser, total = {}, {}, 0

		for cat, slot in pairs(wep.Attachments or {}) do
			if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
				local voulu = atts[tostring(cat)]
				local actuel = slot.sel and slot.atts[slot.sel] or ""

				if isstring(voulu) and voulu ~= actuel then
					if voulu == "" then
						retirer[#retirer + 1] = cat
					elseif table.KeyFromValue(slot.atts, voulu) then
						poser[#poser + 1] = { cat, voulu }
						total = total + S.AccCout(wep, voulu)
					end
				end
			end
		end

		if #retirer == 0 and #poser == 0 then
			Envoyer(ply, wep)
			return
		end

		-- tout ou rien
		if total > 0 and (not ply.canAfford or not ply.addMoney or not ply:canAfford(total)) then
			Envoyer(ply, wep, "Rachat automatique annulé : il te faut " .. S.Dollars(total) .. " (" .. NomArme(wep) .. ")", false)
			return
		end

		-- d'abord retirer, puis poser (dependances / exclusions)
		for _, cat in ipairs(retirer) do
			wep:SetTFAAttachment(cat, "", true)
		end

		local paye = 0

		for _, p in ipairs(poser) do
			local cout = S.AccCout(wep, p[2])

			if wep:SetTFAAttachment(p[1], p[2], true) == true and wep:IsAttached(p[2]) then
				payes[p[2]] = true
				paye = paye + cout
			end
		end

		if paye > 0 then
			ply:addMoney(-paye)
			log(ply:Nick() .. " (" .. ply:SteamID64() .. ") : rachat automatique sur " .. wep:GetClass() .. " -" .. paye .. " $")
			Envoyer(ply, wep, "Accessoires rachetés (" .. NomArme(wep) .. ") : -" .. S.Dollars(paye), true)
		else
			Envoyer(ply, wep)
		end
	end

	S.AccRacheter = Racheter

	-- armes recues dans les 10 s suivant l'apparition = equipement du respawn
	hook.Add("PlayerSpawn", "TFASunset_Rachat", function(ply)
		ply.SunsetRachatJusqua = CurTime() + 10
	end)

	hook.Add("WeaponEquip", "TFASunset_Rachat", function(wep, ply)
		if not IsValid(ply) or not ply:IsPlayer() or not IsValid(wep) or not wep.IsTFAWeapon then return end
		if (ply.SunsetRachatJusqua or 0) < CurTime() then return end
		if not (ply.SunsetRachat and ply.SunsetRachat[wep:GetClass()]) then return end

		-- le proprietaire n'est connu qu'a l'image suivante, et TFA pose les
		-- accessoires d'origine juste apres (timer 0)
		timer.Simple(1, function() Racheter(ply, wep, 0) end)
	end)

	net.Receive(S.RachatNet, function(len, ply)
		if not IsValid(ply) or Spam(ply) then return end

		local typ = net.ReadUInt(2)
		local conf = Conf(ply)

		if typ == 0 then
			-- configs gardees par le client, envoyees une fois a son arrivee
			if ply.SunsetRachatInit then return end
			ply.SunsetRachatInit = true

			local nb = net.ReadUInt(8)
			if nb > MAX_CLASSES then return end

			local recu = {}

			for i = 1, nb do
				local classe = net.ReadString()
				local atts = LireAtts()
				if not atts or #classe > MAX_LONG then return end

				recu[classe] = atts
			end

			for classe, atts in pairs(recu) do
				conf[classe] = atts
			end

			-- premiere apparition : les armes ont ete donnees avant l'arrivee
			-- de la config, on les rachete maintenant
			if ply:Alive() then
				for _, wep in ipairs(ply:GetWeapons()) do
					Racheter(ply, wep, 0)
				end
			end

			return
		end

		local classe = net.ReadString()
		if #classe > MAX_LONG then return end

		if typ == 1 then
			-- activer : on retient la config actuelle de l'arme en main
			local wep = ply:GetWeapon(classe)
			if not IsValid(wep) or not wep.IsTFAWeapon then return end
			if not conf[classe] and table.Count(conf) >= MAX_CLASSES then return end

			conf[classe] = S.AccLoadout(wep)
		else
			conf[classe] = nil
		end

		EnvoyerConf(ply, classe)
	end)

	-- appele par la reception de TFA_Attachment_Set ; renvoie true si la
	-- demande est acceptee (sinon TFA remet l'ancien accessoire chez le client)
	function S.AccDemande(ply, wep, cat, ind)
		if not IsValid(ply) or not IsValid(wep) or wep:GetOwner() ~= ply then return false end
		if not isstring(ind) or Spam(ply) then return false end

		local slot = wep.Attachments and wep.Attachments[cat]
		if not istable(slot) or not istable(slot.atts) then return false end

		local payes = Payes(wep)

		-- retrait : gratuit
		if ind == "" then
			local ok = wep:SetTFAAttachment(cat, ind, ply) == true
			if ok then MajConf(ply, wep) end
			Envoyer(ply, wep)
			return ok
		end

		if not table.KeyFromValue(slot.atts, ind) then return false end

		local cout = S.AccCout(wep, ind)

		if cout > 0 then
			-- pas de DarkRP (argent introuvable) : on refuse plutot que d'offrir
			if not ply.canAfford or not ply.addMoney then return false end

			if not ply:canAfford(cout) then
				Envoyer(ply, wep, "Il te faut " .. S.Dollars(cout) .. " pour installer : " .. Nom(ind), false)
				return false
			end
		end

		local ok = wep:SetTFAAttachment(cat, ind, ply) == true

		-- SetTFAAttachment peut repondre true sans avoir pose (erreur dans
		-- l'accessoire) : on ne debite que si la piece est vraiment montee
		if ok and wep:IsAttached(ind) then
			payes[ind] = true
			MajConf(ply, wep)

			if cout > 0 then
				ply:addMoney(-cout)
				log(ply:Nick() .. " (" .. ply:SteamID64() .. ") : " .. ind .. " sur " .. wep:GetClass() .. " -" .. cout .. " $")
				Envoyer(ply, wep, Nom(ind) .. " installé · -" .. S.Dollars(cout), true)
				return true
			end
		end

		Envoyer(ply, wep)
		return ok
	end

	-- /drop : l'arme au sol (spawned_weapon) garde les accessoires de l'arme
	local function Mort(ply)
		return IsValid(ply) and (not ply:Alive() or ply:Health() <= 0)
	end

	hook.Add("onDarkRPWeaponDropped", "TFASunset_Accessoires", function(ply, ent, wep)
		if not IsValid(ent) or not IsValid(wep) or not wep.IsTFAWeapon then return end
		if Mort(ply) then return end

		local sel = {}

		for cat, slot in pairs(wep.Attachments or {}) do
			if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) and slot.sel and slot.atts[slot.sel] then
				sel[cat] = slot.atts[slot.sel]
			end
		end

		ent.SunsetAcc = { classe = wep:GetClass(), sel = sel, payes = table.Copy(wep.SunsetAccPayes or {}) }
	end)

	-- avant le Give : le joueur avait-il deja cette arme ? (alors il ne recoit
	-- que les munitions, on ne touche pas a ses accessoires)
	hook.Add("PlayerPickupDarkRPWeapon", "TFASunset_Accessoires", function(ply, ent, wep)
		if IsValid(ent) and ent.SunsetAcc then
			ent.SunsetAccDejaEue = IsValid(ply) and ply:HasWeapon(ent.SunsetAcc.classe)
		end
	end)

	local function Remonter(ply, wep, data, essai)
		if not IsValid(wep) or wep:GetOwner() ~= ply then return end

		-- accessoires de TFA pas encore prets : on reessaie un peu plus tard
		if not wep.HasInitAttachments then
			if essai < 10 then
				timer.Simple(0.3, function() Remonter(ply, wep, data, essai + 1) end)
			end

			return
		end

		local payes = Payes(wep)

		for attn in pairs(data.payes) do
			payes[attn] = true
		end

		for cat, attn in pairs(data.sel) do
			local slot = wep.Attachments and wep.Attachments[cat]

			if istable(slot) and istable(slot.atts) and table.KeyFromValue(slot.atts, attn) then
				wep:SetTFAAttachment(cat, attn, true, true)
				payes[attn] = true
			end
		end

		Envoyer(ply, wep)
	end

	hook.Add("playerPickedUpWeapon", "TFASunset_Accessoires", function(ply, ent, wep)
		local data = IsValid(ent) and ent.SunsetAcc
		if not data then return end

		local deja = ent.SunsetAccDejaEue
		-- une seule fois (un lot de plusieurs armes ne duplique rien)
		ent.SunsetAcc, ent.SunsetAccDejaEue = nil, nil

		if deja or not IsValid(wep) or not wep.IsTFAWeapon or wep:GetClass() ~= data.classe then return end

		-- apres la pose des accessoires d'origine par TFA (timer 0)
		timer.Simple(0.3, function() Remonter(ply, wep, data, 0) end)
	end)
else
	-- dernier message recu, affiche par le menu (cl_tfa_sunset_custom.lua)
	S.AccMsg = nil

	local function LireSet()
		local set = {}

		for i = 1, net.ReadUInt(8) do
			set[net.ReadString()] = true
		end

		return set
	end

	net.Receive(S.AccNet, function()
		local wep = net.ReadEntity()
		local payes = LireSet()
		local origine = LireSet()
		local texte = net.ReadString()
		local ok = net.ReadBool()

		if IsValid(wep) then
			wep.SunsetAccPayes = payes
			wep.SunsetAccOrigine = origine
		end

		if texte == "" then return end

		-- menu ouvert : message dans le menu (il passe au-dessus du HUD)
		if IsValid(S.Panel) then
			S.AccMsg = { texte = texte, ok = ok, t = RealTime() }
		else
			notification.AddLegacy(texte, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 5)
			surface.PlaySound(ok and "buttons/lightswitch2.wav" or "buttons/button10.wav")
		end
	end)

	--[[------------------------------------------------------------------
		Rachat automatique : S.RachatConf[classe] = configuration a racheter,
		gardee d'une session a l'autre dans data/tfa_sunset/rachat.json
	--------------------------------------------------------------------]]
	local FICHIER = "tfa_sunset/rachat.json"
	S.RachatConf = {}

	do
		local raw = file.Read(FICHIER, "DATA")
		local t = raw and util.JSONToTable(raw)

		if istable(t) then
			for classe, atts in pairs(t) do
				if isstring(classe) and istable(atts) then
					local propre = {}

					-- JSONToTable change les cles "1" en nombres
					for cat, attn in pairs(atts) do
						propre[tostring(cat)] = tostring(attn)
					end

					S.RachatConf[classe] = propre
				end
			end
		end
	end

	local function Sauver()
		file.CreateDir("tfa_sunset")
		file.Write(FICHIER, util.TableToJSON(S.RachatConf))
	end

	function S.RachatActif(wep)
		return IsValid(wep) and S.RachatConf[wep:GetClass()] ~= nil
	end

	-- prix affiche a cote de la case : config retenue si active, sinon config actuelle
	function S.RachatPrix(wep)
		local atts = S.RachatActif(wep) and S.RachatConf[wep:GetClass()] or S.AccLoadout(wep)

		return S.AccPrixLoadout(wep, atts)
	end

	function S.RachatBasculer(wep)
		if not IsValid(wep) then return end

		local classe = wep:GetClass()
		local actif = S.RachatConf[classe] == nil

		-- en attendant la reponse du serveur, qui fait foi
		S.RachatConf[classe] = actif and S.AccLoadout(wep) or nil
		Sauver()

		net.Start(S.RachatNet)
		net.WriteUInt(actif and 1 or 2, 2)
		net.WriteString(classe)
		net.SendToServer()

		return actif
	end

	net.Receive(S.RachatNet, function()
		local classe = net.ReadString()
		local actif = net.ReadBool()
		local atts = LireAtts()

		S.RachatConf[classe] = (actif and atts) or nil
		Sauver()
	end)

	-- a l'arrivee : le serveur ne connait pas encore nos choix
	local function EnvoyerInit()
		local classes = table.GetKeys(S.RachatConf)
		table.sort(classes)

		-- on s'arrete avant la taille maximale d'un message
		local garder, taille = {}, 0

		for _, classe in ipairs(classes) do
			local sz = #classe + 3

			for cat, attn in pairs(S.RachatConf[classe]) do
				sz = sz + #cat + #attn + 2
			end

			if #garder >= MAX_CLASSES or taille + sz > 50000 then break end

			garder[#garder + 1] = classe
			taille = taille + sz
		end

		if #garder == 0 then return end

		net.Start(S.RachatNet)
		net.WriteUInt(0, 2)
		net.WriteUInt(#garder, 8)

		for _, classe in ipairs(garder) do
			net.WriteString(classe)
			EcrireAtts(S.RachatConf[classe])
		end

		net.SendToServer()
	end

	hook.Add("InitPostEntity", "TFASunset_Rachat", function()
		timer.Simple(3, EnvoyerInit)
	end)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_sunset_stickers.lua",[=[
-- SUNSET CUSTOM 24/09/2026 : stickers poses sur les armes, facon CS2.
-- Achat dans l'onglet STICKERS du menu de personnalisation (200 000 $ ou
-- 200 Suncoins l'exemplaire). Un exemplaire se consomme a la pose ; gratter
-- un sticker le detruit. Tout est lie au compte Steam (pas a l'arme : une
-- arme ramassee n'a pas les stickers de son ancien proprietaire).
-- Ce fichier (partage) : catalogue, validation, reseau cote client.
-- Serveur (achats, base MySQL, webhook) : sv_tfa_sunset_stickers.lua
-- Rendu : cl_tfa_sunset_custom.lua et weapons/tfa_gun_base/client/sunset_custom.lua

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.StickerMax = 4
S.StickerPrix = { argent = 200000, suncoins = 200 }
-- delai pendant lequel un sticker pose peut etre retire gratuitement (exemplaire rendu)
S.StickerGrace = 60

-- textures VTF DXT5 livrees avec l'addon (materials/sunset_stickers2/<id>.vtf),
-- deja retournees verticalement (le moteur projette les decals a l'envers)
S.StickerDossier = "sunset_stickers2/"

S.StickerList = {
	{ id = "boss_couronne", nom = "Boss couronné" },
	{ id = "bombe_amie", nom = "Bombe amie" },
	{ id = "bombe_a_bord", nom = "Bomb on board" },
	{ id = "scotch_croix", nom = "Scotch en croix" },
	{ id = "pilote_arcenciel", nom = "Pilote arc-en-ciel" },
	{ id = "grenouille_couteau", nom = "Grenouille au couteau" },
	{ id = "pansement_toxique", nom = "Pansement toxique" },
	{ id = "brique_jus", nom = "Brique de jus" },
	{ id = "roi_coeur", nom = "Roi de cœur" },
	{ id = "geyser", nom = "Geyser" },
	{ id = "dont_worry_pro", nom = "Don't Worry I'm Pro" },
	{ id = "balle_perforante", nom = "Balle perforante" },
	{ id = "casque_fou", nom = "Casque fou" },
	{ id = "ailes_ange", nom = "Ailes d'ange" },
	{ id = "tireuse_rose", nom = "Tireuse rose" },
	{ id = "yeux_chat", nom = "Yeux de chat" },
	{ id = "bash", nom = "BASH" },
	{ id = "fou_rire", nom = "Fou rire" },
	{ id = "cutie", nom = "Hello I'm Cutie" },
	{ id = "explosion", nom = "Explosion" },
	{ id = "leopard_couteau", nom = "Léopard au couteau" },
	{ id = "oeil_globuleux", nom = "Œil globuleux" },
	{ id = "tentacule", nom = "Tentacule" },
	{ id = "flamme", nom = "Flamme" },
	{ id = "crane_bequilles", nom = "Crâne et béquilles" },
	{ id = "bonne_humeur", nom = "Bonne humeur" },
	{ id = "pansement_sanglant", nom = "Pansement sanglant" },
	{ id = "recyclage", nom = "Recyclage" },
	{ id = "langue_tiree", nom = "Langue tirée" },
	{ id = "im_lit", nom = "I'm Lit" },
	{ id = "dents_requin", nom = "Dents de requin" },
	{ id = "welcome_clutch", nom = "Welcome to the Clutch" },
	{ id = "compteur", nom = "Compteur de vitesse" },
	{ id = "pinup_ak", nom = "Pin-up à l'AK" },
	{ id = "triangle_impossible", nom = "Triangle impossible" },
	{ id = "vague", nom = "Vague" },
	{ id = "regard_determine", nom = "Regard déterminé" },
	{ id = "lanceur_poulet", nom = "Lanceur de poulet" },
	{ id = "fusee", nom = "Fusée" },
	{ id = "detonateur", nom = "Détonateur" },
	{ id = "os_brise", nom = "Os brisé" },
	{ id = "sniper_head", nom = "Sniper Head" },
	{ id = "jackass", nom = "Jackass" },
	{ id = "sourire_or", nom = "Sourire en or" },
	{ id = "cone_chantier", nom = "Cône de chantier" },
	{ id = "rush_b", nom = "Rush B" },
	{ id = "if_found", nom = "If Found Please Return To" },
	{ id = "corne_brume", nom = "Corne de brume" },
	{ id = "bouton_rouge", nom = "Bouton rouge" },
	{ id = "diamant", nom = "Diamant" },
	{ id = "salty", nom = "Salty" },
	{ id = "pros_dont_fake", nom = "Pros Don't Fake" },
	{ id = "pinup_ange", nom = "Pin-up ange" },
	{ id = "arc_en_ciel", nom = "Arc-en-ciel" },
	{ id = "flammes", nom = "Flammes" },
	{ id = "moustache", nom = "Moustache" },
	{ id = "sourire_monstre", nom = "Sourire monstre" },
	{ id = "citron_ez", nom = "Citron EZ" },
	{ id = "noeud_rose", nom = "Nœud rose" },
	{ id = "this_is_fine", nom = "This Is Fine" },
	{ id = "visage_timide", nom = "Visage timide" },
	{ id = "griffures", nom = "Griffures" },
	{ id = "such_bomb", nom = "Such Bomb" },
	{ id = "serpent", nom = "Serpent" },
	{ id = "balle_rapide", nom = "Balle rapide" },
	{ id = "roue_turbo", nom = "Roue turbo" },
	{ id = "cornichon", nom = "Cornichon" },
	{ id = "terro_pixel", nom = "Terro pixel" },
	{ id = "langue_holo", nom = "Langue holo" },
	{ id = "neon_mvp", nom = "Néon MVP" },
	{ id = "please_be_patient", nom = "Please Be Patient" },
	{ id = "crane_holo", nom = "Crâne holo" },
	{ id = "drug_war_veteran", nom = "Drug War Veteran" },
	{ id = "ho_ho_ho", nom = "Ho Ho Ho" },
	{ id = "poulet", nom = "Poulet" },
	{ id = "banane_armee", nom = "Banane armée" },
	{ id = "gant_rose", nom = "Gant rose" },
	{ id = "empreinte_holo", nom = "Empreinte holo" },
	{ id = "kawaii_killer", nom = "Kawaii Killer" },
	{ id = "eclair", nom = "Éclair" },
}

S.StickerById = {}
for _, st in ipairs(S.StickerList) do
	st.decal = S.StickerDossier .. st.id
	S.StickerById[st.id] = st
end

S.NET = {
	Inv = "TFASunset_StickersInv",        -- serveur -> joueur : son inventaire
	Poses = "TFASunset_Stickers",         -- serveur -> clients : stickers poses (joueur, arme)
	Demande = "TFASunset_StickersDemande", -- client -> serveur : stickers d'un joueur pour une arme
	Action = "TFASunset_StickersAction",  -- client -> serveur : achat / pose / grattage
	Msg = "TFASunset_StickersMsg"         -- serveur -> joueur : resultat d'une action
}

-- toujours vrai pour un joueur valide : l'onglet est ouvert a tous
function S.StickersAllowed(ply)
	return IsValid(ply)
end

local function Num(v, a, b, d)
	v = tonumber(v)
	if not v or v ~= v then return d end

	return math.Clamp(v, a, b)
end

--[[ Un sticker pose : { s = id, d = unites derriere la bouche du canon,
h = unites au-dessus de la bouche, c = 1 cote gauche / -1 cote droit,
t = taille en unites, r = rotation en degres (pas de 15),
p = heure de pose (os.time du SERVEUR, jamais celle du client) }.
Repere depuis la bouche du canon : commun a l'arme en main et a l'arme vue
par les autres (modeles differents mais a la meme echelle). ]]
function S.NettoyerSpec(st)
	if not istable(st) or not isstring(st.s) or not S.StickerById[st.s] then return end

	return {
		s = st.s,
		d = Num(st.d, -20, 120, 10),
		h = Num(st.h, -40, 40, 0),
		c = (tonumber(st.c) or 1) < 0 and -1 or 1,
		t = Num(st.t, 0.5, 30, 4),
		r = (math.Round(Num(st.r, -360, 720, 0) / 15) * 15) % 360,
		p = tonumber(st.p) and math.floor(tonumber(st.p)) or nil
	}
end

function S.NettoyerStickers(list)
	if not istable(list) then return {} end

	local out = {}

	for _, st in ipairs(list) do
		if #out >= S.StickerMax then break end

		local ok = S.NettoyerSpec(st)
		if ok then out[#out + 1] = ok end
	end

	return out
end

-- tables compressees sur le reseau (taille bornee a la lecture)
function S.EcrireTable(tbl)
	local data = util.Compress(util.TableToJSON(tbl or {}))
	net.WriteUInt(#data, 16)
	net.WriteData(data, #data)
end

function S.LireTable()
	local len = net.ReadUInt(16)
	if len <= 0 or len > 16000 then return {} end

	-- 21/12/2026 : taille decompressee bornee : 16 Ko bien compresses pouvaient donner des dizaines de Mo a relire (gel du
	-- serveur a volonte par un tricheur). Nos listes font quelques Ko au plus.
	local json = util.Decompress(net.ReadData(len), 65536)
	local t = json and json ~= "" and util.JSONToTable(json)

	return istable(t) and t or {}
end

if SERVER then return end

-- [joueur][classe] = { list = {...}, version = n } ; false = demande en cours
S.StickerCache = S.StickerCache or setmetatable({}, { __mode = "k" })
S.StickerVersion = S.StickerVersion or 0
-- inventaire du joueur local : [id] = exemplaires
S.StickerInv = S.StickerInv or {}
S.StickerInvRecu = S.StickerInvRecu or false

net.Receive(S.NET.Poses, function()
	local owner = net.ReadEntity()
	local class = net.ReadString()
	local list = S.NettoyerStickers(S.LireTable())
	-- heure du serveur : sert au compte a rebours du retrait gratuit
	S.ServerTimeDelta = net.ReadUInt(32) - os.time()
	if not IsValid(owner) then return end

	-- liste identique a celle deja appliquee : rien a refaire
	local old = S.StickerCache[owner] and S.StickerCache[owner][class]
	if old and util.TableToJSON(old.list) == util.TableToJSON(list) then return end

	S.StickerVersion = S.StickerVersion + 1
	S.StickerCache[owner] = S.StickerCache[owner] or {}
	S.StickerCache[owner][class] = { list = list, version = S.StickerVersion }
end)

net.Receive(S.NET.Inv, function()
	local inv = {}

	for id, qty in pairs(S.LireTable()) do
		qty = math.floor(tonumber(qty) or 0)
		if S.StickerById[id] and qty > 0 then inv[id] = qty end
	end

	S.StickerInv = inv
	S.StickerInvRecu = true
	S.StickerAttente = nil
end)

net.Receive(S.NET.Msg, function()
	local ok = net.ReadBool()
	local text = net.ReadString()

	S.StickerAttente = nil
	S.StickerMsg = { ok = ok, text = text, t = RealTime() }

	chat.AddText(Color(255, 157, 43), "[Stickers] ", ok and Color(235, 238, 245) or Color(255, 93, 108), text)
end)

-- stickers poses d'un joueur pour une arme ; demandes au serveur la premiere fois
function S.GetStickers(owner, class)
	local byClass = S.StickerCache[owner]
	local e = byClass and byClass[class]

	if e == nil then
		S.StickerCache[owner] = byClass or {}
		S.StickerCache[owner][class] = false

		net.Start(S.NET.Demande)
		net.WriteEntity(owner)
		net.WriteString(class)
		net.SendToServer()

		return
	end

	return e or nil
end

-- actions : le serveur verifie tout (prix, solde, exemplaires, arme en main)
local function Action(name, data)
	S.StickerAttente = RealTime() + 6

	net.Start(S.NET.Action)
	net.WriteString(name)
	S.EcrireTable(data)
	net.SendToServer()
end

function S.AcheterSticker(id, devise)
	Action("achat", { s = id, devise = devise })
end

function S.PoserSticker(class, spec)
	Action("pose", { w = class, st = spec })
end

-- secondes restantes pour retirer gratuitement un sticker pose (0 = delai passe)
function S.StickerGraceRestant(st)
	if not st or not st.p then return 0 end

	local now = os.time() + (S.ServerTimeDelta or 0)
	return math.max(0, S.StickerGrace - (now - st.p))
end

function S.GratterSticker(class, index)
	Action("gratte", { w = class, i = index })
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_sunset_vitrines.lua",[=[
-- SUNSET CUSTOM 24/09/2026 : reglage de la « vitrine » de chaque arme (position,
-- taille, rotation dans le menu de personnalisation), fait en jeu par les
-- superadmins depuis le menu (bouton cle), sauvegarde cote serveur dans
-- data/tfa_sunset/vitrines.json et envoye a tous les joueurs.
-- Format d'une arme : { c = { x, y, z } centre local du modele, l = longueur
-- cadree a 58 % de l'ecran, a = { tangage, lacet, roulis } en degres }

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.Vitrines = S.Vitrines or {}

local function Num(v, a, b, d)
	v = tonumber(v)
	if not v or v ~= v then return d end

	return math.Clamp(v, a, b)
end

-- valide et borne une config recue (reseau ou fichier)
function S.NettoyerVitrine(cfg)
	if not istable(cfg) then return end

	local c = istable(cfg.c) and cfg.c or {}
	local a = istable(cfg.a) and cfg.a or {}

	return {
		c = { Num(c[1], -60, 150, 20), Num(c[2], -60, 60, 0), Num(c[3], -80, 60, -5) },
		l = Num(cfg.l, 3, 250, 30),
		a = { Num(a[1], -90, 90, 0), Num(a[2], -180, 180, 0), Num(a[3], -180, 180, 0) }
	}
end

local function Ecrire(tbl)
	local json = util.TableToJSON(tbl)
	local data = util.Compress(json)
	net.WriteUInt(#data, 32)
	net.WriteData(data, #data)
end

local function Lire()
	local len = net.ReadUInt(32)
	if len <= 0 or len > 1048576 then return end

	local json = util.Decompress(net.ReadData(len))

	return json and util.JSONToTable(json)
end

if SERVER then
	local FICHIER = "tfa_sunset/vitrines.json"

	-- Reglages faits en jeu le 24/09/2026 (65 armes), integres a l'addon pour
	-- survivre a un nettoyage de data/. Le fichier du serveur passe par-dessus :
	-- une arme reglee ensuite en jeu y est enregistree, une arme remise en
	-- « AUTO » y est notee false (le defaut ci-dessous est alors ignore).
	local DEFAUTS = {
		["rust_bow"] = { c = { 24.5, -12.02, -29.75 }, l = 84, a = { -27, -16, -72 } },
		["tfa_1887winchester"] = { c = { 16.5, -0.92, -6 }, l = 24.5, a = { 0, 0, 0 } },
		["tfa_acr"] = { c = { 9, -0.22, -7.25 }, l = 25, a = { 0, 0, 0 } },
		["tfa_ak47"] = { c = { 16.5, 3.36, -7.3 }, l = 26, a = { 0, 0, 0 } },
		["tfa_auga3"] = { c = { 10.5, 2.83, -6 }, l = 28.48, a = { 0, 0, 0 } },
		["tfa_bat"] = { c = { 12.77, -0.09, -4.57 }, l = 36.74, a = { 0, 85, 0 } },
		["tfa_cane"] = { c = { 21, -0.07, -4.46 }, l = 37.06, a = { -6, -13, -87 } },
		["tfa_cod_accuracy_international_l115a3"] = { c = { 20, -3.77, -4.5 }, l = 41, a = { 0, 0, 0 } },
		["tfa_colt1911"] = { c = { 11.5, -2.02, -5 }, l = 19.5, a = { 0, 0, 0 } },
		["tfa_custom_ranger"] = { c = { 16, -1.79, -5.25 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_deagle"] = { c = { 11, -1.55, -3.5 }, l = 16, a = { 0, 0, 0 } },
		["tfa_famas"] = { c = { 11, 0.08, -7.25 }, l = 29.5, a = { 0, 0, 0 } },
		["tfa_g36"] = { c = { 11, 3.02, -6.5 }, l = 26, a = { 0, 0, 0 } },
		["tfa_g3a3"] = { c = { 13, 4, -6 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_glock"] = { c = { 12, 0.09, -6 }, l = 16, a = { 0, 0, 0 } },
		["tfa_hk45"] = { c = { 14.5, -1.33, -4.5 }, l = 16.5, a = { 0, 0, 0 } },
		["tfa_honeybadger"] = { c = { 12.05, -3.3, -4.28 }, l = 29, a = { 0, 0, 0 } },
		["tfa_ins2_akvalentin"] = { c = { 13, -2.65, -5.75 }, l = 40, a = { 0, 0, 0 } },
		["tfa_ins2_arx160"] = { c = { 13.5, -4.22, -7.5 }, l = 29, a = { 0, 0, 0 } },
		["tfa_ins2_deagle"] = { c = { 18, -3.26, -3.75 }, l = 18.5, a = { 0, 0, 0 } },
		["tfa_ins2_famas"] = { c = { 16.5, -2.17, -6.61 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_l85a2"] = { c = { 14.5, -2.48, -5.75 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_mk18"] = { c = { 13, -2.31, -6.75 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_remington_m24_sws"] = { c = { 16, -3.47, -5 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_remington_m870"] = { c = { 10.5, -0.51, -4.5 }, l = 26, a = { 0, 0, 0 } },
		["tfa_ins2_spas12"] = { c = { 16.5, -5.62, -5.21 }, l = 32.5, a = { 0, 0, 0 } },
		["tfa_ins2_warface_amp_dsr1_nikke_d"] = { c = { 13.5, -1.8, -4.25 }, l = 31, a = { 0, 0, 0 } },
		["tfa_ins2_warface_cheytac_m200"] = { c = { 20.5, -1.21, -5.75 }, l = 31, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_ak74izh"] = { c = { 14.44, -2.05, -5.48 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_hkmp5kpdw"] = { c = { 11.5, -2.41, -5 }, l = 18.5, a = { 0, 0, 0 } },
		["tfa_ins2_wpn_steyrmp40"] = { c = { 11.5, -2.32, -4.88 }, l = 27, a = { 0, 0, 0 } },
		["tfa_ithacam37"] = { c = { 10.42, 2.22, -4.7 }, l = 24, a = { 0, 0, 0 } },
		["tfa_knif_pool_m"] = { c = { 25.5, 0.52, -1 }, l = 29, a = { 0, 0, 0 } },
		["tfa_l85"] = { c = { 9.5, -1.68, -4.25 }, l = 18, a = { 0, 0, 0 } },
		["tfa_luger"] = { c = { 10, 0.24, -5.75 }, l = 14.5, a = { 0, 0, 0 } },
		["tfa_m16a4_acog"] = { c = { 10, -5.94, -6.5 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_m249lmg"] = { c = { 13.5, -0.55, -7.5 }, l = 26.5, a = { 0, 0, 0 } },
		["tfa_m29satan"] = { c = { 13, -2.98, -3.5 }, l = 18, a = { 0, 0, 0 } },
		["tfa_m416"] = { c = { 8.5, 0.59, -5.75 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_m4a1"] = { c = { 10.46, -5.89, -5.05 }, l = 15.5, a = { 0, 0, 0 } },
		["tfa_m92beretta"] = { c = { 13.5, 0.58, -4.25 }, l = 16, a = { 0, 0, 0 } },
		["tfa_minigun"] = { c = { 18.51, -1.79, -9.5 }, l = 30.5, a = { 0, 0, 0 } },
		["tfa_mossberg590"] = { c = { 12.5, 3.89, -4.25 }, l = 20.5, a = { 0, 0, 0 } },
		["tfa_mp40"] = { c = { 12.5, 3.43, -6.5 }, l = 27, a = { 0, 0, 0 } },
		["tfa_mp5sd"] = { c = { 9.77, 1.44, -5.87 }, l = 22, a = { 0, 0, 0 } },
		["tfa_mp9"] = { c = { 11.5, 3.68, -5.75 }, l = 20.01, a = { 0, 0, 0 } },
		["tfa_mw_aac_deepspace"] = { c = { 11.41, -0.9, -6 }, l = 25, a = { 0, 0, 0 } },
		["tfa_paddle"] = { c = { 9, 0.49, 1 }, l = 62.5, a = { 8, 106, -3 } },
		["tfa_paddle2"] = { c = { 22, 0.51, 0.25 }, l = 47.5, a = { 6, -109, -8 } },
		["tfa_pkm"] = { c = { 12.5, -3.62, -3.5 }, l = 26.5, a = { 0, 0, 0 } },
		["tfa_pump"] = { c = { 31, 0.48, -2.54 }, l = 39, a = { 0, 0, 0 } },
		["tfa_rose"] = { c = { 26, 0.44, -3.75 }, l = 43.5, a = { 0, 0, 0 } },
		["tfa_scar"] = { c = { 9.78, -2.82, -4.5 }, l = 22.5, a = { 0, 0, 0 } },
		["tfa_smgp90"] = { c = { 10.5, -0.16, -6.5 }, l = 15.5, a = { 0, 0, 0 } },
		["tfa_spas12"] = { c = { 8, -0.66, -4.9 }, l = 20, a = { 0, 0, 0 } },
		["tfa_tar21"] = { c = { 7, 0.9, -4.25 }, l = 16.5, a = { 0, 0, 0 } },
		["tfa_thompson"] = { c = { 13, -1.99, -6.5 }, l = 20, a = { 0, 0, 0 } },
		["tfa_ump45"] = { c = { 9, 1.28, -8 }, l = 27, a = { 0, 0, 0 } },
		["tfa_usp"] = { c = { 10.5, -2.02, -3.34 }, l = 14.5, a = { 0, 0, 0 } },
		["tfa_uzi"] = { c = { 12.5, 1.33, -5.75 }, l = 21.5, a = { 0, 0, 0 } },
		["tfa_vector"] = { c = { 11, 0.42, -6.75 }, l = 23, a = { 0, 0, 0 } },
		["tfa_watergun"] = { c = { 13, -1.74, -5 }, l = 23, a = { 0, 0, 0 } },
		["tfa_whip"] = { c = { 24.5, 0.42, -2.84 }, l = 33, a = { 0, 0, 0 } },
		["tfa_whip2"] = { c = { 19, -0.02, -4.46 }, l = 37.02, a = { -2, 0, -53 } },
		["tfa_wine"] = { c = { 37, 0.47, 1 }, l = 20.5, a = { 0, 130, -180 } },
	}

	for class, cfg in pairs(DEFAUTS) do
		S.Vitrines[class] = S.NettoyerVitrine(cfg)
	end

	-- ce qui est dans le fichier : reglages (table) ou retours en auto (false)
	local Fichier = {}

	util.AddNetworkString("TFASunset_Vitrines")
	util.AddNetworkString("TFASunset_VitrineMaj")
	util.AddNetworkString("TFASunset_VitrineSauver")

	do
		local raw = file.Read(FICHIER, "DATA")
		local t = raw and util.JSONToTable(raw)

		if istable(t) then
			for class, cfg in pairs(t) do
				if cfg == false then
					Fichier[class] = false
					S.Vitrines[class] = nil
				else
					local ok = S.NettoyerVitrine(cfg)

					if ok then
						Fichier[class] = ok
						S.Vitrines[class] = ok
					end
				end
			end
		end
	end

	local function Sauver()
		file.CreateDir("tfa_sunset")
		file.Write(FICHIER, util.TableToJSON(Fichier, true))
	end

	local derniere = {}

	-- le client demande toutes les vitrines a son arrivee
	net.Receive("TFASunset_Vitrines", function(_, ply)
		if not IsValid(ply) then return end

		local id = ply:SteamID64() or ""
		if derniere[id] and derniere[id] > CurTime() then return end
		derniere[id] = CurTime() + 10

		net.Start("TFASunset_Vitrines")
		Ecrire(S.Vitrines)
		net.Send(ply)
	end)

	net.Receive("TFASunset_VitrineSauver", function(_, ply)
		if not IsValid(ply) or not ply:IsSuperAdmin() then return end

		local class = net.ReadString()
		local has = net.ReadBool()
		local cfg

		if has then
			cfg = S.NettoyerVitrine(Lire())
			if not cfg then return end
		end

		if #class == 0 or #class > 80 or not weapons.GetStored(class) then return end

		S.Vitrines[class] = cfg
		-- remise en auto d'une arme reglee par defaut : on le note, sinon le defaut reviendrait au redemarrage
		if cfg then
			Fichier[class] = cfg
		elseif DEFAUTS[class] then
			Fichier[class] = false
		else
			Fichier[class] = nil
		end
		Sauver()

		net.Start("TFASunset_VitrineMaj")
		net.WriteString(class)
		net.WriteBool(cfg ~= nil)
		if cfg then Ecrire(cfg) end
		net.Broadcast()

		print(string.format("[TFA Sunset] vitrine %s %s par %s (%s)", class, cfg and "reglee" or "remise en auto", ply:Nick(), ply:SteamID()))
	end)
else
	net.Receive("TFASunset_Vitrines", function()
		local t = Lire()
		if not istable(t) then return end

		S.Vitrines = {}

		for class, cfg in pairs(t) do
			S.Vitrines[class] = S.NettoyerVitrine(cfg)
		end
	end)

	net.Receive("TFASunset_VitrineMaj", function()
		local class = net.ReadString()
		local has = net.ReadBool()
		S.Vitrines[class] = has and S.NettoyerVitrine(Lire()) or nil
	end)

	local function Demander()
		net.Start("TFASunset_Vitrines")
		net.SendToServer()
	end

	hook.Add("InitPostEntity", "TFASunset_Vitrines", Demander)

	-- rechargement du fichier en cours de partie
	if IsValid(LocalPlayer()) then
		Demander()
	end

	function S.SauverVitrine(class, cfg)
		net.Start("TFASunset_VitrineSauver")
		net.WriteString(class)
		net.WriteBool(cfg ~= nil)
		if cfg then Ecrire(cfg) end
		net.SendToServer()
	end
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/modules/tfa_tttpatch.lua",[=[
if engine.ActiveGamemode() ~= "terrortown" then return end

local cv_enabled = CreateConVar("sv_tfa_ttt_patch_weapons", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY}, "Patch TFA Base weapons to automatically spawn")

-- luacheck: globals WEAPON_NONE WEAPON_MELEE WEAPON_PISTOL WEAPON_HEAVY WEAPON_NADE WEAPON_CARRY WEAPON_EQUIP1 WEAPON_EQUIP2 WEAPON_ROLE WEAPON_EQUIP WEAPON_UNARMED ROLE_INNOCENT ROLE_TRAITOR ROLE_DETECTIVE ROLE_NONE
WEAPON_NONE = WEAPON_NONE or 0
WEAPON_MELEE = WEAPON_MELEE or 1
WEAPON_PISTOL = WEAPON_PISTOL or 2
WEAPON_HEAVY = WEAPON_HEAVY or 3
WEAPON_NADE = WEAPON_NADE or 4
WEAPON_CARRY = WEAPON_CARRY or 5
WEAPON_EQUIP1 = WEAPON_EQUIP1 or 6
WEAPON_EQUIP2 = WEAPON_EQUIP2 or 7
WEAPON_ROLE = WEAPON_ROLE or 8
WEAPON_EQUIP = WEAPON_EQUIP or WEAPON_EQUIP1
WEAPON_UNARMED = WEAPON_UNARMED or -1
ROLE_INNOCENT = ROLE_INNOCENT or 0
ROLE_TRAITOR = ROLE_TRAITOR or 1
ROLE_DETECTIVE = ROLE_DETECTIVE or 2
ROLE_NONE = ROLE_NONE or ROLE_INNOCENT

local KindTable = {
	[0] = WEAPON_MELEE,
	[1] = WEAPON_PISTOL,
	[2] = WEAPON_HEAVY,
	[3] = WEAPON_HEAVY,
	[4] = WEAPON_HEAVY,
	[5] = WEAPON_EQUIP1,
	[6] = WEAPON_EQUIP2
}

local TypeStrings = {
	[WEAPON_NONE] = "Invalid",
	[WEAPON_MELEE] = "Melee",
	[WEAPON_PISTOL] = "Pistol",
	[WEAPON_HEAVY] = "Heavy",
	[WEAPON_NADE] = "Grenade",
	[WEAPON_CARRY] = "Carry",
	[WEAPON_EQUIP1] = "Equipment",
	[WEAPON_EQUIP2] = "Equipment",
	[WEAPON_ROLE] = "Role"
}

local function PatchWep(wep)
	if not weapons.IsBasedOn(wep, "tfa_gun_base") then return end
	if wep:find("base") then return end

	local tbl = weapons.GetStored(wep)
	if not tbl then return end

	tbl.AllowSprintAttack = true -- no sprinting ever, running convar is a dumb idea

	if (not tbl.Kind) or (not isnumber(tbl.Kind)) then
		tbl.Kind = KindTable[tbl.Slot or 2] or WEAPON_HEAVY

		if (tbl.ProjectileVelocity and tbl.ProjectileVelocity < 1000 and tbl.ProjectileVelocity > 0) or string.find(tbl.Base or "", "nade") then
			tbl.Kind = WEAPON_NADE
		end

		if tbl.IsMelee then
			tbl.Kind = WEAPON_MELEE
		end

		if not tbl.Spawnable then
			tbl.Kind = WEAPON_NONE
		end
	end

	--if not tbl.Icon then
	--	tbl.Icon = nil--"vgui/entities/" .. wep
	--end
	tbl.model = tbl.model or tbl.WorldModel

	if not tbl.CanBuy then
		--if tbl.Spawnable then
		--	tbl.CanBuy = { ROLE_TRAITOR, ROLE_DETECTIVE }
		--else
		tbl.CanBuy = {}
		--end
	end

	for _, v in pairs(tbl.CanBuy) do
		if v ~= ROLE_TRAITOR and v ~= ROLE_DETECTIVE then
			table.RemoveByValue(tbl.CanBuy, v)
		end
	end

	if (not tbl.Icon) or (string.len(tbl.Icon) <= 0) then
		tbl.Icon = nil
		if file.Exists("materials/entities/" .. wep .. ".png", "GAME") then
			tbl.Icon = "entities/" .. wep .. ".png"
		elseif file.Exists("materials/vgui/entities/" .. wep .. ".vmt", "GAME") then
			tbl.Icon = "vgui/entities/" .. wep
		end
	end

	if tbl.LimitedStock == nil then
		tbl.LimitedStock = false
	end

	if not tbl.EquipMenuData then
		tbl.EquipMenuData = {
			["type"] = TypeStrings[tbl.Kind],
			["desc"] = tbl.PrintName or wep
		}
	end

	if tbl.IsSilent == nil then
		tbl.IsSilent = false
	end

	if tbl.NoSights == nil then
		if tbl.data then
			tbl.NoSights = tbl.Secondary.IronSightsEnabled == false or tbl.data and tbl.data.ironsights ~= 0 or false
		end

		if tbl.NoSights == nil then
			tbl.NoSights = false
		end
	end

	if tbl.AutoSpawnable == nil then
		tbl.AutoSpawnable = tbl.Spawnable
	end
end

local function Patch()
	if not cv_enabled:GetBool() then return end

	for _, v in pairs(weapons.GetList()) do
		local wep = v.ClassName

		if wep then
			PatchWep(wep)
		end
	end
end

if SERVER then
	hook.Add("Initialize", "TFAPatchTTT", Patch)
end
if CLIENT then
	hook.Add("HUDPaint", "TFAPatchTTT", function()
		if LocalPlayer():IsValid() then
			Patch()
			hook.Remove("HUDPaint","TFAPatchTTT")
		end
	end)
end
]=])
A("addons/sunseteasy_arme_tfa/lua/","tfa/muzzleflash_base.lua",[=[
EFFECT.Life = 0.1
EFFECT.XFlashSize = 1
EFFECT.FlashSize = 1
EFFECT.SmokeSize = 1
EFFECT.SparkSize = 1
EFFECT.HeatSize = 1
EFFECT.Color = Color(255, 192, 64)
EFFECT.ColorSprites = false
EFFECT.UseDynamicLight = false -- PERF: lumiere dynamique muzzle coupee (tueur de FPS client en gros combat)

-- SUNSET PERF 22/12/2026 : le dessin est dans tfa/modules/cl_tfa_particles_lua.lua (TFA.Particles.Flammes). Les armes TFA l'appellent
-- directement (SWEP:MuzzleFlashCustom) ; ce fichier sert a ceux qui passent encore par util.Effect, avec le meme resultat.
EFFECT.SunsetFlamme = true

function EFFECT:SunsetInit(data)
	local arme = data:GetEntity()
	if not IsValid(arme) then return end

	self.WeaponEnt = arme
	self.Attachment = data:GetAttachment()
	if self.SunsetPreparer then self:SunsetPreparer(arme) end
	self.vOffset, self.Forward = TFA.Particles.Flammes(self, arme, self.Attachment, data:GetOrigin(), data:GetNormal())
	self.Position = self.vOffset

	if self.vOffset then
		if self.SunsetApres then self:SunsetApres(self.vOffset, self.Forward) end

		if self.UseDynamicLight then
			local porteur = arme:GetOwner()
			if not IsValid(porteur) then porteur = LocalPlayer() end

			local lum = DynamicLight(porteur:EntIndex())

			if lum then
				lum.pos = self.vOffset
				lum.r, lum.g, lum.b = self.Color.r, self.Color.g, self.Color.b
				lum.brightness = 4.5
				lum.decay = 200 / self.Life
				lum.size = self.FlashSize * 96
				lum.dietime = CurTime() + self.Life
			end
		end
	end
end

EFFECT.Init = EFFECT.SunsetInit

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/custom_ranger_bird.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Birdshot Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Shoot 3x as many projectiles",
	TFA.AttachmentColors["-"], "-95% projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_bird.png"
ATTACHMENT.ShortName = "BIRD"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["NumShots"] = function(wep,stat) return stat * 3, true end,
		["Damage"] = function(wep,stat) return stat * 0.05 end,
		["Force"] = function(wep,stat) return 0 end,
	}
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/custom_ranger_fire.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dragon's Breath Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Fire damage",
	TFA.AttachmentColors["-"], "-60% projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_fire.png"
ATTACHMENT.ShortName = "FIRE"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["DamageType"] = function(wep,stat) return bit.bor( stat or 0, DMG_BURN ) end,
		["Damage"] = function(wep,stat) return stat * 0.4 end,
	},
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/custom_ranger_frag.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Explosive Slug Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["-"], "Shoot a single projectile",
	TFA.AttachmentColors["+"], "Explosive damage",
	TFA.AttachmentColors["+"], "2x projectile damage",
	TFA.AttachmentColors["-"], "Reduced effective range",
}
ATTACHMENT.Icon = "entities/custom_ranger_frag.png"
ATTACHMENT.ShortName = "FRAG"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["DamageType"] = function(wep,stat) return bit.bor( stat or 0, DMG_BLAST ) end,
		["Damage"] = function(wep,stat) return stat * 2 end,
		["NumShots"] = function( wep, stat ) return 1, true end,
		["Force"] = function(wep,stat) return 50 end,
		["Spread"] = function(wep,stat) return stat * 0.7 end,
		["IronAccuracy"] = function(wep,stat) return stat * 0.4 end,
		["Range"] = function( wep, stat ) return stat * 0.5 end
	},
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/custom_ranger_slug.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Slug Shells"
ATTACHMENT.Description = {
	TFA.AttachmentColors["-"], "Shoot a single projectile",
	TFA.AttachmentColors["+"], "Increased range and accuracy",
	TFA.AttachmentColors["+"], "4x projectile damage",
}
ATTACHMENT.Icon = "entities/custom_ranger_slug.png"
ATTACHMENT.ShortName = "SLUG"

ATTACHMENT.WeaponTable = {
	["Primary"] = {
		["NumShots"] = function( wep, stat ) return 1, true end,
		["Damage"] = function(wep,stat) return stat * 4 end,
		["Spread"] = function(wep,stat) return stat * 0.5 end,
		["IronAccuracy"] = function(wep,stat) return stat * 0.3 end,
		["Range"] = function( wep, stat ) return stat * 1.5 end
	}
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/darky_rust_bone_arrows.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Bone Arrow"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "An Arrow equipped with a large bone arrowhead making it very easy to hit targets at the expense of damage",
	TFA.AttachmentColors["+"], "Bigger hitbox",
	TFA.AttachmentColors["-"], "10% less velocity",
	TFA.AttachmentColors["-"], "20% less damage",
}
ATTACHMENT.Icon = "entities/arrow.bone.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "BONE"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["bone_arrow"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["bone_arrow"] = {
			["active"] = true
		}
	},
	["Primary"] = {
		["Damage"] = function(wep,stat) return stat * 0.8 end,
		["ProjectileModel"] = function(wep,stat) return "models/weapons/darky_m/rust/bone_arrow.mdl" end,
		["ProjectileVelocity"] = function(wep,stat) return stat * 0.9 end,
	},
	["Bodygroups_V"] = {
		[2] = 1,
	},	
	
}


function ATTACHMENT:Attach(wep)
	wep:Unload()
	wep.Pull = false
	wep.Keydown = false
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
	wep.Pull = false
	wep.Keydown = false
end



if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/darky_rust_speed_arrows.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "High Velocity Arrow"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "Lighter, faster arrow that deals less damage.",
	TFA.AttachmentColors["+"], "60% more velocity",
	TFA.AttachmentColors["-"], "20% less damage",
}
ATTACHMENT.Icon = "entities/arrow.hv.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "HV"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["hv_arrow"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["hv_arrow"] = {
			["active"] = true
		}
	},
	["Primary"] = {
		["Damage"] = function(wep,stat) return stat * 0.8 end,
		["ProjectileModel"] = function(wep,stat) return "models/weapons/darky_m/rust/metal_arrow.mdl" end,
		["ProjectileVelocity"] = function(wep,stat) return stat * 1.6 end,
	},
	["Bodygroups_V"] = {
		[2] = 2,
	},	
	
}


function ATTACHMENT:Attach(wep)
	wep:Unload()
	wep.Pull = false
	wep.Keydown = false
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
	wep.Pull = false
	wep.Keydown = false
end



if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/eft_fl_wf501b.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "WF501B"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/eft_wf501.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "FL"

ATTACHMENT.WeaponTable = {
["VElements"] = {
		["flashlight"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["flashlight"] = {
			["active"] = true
		}
	},
	["FlashlightAttachment"] = 1,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ghost_l115a3_ballistics_cpu_scope.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Base      = "ins2_scope_base"

ATTACHMENT.Name      = "Ballistics CPU Scope"
ATTACHMENT.ShortName = "CPU Scope"

ATTACHMENT.Icon      = "entities/ghost_l115a3_ballistics_cpu_scope.png" -- Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"

ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x12", TFA.AttachmentColors["="], "Ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["VElements"] = {
		["scope_ballistics_cpu"] = {
			["active"] = true, -- SUNSET PERF 22/12/2026 : anime par le crochet de cl_ins2_sightanims.lua, comme les autres viseurs
			["ins2_sightanim_idle"] = "scope_idle",
			["ins2_sightanim_iron"] = "scope_zoom",
		}
	},
	
	["WElements"] = {
		["scope_ballistics_cpu"] = {
			["active"] = true
		}
	},
	
	["Secondary"] = {
		["ScopeZoom"] = function(wep, val) return 12 end
	},
	
	["INS2_SightVElement"] = "scope_ballistics_cpu",
	["INS2_SightSuffix"] = "CPU"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ghost_l115a3_extented_magazine.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name      = "Extended Magazines"
ATTACHMENT.ShortName = "Ext Mag"

ATTACHMENT.Icon      = "entities/ghost_l115a3_extented_magazine.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "Extended Magazine To 10 Bullets", "Looks Cool",    
TFA.AttachmentColors["-"], "More Weight",   
}

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[6] = 1
	},
	
	["Bodygroups_W"] = {
		[2] = 1
	},
	
	["Primary"] = {
		["ClipSize"] = function(wep,stat) return stat + 5 end,
	    ["MoveSpeed"] = function(wep,stat) return stat * 0.98 end,
	    ["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.98 end,
	},
	
	["Animations"] = {
		["reload"] = {
		    ["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		    ["value"] = "ext_reload"
	    },
		
		["reload_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "ext_reload_empty"
		}
	},
}
	
function ATTACHMENT:Attach(wep)
	if not wep.IsFirstDeploy then
		wep:Unload()
	end
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ghost_l115a3_short_barrel.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name      = "Short Barrel"
ATTACHMENT.ShortName = "Short"

ATTACHMENT.Icon      = "entities/ghost_l115a3_short_barrel.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "+10% Fire Rate", "+5% Move Speed", "+5% Aim Move Speed", "Decreases Aim Time", "Increases Spread Recovery",  
TFA.AttachmentColors["-"], "-10% Damage", "-10% Range", "+10% Spread", "+5% Aim Spread", "Increases Recoil" 
}

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[5] = 1
	},
	
	["Bodygroups_W"] = {
		[1] = 1
	},
	
	["ViewModelBoneMods"] = {
		["A_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(-10, -0.0245, 0), angle = Angle(0, 180, 0) },
		["A_Suppressor"] = { scale = Vector(1.07, 1.07, 1.07), pos = Vector(-10, -0.0245, 0), angle = Angle(180, 0, 180) },
    },
	
    ["WorldModelBoneMods"] = {
		["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 10, 0), angle = Angle(0, 0, 0) },
	},
	
	["Primary"] = {
		["IronAccuracy"] = function(wep,stat) return stat * 1.05 end,
		["Spread"] = function(wep,stat) return stat * 1.1 end,
		["SpreadRecovery"] = function(wep,stat) return stat * 1.15 end,
		["RPM"] = function(wep,stat) return stat + 5 end,
		
		["Damage"] = function(wep,stat) return stat * 0.9 end,
		["Range"] = function(wep,stat) return stat * 0.9 end,
		["KickUp"] = function(wep,stat) return stat * 1.1 end,
		["KickDown"] = function(wep,stat) return stat * 1.05 end,
		["KickHorizontal"] = function(wep,stat) return stat * 1.05 end,
	},
	
	["MoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightTime"] = function(wep, val) return val * 0.9 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_br_deagle_comp.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Muzzle Brake"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_br_comp.png"
ATTACHMENT.ShortName = "COMP"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		["Barrel_Ext"] = 1
	},
	["Bodygroups_W"] = {
		["Barrel_Ext"] = 1
	},
	["Primary"] = {

	},
	["MuzzleFlashEffect"] = "tfa_muzzleflash_revolver",
	["MuzzleAttachmentMod"] = function(wep, stat) return wep.MuzzleAttachmentComp or stat end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_br_deagle_ext.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Long Barrel"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_br_ext.png"
ATTACHMENT.ShortName = "LONG"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		["Barrel"] = 1
	},
	["Bodygroups_W"] = {
		["Barrel"] = 1
	},
	["Primary"] = {


	},
	["MuzzleAttachmentMod"] = function(wep, stat) return wep.MuzzleAttachmentExt or stat end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_deagle_black.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Black Finish"
ATTACHMENT.Description = {
	Color(80, 160, 153), "- We're 100% BLACK.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_black.png"
ATTACHMENT.ShortName = "BLACK"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/black/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/black/grip",
	},
	["MaterialTable_W"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/black/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/black/grip",
	},
	["WepSelectIcon_Override"] = "vgui/hud/tfa_ins2_deagle_black"
}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_deagle_gold.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Gold Finish"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "Reflective golden metallic finish", "Engravings (with no tactical advantages whatsoever)",
	TFA.AttachmentColors["="], "Better than silver"
}
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_gold.png"
ATTACHMENT.ShortName = "GOLD"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/gold/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/gold/grip",
	},
	["MaterialTable_W"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/gold/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/gold/grip",
	},
	["WepSelectIcon_Override"] = "vgui/hud/tfa_ins2_deagle_gold"
}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_deagle_olive.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "OD Green Finish"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "- We're 100% GREEN.",
	Color(255, 255, 255), "- Me too.",
	TFA.AttachmentColors["-"], "Does not affect the camo index",
}
ATTACHMENT.Icon = "entities/tfa_ins2_deagle_od.png"
ATTACHMENT.ShortName = "GREEN"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/od/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/od/grip",
	},
	["MaterialTable_W"] = {
		[1] = "models/weapons/tfa_ins2/deserteagle/skins/od/deagle",
		[2] = "models/weapons/tfa_ins2/deserteagle/skins/od/grip",
	},
	["WepSelectIcon_Override"] = "vgui/hud/tfa_ins2_deagle_od"
}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_dsr1_bipods_1.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Bipods"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_ub_bipods.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "BIPODS1"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["bipods1"] = {
			["active"] = true
		},
	},
	["WElements"] = {
		["bipods1"] = {
			["active"] = true
		},
	},
	["Primary"] = {
		--["IronRecoilMultiplier"] = function(wep,stat) return stat * 0.1 end,
	},
	--["IronRecoilMultiplier"] = function(wep,stat) return stat * 0.4 end,
	--["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.2 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_dsr1_bipods_2.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Bipods(disploy)"
--ATTACHMENT.ID = "base" -- normally this is just your filename
--ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Just an accessory, doing nothing." }
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_ub_bipods.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "BIPODS2"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["bipods2"] = {
			["active"] = true
		},
	},
	["WElements"] = {
		["bipods2"] = {
			["active"] = true
		},
	},
	["Primary"] = {
		--["IronRecoilMultiplier"] = function(wep,stat) return stat * 0.1 end,
	},
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_dsr1_flashhider_2.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Flash Hider"
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Cache la flamme du tir", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/r6s_flashhider.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "DFLHIDER"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["dflashhider"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["dflashhider"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["MuzzleAttachmentMod"] = 1,--Muzzle flash attachment
	["MuzzleFlashEffect"] = "tfa_muzzleflash_silenced",
		["Primary"] = {
    },
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_dsr1_muzzle_2.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Dsr1 Muzzle Brake"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/r6s_muzzlebreak.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "DMUBREAK"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["dmuzzlebrake"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["dmuzzlebrake"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["Primary"] = {
    },
}
	
if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_fg_grip.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = CLIENT and "#insurgency_weapon_upgrade_foregrip" or "Foregrip"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_grp.png"
ATTACHMENT.ShortName = "GRIP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["Animations"] = {
		["draw"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw"
		},
		["draw_first"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_ready"
		},
		["draw_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw_empty"
		},
		["shoot1"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire"
		},
		["shoot1_last"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire_last"
		},
		["shoot1_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_dryfire"
		},
		["reload"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_reload"
		},
		["reload_empty"] = function(wep, val)
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = "foregrip_reload_empty"

			if wep:CheckVMSequence("foregrip_reloadempty") then
				val.value = "foregrip_reloadempty"
			end

			return val, true
		end,
		["reload_shotgun_start"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_start"
		},
		["reload_shotgun_finish"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_end"
		},
		["idle"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_idle"
		},
		["idle_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_empty_idle"
		},
		["holster"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster"
		},
		["holster_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster_empty"
		},
		["rof"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fireselect"
		},
		["rof_is"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_iron_fireselect"
		}
	},
	["Primary"] = {
	},
	["HoldType"] = function(wep,stat)
		return "smg", true
	end,
	["SprintAnimation"] = {
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if val.value then
				val["value"] = "foregrip_sprint"
			end
			if val.value_empty then
				val["value_empty"] = "foregrip_sprint_empty"
			end
			return val, true, false
		end
	},
	["IronAnimation"] = {
		["shoot"] = function(wep,val)
			if not wep.IronAnimation.shoot then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
			if val.value then
				val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_1
			end
			if val.value_last then
				val["value_last"] = ACT_VM_PRIMARYATTACK_DEPLOYED_2
			end
			if val.value_empty then
				val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_3
			end
			return val, true, false
		end
	},
	["PumpAction"] = function(wep,val)
		val = table.Copy(val) or {}
		val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
		if val.value then
			val["value"] = ACT_VM_PULLBACK_LOW
		end
		if val.value_is then
			val["value_is"] = ACT_VM_PULLBACK_HIGH
		end
		return val, true, false
	end
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_gl_base.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "INS2 GL Base"
ATTACHMENT.Description = {
	TFA.AttachmentColors["+"], "E+Click to select grenade launcher",
	"20% less vertical recoil",
	TFA.AttachmentColors["-"], "10% lower base accuracy",
	"5% lower scoped accuracy",
	"Marginally slower movespeed"
}
ATTACHMENT.Icon = "entities/ins2_att_m203.png"
ATTACHMENT.ShortName = "GL"

ATTACHMENT.Ent = "tfa_exp_contact"
ATTACHMENT.Damage = 250
ATTACHMENT.DefaultModel = "models/weapons/tfa_ins2/upgrades/a_projectile_m203.mdl"
ATTACHMENT.Velocity = 76.5 * 39.370 * 4 / 3 --76.5 M/s * Meters to Inches * Inches to Hammer Units
ATTACHMENT.Ammo = "smg1_grenade"
ATTACHMENT.Automatic = false
ATTACHMENT.ClipSize = 1
ATTACHMENT.DefaultClip = 3
ATTACHMENT.Delay = 0.3
ATTACHMENT.Sound = Sound("weapons/ar2/ar2_altfire.wav")

ATTACHMENT.RecoilV = -5
ATTACHMENT.RecoilH = -2.5

ATTACHMENT.WeaponTable = {
	VElements = {
		gl = {
			active = true
		}
	},
	WElements = {
		gl = {
			active = true
		}
	},
	Animations = {
		draw = function(wep, val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ
			if wep:GLDeployed() then
				val["value"] = "glsetup_draw"
			else
				val["value"] = "gl_draw"
			end
			return val, true, true
		end,
		draw_first = function(wep, val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ
			if wep:GLDeployed() then
				val["value"] = "glsetup_ready"
			else
				val["value"] = "gl_ready"
			end
			return val, true, true
		end,
		draw_empty = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_draw"
			else
				val["value"] = "gl_draw_empty"
			end
			return val, true, true
		end,
		shoot1 = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_fire"
			else
				val["value"] = "gl_fire"
			end
			return val, true, true
		end,
		shoot1_last = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_fire"
			else
				val["value"] = "gl_fire_empty"
			end
			return val, true, true
		end,
		shoot1_empty = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_dryfire"
			else
				val["value"] = "gl_dryfire"
			end
			return val, true, true
		end,
		reload = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_reload"
			else
				val["value"] = "gl_reload"
			end
			return val, true, true
		end,
		reload_empty = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_reload"
			else
				val["value"] = "gl_reload_empty"

				if wep:CheckVMSequence("gl_reloadempty") then
					val["value"] = "gl_reloadempty"
				end
			end
			val["enabled"] = true
			return val, true, true
		end,
		idle = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_idle"
			else
				val["value"] = "gl_idle"
			end
			return val, true, true
		end,
		idle_empty = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_idle"
			else
				val["value"] = "gl_idle_empty"
			end
			return val, true, true
		end,
		rof = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "gl_fireselect"
				val["enabled"] = false
			else
				val["value"] = "gl_fireselect"
			end
			return val, true, true
		end,
		rof_is = function(wep,val)
			val = table.Copy(val)
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "gl_iron_fireselect"
				val["enabled"] = false
			else
				val["value"] = "gl_iron_fireselect"
			end
			return val, true, true
		end
	},
	Primary = {
		GLSound = function(wep,stat)
			return stat or wep:GetStat("Secondary.Sound") or wep:GetStat("Primary.Sound")
		end,
		KickUp = function(wep,stat) return stat * 0.8 end,
		KickDown = function(wep,stat) return stat * 0.8 end,
		Spread = function(wep,stat) return stat * 1.1 end,
		IronAccuracy = function(wep,stat) return stat * 1.05 end
	},
	Secondary = {
		ClipSize = ATTACHMENT.ClipSize,
		Ammo = ATTACHMENT.Ammo
	},
	SprintAnimation = {
		loop = function(wep,val)
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if wep:GLDeployed() then
				val["value"] = "glsetup_sprint"
			else
				val["value"] = "gl_sprint"
			end
			if val.value_empty then
				if wep:GLDeployed() then
					val["value_empty"] = "glsetup_sprint_empty"
				else
					val["value_empty"] = "gl_sprint_empty"
				end
			end
			return val, true, true
		end
	},
	IronAnimation = {
		shoot = function(wep,val)
			val = table.Copy(val) or {}
			if wep:GLDeployed() then
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				val["value"] = "glsetup_iron_fire"
				val["value_empty"] = "glsetup_dryfire"
			else
				if not wep.IronAnimation.shoot then return nil, false, true end
				val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
				if val.value then
					val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_4
				end
				if val.value_last then
					val["value_last"] = ACT_VM_PRIMARYATTACK_DEPLOYED_5
				end
				if val.value_empty then
					val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_6
				end
			end
			return val, true, true
		end
	},
	IronSightsPos = function(wep,val)
		if wep:GLDeployed() then
			return wep.IronSightsPos_GL, true, true
		else
			return val, false, true
		end
	end,
	IronSightsAng = function(wep,val)
		if wep:GLDeployed() then
			return wep.IronSightsAng_GL, true, true
		else
			return val, false, true
		end
	end,
	MoveSpeed = function(wep,stat) return stat * 0.975 end,
	IronSightsMoveSpeed = function(wep,stat) return stat * 0.975 end,
}

local function SetVel( ent, vel )
	ent:SetVelocity( vel )
	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity( vel )
	end
end

function ATTACHMENT:Attach( wep )
	wep.SetNW2Bool = wep.SetNW2Bool or wep.SetNWBool
	wep.GetNW2Bool = wep.GetNW2Bool or wep.GetNWBool

	if SERVER and not wep.HasBeenGivenGLAmmo and (IsValid(wep:GetOwner()) and wep:GetOwner().GiveAmmo) then
		wep:SetClip2( math.Clamp( self.DefaultClip,0,1 ) )
		wep:GetOwner():GiveAmmo( math.max( self.DefaultClip - 1, 0 ), self.Ammo )
		wep.HasBeenGivenGLAmmo = 1
	end

	wep:SetNW2Bool("GLDeployed",false)

	function wep:GLDeployed()
		return wep:GetNW2Bool("GLDeployed")
	end

	wep.PrimaryAttackOld_GL = wep.PrimaryAttackOld_GL or wep.PrimaryAttack
	wep.PrimaryAttack = function( myself, ... )
		if IsValid(myself:GetOwner()) and not myself:GetOwner():IsPlayer() then
			return wep.PrimaryAttackOld_GL( myself, ... )
		end

		if myself.Owner:KeyPressed( IN_ATTACK ) and myself.Owner:KeyDown( IN_USE ) and TFA.Enum.ReadyStatus[ myself:GetStatus() ] and not myself:GetSprinting() then
			myself:SetNW2Bool("GLDeployed", not myself:GetNW2Bool("GLDeployed") )
			if CurTime() > myself:GetNextPrimaryFire() then
				if myself:GetNW2Bool("GLDeployed") then
					local _,tanim = myself:SendViewModelSeq( "glsetup_in" )
					myself:SetNextPrimaryFire( CurTime() + wep:GetActivityLength( tanim ) )
				else
					local _,tanim = myself:SendViewModelSeq( "glsetup_out" )
					myself:SetNextPrimaryFire( CurTime() + wep:GetActivityLength( tanim ) )
				end
			end
		elseif myself.Owner:KeyDown( IN_USE ) then
			return
		elseif myself:GLDeployed() then
			if ( myself.Owner:KeyPressed( IN_ATTACK ) or self.Automatic ) then
				return myself:SecondaryAttack( true )
			end
		else
			return wep.PrimaryAttackOld_GL( myself, ... )
		end
	end

	wep.Reload_GLOld = wep.Reload_GLOld or wep.Reload
	wep.Reload = function( myself, ... )
		if myself:GLDeployed() then
			return wep.Reload2( myself, ... )
		else
			return wep.Reload_GLOld( myself, ... )
		end
	end

	wep.CompleteReload_GLOld = wep.CompleteReload_GLOld or wep.CompleteReload

	wep.CompleteReload = function( myself, ... )
		if myself:GLDeployed() then
			local maxclip = self.ClipSize
			local curclip = myself:Clip2()
			local amounttoreplace = math.min(maxclip - curclip, myself:Ammo2())
			myself:TakeSecondaryAmmo(amounttoreplace * -1)
			myself:TakeSecondaryAmmo(amounttoreplace, true)
		else
			return wep.CompleteReload_GLOld( myself, ... )
		end
	end

	wep.SecondaryAttack_GLOld = wep.SecondaryAttack_GLOld or wep.SecondaryAttack

	wep.SecondaryAttack = function( myself, gogogo, ... )
		if myself:GLDeployed() then
			if not gogogo then return end
			if CurTime() >  myself:GetNextPrimaryFire() and TFA.Enum.ReadyStatus[ myself:GetStatus() ] and not myself:GetSprinting() then
				myself.LuaShellEject_Old = myself.LuaShellEject
				myself.LuaShellEject = false
				local c1 = myself:Clip1()
				myself:SetClip1( myself:Clip2() )
				myself:ChooseShootAnim( )
				myself:SetClip1( c1 )
				if myself:Clip2() > 0 then
					if SERVER then
						local ent = ents.Create( self.Ent )
						ent:SetOwner( myself.Owner )
						ent:SetPos( myself.Owner:GetShootPos() )
						ent:SetAngles( myself.Owner:EyeAngles() )
						ent:SetModel( myself:GetStat("Primary.ProjectileModel") or self.DefaultModel )
						ent:Spawn()
						ent:Activate()
						ent.Damage = self.Damage
						SetVel( ent, myself.Owner:GetAimVector() * self.Velocity )
					end
					myself:SetNextPrimaryFire( CurTime()  + self.Delay )
					myself:SetClip2( math.max( myself:Clip2() - 1, 0 ) )
					if IsFirstTimePredicted() then
						myself:EmitSound( myself:GetStat("Primary.GLSound") )
					end
					myself.Owner:ViewPunch( Angle( self.RecoilV, self.RecoilH, self.RecoilH / 2 ) )
				end
				myself.LuaShellEject = myself.LuaShellEject_Old
			end
		else
			return wep.SecondaryAttack_GLOld( myself, gogogo, ... )
		end
	end

	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )

	wep:SetNW2Bool("GLDeployed",false)
	wep.PrimaryAttack = wep.PrimaryAttackOld_GL or wep.PrimaryAttack
	wep.Reload = wep.Reload_GLOld or wep.Reload
	wep.CompleteReload = wep.CompleteReload_GLOld or wep.CompleteReload
	wep.SecondaryAttack = wep.SecondaryAttack_GLOld or wep.SecondaryAttack

	wep.PrimaryAttackOld_GL = nil
	wep.Reload_GLOld = nil
	wep.CompleteReload_GLOld = nil
	wep.SecondaryAttack_GLOld = nil

	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_scope_base.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "INS2 RT Scope Base"
ATTACHMENT.Description = {TFA.AttachmentColors["-"], "Why the hell would you equip this?"}
ATTACHMENT.Icon = ""
ATTACHMENT.ShortName = "BASE"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		rail_sights = { active = true },
		sights_folded = { active = false },
	},
	["WElements"] = {
		rail_sights = { active = true },
		sights_folded = { active = false },
	},
	["IronSightsPos"] = function(wep, val) return wep:GetStat("IronSightsPos_" .. wep:GetStat("INS2_SightSuffix")) or val end,
	["IronSightsAng"] = function(wep, val) return wep:GetStat("IronSightsAng_" .. wep:GetStat("INS2_SightSuffix")) or val end,
	["IronSightsSensitivity"] = function(wep, val)
		local res = val * wep:Get3DSensitivity()

		return res, false, true
	end,
	["Secondary"] = {
		["IronFOV"] = function(wep, val) return wep:GetStat("Secondary.IronFOV_" .. wep:GetStat("INS2_SightSuffix")) or val end
	},
	["RTScopeFOV"] = function(wep, val) return (wep:GetStat("RTScopeFOV_" .. wep:GetStat("INS2_SightSuffix")) or wep:GetStat("Secondary.IronFOV")) / wep:GetStat("Secondary.ScopeZoom") / 2 end,
	["RTOpaque"] = -1,
	["RTMaterialOverride"] = -1,
	["RTDrawEnabled"] = true
}

local shadowborder = 256
local cd = {}
local myshad
local debugcv = GetConVar("cl_tfa_debug_rt")
local shadowcv = GetConVar("cl_tfa_3dscope_overlay")
local tmpts = {}

function ATTACHMENT:GetScopeOrigin(myself)
	local vm = myself.OwnerViewModel
	if not IsValid(vm) then return end
	vm:SetupBones()
	local vel = myself:GetStat("VElements")
	if not vel then return end
	local siVel = myself:GetStat("INS2_SightVElement")
	if not siVel then return end
	local mdl = myself:GetStat("VElements." .. siVel .. ".curmodel")
	if not IsValid(mdl) then return end
	mdl:SetupBones()
	local att = mdl:GetAttachment(mdl:LookupAttachment("scope_origin"))
	if not att then return end
	if not att.Ang then return end
	att.Ang:RotateAroundAxis(att.Ang:Forward(), -90)
	local traceres = util.QuickTrace(att.Pos, att.Ang:Forward() * 5, {vm, mdl, myself, myself:GetOwner()})

	if traceres and traceres.Hit then
		local offset = 5 - att.Pos:Distance(traceres.HitPos)
		att.TracePos = att.Pos - att.Ang:Forward() * offset
		att.znear = 0.1
	end

	return att
end

local shadowAngCache, lastFN
local ShadowScreenScale = 1

hook.Add("PostDrawViewModel", "TFA_INS2_SCOPEBASE_CACHE_EP", function(vm, ply, wep)
	if not IsValid(vm) or not IsValid(wep) then return end
	if lastFN == FrameNumber() then return end
	local wep2 = wep:GetTable()
	if not wep2.GetStat then return end
	local siVel = wep2.GetStat(wep, "INS2_SightVElement")
	if not siVel then return end
	local mdl = wep:GetStat("VElements." .. siVel .. ".curmodel")
	if not IsValid(mdl) then return end
	local attID = mdl:LookupAttachment("scope_origin")
	if attID == 0 then return end
	if TFA.DrawingRenderTarget then return end
	local att = mdl:GetAttachment(attID)
	if not att or not att.Pos then return end
	local attPos = att.Pos
	local _, ang = WorldToLocal(vector_origin, (attPos - EyePos()):Angle(), vector_origin, EyeAngles())
	shadowAngCache = ang * ShadowScreenScale
	lastFN = FrameNumber()
end)

function ATTACHMENT:GetScopeTarget(myself)
	local suffix = myself:GetStat("INS2_SightSuffix")
	if not suffix then return end
	local vm = myself.OwnerViewModel
	if not IsValid(vm) then return end
	vm:SetupBones()
	local vel = myself:GetStat("VElements")
	if not vel then return end
	local siVel = myself:GetStat("INS2_SightVElement")
	if not siVel then return end
	local mdl = myself:GetStat("VElements." .. siVel .. ".curmodel")
	if not IsValid(mdl) then return end
	mdl:SetupBones()
	local att = mdl:GetAttachment(mdl:LookupAttachment("scope_align"))
	if not att then return end
	if not att.Pos then return end
	local origin = mdl:GetAttachment(mdl:LookupAttachment("scope_origin"))
	if not origin then return end
	if not origin.Pos then return end
	local ply = myself:GetOwner()
	if not IsValid(ply) then return end
	local fov = math.sqrt(myself:GetStat("RTScopeFOV") or 10)
	local ang = mdl:WorldToLocalAngles((att.Pos - origin.Pos):Angle())
	local ang2 = shadowAngCache or mdl:WorldToLocalAngles((origin.Pos - ply:EyePos()):Angle())
	local t = TFA.INS2.SightShadowOffsets[mdl:GetModel()]

	if t then
		ang2.p = ang2.p + t[1] * ShadowScreenScale
		ang2.y = ang2.y + t[2] * ShadowScreenScale
	end

	tmpts.x = (-ang.y + ang2.y) / fov + 0.5
	tmpts.y = (ang.p + -ang2.p) / fov + 0.5
	local trans = myself:GetStat("RTOverlayTransforms_" .. suffix)

	if trans then
		tmpts.x = tmpts.x + trans[1]
		tmpts.y = tmpts.y - trans[2]
	end

	return tmpts
end

function ATTACHMENT:GetScopeTargetLegacy(myself)
	local suffix = myself:GetStat("INS2_SightSuffix")
	if not suffix then return end
	local attn = myself:GetStat("RTAttachment_" .. suffix)
	if not attn then return end
	local vm = myself.OwnerViewModel
	if not IsValid(vm) then return end
	local ply = myself:GetOwner()
	if not IsValid(ply) then return end
	local att = vm:GetAttachment(math.max(isnumber(attn) and attn or vm:LookupAttachment(attn), 1))
	if not att or not att.Pos then return end
	local fov = math.sqrt(myself:GetStat("RTScopeFOV") or 10)
	local ang = vm:WorldToLocalAngles((att.Pos - ply:EyePos()):Angle())
	local trans = myself:GetStat("ScopeOverlayTransforms_" .. suffix)
	tmpts.x = ang.y / fov / 15 + 0.5
	tmpts.y = -ang.p / fov / 15 + 0.5

	if trans then
		tmpts.x = tmpts.x + trans[1]
		tmpts.y = tmpts.y - trans[2]
	end

	return tmpts
end

function ATTACHMENT:DistanceFactor(myself)
	local distfac
	local suffix = myself:GetStat("INS2_SightSuffix")

	if suffix and myself:GetStat("RTAttachment_" .. suffix) and myself:GetStat("ScopeDistanceMin_" .. suffix) and myself:GetStat("ScopeDistanceRange_" .. suffix) then
		local targent = myself.OwnerViewModel

		if IsValid(targent) then
			local att = targent:GetAttachment(myself:GetStat("RTAttachment_" .. suffix))

			if att and att.Pos then
				local dist = att.Pos:Distance(myself:GetOwner():GetShootPos())
				distfac = 1 - 0.5 * math.Clamp(dist - myself:GetStat("ScopeDistanceMin_" .. suffix), 0, myself:GetStat("ScopeDistanceRange_" .. suffix)) / myself:GetStat("ScopeDistanceRange_" .. suffix)
			end
		end
	else
		distfac = (myself.CLIronSightsProgress or 1) * 0.4 + 0.5
	end

	return distfac
end

local tsFinal = {}

if TFA_BASE_VERSION >= 4.5 then -- updates never
	function ATTACHMENT:RTCode(myself, rt, scrw, scrh)
		if not IsValid(myself:GetOwner()) or not IsValid(myself.OwnerViewModel) then return end
		-- SUNSET PERF 21/12/2026 : sans viser, l'ecran de la lunette finit recouvert de noir : tout le calcul (os de l'arme,
		-- attaches, trace, ombre) se faisait quand meme, a chaque image
		if (myself.CLIronSightsProgress or 0) <= 0.005 then
			render.Clear(0, 0, 0, 255, true, true)
			return
		end
		local rttw, rtth
		rttw = ScrW()
		rtth = ScrH()

		if not myshad then
			myshad = Material("vgui/scope_shadowmask")
		end

		local ang = myself.OwnerViewModel:GetAngles()
		cd.angles = ang
		cd.origin = myself:GetOwner():GetShootPos()
		local attpos = self:GetScopeOrigin(myself)

		if attpos then
			cd.angles = attpos.Ang
			cd.origin = attpos.TracePos or attpos.Pos
			cd.znear = attpos.znear
		end

		local suffix = myself:GetStat("INS2_SightSuffix")

		if suffix then
			local angtrans = myself:GetStat("ScopeAngleTransforms_" .. suffix)

			if angtrans then
				cd.angles:RotateAroundAxis(cd.angles:Right(), angtrans.p)
				cd.angles:RotateAroundAxis(cd.angles:Up(), angtrans.y)
				cd.angles:RotateAroundAxis(cd.angles:Forward(), angtrans.r)
			end
		end

		local sipos = self:GetScopeTarget(myself)

		if not sipos then
			sipos = self:GetScopeTargetLegacy(myself)
		end

		cd.x = 0
		cd.y = 0
		cd.w = rttw
		cd.h = rtth
		cd.fov = myself:GetStat("RTScopeFOV")
		cd.drawviewmodel = false
		cd.drawhud = false
		render.Clear(0, 0, 0, 255, true, true)

		if myself.CLIronSightsProgress > 0.005 then
			render.RenderView(cd)

			if attpos and not (suffix and myself:GetStat("RTRedrawViewModel_" .. suffix) == false) then
				cam.Start3D(cd.origin, cd.angles)
				cam.IgnoreZ(true)
				myself.OwnerViewModel:SetupBones()
				myself.OwnerViewModel:DrawModel()
				cam.IgnoreZ(false)
				cam.End3D()
			end
		end

		cam.Start2D()

		if sipos and shadowcv and shadowcv:GetBool() then
			local distfac = self:DistanceFactor(myself)

			if debugcv and debugcv:GetBool() then
				distfac = 1
			end

			tsFinal.x = sipos.x
			tsFinal.y = sipos.y
			tsFinal.x = tsFinal.x * rttw
			tsFinal.y = tsFinal.y * rttw
			local texW = rttw * distfac
			local texH = rtth * distfac
			local texX = tsFinal.x - texW / 2
			local texY = tsFinal.y - texH / 2
			surface.SetMaterial(myshad)
			surface.SetDrawColor(color_white)
			surface.DrawTexturedRect(texX, texY, texW, texH)
			surface.SetDrawColor(color_black)
			surface.DrawRect(0, 0, texX + 1, rtth)
			surface.DrawRect(texX + texW - 1, 0, rttw - texX - texW + 1, rtth)
			surface.DrawRect(0, 0, rttw, texY + 1)
			surface.DrawRect(0, texY + texH - 1, rttw, rtth - texY - texH + 1)
		else
			surface.SetMaterial(myshad)
			surface.SetDrawColor(color_white)
			surface.DrawTexturedRect(-shadowborder, -shadowborder, shadowborder * 2 + rttw, shadowborder * 2 + rtth)
		end

		surface.SetDrawColor(ColorAlpha(color_black, 255 * (1 - myself.CLIronSightsProgress)))
		surface.DrawRect(0, 0, scrw, scrh)
		cam.End2D()
	end
else
	function ATTACHMENT:Attach(wep)
		if not IsValid(wep) then return end
		wep.RTCodeOld = wep.RTCodeOld or wep.RTCode

		wep.RTCode = function(myself, rt, scrw, scrh)
			if not IsValid(myself:GetOwner()) or not IsValid(myself.OwnerViewModel) then return end
			local rttw, rtth
			rttw = ScrW()
			rtth = ScrH()

			if not myshad then
				myshad = Material("vgui/scope_shadowmask")
			end

			local ang = myself.OwnerViewModel:GetAngles()
			cd.angles = ang
			cd.origin = myself:GetOwner():GetShootPos()
			local attpos = self:GetScopeOrigin(myself)

			if attpos then
				cd.angles = attpos.Ang
				cd.origin = attpos.TracePos or attpos.Pos
				cd.znear = attpos.znear
			end

			local suffix = myself:GetStat("INS2_SightSuffix")

			if suffix then
				local angtrans = myself:GetStat("ScopeAngleTransforms_" .. suffix)

				if angtrans then
					cd.angles:RotateAroundAxis(cd.angles:Right(), angtrans.p)
					cd.angles:RotateAroundAxis(cd.angles:Up(), angtrans.y)
					cd.angles:RotateAroundAxis(cd.angles:Forward(), angtrans.r)
				end
			end

			local sipos = self:GetScopeTarget(myself)

			if not sipos then
				sipos = self:GetScopeTargetLegacy(myself)
			end

			cd.x = 0
			cd.y = 0
			cd.w = rttw
			cd.h = rtth
			cd.fov = myself:GetStat("RTScopeFOV")
			cd.drawviewmodel = false
			cd.drawhud = false
			render.Clear(0, 0, 0, 255, true, true)

			if myself.CLIronSightsProgress > 0.005 then
				render.RenderView(cd)

				if attpos and not (suffix and myself:GetStat("RTRedrawViewModel_" .. suffix) == false) then
					cam.Start3D(cd.origin, cd.angles)
					cam.IgnoreZ(true)
					myself.OwnerViewModel:SetupBones()
					myself.OwnerViewModel:DrawModel()
					cam.IgnoreZ(false)
					cam.End3D()
				end
			end

			cam.Start2D()

			if sipos and shadowcv and shadowcv:GetBool() then
				local distfac = self:DistanceFactor(myself)

				if debugcv and debugcv:GetBool() then
					distfac = 1
				end

				tsFinal.x = sipos.x
				tsFinal.y = sipos.y
				tsFinal.x = tsFinal.x * rttw
				tsFinal.y = tsFinal.y * rttw
				local texW = rttw * distfac
				local texH = rtth * distfac
				local texX = tsFinal.x - texW / 2
				local texY = tsFinal.y - texH / 2
				surface.SetMaterial(myshad)
				surface.SetDrawColor(color_white)
				surface.DrawTexturedRect(texX, texY, texW, texH)
				surface.SetDrawColor(color_black)
				surface.DrawRect(0, 0, texX + 1, rtth)
				surface.DrawRect(texX + texW - 1, 0, rttw - texX - texW + 1, rtth)
				surface.DrawRect(0, 0, rttw, texY + 1)
				surface.DrawRect(0, texY + texH - 1, rttw, rtth - texY - texH + 1)
			else
				surface.SetMaterial(myshad)
				surface.SetDrawColor(color_white)
				surface.DrawTexturedRect(-shadowborder, -shadowborder, shadowborder * 2 + rttw, shadowborder * 2 + rtth)
			end

			surface.SetDrawColor(ColorAlpha(color_black, 255 * (1 - myself.CLIronSightsProgress)))
			surface.DrawRect(0, 0, scrw, scrh)
			cam.End2D()
		end
	end

	function ATTACHMENT:Detach(wep)
		if not IsValid(wep) then return end
		wep.RTCode = wep.RTCodeOld
		wep.RTCodeOld = nil
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_si_l85a2_susat.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "SUSAT 4X"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x4", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_si_l85a2_susat.png"
ATTACHMENT.ShortName = "SUSAT"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_susat"] = {
			["active"] = true, -- SUNSET PERF 22/12/2026 : anime par le crochet de cl_ins2_sightanims.lua, comme les autres viseurs
			["ins2_sightanim_idle"] = "elcan_idle",
			["ins2_sightanim_iron"] = "elcan_zoom",
		}
	},
	["WElements"] = {
		["scope_susat"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 4 end
	},
	["INS2_SightVElement"] = "scope_susat",
	["INS2_SightSuffix"] = "SUSAT"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_si_microaimpoint.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Micro Aimpoint"

ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/microaimpoint.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "Micro"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["sight_microaimpoint"] = {
			["active"] = true, -- SUNSET PERF 22/12/2026 : anime par le crochet de cl_ins2_sightanims.lua, comme les autres viseurs
			["ins2_sightanim_idle"] = "idle",
			["ins2_sightanim_iron"] = "zoom",
		},
		["sights_folded"] = {
			["active"] = false
		},
		["sight_microaimpoint_lens"] = {
			["active"] = true
		}
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_MAIM or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_MAIM or val end,
	["Secondary"] = {
	},
	["INS2_SightVElement"] = "sight_microaimpoint",
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_si_rmr.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Trijicon RMR"

ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/rmr.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "RMR"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["sight_rmr"] = {
			["active"] = true, -- SUNSET PERF 22/12/2026 : anime par le crochet de cl_ins2_sightanims.lua, comme les autres viseurs
			["ins2_sightanim_idle"] = "idle",
			["ins2_sightanim_iron"] = "zoom",
		},
		["sights_folded"] = {
			["active"] = false
		},
		["sight_rmr_lens"] = {
			["active"] = true
		}
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_RMR or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_RMR or val end,
	["Secondary"] = {
	},
	["INS2_SightVElement"] = "sight_rmr",
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/ins2_si_vudu.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Vudu Scope"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x8,7", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_si_vudu.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "VUDU"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_vudu"] = {
			["active"] = true,
			["ins2_sightanim_idle"] = "scope_idle",
			["ins2_sightanim_iron"] = "scope_zoom",
		}
	},
	["WElements"] = {
		["scope_vudu"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function(wep, val) return 8.7 end
	},
	["INS2_SightVElement"] = "scope_vudu",
	["INS2_SightSuffix"] = "VUDU"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])

