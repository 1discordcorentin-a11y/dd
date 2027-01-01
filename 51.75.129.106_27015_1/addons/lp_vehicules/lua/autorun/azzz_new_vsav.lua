-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_new_vsav.lua
AddCSLuaFile()

local VehicleName = "VSAV NEW - Pompier"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
}

EMV.Auto = {
	{
		ID = "W4 - Mini Mercura Vega",
		Scale = 1,
		Pos = Vector( 0, 4, 92.5 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "W4 - Mercura Vega",
		Scale = 1,
		Pos = Vector( 0, -96, 92.5 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -9, 103, 21.6 ),
		Ang = Angle( 0, 275, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 9, 103, 21.6 ),
		Ang = Angle( 0, 265, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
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
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/rytrak/rmaster2017_vsav.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/rmaster2017_vsav.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "vsav2", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end


