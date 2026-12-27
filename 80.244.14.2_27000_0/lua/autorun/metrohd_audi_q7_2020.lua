-- oink.industries
-- lua source: lua/autorun/metrohd_audi_q7_2020.lua
local V = {
	-- Required information
	Name = "Audi Q7 2020",
	Model = "models/metrohd/audi_q7_2020.mdl",
	Class = "prop_vehicle_jeep",
	Category = "MetroHD",

	-- Optional information
	Author = "MetroHD",
	Information = "Vr00m vr00m",

	KeyValues = {
		vehiclescript = "scripts/vehicles/metrohd/audi_q7_2020.txt"
	}
}
list.Set( "Vehicles", "metrohd_audi_q7_2020", V )
