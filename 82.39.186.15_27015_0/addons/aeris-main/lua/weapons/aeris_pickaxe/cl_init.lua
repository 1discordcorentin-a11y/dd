-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_pickaxe/cl_init.lua
include("shared.lua")

function SWEP:GetViewModelPosition(eyePos, eyeAng)
	local view = Aeris.Farm.Pickaxe.View
	local offset = Vector(view.Forward, -view.Right, view.Up)

	return LocalToWorld(offset, view.Angle, eyePos, eyeAng)
end

