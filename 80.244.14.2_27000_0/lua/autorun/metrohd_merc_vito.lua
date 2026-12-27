-- oink.industries
-- lua source: lua/autorun/metrohd_merc_vito.lua
local V = {
	-- Required information
	Name = "Mercedes-Benz Vito",
	Model = "models/metrohd/merc_vito.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/merc_v.txt"
	}
}
list.Set( "Vehicles", "metrohd_merc_vito", V )
