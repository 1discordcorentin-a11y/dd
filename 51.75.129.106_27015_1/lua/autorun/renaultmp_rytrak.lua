-- oink.industries
-- lua source: lua/autorun/renaultmp_rytrak.lua
local Category = "Rytrak Cars"

local V = {
				// Required information
				Name =	"Renault Master VSAV",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Rytrak",
				Information = "",
				Model =	"models/rytrak/renaultmp.mdl",
 
                                           

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/rytrak/renaultmp.txt"
					    }
}

list.Set( "Vehicles", "renaultmp_rytrak", V )
