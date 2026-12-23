-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/2021_m5_competition.lua
local V = {
			Name = "2021 BMW M5 Competition", 
			Class = "prop_vehicle_jeep",
			Category = "RedWine Automobili",
			Author = "redwine",
			Information = "Driveable 2021_m5_competition by TASS",
			Model = "models/rwcars/2021_m5_competition.mdl",

										
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/rwcars/2021_m5_competition.txt"
							}
			}
list.Set("Vehicles", "2021_m5_competition", V)
