-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_phone/shared.lua
SWEP.PrintName = "Téléphone Motisma"
SWEP.Author = "Aeris"
SWEP.Instructions = "Clic gauche pour utiliser, clic droit pour baisser"
SWEP.Category = "Aeris - Dresseur"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.UseHands = false
SWEP.ViewModel = "models/aeris/phone/phone.mdl"
SWEP.WorldModel = "models/aeris/phone/phone.mdl"
SWEP.ViewModelFOV = 54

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

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Case")
	self:NetworkVar("Int", 1, "Pose")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:DrawShadow(false)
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

