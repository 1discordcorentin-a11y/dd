-- oink.industries
-- lua source: lua/autorun/metrohd_merc_v.lua
local V = {
	-- Required information
	Name = "Mercedes-Benz V-Class",
	Model = "models/metrohd/merc_v.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/merc_v.txt"
	}
}
list.Set( "Vehicles", "metrohd_merc_v", V )
