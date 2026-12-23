-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/entities/zfs_fruitcup_base/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

