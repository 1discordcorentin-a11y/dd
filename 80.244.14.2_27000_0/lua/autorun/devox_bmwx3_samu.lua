-- oink.industries
-- lua source: lua/autorun/devox_bmwx3_samu.lua
AddCSLuaFile()

local VehicleName = "BMW X3 SAMU"

local EMV = {}

EMV.Siren = "w4nou_samu"
EMV.Skin = 4
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- refract
	{ 2, 0 }, -- clearglass
	{ 3, 0 }, -- null
	{ 4, 1 }, -- Rims
	{ 5, 1 }, -- Front grill
	{ 6, 1 }, -- Skineable pillars and windows
	{ 7, 0 }, -- clamped1
	{ 8, 0 }, -- clamped2
	{ 9, 0 }, -- clamped3
	{ 10, 0 }, -- clamped4
	{ 11, 0 }, -- clamped5
	{ 12, 0 }, -- clamped6
	{ 13, 0 }, -- clamped7
	{ 14, 0 }, -- clamped8
	{ 15, 0 }, -- clamped9
	{ 16, 0 }, -- clamped10
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Vega",
		Scale = 0.93,
		Pos = Vector( 0, -15, 84.3 ),
		Ang = Angle( 0, 180, 3.8 ),
		BodyGroups = {
	{ 1, 0 },
	{ 2, 3 },
	{ 3, 0 },
	{ 4, 3 },
	},
	},
	{
		ID = "Whelen Ion",
		Scale = 0.95,
		Color1 = "BLUE",
		Phase = "B",
		Pos = Vector( 13.4, 103.8, 38 ),
		Ang = Angle( -90, 0, 0),
	},
	{
		ID = "Whelen Ion",
		Scale = 0.95,
		Color1 = "BLUE",
		Phase = "A",
		Pos = Vector( -13.4, 103.8, 38 ),
		Ang = Angle( 90, 0, 0),
	},
	{
		ID = "W4nou - Control Panel",
		Scale = 1,
		Pos = Vector( 4, 20.5, 51 ),
		Ang = Angle( 0, -6, -10),
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "<<<", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "<<>>", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = ">>>", Stage = "R", Components = {}, Disconnect = {} }
	}
}

EMV.Props = {
	{
		Model = "models/w4nou/antenne_antares.mdl",
		Scale = 1,
		Pos = Vector( 0, -63, 80 ),
		Ang = Angle( 0, 0, 10)
	},
	{
		Model = "models/w4nou/gruau_logo.mdl",
		Scale = 1.3,
		Pos = Vector( -19.5, -110, 55 ),
		Ang = Angle( 0, 172, 6),
		Color = Color( 200, 200, 200 ),
	},
	{
		Model = "models/w4nou/french_license_plate_front.mdl",
		Scale = 0.95,
		Pos = Vector( 0, 107.87, 27.5 ),
		Ang = Angle( 0, 0, -6),
	},
	{
		Model = "models/w4nou/french_license_plate_back.mdl",
		Scale = 0.55,
		Pos = Vector( 0, -110.3, 47.5 ),
		Ang = Angle( 0, 180, 17),
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Devox's Cars",
	Author = "Đevøx",
	Model = "models/dannio/x3.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/dannio/x3.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "bmw_x3_samu_85762233", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

