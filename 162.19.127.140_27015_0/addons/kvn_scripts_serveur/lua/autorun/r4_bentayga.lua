-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/r4_bentayga.lua
local V = {

	Name = "Bentley Bentayga",
	Model = "models/r4_vehicles/bentley/bentayga.mdl",
	Class = "prop_vehicle_jeep",
	Category = "R4 Vehicles",


	Author = "Raccoon Brother",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/r4_vehicles/r4_bentayga.txt"
	}
}
list.Set( "Vehicles", "r4_bentayga", V )
