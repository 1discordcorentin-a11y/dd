-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4nou_vw_touran.lua
local V = {

				Name =	"Volkswagen Touran",
				Class = "prop_vehicle_jeep",
				Category = "W4nou",


				Author = "W4nou",
				Information = "vroom vroom",
				Model =	"models/w4nou/vw_touran.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/w4nou/vw_touran.txt"
					    }
}

list.Set( "Vehicles", "w4nou_vw_touran", V )
