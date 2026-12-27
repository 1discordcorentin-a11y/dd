-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/entities/cardealer_garage/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if not KVS then
		return
	end

	KVS:SetNPCName( self, AdvCarDealer.L(67), 0xf494 )
end
