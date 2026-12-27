-- oink.industries
-- lua source: lua/autorun/azok30_citroen_berlingo_2017.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Citroen Berlingo 2017",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/citroen_berlingo_2017.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/citroen_berlingo_2017.txt"
					    }
}

list.Set( "Vehicles", "azok30_citroen_berlingo_2017", V )
