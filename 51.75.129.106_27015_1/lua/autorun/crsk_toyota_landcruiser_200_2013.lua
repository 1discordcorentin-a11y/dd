-- oink.industries
-- lua source: lua/autorun/crsk_toyota_landcruiser_200_2013.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk Autos"

local V = {
	-- Required information
	Name = "Toyota Land Cruiser 200 '13",
	Model = "models/crsk_autos/toyota/landcruiser_200_2013.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_toyota_landcruiser_200_2013.txt"
	}
}
list.Set( "Vehicles", "crsk_toyota_landcruiser_200_2013", V )

local V = {
	-- Required information
	Name = "Toyota Land Cruiser 200 '13 Black Edition",
	Model = "models/crsk_autos/toyota/landcruiser_200_2013_black.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_toyota_landcruiser_200_2013_black.txt"
	}
}
list.Set( "Vehicles", "crsk_toyota_landcruiser_200_2013_black", V )
