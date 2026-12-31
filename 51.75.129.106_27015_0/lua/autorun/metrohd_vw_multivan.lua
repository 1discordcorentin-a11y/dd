-- oink.industries
-- lua source: lua/autorun/metrohd_vw_multivan.lua
local V = {
	-- Required information
	Name = "VW Multivan",
	Model = "models/metrohd/vw_multivan.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/vw_multivan.txt"
	}
}
list.Set( "Vehicles", "metrohd_vw_multivan", V )
