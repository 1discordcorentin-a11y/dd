-- oink.industries
-- lua source: lua/autorun/azok30_renault_zoe.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Renault Zoe",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/renault_zoe.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/renault_zoe.txt"
					    }
}

list.Set( "Vehicles", "azok30_renault_zoe", V )
