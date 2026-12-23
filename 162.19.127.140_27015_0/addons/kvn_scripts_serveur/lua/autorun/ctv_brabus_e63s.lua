-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/ctv_brabus_e63s.lua
local V = {

	Name = "Brabus E63S",
	Model = "models/ctvehicles/mercedes/w213_brabus.mdl",
	Class = "prop_vehicle_jeep",
	Category = "CTVehicles",


	Author = "CTV",
	Information = "pritty fast",

	KeyValues = {
		vehiclescript = "scripts/vehicles/ctvehicles/ctv_mercedes_w213_brabus.txt"
	}
}
list.Set( "Vehicles", "ctv_mercedes_w213_brabus", V )
