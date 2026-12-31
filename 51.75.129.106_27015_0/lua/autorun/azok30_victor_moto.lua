-- oink.industries
-- lua source: lua/autorun/azok30_victor_moto.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Moto",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/victor_moto.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/victor_moto.txt"
					    }
}

list.Set( "Vehicles", "azok30_victor_moto", V )
