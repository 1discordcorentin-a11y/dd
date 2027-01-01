-- oink.industries
-- lua source: lua/autorun/azok30_mercedes_classe_a_2019.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Mercedes-Benz Classe A 2019",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/mercedes_classe_a_2019.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/mercedes_classe_a_2019.txt"
					    }
}

list.Set( "Vehicles", "azok30_mercedes_classe_a_2019", V )
