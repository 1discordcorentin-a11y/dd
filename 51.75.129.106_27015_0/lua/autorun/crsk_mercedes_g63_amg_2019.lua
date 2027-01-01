-- oink.industries
-- lua source: lua/autorun/crsk_mercedes_g63_amg_2019.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk Autos"


local V = {
	-- Required information
	Name = "Mercedes-AMG G 63 '19",
	Model = "models/crsk_autos/mercedes-benz/g63_amg_2019.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_mercedes_g63_amg_2019.txt"
	}
}
list.Set( "Vehicles", "crsk_mercedes_g63_amg_2019", V )

local V = {
	-- Required information
	Name = "Mercedes-AMG G 63 '19 Black Edition",
	Model = "models/crsk_autos/mercedes-benz/g63_amg_2019_black.mdl",
	Class = PrVeh,
	Category = Cat,

	-- Optional information
	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_mercedes_g63_amg_2019.txt"
	}
}
list.Set( "Vehicles", "crsk_mercedes_g63_amg_2019_black", V )


