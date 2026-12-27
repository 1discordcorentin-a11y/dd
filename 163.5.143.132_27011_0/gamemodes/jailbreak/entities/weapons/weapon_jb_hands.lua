-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_hands.lua
-- Hands: an empty slot every role has, so nobody walks around with a tool always out.
-- Given first at loadout and selected on spawn. Does nothing, shows nothing, cannot be dropped.
AddCSLuaFile()

SWEP.PrintName = "Mains"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.JBKeep = true -- never dropped by the handcuffs (police/sv_police.lua)

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Deploy()
	return true
end

function SWEP:Holster()
	return true
end

function SWEP:DrawWorldModel() end
function SWEP:ShouldDrawViewModel() return false end

-- Never left on the floor
function SWEP:OnDrop()
	if SERVER then self:Remove() end
end

