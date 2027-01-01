-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/renault_trafic.lua
local V = {
	-- Required information
	Name = "Renault Trafic 3 P",
	Model = "models/rytrak/renault_trafic.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	-- Optional information
	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/renault_trafic_p.txt"
	}
}
list.Set( "Vehicles", "renault_trafic_p", V )
