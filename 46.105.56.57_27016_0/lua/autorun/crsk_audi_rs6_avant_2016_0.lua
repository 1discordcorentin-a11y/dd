-- oink.industries
-- lua source: lua/autorun/crsk_audi_rs6_avant_2016.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "Sunset EasyRP"


local V = {
	-- Required information
	Name = "Audi RS6 Avant Quattro '16",
	Model = "models/crsk_autos/audi/rs6_avant_2016.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_audi_rs6_avant_2016.txt"
	}
}
list.Set( "Vehicles", "crsk_audi_rs6_avant_2016", V )

