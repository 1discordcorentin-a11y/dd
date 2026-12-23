-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/tdmcars_audi.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "TDM Cars"

local V = {
			Name = "Audi RS4 Avant", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Audi RS4 Avant by TheDanishMaster",
				Model = "models/tdmcars/aud_rs4avant.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/rs4avant.txt"
							}
			}
list.Set("Vehicles", "rs4avanttdm", V)

local V = {
			Name = "Audi R8", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Audi R8 by TheDanishMaster",
				Model = "models/tdmcars/audir8.mdl",
				KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/audir8.txt"
							}
			}
list.Set("Vehicles", "audir8tdm", V)




local V = {
			Name = "Audi S5", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Audi S5 by TheDanishMaster",
			Model = "models/tdmcars/s5.mdl",
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/s5.txt"
							}
			}
list.Set("Vehicles", "auds5tdm", V)


