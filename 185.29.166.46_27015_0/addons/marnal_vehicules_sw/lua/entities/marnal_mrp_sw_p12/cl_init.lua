-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_p12/cl_init.lua
include("shared.lua")
function ENT:OnFrame()
	local FT = RealFrameTime()
	self:AnimRadar(FT)
end
function ENT:AnimRadar( frametime )
	local RPM = 120
	self.RPM = self.RPM and (self.RPM + RPM * frametime * 0.5) or 0

	self:ManipulateBoneAngles( 1, Angle(0,self.RPM,0) )
	self:InvalidateBoneCache()
end

