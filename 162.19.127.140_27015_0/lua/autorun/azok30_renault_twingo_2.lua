-- oink.industries
-- lua source: lua/autorun/azok30_renault_twingo_2.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Renault Twingo 2 RS",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/renault_twingo_2.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/renault_twingo_2.txt"
					    }
}

list.Set( "Vehicles", "azok30_renault_twingo_2", V )
