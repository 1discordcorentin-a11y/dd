-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_pvp_raid.lua
local V = {
	Name = "PVP - RAID",
	Model = "models/w4nou/pvp_raid.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - RAID",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/w4_pvp_raid.txt"
	}
}
list.Set( "Vehicles", "w4_pvp_raid", V )
