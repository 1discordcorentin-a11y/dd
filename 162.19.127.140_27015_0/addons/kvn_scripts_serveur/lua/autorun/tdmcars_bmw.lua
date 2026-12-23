-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/tdmcars_bmw.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "TDM Cars"

local V = {
			Name = "BMW 340i", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster",
			Information = "A drivable BMW 340i by TheDanishMaster",
			Model = "models/tdmcars/bmw_340i.mdl",
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/bmw_340i.txt"
							}
			}
list.Set("Vehicles", "bmw_340itdm", V)



local V = {
			Name = "BMW 1M", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable BMW 1M by TheDanishMaster",
				Model = "models/tdmcars/bmw_1m.mdl",
				KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/bmw_1m.txt"
							}
			}
list.Set("Vehicles", "bmw1mtdm", V)








sound.Add( 
{
    name = "tdm_isetta_hithead",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 90,
	sound =	{ "vehicles/tdmcars/bmw_isetta/hithead_james.mp3", 
	"vehicles/tdmcars/bmw_isetta/hithead_james2.mp3", 
	"vehicles/tdmcars/bmw_isetta/hithead_richard.mp3",  
	"vehicles/tdmcars/bmw_isetta/hithead_richard2.mp3",  
	"","","","","","","","","","","","","","","","","",  
	"vehicles/tdmcars/bmw_isetta/hithead_richard3.mp3" }
} )
