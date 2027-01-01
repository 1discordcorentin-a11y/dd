-- oink.industries
-- lua source: lua/autorun/azok30_peugeot_508_sw.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Peugeot 508 SW",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/peugeot_508_sw.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/peugeot_508_sw.txt"
					    }
}

list.Set( "Vehicles", "azok30_peugeot_508_sw", V )

