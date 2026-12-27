-- oink.industries
-- lua source: lua/autorun/ravpm.lua
AddCSLuaFile()

local VehicleName = "Toyota RAV4 Police Municipale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 4
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- refract
	{ 2, 1 }, -- clearglass
	{ 3, 0 }, -- Roof
	{ 4, 0 }, -- American spec (back decoration)
	{ 5, 1 }, -- Skin glass
	{ 6, 0 }, -- clamped1
	{ 7, 0 }, -- clamped2
	{ 8, 0 }, -- clamped3
	{ 9, 0 }, -- clamped4
	{ 10, 0 }, -- clamped5
	{ 11, 0 }, -- clamped6
	{ 12, 0 }, -- clamped7
	{ 13, 0 }, -- clamped8
	{ 14, 0 }, -- clamped9
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = 0.79,
		Pos = Vector( 0, -15, 79 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 13.5, 106, 35 ),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -13.5, 106, 35 ),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	}
}

EMV.Props = {
	{
		Model = "models/w4nou/mercura_css4_lite.mdl",
		Scale = 0.8,
		Pos = Vector( 10, 27.5, 50),
		Ang = Angle( 0, 0, -30),
		Skin = 1,
		BodyGroups = {
			{ 0, 0 },
			{ 1, 0 },
			{ 2, 0 },
			{ 3, 1 },
		},
		Color = Color( 142, 142, 142 )
	},
	{
		Model = "models/w4nou/stop_stick_police.mdl",
		Scale = 0.7,
		Pos = Vector( 0, -73, 59),
		Ang = Angle( 0, 0, 0),
		Skin = 1,
		BodyGroups = {
			{ 0, 0 },
			{ 1, 0 },
			{ 2, 0 },
			{ 3, 1 },
		},
		Color = Color( 255, 255, 255 )
	},
	{
		Model = "models/w4nou/pare_soleil.mdl",
		Scale = 0.7,
		Pos = Vector( 18, 13, 66),
		Ang = Angle( 0, 0, 0),
		Skin = 0,
		BodyGroups = {
			{ 0, 0 },
			{ 1, 0 },
			{ 2, 0 },
			{ 3, 0 },
		},
		Color = Color( 255, 255, 255 )
	},
}

EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "WARN 1", Stage = "W1", Components = {}, Disconnect = {} },
		{ Name = "WARN 2", Stage = "W2", Components = {}, Disconnect = {} },
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERSE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Tanmo's Vehicules",
	Author = "[ORP] Tanmo",
	Model = "models/dannio/rav4_19.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/dannio/rav4_19.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "tanmo_rav4_pm", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

