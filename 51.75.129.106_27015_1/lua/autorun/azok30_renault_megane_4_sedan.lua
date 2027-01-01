-- oink.industries
-- lua source: lua/autorun/azok30_renault_megane_4_sedan.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Renault Megane 4 Sedan",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/renault_megane_4_sedan.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/renault_megane_4_sedan.txt"
					    }
}

list.Set( "Vehicles", "azok30_renault_megane_4_sedan", V )
