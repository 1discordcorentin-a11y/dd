-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/landgrimp.lua
local V = {
	Name = "Land GRIMP",
	Model = "models/rytrak/landgrimp.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/landgrimp.txt"
	}
}
list.Set( "Vehicles", "landgrimp", V )
