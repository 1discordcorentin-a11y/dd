-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_menottes/shared.lua
SWEP.PrintName = "Menottes"
SWEP.Author = "Aeris"
SWEP.Instructions = "Clic gauche pour menotter, clic droit pour libérer, recharger pour traîner"
SWEP.Category = "Aeris - Police"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.UseHands = true
SWEP.ViewModel = ""
SWEP.WorldModel = "models/aeris/props/pokeball/pokeball.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.HoldType = "normal"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:DrawShadow(false)
end

function SWEP:Deploy()
	return true
end

