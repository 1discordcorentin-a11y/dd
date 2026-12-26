-- oink.industries
-- lua source: addons/military_stuff/lua/weapons/weapon_trenchwhistle/shared.lua
if SERVER then AddCSLuaFile() end

if CLIENT then
	SWEP.PrintName			= "Trench Whistle"
	SWEP.Author				= "Micro"
	SWEP.Slot				= 1
	SWEP.SlotPos			= 1
end

SWEP.Category				= "Other"
SWEP.ViewModelFlip			= false
SWEP.ViewModelFOV			= 65

SWEP.Spawnable				= true
SWEP.AdminOnly				= false
SWEP.UseHands				= true
SWEP.DrawCrosshair			= false

SWEP.ViewModel				= "models/ufn/ww1/weapons/trenchwhistle/c_trenchwhistle.mdl"
SWEP.WorldModel				= "models/ufn/ww1/weapons/trenchwhistle/w_trenchwhistle.mdl"

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo		    = "none"
SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

function SWEP:Initialize()
	self:SetHoldType("slam")
end

local sound = "/ufn/ww1/weapons/trenchwhistle.wav"

-- Les trois timers du sifflet rejouaient une animation sur `self.Weapon` sans
-- vérifier que l'arme existait encore. Une seconde (ou trois) plus tard, le
-- porteur a pu changer d'arme, mourir, ou tomber à terre -- lbdh_reanimation
-- range les armes du blessé -- et la table n'a plus de champ `Weapon` :
-- « attempt to index field 'Weapon' (a nil value) », remonté en jeu le 04/10.
-- `self.Weapon` est de toute façon l'ancien nom de `self` : l'arme EST l'entité.
local function Anim(wep, acte)
	if not IsValid(wep) then return end

	wep:SendWeaponAnim(acte)
end

function SWEP:Deploy()
	Anim(self, ACT_VM_DRAW)
	timer.Simple(1, function()
		Anim(self, ACT_VM_IDLE)
	end)
end

function SWEP:PrimaryAttack()
	local proprio = self:GetOwner()

	if IsValid(proprio) and proprio:IsPlayer() and ( self.lastUsed or CurTime() ) <= CurTime() then
		self.lastUsed = CurTime() + 3.16
		Anim(self, ACT_VM_PRIMARYATTACK)
		timer.Simple(.25, function()
			if IsValid(self) then self:EmitSound(sound) end
		end)
		timer.Simple(3.16, function()
			Anim(self, ACT_VM_IDLE)
		end)
	end
end

function SWEP:SecondaryAttack()
	local proprio = self:GetOwner()

	if IsValid(proprio) and proprio:IsPlayer() and ( self.lastUsed or CurTime() ) <= CurTime() then
		self.lastUsed = CurTime() + 3.16
		Anim(self, ACT_VM_PRIMARYATTACK)
		timer.Simple(.25, function()
			if IsValid(self) then self:EmitSound(sound) end
		end)
		timer.Simple(3.16, function()
			Anim(self, ACT_VM_IDLE)
		end)
	end
end

function SWEP:Reload()
	return
end

