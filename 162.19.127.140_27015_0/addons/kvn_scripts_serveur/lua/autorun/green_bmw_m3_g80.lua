-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/green_bmw_m3_g80.lua
local Category = "Green Cars"
local V = {
			Name = "BMW M3 G80",
			Model = "models/green/bmw/bmw_m3_g80.mdl",
			Class = "prop_vehicle_jeep",
			Category = Category,
			author = "Green",
			Information = "Fast Car",

			KeyValues = {
				vehiclescript	=	"scripts/vehicles/green/green_bmw_m3_g80.txt"
			}
			}
list.Set("Vehicles", "bmw_m3_g80", V )


