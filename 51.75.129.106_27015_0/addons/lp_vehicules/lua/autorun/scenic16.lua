-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/scenic16.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Renault Grand Scenic 2016",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "MADE FOR PARISCITYRP",
				Model =	"models/dannio/grandscenic.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/grandscenic.txt"
					    }
}

list.Set( "Vehicles", "dannio_2016_renault_grand_scenic", V )
