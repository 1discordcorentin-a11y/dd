-- oink.industries
-- lua source: lua/autorun/renaultmaster_rytrak.lua
local Category = "Rytrak Cars"

local V = {
				// Required information
				Name =	"Renault Master",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Rytrak",
				Information = "",
				Model =	"models/rytrak/renaultmaster.mdl",
 
                                           

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/rytrak/renaultmaster.txt"
					    }
}

list.Set( "Vehicles", "renaultmaster_rytrak", V )
