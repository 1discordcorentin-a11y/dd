-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_nade_base.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

if SERVER then
	AddCSLuaFile()
end

local CurTime = CurTime
local sp = game.SinglePlayer()

DEFINE_BASECLASS("tfa_gun_base")
SWEP.DrawCrosshair = true
SWEP.Type = "Grenade"
SWEP.IsGrenade = true
SWEP.MuzzleFlashEffect = ""
SWEP.Secondary.IronSightsEnabled = false
SWEP.Delay = 0.3 -- Delay to fire entity
SWEP.Delay_Underhand = 0.3 -- Delay to fire entity when underhand
SWEP.Primary.Round = "" -- Nade Entity
SWEP.Velocity = 550 -- Entity Velocity
SWEP.Underhanded = false
SWEP.DisableIdleAnimations = true
SWEP.IronSightsPosition = Vector(5,0,0)
SWEP.IronSightsAngle = Vector(0,0,0)
SWEP.Callback = {}

SWEP.AllowUnderhanded = true

SWEP.AllowSprintAttack = true

local nzombies = nil

function SWEP:Initialize()
	if nzombies == nil then
		nzombies = engine.ActiveGamemode() == "nzombies"
	end

	local self2 = GetTable(self)
	self2.ProjectileEntity = self2.ProjectileEntity or self2.Primary.Round -- Entity to shoot
	self2.ProjectileVelocity = self2.Velocity or 550  -- Entity to shoot's velocity
	self2.ProjectileModel = nil                                          -- Entity to shoot's model

	ENTITY.SetNW2Bool(self, "Underhanded", false)

	BaseClass.Initialize(self)
end

local cl_defaultweapon = GetConVar("cl_defaultweapon")

function SWEP:SwitchToPreviousWeapon()
	local wep = LocalPlayer():GetPreviousWeapon()

	if IsValid(wep) and wep:IsWeapon() and wep:GetOwner() == LocalPlayer() then
		input.SelectWeapon(wep)
	else
		wep = LocalPlayer():GetWeapon(cl_defaultweapon:GetString())

		if IsValid(wep) then
			input.SelectWeapon(wep)
		else
			local _
			_, wep = next(LocalPlayer():GetWeapons())

			if IsValid(wep) then
				input.SelectWeapon(wep)
			end
		end
	end
end

function SWEP:Deploy()
	local self2 = GetTable(self)
	if WEAPON.Clip1(self) <= 0 then
		if self2.Ammo1(self) <= 0 then
			if ENTITY.GetOwner(self):IsPlayer() then
				if CLIENT and not sp then
					self2.SwitchToPreviousWeapon(self)
				elseif SERVER and not nzombies then
					if sp then
						WEAPON.CallOnClient(self, "SwitchToPreviousWeapon", "")
						local ply = ENTITY.GetOwner(self)
						local classname = ENTITY.GetClass(self)
						timer.Simple(0, function() ply:StripWeapon(classname) end)
					else
						ENTITY.GetOwner(self):StripWeapon(ENTITY.GetClass(self))
						return
					end
				end
			end
		else
			self2.TakePrimaryAmmo(self, 1, true)
			WEAPON.SetClip1(self, 1)
		end
	end

	ENTITY.SetNW2Bool(self, "Underhanded", false)

	self2.oldang = ENTITY.GetOwner(self):EyeAngles()
	self2.anga = Angle()
	self2.angb = Angle()
	self2.angc = Angle()

	self2.CleanParticles(self)

	return BaseClass.Deploy(self)
end

function SWEP:ChoosePullAnim()
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end

	if self2.Callback.ChoosePullAnim then
		self2.Callback.ChoosePullAnim(self)
	end

	if ENTITY.GetOwner(self):IsPlayer() then
		ENTITY.GetOwner(self):SetAnimation(PLAYER_RELOAD)
	end

	self2.SendViewModelAnim(self, ACT_VM_PULLPIN)

	if sp then
		WEAPON.CallOnClient(self, "AnimForce", ACT_VM_PULLPIN)
	end

	return true, ACT_VM_PULLPIN
end

function SWEP:ChooseShootAnim()
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end

	if self2.Callback.ChooseShootAnim then
		self2.Callback.ChooseShootAnim(self)
	end

	if ENTITY.GetOwner(self):IsPlayer() then
		ENTITY.GetOwner(self):SetAnimation(PLAYER_ATTACK1)
	end

	local tanim = ENTITY.GetNW2Bool(self, "Underhanded", false) and self2.SequenceEnabled[ACT_VM_RELEASE] and ACT_VM_RELEASE or ACT_VM_THROW
	self2.SendViewModelAnim(self, tanim)

	if sp then
		WEAPON.CallOnClient(self, "AnimForce", tanim)
	end

	return true, tanim
end

function SWEP:ThrowStart()
	if WEAPON.Clip1(self) <= 0 then return end

	local self2 = GetTable(self)
	local success, tanim, animType = self2.ChooseShootAnim(self)

	local delay = ENTITY.GetNW2Bool(self, "Underhanded", false) and self2.Delay_Underhand or self2.Delay
	self2.ScheduleStatus(self, TFA.Enum.STATUS_GRENADE_THROW, delay)

	if success then
		self2.LastNadeAnim = tanim
		self2.LastNadeAnimType = animType
		self2.LastNadeDelay = delay
	end
end

function SWEP:Throw()
	if WEAPON.Clip1(self) <= 0 then return end
	local self2 = GetTable(self)
	self2.SetStatRawL(self, "Primary.ProjectileVelocity", (ENTITY.GetNW2Bool(self, "Underhanded", false) and self2.Velocity_Underhand) or (self2.Velocity or 550))
	self2.ClearStatCache(self, "Primary.ProjectileVelocity")

	self2.TakePrimaryAmmo(self, 1)
	self2.ShootBulletInformation(self)

	if self2.LastNadeAnim then
		local len = self2.GetActivityLength(self, self2.LastNadeAnim, true, self2.LastNadeAnimType)
		self2.ScheduleStatus(self, TFA.Enum.STATUS_GRENADE_THROW_WAIT, len - (self2.LastNadeDelay or len))
	end
end

function SWEP:Think2(...)
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end

	local stat = self2.GetStatus(self)

	-- This is the best place to do this since Think2 is called inside FinishMove
	-- self:SetNW2Bool("Underhanded", self.AllowUnderhanded and self:KeyDown(IN_ATTACK2))

	local statusend = CurTime() >= self2.GetStatusEnd(self)

	if stat == TFA.Enum.STATUS_GRENADE_PULL and statusend then
		stat = TFA.Enum.STATUS_GRENADE_READY
		self2.SetStatus(self, stat, math.huge)
	end

	if stat == TFA.Enum.STATUS_GRENADE_READY and (ENTITY.GetOwner(self):IsNPC() or not self2.KeyDown(self, IN_ATTACK2) and not self2.KeyDown(self, IN_ATTACK)) then
		self2.ThrowStart(self)
	end

	if stat == TFA.Enum.STATUS_GRENADE_THROW and statusend then
		self2.Throw(self)
	end

	if stat == TFA.Enum.STATUS_GRENADE_THROW_WAIT and statusend then
		self2.Deploy(self)
	end

	return BaseClass.Think2(self, ...)
end

function SWEP:PullStart(secondary)
	if WEAPON.Clip1(self) <= 0 then return end

	local self2 = GetTable(self)
	ENTITY.SetNW2Bool(self, "Underhanded", secondary and self2.AllowUnderhanded)

	local _, tanim = self2.ChoosePullAnim(self)

	self2.ScheduleStatus(self, TFA.Enum.STATUS_GRENADE_PULL, self2.GetActivityLength(self, tanim))
end

function SWEP:PrimaryAttack()
	local self2 = GetTable(self)
	if not self2.CanPrimaryAttack(self) then return end

	self2.PrePrimaryAttack(self)

	if hook.Run("TFA_PrimaryAttack", self) then return end

	self2.PullStart(self, false)

	self2.PostPrimaryAttack(self)
	hook.Run("TFA_PostPrimaryAttack", self)
end

function SWEP:SecondaryAttack()
	local self2 = GetTable(self)
	if not self2.CanSecondaryAttack(self) then return end

	self2.PreSecondaryAttack(self)

	if hook.Run("TFA_SecondaryAttack", self) then return end

	self2.PullStart(self, true)

	self2.PostSecondaryAttack(self)
	hook.Run("TFA_PostSecondaryAttack", self)
end

function SWEP:Reload()
	local self2 = GetTable(self)
	if WEAPON.Clip1(self) <= 0 and self2.OwnerIsValid(self) and self2.CanFire(self) then
		self2.Deploy(self)
	end
end

function SWEP:CanFire() -- what
	return self:CanPrimaryAttack()
end

function SWEP:ChooseIdleAnim(...)
	if self:GetStatus() == TFA.Enum.STATUS_GRENADE_READY then return end
	return BaseClass.ChooseIdleAnim(self, ...)
end

SWEP.CrosshairConeRecoilOverride = .05

TFA.FillMissingMetaValues(SWEP)

