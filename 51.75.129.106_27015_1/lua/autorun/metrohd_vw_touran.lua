-- oink.industries
-- lua source: lua/autorun/metrohd_vw_touran.lua
local V = {
	-- Required information
	Name = "VW Touran",
	Model = "models/metrohd/vw_touran.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/vw_touran.txt"
	}
}
list.Set( "Vehicles", "metrohd_vw_touran", V )
