-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_heal_base.lua
-- Base for consumable heals bought at the vending machine. Left click: heal, then the item is used up.
-- View model is the GMod medkit as a placeholder until real models exist.
AddCSLuaFile()

SWEP.PrintName = "Soin"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = "models/weapons/w_medkit.mdl"
SWEP.UseHands = true
SWEP.HoldType = "slam"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HealAmount = 10
SWEP.UseSound = "items/smallmedkit1.wav"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	self:SetNextPrimaryFire(CurTime() + 1)
	if CLIENT then return end

	if owner:Health() >= owner:GetMaxHealth() then
		owner:EmitSound("items/medshotno1.wav")
		return
	end

	hook.Run("JailBreak:HealUsed", owner, self.PrintName, owner:Health(), self.HealAmount) -- logs
	owner:SetHealth(math.min(owner:GetMaxHealth(), owner:Health() + self.HealAmount))
	owner:EmitSound(self.UseSound)
	owner:StripWeapon(self:GetClass())
end

function SWEP:SecondaryAttack() end

