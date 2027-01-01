-- oink.industries
-- lua source: lua/autorun/azok30_peugeot_308_2.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Peugeot 308 2",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/peugeot_308_2.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/peugeot_308_2.txt"
					    }
}

list.Set( "Vehicles", "azok30_peugeot_308_2", V )
