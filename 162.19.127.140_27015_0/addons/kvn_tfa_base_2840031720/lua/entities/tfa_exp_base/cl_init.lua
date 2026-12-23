-- oink.industries
-- lua source: addons/kvn_tfa_base_2840031720/lua/entities/tfa_exp_base/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:IsTranslucent()
	return true
end
