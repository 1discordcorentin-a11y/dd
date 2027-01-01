-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_policia_nacional_photon.lua
AddCSLuaFile()

local VehicleName = "Citroen Jumpy - Policia Nacional"

local EMV = {}

EMV.Siren = "w4nou_espagnol_policia"
EMV.Skin = 11
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- bumper
	{ 2, 0 }, -- roof_galerie
	{ 3, 0 }, -- license_plate
	{ 4, 0 }, -- clamped1
	{ 5, 0 }, -- clamped2
	{ 6, 0 }, -- clamped3
	{ 7, 0 }, -- clamped4
	{ 8, 0 }, -- clamped5
	{ 9, 0 }, -- clamped6
	{ 10, 0 }, -- clamped7
	{ 11, 0 }, -- clamped8
	{ 12, 0 }, -- clamped9
	{ 13, 0 }, -- clamped10
	{ 14, 0 }, -- clamped11
	{ 15, 0 }, -- clamped12
	{ 16, 0 }, -- clamped13
}

EMV.Auto = {
	{
		ID = "Isae Arcus",
		Scale = 1.05,
		Pos = Vector( 0, -5, 86.75 ),
		Ang = Angle( -2, -90, 0 )
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 16, -90, 83.3 ),
		Ang = Angle( -2, 180, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 25.5, -90, 82.7 ),
		Ang = Angle( -5, 180, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
		{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -16, -90, 83.3 ),
		Ang = Angle( 2, 180, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -25.5, -90, 82.7 ),
		Ang = Angle( 5, 180, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
		{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -42, 75.5, 44.5 ),
		Ang = Angle( 0, 85, 0 ),
		Color1 = "BLUE"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 42, 75.5, 44.5 ),
		Ang = Angle( 0, -85, 0 ),
		Color1 = "BLUE"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 10, 102, 42.15 ),
		Ang = Angle( 0, -5, 0 ),
		Color1 = "WHITE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 20, 100.5, 42.25 ),
		Ang = Angle( 0, -12.5, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -10, 102, 42.15 ),
		Ang = Angle( 0, 5, 0 ),
		Color1 = "WHITE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -20, 100.5, 42.25 ),
		Ang = Angle( 0, 12.5, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CRUISE", Stage = "C", Components = {}, Disconnect = {} },
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "WARN", Stage = "W", Components = {}, Disconnect = {} },
		{ Name = "LEFT", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "RIGHT", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "citroen_jumpy_-_policia_nacional_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

