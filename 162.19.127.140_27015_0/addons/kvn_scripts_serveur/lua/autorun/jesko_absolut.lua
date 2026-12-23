-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/jesko_absolut.lua
local V = {
			Name = "Koeingsegg JESKO Absoluta", 
			Class = "prop_vehicle_jeep",
			Category = "RedWine Automobili",
			Author = "redwine",
			Information = "Driveable jesko_absolut by TASS",
			Model = "models/rwcars/jesko_absolut.mdl",

										
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/rwcars/jesko_absolut.txt"
							}
			}
list.Set("Vehicles", "jesko_absolut", V)
