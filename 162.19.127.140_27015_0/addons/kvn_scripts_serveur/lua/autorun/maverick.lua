-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/maverick.lua
local V = {
			Name = "CAN AM Maverick", 
			Class = "prop_vehicle_jeep",
			Category = "RedWine Automobili",
			Author = "redwine",
			Information = "Driveable maverick by TASS",
			Model = "models/rwcars/maverick.mdl",

										
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/rwcars/maverick.txt"
							}
			}
list.Set("Vehicles", "maverick", V)
