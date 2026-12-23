-- oink.industries
-- lua source: addons/zeros_retrominingsystem/lua/entities/zrms_bar/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

