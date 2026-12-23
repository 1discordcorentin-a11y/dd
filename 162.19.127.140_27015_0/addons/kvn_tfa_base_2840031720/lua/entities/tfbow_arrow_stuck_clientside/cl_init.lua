-- oink.industries
-- lua source: addons/kvn_tfa_base_2840031720/lua/entities/tfbow_arrow_stuck_clientside/cl_init.lua
include("shared.lua")

function ENT:Draw()
	if IsValid( self:GetParent() ) then
		self:GetParent():SetupBones()
	end
	self:SetupBones()
	self:DrawModel()
end
