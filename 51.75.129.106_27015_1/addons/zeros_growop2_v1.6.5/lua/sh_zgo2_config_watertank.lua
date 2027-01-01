-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_watertank.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Watertanks = {}
zgo2.config.Watertanks_ListID = zgo2.config.Watertanks_ListID or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

local function AddWatertank(data)
	local PlantID = table.insert(zgo2.config.Watertanks,data)
	zgo2.config.Watertanks_ListID[data.uniqueid] = PlantID
	return PlantID
end

AddWatertank({
	uniqueid = "4z24zhdafdasf",
	class = "zgo2_watertank",
	name = zgo2.language[ "Watertank - Small" ],
	mdl = "models/zerochain/props_growop2/zgo2_watertank_small.mdl",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

	price = 1000,

	// How much water can it hold
	Capacity = 2000,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

	// How fast does it refill
	RefillRate = 25,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

	UIPos = {
		vec = Vector(0, 17, 34),
		ang = Angle(0, 180, 90),
		scale = 0.02,
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

AddWatertank({
	uniqueid = "fkljfi4i4i33i",
	class = "zgo2_watertank",
	name = zgo2.language[ "Watertank - Big" ],
	mdl = "models/zerochain/props_growop2/zgo2_watertank.mdl",
	price = 2000,
	Capacity = 10000,
	RefillRate = 50,
	jobs = zgo2.config.Jobs.Pro,
	UIPos = {
		vec = Vector(0, 54, 50),
		ang = Angle(0, 180, 90),
		scale = 0.05,
	}
})

