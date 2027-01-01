-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_rack.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Racks = {}
zgo2.config.Racks_ListID = zgo2.config.Racks_ListID or {}

local function AddRack(data)
	local PlantID = table.insert(zgo2.config.Racks,data)
	zgo2.config.Racks_ListID[data.uniqueid] = PlantID
	return PlantID
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

AddRack({
	uniqueid = "fasdgalkj343",
	class = "zgo2_rack",
	name = zgo2.language[ "Rack" ],
	mdl = "models/zerochain/props_growop2/zgo2_rack01.mdl",
	price = 1000,
	jobs = zgo2.config.Jobs.Pro,
	PotPositions = {
		[ 1 ] = { Vector(30, 0, 12), Angle(0, -90, 0) },
		[ 2 ] = { Vector(-30, 0, 12), Angle(0, -90, 0) }
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 57ee05763e1c85b121867369e5e7684f39b805285390f4a706f251d7186fe2df

AddRack({
	uniqueid = "fsk48ffsf588",
	class = "zgo2_rack",
	name = zgo2.language[ "Rack" ],
	mdl = "models/zerochain/props_growop2/zgo2_rack.mdl",
	price = 2000,
	jobs = zgo2.config.Jobs.Pro,
	PotPositions = {
		[ 1 ] = { Vector(30, 30, 12), Angle(0, -90, 0) },
		[ 2 ] = { Vector(-30, 30, 12), Angle(0, -90, 0) },
		[ 3 ] = { Vector(30, 0, 41), Angle(0, -90, 0) },
		[ 4 ] = { Vector(-30, 0, 41), Angle(0, -90, 0) },
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

