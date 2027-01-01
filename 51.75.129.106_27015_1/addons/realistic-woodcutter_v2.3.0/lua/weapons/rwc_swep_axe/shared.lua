-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/weapons/rwc_swep_axe/shared.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/


AddCSLuaFile()

SWEP.PrintName = "RWC-Axe"
SWEP.Author = "Avatik & Jhon"
SWEP.Purpose = ""

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

SWEP.Category = "Realistic-WoodCutter"

SWEP.ViewModel = Model("models/wasted/wasted_uniserv_axe_c.mdl")
SWEP.WorldModel = Model("models/wasted/wasted_uniserv_axe_w.mdl")
SWEP.ViewModelFOV = 48
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Delay = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false

SWEP.HitDistance = 200
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function SWEP:Initialize() end

function SWEP:Deploy()
	self:SetHoldType("melee2")
	self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:PrimaryAttack()
	if not IsValid(self.Owner) then return end
	
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Weapon:SetNextPrimaryFire(CurTime() + 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009

	timer.Create("rwc_test", 0.8, 1, function()
		local ent = self:GetOwner():GetEyeTrace().Entity
		if not IsValid(ent) then return end

		if ent:GetClass() == "realistic_woodcutter_maintree" then
			if ent:GetPos():Distance(self.Owner:GetPos()) < 150 then 
				self.Weapon:EmitSound("ambient/misc/shutter2.wav")

				if SERVER then
					ent:TakeDamage(15, self:GetOwner(), self)
				end
			end 
		end
	end)
end

function SWEP:SecondaryAttack() end

if CLIENT then
	function SWEP:DrawWorldModel()
		local hand, offset, rotate 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

		if not IsValid(self.Owner) then
			self:DrawModel()
			return
		end

		hand = self.Owner:GetAttachment(self.Owner:LookupAttachment("anim_attachment_rh"))

		offset = hand.Ang:Right() * 0 + hand.Ang:Forward() * 0 + hand.Ang:Up() * -8

		hand.Ang:RotateAroundAxis(hand.Ang:Right(), 10)
		hand.Ang:RotateAroundAxis(hand.Ang:Forward(), 0)
		hand.Ang:RotateAroundAxis(hand.Ang:Up(), 0)

		self:SetRenderOrigin(hand.Pos + offset)
		self:SetRenderAngles(hand.Ang)

		self:DrawModel()

		if (CLIENT) then
			self:SetModelScale(1,1,1)
		end
	end
end

