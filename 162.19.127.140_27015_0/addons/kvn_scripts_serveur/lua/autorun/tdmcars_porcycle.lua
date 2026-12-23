-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/tdmcars_porcycle.lua
local V = {
			Name = "Porsche Tricycle", 
			Class = "prop_vehicle_jeep",
			Category = "TDM Cars",
			Author = "TheDanishMaster",
			Information = "A drivable Porsche Tricycle by TheDanishMaster",
			Model = "models/tdmcars/por_tricycle.mdl",					
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/porcycle.txt"
							}
			}
list.Set("Vehicles", "porcycletdm", V)

