-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/fa_yogi.lua
local V = {
	Name = "FA Yogi",
	Model = "models/rytrak/fa_yogi.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/fa_yogi.txt"
	}
}
list.Set( "Vehicles", "fa_yogi", V )
