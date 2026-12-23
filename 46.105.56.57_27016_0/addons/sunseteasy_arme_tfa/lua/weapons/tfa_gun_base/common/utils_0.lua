-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/utils.lua
TFA.RangeFalloffLUTStep = 0.01

-- SUNSET PERF 29/10/2026 : ENTITY.GetTable(self) est la fonction que self:GetTable() trouve (la meta
-- Weapon n'en a pas, __index passe a la meta Entity), cherchee au moment de l'appel comme avant,
-- sans passer par le __index Lua de l'entite.
local ENTITY = FindMetaTable("Entity")

-- SUNSET PERF 22/12/2026 : fonctions du moteur appelees sans passer par le __index Lua de l'entite (WEAPON : fonctions
-- que __index trouve en premier dans la meta Weapon, une arme ne peut pas les remplacer).
local WEAPON = FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable
local CurTime = CurTime

-- Stat lue directement dans les valeurs finales de l'arme (voir LECTURE DIRECTE dans stat.lua), sinon GetStatL
local function Stat(self, self2, nom, defaut)
	local v = self2.SunsetStatsL[nom]
	if v ~= nil then return v end

	return self2.GetStatL(self, nom, defaut)
end

TFA.RangeFalloffLUTStepInv = 1 / TFA.RangeFalloffLUTStep

SWEP.AmmoRangeTable = {
	["SniperPenetratedRound"] = 2,
	["SniperPenetratedBullet"] = 2,
	["buckshot"] = 0.5,
	["ar2"] = 1,
	["smg1"] = 0.7,
	["pistol"] = 0.33,
	["def"] = 1
}

function SWEP:AmmoRangeMultiplier()
	local self2 = GetTable(self)
	return self2.AmmoRangeTable[self2.Primary_TFA.Ammo or "def"] or self2.AmmoRangeTable["def"] or 1
end

function SWEP:MetersToUnits(x)
	return x * 39.3701 * 4 / 3
end

function SWEP:GetLastSequenceString()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return "" end

	if self2.GetLastSequence(self) < 0 then return "" end
	return self2.OwnerViewModel:GetSequenceName(self2.GetLastSequence(self))
end

local cv_3dmode = GetConVar("cl_tfa_scope_sensitivity_3d")

SWEP.SensitivtyFunctions = {
	[0] = function() return 1 end,
	[1] = function(self, ...)
		local zoom = self:GetStatL("Secondary.ScopeZoom")

		if zoom and zoom >= 1 then
			return TFA.CalculateSensitivtyScale(90 / zoom, self:GetStatL("Secondary.OwnerFOV"), self:GetStatL("Secondary.ScopeScreenScale"))
		else
			return self.SensitivtyFunctions[2](self, ...)
		end
	end,
	[2] = function(self, ...)
		local rtfov = self:GetStatL("RTScopeFOV")

		if rtfov and rtfov > 0 then
			return TFA.CalculateSensitivtyScale(rtfov, self:GetStatL("Secondary.OwnerFOV"), self:GetStatL("Secondary.ScopeScreenScale"))
		else
			return self.SensitivtyFunctions[0](self, ...)
		end
	end,
	[3] = function(self, ...)
		local rtfov = self:GetStatL("RTScopeFOV")

		if rtfov and rtfov > 0 then
			return TFA.CalculateSensitivtyScale(rtfov, self:GetStatL("Secondary.OwnerFOV"), 1)
		else
			return self.SensitivtyFunctions[0](self, ...)
		end
	end
}

function SWEP:Get3DSensitivity()
	local f = self.SensitivtyFunctions[cv_3dmode:GetInt()]

	return f(self)
end

-- SUNSET PERF 22/12/2026 : le meme calcul pour les deux graines, sans detour (2 a 6 fois par balle)
local function sunset_graine(self)
	local self2 = GetTable(self)

	return math.floor(WEAPON.Clip1(self) + self2.Ammo1(self) + WEAPON.Clip2(self) + self2.Ammo2(self) + self2.GetLastActivity(self)) + self2.GetNextIdleAnim(self) + WEAPON.GetNextPrimaryFire(self) + WEAPON.GetNextSecondaryFire(self)
end

function SWEP:GetSeed()
	return math.Round(sunset_graine(self))
end

function SWEP:GetSeedIrradical()
	return sunset_graine(self)
end

SWEP.SharedRandomValues = {}
local seed

--math.random equivalent
function SWEP:SharedRandom(min, max, id)
	if min and not max then
		max = min
		min = 1
	end

	min = math.Round(min)
	max = math.Round(max)
	local key = (id or "Weapon") .. min .. max
	local self2 = GetTable(self)
	seed = self2.GetSeed(self)
	local val = math.floor(util.SharedRandom(id or "Weapon", min, max + 1, seed))

	-- SUNSET 22/12/2026 : meme regle (jamais deux fois de suite la meme valeur : un cote au hasard, puis une valeur de ce
	-- cote), mais tiree par util.SharedRandom. Avant : math.randomseed, qui remettait a zero le hasard de TOUT le serveur
	-- (casino, caisses, chances de drop...) avec une graine que le joueur peut deviner.
	if self2.SharedRandomValues[key] and self2.SharedRandomValues[key] == val then
		local nom = id or "Weapon"
		local bas, haut = min < val, max > val

		if bas and haut then
			bas = util.SharedRandom(nom .. "cote", 0, 1, seed) < 0.5
		end

		if bas then
			val = math.min(val - 1, math.floor(util.SharedRandom(nom .. "bas", min, val, seed + 1)))
		elseif haut then
			val = math.min(max, math.floor(util.SharedRandom(nom .. "haut", val + 1, max + 1, seed + 1)))
		end
	end

	if IsFirstTimePredicted() then
		timer.Simple(0, function()
			if IsValid(self) then
				self.SharedRandomValues[key] = val
			end
		end)
	end

	return val
end

local rlcv = GetConVar("sv_tfa_reloads_enabled")
local sp = game.SinglePlayer()
local slo, sqlo
local nm

--[[
local sqind

function SWEP:TranslateSequenceActivityTable( tbl )
	if not self:VMIV() then return end
	for k,v in pairs(tbl) do
		if type(k) == "string" then
			sqind = self.OwnerViewModel:GetSequenceActivity( self.OwnerViewModel:LookupSequence( k ) or -1 ) or -1
			tbl[ sqind ] = tbl[sqind] or v
		end
		tbl[k] = nil
	end
end
]]
--
--, seq )
function SWEP:GetActivityLengthRaw(tanim, status, animType)
	local self2 = GetTable(self)
	local vm = self2.VMIVNPC(self)
	if not vm then return 0 end

	if tanim == nil then
		-- we already track last sequence so, we can account sequence
		tanim = self2.GetLastSequence(self)
		animType = TFA.Enum.ANIMATION_SEQ
	end

	if tanim < 0 then return 0 end

	if animType == nil or animType == TFA.Enum.ANIMATION_ACT then
		nm = vm:GetSequenceName(vm:SelectWeightedSequenceSeeded(tanim, self2.GetSeedIrradical(self)))
	else
		nm = vm:GetSequenceName(tanim)
	end

	local sqlen

	if animType == TFA.Enum.ANIMATION_SEQ then
		sqlen = vm:SequenceDuration(tanim)
	elseif tanim == vm:GetSequenceActivity(vm:GetSequence()) then
		sqlen = vm:SequenceDuration(vm:GetSequence())
	else
		sqlen = vm:SequenceDuration(vm:SelectWeightedSequenceSeeded(math.max(tanim or 1, 1), self2.GetSeedIrradical(self)))
	end

	slo = self2.GetStatL(self, "StatusLengthOverride." .. nm) or self2.GetStatL(self, "StatusLengthOverride." .. (tanim or "0"))
	sqlo = self2.GetStatL(self, "SequenceLengthOverride." .. nm) or self2.GetStatL(self, "SequenceLengthOverride." .. (tanim or "0"))

	if status and slo then
		sqlen = slo
	elseif sqlo then
		sqlen = sqlo
	end

	return sqlen
end

function SWEP:GetActivityLength(tanim, status, animType)
	local self2 = GetTable(self)
	if not self2.VMIVNPC(self) then return 0 end
	local sqlen = self2.GetActivityLengthRaw(self, tanim, status, animType)
	if sqlen <= 0 then return 0 end
	return sqlen / self2.GetAnimationRate(self, tanim)
end

-- SUNSET PERF 22/12/2026 : le resultat est garde 0,2 s PAR ARME. Avant, une seule reponse pour toutes les armes du serveur :
-- seul l'objet tenu par le premier joueur arme etait verifie, et les autres pouvaient garder leur arme cachee apres avoir
-- pose un objet. PlayerHolding n'est ecrit que s'il change (meme valeur lue par tout le monde).
function SWEP:GetHolding()
	local self2 = GetTable(self)
	local t = CurTime()
	local fin = self2.SunsetTenuFin

	if fin and t < fin and t > fin - 0.3 then return self2.SunsetTenu end

	self2.SunsetTenuFin = t + 0.2
	self2.SunsetTenu = false

	local owner = ENTITY.GetOwner(self)
	if not owner:IsValid() or not owner:IsPlayer() then return false end

	local ent = owner:GetNW2Entity("LastHeldEntity")
	if not IsValid(ent) then return false end

	if ent.IsPlayerHolding then
		local tenu = ent:IsPlayerHolding()

		if ent:GetNW2Bool("PlayerHolding") ~= tenu then
			ent:SetNW2Bool("PlayerHolding", tenu)
		end
	end

	self2.SunsetTenu = ent:GetNW2Bool("PlayerHolding") and true or false

	return self2.SunsetTenu
end

function SWEP:CanInterruptShooting()
	local self2 = GetTable(self)

	return Stat(self, self2, "Primary.RPM") > 160 and not Stat(self, self2, "BoltAction") and not Stat(self, self2, "BoltAction_Forced")
end

function SWEP:ReloadCV()
	local self2 = GetTable(self)
	if rlcv then
		-- SUNSET PERF 22/12/2026 : le reglage et la table ne sont lus qu'une fois
		local primary = GetTable(self).Primary_TFA
		local actif = rlcv:GetBool()

		if not actif and not primary.ClipSize_PreEdit then
			primary.ClipSize_PreEdit = primary.ClipSize
			primary.ClipSize = -1
			self2.ClearStatCache(self)
		elseif actif and primary.ClipSize_PreEdit then
			primary.ClipSize = primary.ClipSize_PreEdit
			primary.ClipSize_PreEdit = nil
			self2.ClearStatCache(self)
		end
	end
end

-- SUNSET PERF 22/12/2026 : la vraie reponse pour CETTE arme (2 appels au moteur). Avant : une reponse gardee pour toutes les
-- armes a la fois, donc celle d'une autre arme.
function SWEP:OwnerIsValid()
	return ENTITY.IsValid(ENTITY.GetOwner(self))
end

function SWEP:NullifyOIV()
	local self2 = GetTable(self)
	local t = CurTime()
	local fin = self2.SunsetTenuFin

	-- objet tenu a la main : verifie 5 fois par seconde (voir GetHolding)
	if not fin or t >= fin or t <= fin - 0.3 then
		self2.GetHolding(self)
	end

	return self2.VMIV(self)
end

function SWEP:VMIVNPC()
	local ply = ENTITY.GetOwner(self)

	if ply:IsPlayer() then return GetTable(self).VMIV(self) end

	if ply:IsNPC() then
		return self
	end

	return false
end

function SWEP:VMIV()
	-- SUNSET PERF 29/10/2026 : OwnerViewModel lue et ecrite dans la table de l'arme (avant :
	-- self.OwnerViewModel, deux passages par __index a chaque appel ; VMIV tourne plusieurs fois
	-- par tick et par arme). __index et __newindex de l'entite lisent et ecrivent cette meme table.
	-- SUNSET PERF 22/12/2026 : validite et proprietaire demandes directement au moteur
	local self2 = GetTable(self)
	local vm = self2.OwnerViewModel
	local owent = ENTITY.GetOwner(self)

	if not vm or not ENTITY.IsValid(vm) then
		if ENTITY.IsValid(owent) and owent.GetViewModel then
			self2.OwnerViewModel = owent:GetViewModel()
		end

		return false
	end

	if not ENTITY.IsValid(owent) or not owent.GetViewModel then
		self2.OwnerViewModel = nil

		return false
	end

	return vm
end

-- SUNSET PERF 22/12/2026 : memes regles, stats lues directement (CanPrimaryAttack appelle GetPrimaryClipSize a chaque balle)
function SWEP:CanChamber()
	local self2 = GetTable(self)
	local v = self2.C_CanChamber

	if v == nil then
		v = not self2.GetStatL(self, "BoltAction") and not self2.GetStatL(self, "LoopedReload") and not self2.Revolver and not self2.GetStatL(self, "Primary.DisableChambering")
		self2.C_CanChamber = v
	end

	return v
end

function SWEP:GetPrimaryClipSize(calc)
	local self2 = GetTable(self)
	local targetclip = self2.GetStatL(self, "Primary.ClipSize")

	if self2.CanChamber(self) and not (calc and WEAPON.Clip1(self) <= 0) then
		targetclip = targetclip + (Stat(self, self2, "IsAkimbo") and 2 or 1)
	end

	return math.max(targetclip, -1)
end

function SWEP:GetPrimaryClipSizeForReload(calc)
	local self2 = GetTable(self)
	local targetclip = self2.GetStatL(self, "Primary.ClipSize")

	if self2.CanChamber(self) and not (calc and WEAPON.Clip1(self) <= 0) and not self2.IsJammed(self) then
		targetclip = targetclip + (Stat(self, self2, "IsAkimbo") and 2 or 1)
	end

	return math.max(targetclip, -1)
end

function SWEP:GetSecondaryClipSize(calc)
	local targetclip = self:GetStatL("Secondary.ClipSize")

	return math.max(targetclip, -1)
end

--[[

function SWEP:GetPrimaryAmmoType()
	return self:GetStatL( "Primary.Ammo" ) or ""
end

function SWEP:GetPrimaryAmmoTypeC()
	return self:GetStatL( "Primary.Ammo" ) or self:GetPrimaryAmmoType()
end

function SWEP:Ammo1()
	return self:GetOwner():GetAmmoCount( self:GetPrimaryAmmoTypeC() or 0 )
end

function SWEP:GetSecondaryAmmoType()
	return self:GetStatL( "Secondary.Ammo" ) or ""
end

function SWEP:GetSecondaryAmmoTypeC()
	return self:GetStatL( "Secondary.Ammo" ) or self:GetSecondaryAmmoType()
end

function SWEP:Ammo2()
	return self:GetOwner():GetAmmoCount( self:GetSecondaryAmmoTypeC() or -1 )
end

]]
--
-- SUNSET PERF 22/12/2026 : memes regles, proprietaire et table lus une fois (appelees a chaque graine de hasard).
-- GetPrimaryAmmoType / GetSecondaryAmmoType restent en self: : c'est la fonction du moteur qui repond.
function SWEP:GetPrimaryAmmoTypeC()
	local self2 = GetTable(self)
	local at = Stat(self, self2, "Primary.Ammo")

	if at and at ~= self2.Primary_TFA.Ammo then
		return at
	elseif self2.GetPrimaryAmmoTypeOld then
		return self2.GetPrimaryAmmoTypeOld(self)
	else
		return WEAPON.GetPrimaryAmmoType(self)
	end
end

function SWEP:GetSecondaryAmmoTypeC()
	local self2 = GetTable(self)
	local at = Stat(self, self2, "Secondary.Ammo")

	if at and at ~= self2.Secondary_TFA.Ammo then
		return at
	elseif self2.GetSecondaryAmmoTypeOld then
		return self2.GetSecondaryAmmoTypeOld(self)
	else
		return WEAPON.GetSecondaryAmmoType(self)
	end
end

function SWEP:Ammo1()
	local owner = ENTITY.GetOwner(self)
	if not owner:IsValid() then return 0 end
	if owner:IsNPC() then return 9999 end

	return owner:GetAmmoCount(GetTable(self).GetPrimaryAmmoTypeC(self) or 0)
end

function SWEP:Ammo2()
	local owner = ENTITY.GetOwner(self)
	if not owner:IsValid() then return 0 end
	if owner:IsNPC() then return 9999 end

	return owner:GetAmmoCount(GetTable(self).GetSecondaryAmmoTypeC(self) or -1)
end

-- Returns absolute delta of change in ammo count
function SWEP:TakePrimaryAmmo(num, pool)
	num = math.floor(num)
	if num == 0 then return 0 end

	local self2 = GetTable(self)
	if num < 0 then
		-- Doesn't use clips
		if self2.GetStatL(self, "Primary.ClipSize") < 0 or pool then
			if not ENTITY.GetOwner(self):IsPlayer() then return -num end -- assume NPCs always take all the ammo
			return ENTITY.GetOwner(self):GiveAmmo(-num, self2.GetPrimaryAmmoTypeC(self))
		else
			local old = WEAPON.Clip1(self)
			local new = math.max(WEAPON.Clip1(self) - num, 0)
			WEAPON.SetClip1(self, new)
			return new - old
		end
	else
		-- Doesn't use clips
		if self2.GetStatL(self, "Primary.ClipSize") < 0 or pool then
			if not ENTITY.GetOwner(self):IsPlayer() then return num end -- assume NPCs always provide all the ammo
			local old = self2.Ammo1(self)
			if old <= 0 then return 0 end
			local toRemove = math.min(old, num)
			ENTITY.GetOwner(self):RemoveAmmo(toRemove, self2.GetPrimaryAmmoTypeC(self))
			return toRemove
		else
			local old = WEAPON.Clip1(self)
			local new = math.max(WEAPON.Clip1(self) - num, 0)
			WEAPON.SetClip1(self, new)
			return old - new
		end
	end
end

-- Returns absolute delta of change in ammo count
function SWEP:TakeSecondaryAmmo(num, pool)
	num = math.floor(num)
	if num == 0 then return 0 end

	local self2 = GetTable(self)
	if num < 0 then
		-- Doesn't use clips
		if self2.GetStatL(self, "Secondary.ClipSize") < 0 or pool then
			if not ENTITY.GetOwner(self):IsPlayer() then return -num end -- assume NPCs always take all the ammo
			return ENTITY.GetOwner(self):GiveAmmo(-num, self2.GetSecondaryAmmoTypeC(self))
		else
			local old = WEAPON.Clip2(self)
			local new = math.max(WEAPON.Clip2(self) - num, 0)
			WEAPON.SetClip2(self, new)
			return new - old
		end
	else
		-- Doesn't use clips
		if self2.GetStatL(self, "Secondary.ClipSize") < 0 or pool then
			if not ENTITY.GetOwner(self):IsPlayer() then return num end -- assume NPCs always provide all the ammo
			local old = self2.Ammo2(self)
			if old <= 0 then return 0 end
			local toRemove = math.min(old, num)
			ENTITY.GetOwner(self):RemoveAmmo(toRemove, self2.GetSecondaryAmmoTypeC(self))
			return toRemove
		else
			local old = WEAPON.Clip2(self)
			local new = math.max(WEAPON.Clip2(self) - num, 0)
			WEAPON.SetClip2(self, new)
			return old - new
		end
	end
end

-- Inserts up to num ammo rounds into gun's primary clip
-- negative values will unload clip back into ammo reserve (WITHOUT accounting for max ammo reserve!)
-- Returns absolute delta of change in ammo count
function SWEP:InsertPrimaryAmmo(num)
	num = math.floor(num)
	local self2 = GetTable(self)

	if num > 0 then
		num = math.min(math.max(WEAPON.GetMaxClip1(self) - WEAPON.Clip1(self), 0), num)
		return self2.TakePrimaryAmmo(self, -self2.TakePrimaryAmmo(self, num, true))
	end

	return self2.TakePrimaryAmmo(self, -self2.TakePrimaryAmmo(self, num, true))
end

-- Inserts up to num ammo rounds into gun's secondary clip
-- negative values will unload clip back into ammo reserve (WITHOUT accounting for max ammo reserve!)
-- Returns absolute delta of change in ammo count
function SWEP:InsertSecondaryAmmo(num)
	num = math.floor(num)
	local self2 = GetTable(self)

	if num > 0 then
		num = math.min(math.max(WEAPON.GetMaxClip2(self) - WEAPON.Clip2(self), 0), num)
		return self2.TakeSecondaryAmmo(self, -self2.TakeSecondaryAmmo(self, num, true))
	end

	return self2.TakeSecondaryAmmo(self, -self2.TakeSecondaryAmmo(self, num, true))
end

function SWEP:IsEmpty1()
	local self2 = GetTable(self)
	return self2.GetStatL(self, "Primary.ClipSize") > 0 and WEAPON.Clip1(self) == 0 or
		self2.GetStatL(self, "Primary.ClipSize") <= 0 and self2.Ammo1(self) == 0
end

function SWEP:IsEmpty2()
	local self2 = GetTable(self)
	return self2.GetStatL(self, "Secondary.ClipSize") > 0 and WEAPON.Clip2(self) == 0 or
		self2.GetStatL(self, "Secondary.ClipSize") <= 0 and self2.Ammo2(self) == 0
end

SWEP.TakeAmmo1 = SWEP.TakePrimaryAmmo
SWEP.TakeAmmo2 = SWEP.TakeSecondaryAmmo

function SWEP:GetFireDelay()
	local self2 = GetTable(self)

	-- SUNSET PERF 22/12/2026 : memes priorites (rafale, coup par coup, cadence, delai), chaque stat lue une fois
	if self2.GetMaxBurst(self) > 1 then
		local rafale = Stat(self, self2, "Primary.RPM_Burst")
		if rafale and rafale > 0 then return 60 / rafale end
	end

	if not self2.Primary_TFA.Automatic then
		local semi = Stat(self, self2, "Primary.RPM_Semi")
		if semi and semi > 0 then return 60 / semi end
	end

	local rpm = Stat(self, self2, "Primary.RPM")
	if rpm and rpm > 0 then return 60 / rpm end

	return Stat(self, self2, "Primary.Delay") or 0.1
end

function SWEP:GetBurstDelay(bur)
	local self2 = GetTable(self)
	if not bur then
		bur = self2.GetMaxBurst(self)
	end

	if bur <= 1 then return 0 end
	if self2.GetStatL(self, "Primary.BurstDelay") then return self2.GetStatL(self, "Primary.BurstDelay") end

	return self2.GetFireDelay(self) * 3
end

local tickrate = engine.TickInterval()

function SWEP:GetNextCorrectedPrimaryFire(delay)
	local nextfire = WEAPON.GetNextPrimaryFire(self)
	local delta = CurTime() - nextfire

	if delta < 0 or delta > tickrate then
		nextfire = CurTime()
	end

	return nextfire + delay
end

function SWEP:GetNextCorrectedSecondaryFire(delay)
	local nextfire = WEAPON.GetNextSecondaryFire(self)
	local delta = CurTime() - nextfire

	if delta < 0 or delta > tickrate then
		nextfire = CurTime()
	end

	return nextfire + delay
end

--[[
Function Name:  IsSafety
Syntax: self:IsSafety().
Returns:   Are we in safety firemode.
Notes:  Non.
Purpose:  Utility
]]
--
local sunset_minuscules = setmetatable({}, {
	__index = function(t, nom)
		local v = string.lower(nom)
		t[nom] = v
		return v
	end
})

function SWEP:IsSafety()
	-- SUNSET PERF 28/10/2026 : la meme table lue une fois (avant : 2 a 3 GetStatL,
	-- et IsSafety tourne 2 a 3 fois par tick et par joueur arme)
	-- SUNSET PERF 29/10/2026 : appels directs dans la table de l'arme (voir PlayerThink
	-- dans shared.lua) : une lecture de table (GetTable) au lieu de deux passages par __index.
	-- Le nom du mode passe en minuscules par un cache (meme chaine que string.lower, calculee une
	-- fois par nom au lieu de 1 a 3 fois par tick et par arme).
	local self2 = GetTable(self)
	local tFireModes = Stat(self, self2, "FireModes")
	if not tFireModes then return false end
	local fm = tFireModes[self2.GetFireMode(self)]
	local fmn = sunset_minuscules[fm and fm or tFireModes[1]]

	if fmn == "safe" or fmn == "holster" then
		return true
	else
		return false
	end
end

function SWEP:UpdateMuzzleAttachment()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	local vm = self2.OwnerViewModel
	if not IsValid(vm) then return end
	self2.MuzzleAttachmentRaw = nil

	if not self2.MuzzleAttachmentSilenced then
		self2.MuzzleAttachmentSilenced = (vm:LookupAttachment("muzzle_silenced") <= 0) and self2.MuzzleAttachment or "muzzle_silenced"
	end

	if self2.GetSilenced(self) and self2.MuzzleAttachmentSilenced then
		self2.MuzzleAttachmentRaw = vm:LookupAttachment(self2.MuzzleAttachmentSilenced)

		if not self2.MuzzleAttachmentRaw or self2.MuzzleAttachmentRaw <= 0 then
			self2.MuzzleAttachmentRaw = nil
		end
	end

	if not self2.MuzzleAttachmentRaw and self2.MuzzleAttachment then
		self2.MuzzleAttachmentRaw = vm:LookupAttachment(self2.MuzzleAttachment)

		if not self2.MuzzleAttachmentRaw or self2.MuzzleAttachmentRaw <= 0 then
			self2.MuzzleAttachmentRaw = 1
		end
	end

	local mzm = self2.GetStatL(self, "MuzzleAttachmentMod", 0)

	if mzm then
		if isstring(mzm) then
			self2.MuzzleAttachmentRaw = vm:LookupAttachment(mzm)
		elseif mzm > 0 then
			self2.MuzzleAttachmentRaw = mzm
		end
	end
end

function SWEP:UpdateConDamage()
	if not IsValid(self) then return end

	local self2 = GetTable(self)
	if not self2.DamageConVar then
		self2.DamageConVar = GetConVar("sv_tfa_damage_multiplier")
	end

	if self2.DamageConVar and self2.DamageConVar.GetFloat then
		self2.ConDamageMultiplier = self2.DamageConVar:GetFloat()
	end
end

--[[
Function Name:  IsCurrentlyScoped
Syntax: self:IsCurrentlyScoped().
Returns:   Is the player scoped in enough to display the overlay?  true/false, returns a boolean.
Notes:  Change SWEP.ScopeOverlayThreshold to change when the overlay is displayed.
Purpose:  Utility
]]
--
function SWEP:IsCurrentlyScoped()
	local self2 = GetTable(self)

	return (self2.GetIronSightsProgress(self) > Stat(self, self2, "ScopeOverlayThreshold")) and self2.GetStatL(self, "Scoped")
end

--[[
Function Name:  IsCurrently3DScoped
Syntax: self:IsCurrently3DScoped().
Returns:   Is player aiming down the sights while having a RT-enabled scope equipped?
Notes:
Purpose:  Utility
]]
--
function SWEP:IsCurrently3DScoped()
	local self2 = GetTable(self)

	return (Stat(self, self2, "RTDrawEnabled") or self2.RTCode ~= nil) and self2.GetIronSights(self)
end

--[[
Function Name:  IsHidden
Syntax: self:IsHidden().
Returns:   Should we hide self?.
Notes:
Purpose:  Utility
]]
--
function SWEP:GetHidden()
	local self2 = GetTable(self)

	if not self2.VMIV(self) then return true end
	if self2.DrawViewModel ~= nil and not self2.DrawViewModel then return true end
	if self2.ShowViewModel ~= nil and not self2.ShowViewModel then return true end
	if self2.GetHolding(self) then return true end

	return self2.IsCurrentlyScoped(self)
end

--[[
Function Name:  IsFirstPerson
Syntax: self:IsFirstPerson().
Returns:   Is the owner in first person.
Notes:  Broken in singplayer because gary.
Purpose:  Utility
]]
--
-- SUNSET PERF 22/12/2026 : demande jusqu'a 10 fois par image par l'arme tenue, et chaque reponse interroge tous les addons
-- (crochet ShouldDrawLocalPlayer) : une seule reponse par image et par arme
local image1P, arme1P, reponse1P = -1, nil, false
local PremierePersonne

function SWEP:IsFirstPerson()
	if CLIENT then
		local image = FrameNumber()

		if image ~= image1P or arme1P ~= self then
			reponse1P = PremierePersonne(self)
			image1P, arme1P = image, self
		end

		return reponse1P
	end

	return PremierePersonne(self)
end

function PremierePersonne(self)
	if not ENTITY.IsValid(self) then return false end

	-- SUNSET PERF 22/12/2026 : memes tests, proprietaire lu une fois
	local owner = ENTITY.GetOwner(self)
	if not owner:IsValid() or owner:IsNPC() then return false end

	if CLIENT and not sp and owner ~= GetViewEntity() then return false end
	if sp and SERVER then return not owner.TFASDLP end

	if CLIENT then
		if owner.ShouldDrawLocalPlayer and owner:ShouldDrawLocalPlayer() then return false end
		if hook.Call("ShouldDrawLocalPlayer", GAMEMODE, owner) then return false end
	end

	return true
end

--[[
Function Name:  GetMuzzlePos
Syntax: self:GetMuzzlePos( hacky workaround that doesn't work anyways ).
Returns:   The AngPos for the muzzle attachment.
Notes:  Defaults to the first attachment, and uses GetFPMuzzleAttachment
Purpose:  Utility
]]
--
function SWEP:GetMuzzleAttachment()
	local self2 = GetTable(self)

	if Stat(self, self2, "IsAkimbo") then
		return 1 + self2.GetAnimCycle(self)
	end

	return math.max(1, self2.MuzzleAttachmentRaw or (sp and self2.OwnerViewModel or self):LookupAttachment(self2.MuzzleAttachment))
end

function SWEP:GetMuzzlePos(ignorepos)
	local self2 = GetTable(self)
	local fp = self2.IsFirstPerson(self)
	local vm = self2.OwnerViewModel

	if not IsValid(vm) then
		vm = self
	end

	-- Avoid returning strings inside MuzzleAttachmentMod, since this would decrease performance
	-- Better call :UpdateMuzzleAttachment() or return number in MuzzleAttachmentMod
	local obj = Stat(self, self2, "MuzzleAttachmentMod") or self2.MuzzleAttachmentRaw or vm:LookupAttachment(self2.MuzzleAttachment)

	if type(obj) == "string" then
		obj = tonumber(obj) or vm:LookupAttachment(obj)
	end

	local muzzlepos
	obj = math.Clamp(obj or 1, 1, 128)

	if fp then
		muzzlepos = vm:GetAttachment(obj)
	else
		muzzlepos = ENTITY.GetAttachment(self, obj)
	end

	return muzzlepos
end

function SWEP:FindEvenBurstNumber()
	local self2 = GetTable(self)
	local burstOverride = self2.GetStatL(self, "BurstFireCount")

	if burstOverride then
		return burstOverride
	end

	if (self2.GetStatL(self, "Primary.ClipSize") % 3 == 0) then
		return 3
	elseif (self2.GetStatL(self, "Primary.ClipSize") % 2 == 0) then
		return 2
	else
		local i = 4

		while i <= 7 do
			if self2.GetStatL(self, "Primary.ClipSize") % i == 0 then return i end
			i = i + 1
		end
	end

	return nil
end

function SWEP:GetFireModeName(fm)
	local self2 = GetTable(self)
	if not fm then fm = self2.GetFireMode(self) end

	local fmn = string.lower(self2.GetStatL(self, "FireModes")[fm])
	if fmn == "safe" or fmn == "holster" then return language.GetPhrase("tfa.firemode.safe") end
	if self2.GetStatL(self, "FireModeName") then return language.GetPhrase(self2.GetStatL(self, "FireModeName")) end
	if fmn == "auto" or fmn == "automatic" then return language.GetPhrase("tfa.firemode.auto") end

	if fmn == "semi" or fmn == "single" then
		if self2.GetStatL(self, "Revolver") then
			if (self2.GetStatL(self, "BoltAction")) then
				return language.GetPhrase("tfa.firemode.single")
			else
				return language.GetPhrase("tfa.firemode.revolver")
			end
		else
			if (self2.GetStatL(self, "BoltAction")) then
				return language.GetPhrase("tfa.firemode.bolt")
			else
				if self2.GetStatL(self, "LoopedReload") and self2.GetStatL(self, "Primary.RPM") < 250 then
					return language.GetPhrase("tfa.firemode.pump")
				else
					return language.GetPhrase("tfa.firemode.semi")
				end
			end
		end
	end

	local bpos = string.find(fmn, "burst")
	if bpos then return language.GetPhrase("tfa.firemode.burst"):format(string.sub(fmn, 1, bpos - 1)) end

	return ""
end

SWEP.BurstCountCache = {}

function SWEP:GetMaxBurst()
	local self2 = GetTable(self)
	local fm = self2.GetFireMode(self)
	local cache = self2.BurstCountCache
	local n = cache[fm]

	if not n then
		local fmt = self2.GetStatL(self, "FireModes")
		local fmn = string.lower(fmt[fm])
		local bpos = string.find(fmn, "burst")

		n = bpos and tonumber(string.sub(fmn, 1, bpos - 1)) or not bpos and 1 or nil
		cache[fm] = n
	end

	return n
end

--[[
Function Name:  CycleFireMode
Syntax: self:CycleFireMode()
Returns:  Nothing.
Notes: Cycles to next firemode.
Purpose:  Feature
]]
--
local l_CT = CurTime

SWEP.FireModesAutomatic = {
	["Automatic"] = true,
	["Auto"] = true,
}

SWEP.FireModeSound = Sound("Weapon_AR2.Empty") -- firemode toggle sound

function SWEP:CycleFireMode()
	local ct = l_CT()
	local self2 = GetTable(self)
	local fm = self2.GetFireMode(self)
	fm = fm + 1

	if fm >= #self2.GetStatL(self, "FireModes") then
		fm = 1
	end

	self2.SetFireMode(self, fm)
	local success, tanim, ttype = self2.ChooseROFAnim(self)

	if success then
		WEAPON.SetNextPrimaryFire(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
	else
		ENTITY.EmitSound(self, self2.GetStatL(self, "FireModeSound"))
		WEAPON.SetNextPrimaryFire(self, ct + math.max(self2.GetFireDelay(self), 0.25))
	end

	self2.BurstCount = 0
	self2.SetIsCyclingSafety(self, false)
	self2.SetStatus(self, TFA.Enum.STATUS_FIREMODE, WEAPON.GetNextPrimaryFire(self))

	self2.Primary.Automatic = self2.IsFireModeAutomatic(self, fm)
	self2.Primary_TFA.Automatic = self2.Primary.Automatic
end

--[[
Function Name:  CycleSafety
Syntax: self:CycleSafety()
Returns:  Nothing.
Notes: Toggles safety
Purpose:  Feature
]]
--
function SWEP:CycleSafety()
	local ct = l_CT()
	local self2 = GetTable(self)
	local fm = self2.GetFireMode(self)
	local fmt = self2.GetStatL(self, "FireModes")

	self2.BurstCount = 0
	self2.SetIsCyclingSafety(self, true)
	self2.SetIronSightsRaw(self, false)

	if fm ~= #fmt then
		self2.LastFireMode = fm
		self2.SetFireMode(self, #fmt)
	else
		self2.SetFireMode(self, self2.LastFireMode or 1)
	end

	local success, tanim, ttype = self2.ChooseROFAnim(self)

	if success then
		self2.SetSafetyCycleAnimated(self, true)
		WEAPON.SetNextPrimaryFire(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
	else
		self2.SetSafetyCycleAnimated(self, false)
		ENTITY.EmitSound(self, self2.GetStatL(self, "FireModeSound"))
		WEAPON.SetNextPrimaryFire(self, ct + math.max(self2.GetFireDelay(self), 0.25))
	end

	self2.SetStatus(self, TFA.Enum.STATUS_FIREMODE, WEAPON.GetNextPrimaryFire(self))

	if self2.IsSafety(self) then
		self2.Primary.Automatic = false
		self2.Primary_TFA.Automatic = false
	else
		self2.Primary.Automatic = self2.IsFireModeAutomatic(self)
		self2.Primary_TFA.Automatic = self2.Primary.Automatic
	end
end

--[[
Function Name:  1FireMode
Syntax: self:ProcessFireMode()
Returns:  Nothing.
Notes: Processes fire mode changing and whether the swep is auto or not.
Purpose:  Feature
]]
--
function SWEP:ProcessFireMode()
	-- SUNSET PERF 28/10/2026 : touches testees avant le reglage du joueur (GetInfoNum
	-- relu a chaque tick avant) : rien ne change tant que E + R ne sont pas appuyes.
	-- SUNSET PERF 22/12/2026 : touches testees en tout premier (R vient d'etre appuye : presque jamais), le
	-- proprietaire ensuite (memes sorties)
	local self2 = GetTable(self)
	if not self2.KeyPressed(self, IN_RELOAD) or not self2.KeyDown(self, IN_USE) then return end
	if not self2.OwnerIsValid(self) or ENTITY.GetOwner(self):IsNPC() then return end

	if ENTITY.GetOwner(self).GetInfoNum and ENTITY.GetOwner(self):GetInfoNum("cl_tfa_keys_firemode", 0) > 0 then
		return
	end

	if self2.GetStatus(self) == TFA.Enum.STATUS_IDLE and (SERVER or not sp) then
		if self2.GetStatL(self, "SelectiveFire") and not self2.KeyDown(self, IN_SPEED) then
			self2.CycleFireMode(self)
		elseif ENTITY.GetOwner(self):KeyDown(IN_SPEED) then
			self2.CycleSafety(self)
		end
	end
end

--[[
Function Name:  Unload
Syntax: self:Unload()
Returns:  Nothing.
Notes: Returns Clip1 ammo to reserve.
Purpose:  Utility
]]
--
function SWEP:Unload()
	local amm = WEAPON.Clip1(self)
	WEAPON.SetClip1(self, 0)

	local self2 = GetTable(self)
	if self2.OwnerIsValid and self2.OwnerIsValid(self) and self.Owner.GiveAmmo then
		ENTITY.GetOwner(self):GiveAmmo(amm, WEAPON.GetPrimaryAmmoType(self), true)
	end
end

--[[
Function Name:  Unload
Syntax: self:Unload()
Returns:  Nothing.
Notes: Returns Clip1 ammo to reserve.
Purpose:  Utility
]]
--
function SWEP:Unload2()
	local amm = WEAPON.Clip2(self)
	WEAPON.SetClip2(self, 0)

	local self2 = GetTable(self)
	if self2.OwnerIsValid and self2.OwnerIsValid(self) and self.Owner.GiveAmmo then
		ENTITY.GetOwner(self):GiveAmmo(amm, WEAPON.GetSecondaryAmmoType(self), true)
	end
end

local penetration_hitmarker_cvar = GetConVar("sv_tfa_penetration_hitmarker")

function SWEP:SendHitMarker(ply, traceres, dmginfo)
	if CLIENT or not penetration_hitmarker_cvar:GetBool() then return end
	if not IsValid(ply) or not ply:IsPlayer() then return end

	local hm3d = ply:GetInfoNum("cl_tfa_hud_hitmarker_3d_all", 0) > 0
	local hm3d_sg = ply:GetInfoNum("cl_tfa_hud_hitmarker_3d_shotguns", 0) > 0 and self:GetStatL("Primary.NumShots") > 1

	if hm3d or hm3d_sg then
		net.Start("tfaHitmarker3D", true)
		net.WriteVector(traceres.HitPos)
		net.Send(ply)
	else
		net.Start("tfaHitmarker", true)
		net.Send(ply)
	end
end

SWEP.VMSeqCache = {}
local vm -- are you fucking kidding me

function SWEP:CheckVMSequence(seqname)
	if not IsValid(self) then return false end
	local self2 = GetTable(self)
	vm = self2.OwnerViewModel
	if not IsValid(vm) then return false end
	local mdl = vm:GetModel()
	if not mdl then return false end
	self2.VMSeqCache[mdl] = self2.VMSeqCache[mdl] or {}

	if self2.VMSeqCache[mdl][seqname] == nil then
		self2.VMSeqCache[mdl][seqname] = vm:LookupSequence(seqname) >= 0
	end

	return self2.VMSeqCache[mdl][seqname]
end

do
	local function sorter(a, b)
		return a.range < b.range
	end

	local function linear(a) return a end

	function SWEP:BuildFalloffTable(input, step)
		if step == nil then step = TFA.RangeFalloffLUTStep end

		table.sort(input.lut, sorter)

		if input.lut[1].range > 0 then
			for i = #input.lut, 1, -1 do
				input.lut[i + 1] = input.lut[i]
			end

			input.lut[1] = {range = 0, damage = 1}
		end

		local div = (input.units == "hammer" or input.units == "inches" or input.units == "inch" or input.units == "hu") and 1 or 0.0254

		local build = {}
		local minimal = input.lut[1].range
		local maximal = input.lut[#input.lut].range

		local fnrange = isfunction(input.range_func) and input.range_func or
			input.range_func == "quintic" and TFA.Quintic or
			input.range_func == "cubic" and TFA.Cubic or
			input.range_func == "cosine" and TFA.Cosine or
			input.range_func == "sinusine" and TFA.Sinusine or
			linear

		if input.bezier then
			local build_range = {}
			local build_damage = {}

			for _, data in ipairs(input.lut) do
				table.insert(build_range, data.range / div)
				table.insert(build_damage, data.damage)
			end

			for i = 0, 1, step do
				local value = fnrange(i)
				table.insert(build, {TFA.tbezier(value, build_range), TFA.tbezier(value, build_damage)})
			end
		else
			local current, next = input.lut[1], input.lut[2]
			local nextindex = 1

			for i = 0, 1, step do
				local value = fnrange(i)
				local interp = Lerp(value, minimal, maximal)

				if next.range < interp then
					nextindex = nextindex + 1
					current, next = input.lut[nextindex], input.lut[nextindex + 1]
				end

				if not current or not next then break end -- safeguard
				table.insert(build, {interp / div, Lerp(1 - (next.range - interp) / (next.range - current.range), current.damage, next.damage)})
			end
		end

		return build
	end
end

function SWEP:IncreaseRecoilLUT()
	local self2 = GetTable(self)
	if not self2.HasRecoilLUT(self) then return end

	local time = CurTime()

	if not self2.GetRecoilThink(self) then
		self2.SetRecoilThink(self, true)
	end

	if not self2.GetRecoilLoop(self) then
		local newvalue = self2.GetRecoilInProgress(self) + self2.Primary_TFA.RecoilLUT["in"].increase

		self2.SetRecoilInProgress(self, math.min(1, newvalue))

		self2.SetRecoilInWait(self, time + self2.Primary_TFA.RecoilLUT["in"].wait)

		if self2.GetRecoilInProgress(self) >= 1 then
			self2.SetRecoilLoop(self, true)
			self2.SetRecoilLoopProgress(self, math.Clamp(newvalue % 1, 0, 1))
			self2.SetRecoilLoopWait(self, time + self2.Primary_TFA.RecoilLUT["loop"].wait)
		end

		return
	end

	local sub = 0

	if self2.GetRecoilOutProgress(self) ~= 0 then
		local prev = self2.GetRecoilOutProgress(self)
		local newvalue = math.max(0, prev - self2.Primary_TFA.RecoilLUT["out"].increase)
		self2.SetRecoilOutProgress(self, newvalue)
		self2.SetRecoilLoopWait(self, time + self2.Primary_TFA.RecoilLUT["loop"].wait)

		if newvalue ~= 0 then
			return
		end

		sub = self2.Primary_TFA.RecoilLUT["out"].increase - prev
	end

	local newvalue = (self2.GetRecoilLoopProgress(self) + self2.Primary_TFA.RecoilLUT["loop"].increase + sub) % 1
	self2.SetRecoilLoopProgress(self, newvalue)
	self2.SetRecoilLoopWait(self, time + self2.Primary_TFA.RecoilLUT["loop"].wait)
end

function SWEP:HasRecoilLUT()
	return self.Primary_TFA.RecoilLUT ~= nil
end

do
	local function linear(a) return a end

	local function getfn(input)
		return isfunction(input.func) and input.func or
			input.func == "quintic" and TFA.Quintic or
			input.func == "cubic" and TFA.Cubic or
			input.func == "cosine" and TFA.Cosine or
			input.func == "sinusine" and TFA.Sinusine or
			linear
	end

	function SWEP:GetRecoilLUTAngle()
		local self2 = GetTable(self)
		if not self2.GetRecoilThink(self) then
			return Angle()
		end

		local isp = 1 - self2.GetIronSightsProgress(self) * self2.GetStatL(self, "Primary.RecoilLUT_IronSightsMult")

		if not self2.GetRecoilLoop(self) then
			-- currently, we only playing IN animation

			local t = getfn(self2.Primary_TFA.RecoilLUT["in"])(self2.GetRecoilInProgress(self))

			local pitch = TFA.tbezier(t, self2.Primary_TFA.RecoilLUT["in"].points_p)
			local yaw = TFA.tbezier(t, self2.Primary_TFA.RecoilLUT["in"].points_y)

			return Angle(pitch * isp, yaw * isp)
		end

		local out = getfn(self2.Primary_TFA.RecoilLUT["out"])(self2.GetRecoilOutProgress(self))
		local loop = getfn(self2.Primary_TFA.RecoilLUT["loop"])(self2.GetRecoilLoopProgress(self))

		local pitch = TFA.tbezier(loop, self2.Primary_TFA.RecoilLUT["loop"].points_p)
		local yaw = TFA.tbezier(loop, self2.Primary_TFA.RecoilLUT["loop"].points_y)

		if out ~= 0 then
			-- cooling out
			self2.Primary_TFA.RecoilLUT["out"].points_p[1] = pitch
			self2.Primary_TFA.RecoilLUT["out"].points_y[1] = yaw

			local pitch2 = TFA.tbezier(out, self2.Primary_TFA.RecoilLUT["out"].points_p)
			local yaw2 = TFA.tbezier(out, self2.Primary_TFA.RecoilLUT["out"].points_y)

			return Angle(pitch2 * isp, yaw2 * isp)
		end

		return Angle(pitch * isp, yaw * isp)
	end
end

local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

function SWEP:GetAimVector()
	return self:GetAimAngle():Forward()
end

function SWEP:GetAimAngle()
	local ang = ENTITY.GetOwner(self):GetAimVector():Angle()

	local self2 = GetTable(self)
	if sv_tfa_recoil_legacy:GetBool() and ENTITY.GetOwner(self):IsPlayer() then
		ang:Add(ENTITY.GetOwner(self):GetViewPunchAngles())
	elseif self2.HasRecoilLUT(self) then
		ang:Add(self2.GetRecoilLUTAngle(self))
	else
		ang.p = ang.p + self2.GetViewPunchP(self)
		ang.y = ang.y + self2.GetViewPunchY(self)
	end

	ang:Normalize()
	return ang
end

function SWEP:EmitSoundNet(sound, ifp, shouldPause)
	if ifp == nil then ifp = IsFirstTimePredicted() end
	if not ifp then return end

	if shouldPause == nil then shouldPause = false end

	if CLIENT and sp then return end

	if CLIENT or sp then
		ENTITY.EmitSound(self, sound, nil, nil, nil, nil, shouldPause and SND_SHOULDPAUSE or SND_NOFLAGS)
		return
	end

	-- on n'envoie pas le son aux joueurs au-dela de la distance max audible (sv_tfa_sound_maxdist)
	-- SUNSET PERF 22/12/2026 : destinataires gardes 0,2 s par tireur (common/effects.lua)
	local filter, n = TFA.SunsetAudience(self, "son")
	if n == 0 then return end

	net.Start("tfaSoundEvent", true)
	net.WriteEntity(self)
	net.WriteString(sound)
	net.WriteBool(shouldPause)
	net.Send(filter)
end

function SWEP:StopSoundNet(sound, ifp)
	if ifp == nil then ifp = IsFirstTimePredicted() end
	if not ifp then return end

	if CLIENT and sp then return end

	if CLIENT or sp then
		ENTITY.StopSound(self, sound)
		return
	end

	local filter = RecipientFilter()

	filter:AddPAS(ENTITY.GetPos(self))

	if IsValid(ENTITY.GetOwner(self)) and ENTITY.GetOwner(self):IsPlayer() then
		filter:RemovePlayer(ENTITY.GetOwner(self))
	end

	if filter:GetCount() == 0 then return end

	net.Start("tfaSoundEventStop", true)
	net.WriteEntity(self)
	net.WriteString(sound)
	net.Send(filter)
end

function SWEP:IsFireModeAutomatic(fm)
	local fmn

	local self2 = GetTable(self)
	if type(fm) == "string" then
		fmn = fm
	elseif type(fm) == "number" then
		fmn = self2.GetStatL(self, "FireModes")[fm]
	else
		fmn = self2.GetStatL(self, "FireModes")[self2.GetFireMode(self)]
	end

	return self2.GetStatL(self, "FireModesAutomatic." .. fmn) == true
end

function SWEP:ShouldEmitGunfireLoop(tableName)
	local self2 = GetTable(self)
	if self2.IsFireModeAutomatic(self) then return true end
	if not self2.GetStatL(self, (tableName or "Primary") .. ".LoopSoundAutoOnly", false) then return true end

	return false
end

function SWEP:ShouldPlayLoopShootAnim()
	local self2 = GetTable(self)
	if self2.IsFireModeAutomatic(self) then return true end
	if not self2.GetStatL(self, "ShootAnimationLoopAutoOnly", true) then return true end

	return false
end

