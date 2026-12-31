-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/remolquedanniolucifer.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "Paris 75 Rôleplay"


local V = {
			Name = "Remorque de barrières", 
			Class = PrVeh,
			Category = Cat,
			Author = "dannio",
			Information = "a",
			Model = "models/dannio/lucifer/remolque.mdl",		
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/dannio/lucifer/remolque.txt"
							}
			}
list.Set("Vehicles", "uinremoquedskdlcufier", V)

