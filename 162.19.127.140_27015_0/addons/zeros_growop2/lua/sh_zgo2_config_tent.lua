-- oink.industries
-- lua source: addons/zeros_growop2/lua/sh_zgo2_config_tent.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Tents = {}
zgo2.config.Tents_ListID = zgo2.config.Tents_ListID or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

local function AddTent(data)
	local PlantID = table.insert(zgo2.config.Tents,data)
	zgo2.config.Tents_ListID[data.uniqueid] = PlantID
	return PlantID
end

AddTent({
	uniqueid = "4624vcsvfhfgv",
	class = "zgo2_tent",
	name = zgo2.language[ "Tent - Small" ],
	mdl = "models/zerochain/props_growop2/zgo2_tent01.mdl",
	price = 1000,
	lamps = {
		{Vector(0,0,69),Angle(0,0,0)}
	},

	pots = {
		{Vector(0,0,1),Angle(0,-90,0)}
	},
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

	battery_bg = {
		[1] = 0
	}
})

AddTent({
	uniqueid = "4621zhfhss",
	class = "zgo2_tent",
	name = zgo2.language[ "Tent - Big" ],
	mdl = "models/zerochain/props_growop2/zgo2_tent02.mdl",
	price = 2500,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	lamps = {
		{Vector(30,0,69),Angle(0,0,0)},
		{Vector(-29,0,69),Angle(0,0,0)},
	},

	pots = {
		{Vector(30,0,1),Angle(0,-90,0)},
		{Vector(-30,0,1),Angle(0,-90,0)},
	},
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	battery_bg = {
		[1] = 1,
		[2] = 0,
	}
})

