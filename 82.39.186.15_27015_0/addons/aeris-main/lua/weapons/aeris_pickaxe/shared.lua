-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_pickaxe/shared.lua
SWEP.PrintName = "Pioche"
SWEP.Author = "Aeris"
SWEP.Instructions = "Clique gauche pour miner"
SWEP.Category = "Aeris - Farm"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.UseHands = true
SWEP.ViewModel = "models/aeris/props/pioche_vue/pioche_vue.mdl"
SWEP.WorldModel = "models/aeris/props/pioche/pioche.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.HoldType = "melee2"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "SwingStart")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlayViewSequence(name, speed)
	local owner = self:GetOwner()
	local viewModel = IsValid(owner) and owner:GetViewModel()
	if not IsValid(viewModel) then return end

	local sequence = viewModel:LookupSequence(name)
	if sequence < 0 then return end

	viewModel:SendViewModelMatchingSequence(sequence)
	viewModel:SetPlaybackRate(speed)
end

function SWEP:Deploy()
	self:PlayViewSequence("draw", Aeris.Farm.Pickaxe.DrawSpeed)

	return true
end

function SWEP:PlaySwing(owner)
	if owner:LookupSequence(Aeris.Farm.Pickaxe.Swing.Sequence) < 0 then
		owner:SetAnimation(PLAYER_ATTACK1)
		return
	end

	self:SetSwingStart(CurTime())
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + Aeris.Farm.Pickaxe.HitDelay)

	local owner = self:GetOwner()
	local bonus = SERVER and self:GetDropBonus(owner)
	if SERVER and not bonus then return end

	self:EmitSound("Weapon_Crowbar.Single", 60)
	self:PlayViewSequence("hit", Aeris.Farm.Pickaxe.HitSpeed)
	self:PlaySwing(owner)

	if SERVER then self:QueueStrike(owner, bonus) end
end

function SWEP:SecondaryAttack()
end

