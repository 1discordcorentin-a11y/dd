-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/galaxy16_dannio.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Ford Galaxy 2016",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "MADE FOR QUENTIN, DO NOT RIP OR STEAL",
				Model =	"models/dannio/galaxy16.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/galaxy16.txt"
					    }
}

list.Set( "Vehicles", "dannio_2016_ford_galaxy", V )
