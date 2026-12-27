-- oink.industries
-- lua source: lua/autorun/x317_dannio.lua
local Category = "Dannio's Cars"

local V = {
				// Required information
				Name =	"BMW X3 2017",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "COÑETE",
				Model =	"models/dannio/x3.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/x3.txt"
					    }
}

list.Set( "Vehicles", "dannio_2017_bmw_x3", V )
