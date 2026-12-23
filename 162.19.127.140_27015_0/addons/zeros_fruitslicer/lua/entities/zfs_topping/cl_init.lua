-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/entities/zfs_topping/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Initialize()
end

