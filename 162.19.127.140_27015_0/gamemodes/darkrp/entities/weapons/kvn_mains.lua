-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/kvn_mains.lua












AddCSLuaFile()

SWEP.PrintName = "Mains"
SWEP.Author = "KAVEN"
SWEP.Instructions = "Rien en main : les bras le long du corps."
SWEP.Category = "KAVEN"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 0
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false



SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.HoldType = "normal"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
	function SWEP:ShouldDrawViewModel() return false end
	function SWEP:DrawWorldModel() end
	function SWEP:DrawWorldModelTranslucent() end
end

