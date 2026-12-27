-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mim104/cl_init.lua
include("shared.lua")

function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	local Fold = self:GetFold()

	self:SetPoseParameter( "fold", self:QuickLerp( "fold", (Fold and 1 or 0), 10 ) )
end

