-- oink.industries
-- lua source: addons/kvn_bucheron/lua/weapons/fw_carry/shared.lua





local FW = ForestWorks

SWEP.PrintName = FW.L("wep_carry")
SWEP.Category = FW.L("category")
SWEP.Author = "ForestWorks"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.DisableDuplicator = true

SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 0



SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.HoldKind = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.IsForestWorksCarry = true

function SWEP:SetupDataTables()
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldKind)
end

function SWEP:Deploy()
	return true
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
end

function SWEP:ShouldDropOnDie()
	return false
end

