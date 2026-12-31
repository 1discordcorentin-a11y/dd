-- oink.industries
-- lua source: lua/autorun/azok30_peugeot_expert_2017.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Peugeot Expert 2017",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/peugeot_expert_2017.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/peugeot_expert_2017.txt"
					    }
}

list.Set( "Vehicles", "azok30_peugeot_expert_2017", V )
