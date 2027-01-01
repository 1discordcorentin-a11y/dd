-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azok30_renault_midlum_300_fsr.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Renault Midlum 300 FSR",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/renault_midlum_300_fsr.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/renault_midlum_300_fsr.txt"
					    }
}

list.Set( "Vehicles", "azok30_renault_midlum_300_fsr", V )

