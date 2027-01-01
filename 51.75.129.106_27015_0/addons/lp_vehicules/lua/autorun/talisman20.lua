-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/talisman20.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Renault Talisman 2020",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "MADE FOR QUENTIN",
				Model =	"models/dannio/talisman.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/talisman.txt"
					    }
}

list.Set( "Vehicles", "dannio_2020_renault_talisman", V )
