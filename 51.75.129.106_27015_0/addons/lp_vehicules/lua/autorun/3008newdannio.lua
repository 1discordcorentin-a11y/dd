-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/3008newdannio.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Peugeot 3008 2021",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "MADE FOR QUENTIN AS A COMMISSION, DO NOT STEAL OR TIP ANY FILES OR I'LL TERMINATE YOU.",
				Model =	"models/dannio/3008new.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/3008new.txt"
					    }
}

list.Set( "Vehicles", "dannio_2021_peugeot_3008", V )


