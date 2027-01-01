-- oink.industries
-- lua source: lua/autorun/masterconfigfv.lua
AddCSLuaFile()

local VehicleName = "Renault Master 2020 FeuVert"

local EMV = {}

EMV.Siren = 0
EMV.Skin = 1
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- car
	{ 2, 0 }, -- car
	{ 3, 1 }, -- license_plate
	{ 4, 0 }, -- antenna
	{ 5, 0 }, -- clamped1
	{ 6, 0 }, -- clamped2
	{ 7, 0 }, -- clamped3
	{ 8, 0 }, -- clamped4
	{ 9, 0 }, -- clamped5
	{ 10, 0 }, -- clamped6
	{ 11, 0 }, -- clamped7
	{ 12, 0 }, -- clamped8
	{ 13, 0 }, -- clamped9
}

EMV.SubMaterials = {
	["9"] = "models/w4nou/renault_master_2020/sub_black1"
}

EMV.Auto = {
	{
		ID = "Federal Signal Integrity SenCo",
		Scale = 1,
		Pos = Vector( 0, -109, 103 ),
		Ang = Angle( 0, 90, 0 )
	},
	{	
		ID = "Federal Signal Integrity SenCo",
		Scale = 1,
		Pos = Vector( 0, 10, 103 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 10, 110, 38 ),
		Ang = Angle( 0, -9, 0 ),
		Color1 = "AMBER",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -10, 110, 38 ),
		Ang = Angle( 0, 9, 0 ),
		Color1 = "AMBER",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 0, 112, 33 ),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "AMBER",
		Phase = "B"
	}
	
	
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
	Category = "ElyxiaRP",
	Author = "Adrien",
	Model = "models/w4nou/renault_master_2020.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_renault_master_2020.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_master_2020_feuvert_446432280", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

