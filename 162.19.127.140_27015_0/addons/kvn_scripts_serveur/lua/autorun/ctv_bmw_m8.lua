-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/ctv_bmw_m8.lua
local V = {

	Name = "BMW M8",
	Model = "models/ctvehicles/bmw/m8_f92.mdl",
	Class = "prop_vehicle_jeep",
	Category = "CTVehicles",


	Author = "CTV",
	Information = "i have exams",

	KeyValues = {
		vehiclescript = "scripts/vehicles/ctvehicles/ctv_bmw_m8.txt"
	}
}
list.Set( "Vehicles", "ctv_bmw_m8", V )
