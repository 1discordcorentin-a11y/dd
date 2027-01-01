-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/renault_master_pompier_rytrak.lua
-- ⚠️ Ne pas toucher le code ci-dessous, sous risque de ne plus voir le véhicule dans le jeu. ⚠️
-- ⚠️ Do not touch the code below, otherwise you may not see the vehicle in the game. ⚠️

RVEHICULE = RVEHICULE or {}

RVEHICULE["renault_master_pompier_rytrak"] = {
	Name = "Renault Master Pompiers de Paris",
	Model = "models/rytrak/renault_master_pompier_rytrak.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/renault_master_pompier_rytrak.txt" 
	}
}

list.Set( "Vehicles", "renault_master_pompier_rytrak", RVEHICULE["renault_master_pompier_rytrak"] )

