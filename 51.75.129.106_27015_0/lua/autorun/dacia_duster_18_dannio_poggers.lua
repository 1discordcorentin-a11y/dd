-- oink.industries
-- lua source: lua/autorun/dacia_duster_18_dannio_poggers.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"Dacia Duster 2018",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "don't you love when people pin point issues than themselves have also have? how ironic.",
				Model =	"models/dannio/duster18.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/duster18.txt"
					    }
}

list.Set( "Vehicles", "dannio_dacia_duster_18", V )
