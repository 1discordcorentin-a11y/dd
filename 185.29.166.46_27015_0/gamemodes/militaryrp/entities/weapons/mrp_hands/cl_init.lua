-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_hands/cl_init.lua
include("shared.lua")

SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false

function SWEP:PreDrawViewModel()
	return true
end

function SWEP:DrawWorldModel()
end

