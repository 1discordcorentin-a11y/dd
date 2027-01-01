-- oink.industries
-- lua source: lua/autorun/e63_taxi.lua
AddCSLuaFile()

local VehicleName = "Mercedes e63 Taxi G7"

local EMV = {}

local R = "RED"
local W = "WHITE"
local G = "GREEN"

EMV.Siren = 0
EMV.Skin = 5
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Volvo
}

EMV.Props = {
	{
		Model = "models/taxi_prop/taxi_prop.mdl",
		Scale = 0.40,
		Pos = Vector( 0, 0, 70 ),
		Ang = Angle( 0, 0, 0),
	},
}


EMV.Meta = {
	free = {
		AngleOffset = -90,
		W = 2,
		H = 2,
		Sprite = "sprites/emv/square",
		Scale = 3
	},
		occupied = {
		AngleOffset = -90,
		W = 2,
		H = 2,
		Sprite = "sprites/emv/square",
		Scale = 3
	},
}


EMV.Positions = {

	 [1] = { Vector(-28.2, -112, 57.9), Angle(0,166,40), "rear_1" },
	 [2] = { Vector(28.2, -112, 57.9), Angle(0,194,4), "rear_2" },
	 
	 [3] = { Vector(-4, 0, 71), Angle(0,0,12), "occupied" },
	 [4] = { Vector(-4, 0, 71), Angle(0,0,12), "occupied" },	
	 
	 [5] = { Vector(4, 0, 71), Angle(0,0,0), "free" },
	 [6] = { Vector(4, 0, 71), Angle(0,0,0), "free" },	
}

EMV.Sections = {
	["rear"] = {
		{{1,R},{2,R},},
		{{1,R},},
		{{2,R},},
	},
	["occupied"] = {
		{ { 3, R, { 0, .1, 0 } }, { 4, R, { 0, .1, 0 } }, },
		{ { 3, R, { 0, .1, 0 } }, { 4, R, { 0, .1, 0 } }, }
	},
	["free"] = {
		{ { 5, G, { 0, .1, 0 } }, { 6, G, { 0, .1, 0 } }, },
		{ { 5, G, { 0, .1, 0 } }, { 6, G, { 0, .1, 0 } }, }
	},
}

EMV.Patterns = {
	["rear"] = {
		["alle"] = {
			1
		},
		["code2"] = {
			3,3,0,3,3,0,2,2,0,2,2,
		},
		["code3"] = {
			2,2,3,3,2,2,3,3,2,2,3,3,2,2,3,3,
			2,2,3,3,2,2,3,3,2,2,3,3,2,2,3,3,
		},
	},
	["occupied"] = {
		["code2"] = {
			1
		},
		["code3"] = {
			1
		}
	},
	["free"] = {
		["code2"] = {
			1
		},
		["code3"] = {
			1
		}
	},
}

EMV.Sequences = {
	Sequences = {
		{ Name = "FREE", Stage = "M2", Components = {["rear"] = "code2", ["free"] = "code2",}, Disconnect = {} },
		{ Name = "OCCUPIED", Stage = "M3", Components = {["rear"] = "code3", ["occupied"] = "code3",}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "LEFT", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "RIGHT", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Karime Vehicules",
	Author = "Karime Klein™",
	Model = "models/tdmcars/mer_e63.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/tdmcars/mere63.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

