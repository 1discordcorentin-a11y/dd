-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/cybertruck_sgm.lua
local Category = "SGM Cars"

local V = {

				Name =	"2021 Tesla Cybertruck",
				Class = "prop_vehicle_jeep",
				Category = Category,


				Author = "SentryGunMan, Turn 10",
				Information = "vroom vroom",
				Model =	"models/sentry/cybertruck.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/sentry/cybertruck.txt"
					    }
}

list.Set( "Vehicles", "cybertruck_sgm", V )
