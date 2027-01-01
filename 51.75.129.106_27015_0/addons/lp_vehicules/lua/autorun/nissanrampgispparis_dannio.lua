-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/nissanrampgispparis_dannio.lua
local Category = "Paris 75 Rôleplay"

local V = {
				Name =	"Nissan Navara GIGN 2019",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "ItzDannio25",
				Information = "made for Paris 75 Rôleplay",
				Model =	"models/dannio/lucifer/nissanramp.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/dannio/nissanramp.txt"
					    }
}

list.Set( "Vehicles", "dannio_gign_nissannavara_pariscity", V )

