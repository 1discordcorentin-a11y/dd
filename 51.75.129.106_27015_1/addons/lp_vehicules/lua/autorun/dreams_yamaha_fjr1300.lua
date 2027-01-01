-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/dreams_yamaha_fjr1300.lua

local function HandleAirboat( vehicle, player )
	return player:LookupSequence( "drive_airboat" )
end

local V = {
	Name = "Yamaha FJR1300", 
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Véhicules",
	Author = "Dreams et GA",
	Information = "Yamaha FJR1300",
	Model = "models/Dreams/yamaha_fjr1300.mdl",
	KeyValues = {
		vehiclescript	=	"scripts/vehicles/Dreams_fjr1300.txt"
	},
	Members = {
		HandleAnimation = HandleAirboat,
	}
}
list.Set("Vehicles", "Dreams_yamaha_fjr1300", V)
