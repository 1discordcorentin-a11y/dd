-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/crsk_aston_db11_2017.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "CrSk Autos"


local V = {

	Name = "Aston Martin DB11 2017",
	Model = "models/crsk_autos/aston_martin/db11_2017.mdl",
	Class = PrVeh,
	Category = Cat,


	Author = "CrushingSkirmish",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/crsk_autos/crsk_aston_db11_2017.txt"
	}
}
list.Set( "Vehicles", "crsk_aston_db11_2017", V )


