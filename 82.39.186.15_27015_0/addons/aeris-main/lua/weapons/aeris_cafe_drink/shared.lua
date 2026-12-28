-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_cafe_drink/shared.lua
local CFG = Aeris.Cafe.Config

SWEP.PrintName = "Boisson chaude"
SWEP.Author = "Aeris"
SWEP.Instructions = "Clic gauche pour boire, clic droit pour ranger"
SWEP.Category = "Aeris - Dresseur"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.ViewModelFOV = 54
SWEP.WorldModel = CFG.CupModel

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
SWEP.HoldType = "normal"

local RAISE_TIME = 0.6
local CLICK_DELAY = 0.5

function SWEP:SetupDataTables()
	self:NetworkVar("String", 0, "Drink")
	self:NetworkVar("Float", 0, "DrinkStart")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:DrawShadow(false)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)

	return true
end

function SWEP:Holster()
	self:SetDrinkStart(0)

	return true
end

function SWEP:GetDrinkState()
	if self:GetDrinkStart() == 0 then return 0, 1 end

	local flTime = CurTime() - self:GetDrinkStart()
	local flLift = math.Clamp(math.min(flTime, CFG.DrinkTime - flTime) / RAISE_TIME, 0, 1)
	local flDrunk = math.Clamp((flTime - RAISE_TIME) / (CFG.DrinkTime - RAISE_TIME * 2), 0, 1)

	return math.ease.InOutSine(flLift), 1 - flDrunk
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + CLICK_DELAY)
	if CLIENT or self:GetDrinkStart() > 0 then return end

	Aeris.Cafe:StartDrinking(self:GetOwner(), self)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + CLICK_DELAY)
	if CLIENT or self:GetDrinkStart() > 0 then return end

	Aeris.Cafe:PutAway(self:GetOwner())
end

function SWEP:Reload()
end

