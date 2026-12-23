-- oink.industries
-- lua source: lua/autorun/azok30_renault_clio_4.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Renault Clio 4",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/renault_clio_4.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/renault_clio_4.txt"
					    }
}

list.Set( "Vehicles", "azok30_renault_clio_4", V )
