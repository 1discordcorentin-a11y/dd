-- oink.industries
-- lua source: addons/zeros_retrominingsystem/lua/entities/zrms_minecart/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Think()
	self:SetNextClientThink(CurTime())

	return true
end

