-- oink.industries
-- lua source: addons/simfphys_lua_vehicles_base_771487490/lua/simfphys/client/damage.lua
local function damagedbackfire( length )
	local veh = net.ReadEntity()
	if not IsValid( veh ) then return end
	veh:Backfire( true )
end
net.Receive("simfphys_backfire", damagedbackfire)

