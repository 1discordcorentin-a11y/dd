-- oink.industries
-- lua source: addons/darkrp-fire-system-weapons-dlc/lua/autorun/firedlc_darkrpadds.lua
function CH_FIRE_WeaponsDLC.DarkRPAdds()
	DarkRP.createEntity( "Gasoline Tank (Highly Explosive)", {
		ent = "ent_gas_tank",
		model = "models/props_junk/gascan001a.mdl",
		price = 200,
		max = 50,
		cmd = "/buygastank"
	})
end
hook.Add( "loadCustomDarkRPItems", "CH_FIRE_WeaponsDLC.DarkRPAdds", CH_FIRE_WeaponsDLC.DarkRPAdds )
