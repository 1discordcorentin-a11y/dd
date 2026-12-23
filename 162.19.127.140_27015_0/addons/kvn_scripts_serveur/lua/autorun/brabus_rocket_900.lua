-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/brabus_rocket_900.lua
local V = {
			Name = "Brabus Rocket 900", 
			Class = "prop_vehicle_jeep",
			Category = "RedWine Automobili",
			Author = "redwine",
			Information = "Driveable brabus_rocket_900 by TASS",
			Model = "models/rwcars/brabus_rocket_900.mdl",

										
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/rwcars/brabus_rocket_900.txt"
							}
			}
list.Set("Vehicles", "brabus_rocket_900", V)
