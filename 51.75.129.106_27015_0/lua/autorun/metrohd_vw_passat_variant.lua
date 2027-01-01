-- oink.industries
-- lua source: lua/autorun/metrohd_vw_passat_variant.lua
local V = {
	-- Required information
	Name = "VW Passat Variant R-Line",
	Model = "models/metrohd/vw_passat_variant.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/vw_passat_variant.txt"
	}
}
list.Set( "Vehicles", "metrohd_vw_passat_variant", V )
