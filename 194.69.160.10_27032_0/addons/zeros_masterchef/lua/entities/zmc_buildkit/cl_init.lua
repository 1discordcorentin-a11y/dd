-- oink.industries
-- lua source: addons/zeros_masterchef/lua/entities/zmc_buildkit/cl_init.lua
include("shared.lua")

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
end

