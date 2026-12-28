-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_police_voltorbe/shared.lua
local CFG = Aeris.PoliceStun.Config

SWEP.PrintName = "Voltorbe de service"
SWEP.Author = "Aeris"
SWEP.Instructions = "Clic gauche pour lancer, clic droit pour sortir les menottes"
SWEP.Category = "Aeris - Police"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.ViewModelFOV = 54
SWEP.WorldModel = CFG.Model

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.HoldType = "grenade"

local REFUSE_DELAY = 0.6
local SECONDARY_DELAY = 0.5
local WINDUP_RATE = 1.4
local REFILL_DELAY = 0.7

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ThrowTime")
	self:NetworkVar("Float", 1, "RefillTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:DrawShadow(false)
end

function SWEP:Deploy()
	if SERVER then
		Aeris.PoliceStun.SyncCharges(self:GetOwner())
	end

	self:SetThrowTime(0)
	self:SetRefillTime(CurTime())
	self:SendWeaponAnim(ACT_VM_DRAW)

	return true
end

function SWEP:Holster()
	if SERVER and self:GetThrowTime() > 0 and IsValid(self:GetOwner()) then
		self:GetOwner():ResetAnimation()
	end

	self:SetThrowTime(0)

	return true
end

function SWEP:IsBallInHand()
	return self:GetThrowTime() > 0 or self:GetRefillTime() == 0
end

function SWEP:Refill()
	if self:GetRefillTime() == 0 or CurTime() < self:GetRefillTime() then return end
	if Aeris.PoliceStun.GetCharges(self:GetOwner()) < 1 then return end

	self:SetRefillTime(0)
	self:SendWeaponAnim(ACT_VM_DRAW)
end

function SWEP:PrimaryAttack()
	if self:GetThrowTime() > 0 then return end
	if self:GetRefillTime() > 0 and CurTime() < self:GetRefillTime() then return end

	local pOwner = self:GetOwner()
	if not self:CanThrow(pOwner) then
		self:SetNextPrimaryFire(CurTime() + REFUSE_DELAY)
		return
	end

	local tThrow = CFG.Throw
	self:SetNextPrimaryFire(CurTime() + tThrow.Cooldown)
	self:SetThrowTime(CurTime() + tThrow.Delay)
	self:SendWeaponAnim(ACT_VM_PULLBACK_HIGH)
	pOwner:GetViewModel():SetPlaybackRate(WINDUP_RATE)

	if CLIENT then return end

	pOwner:Animation(tThrow.Animation, {rateFloat = tThrow.AnimationRate, startFloat = 0, endFloat = 1, isLooped = false})
end

function SWEP:Think()
	self:Refill()
	if self:GetThrowTime() == 0 or CurTime() < self:GetThrowTime() then return end

	self:SetThrowTime(0)
	self:SetRefillTime(CurTime() + REFILL_DELAY)
	self:SendWeaponAnim(ACT_VM_THROW)

	if CLIENT then return end

	self:Launch(self:GetOwner())
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + SECONDARY_DELAY)
	if CLIENT or self:GetThrowTime() > 0 then return end

	Aeris.PoliceStun.TakeOutCuffs(self:GetOwner())
end

function SWEP:Reload()
end

