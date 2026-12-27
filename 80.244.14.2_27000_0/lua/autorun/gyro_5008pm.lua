-- oink.industries
-- lua source: lua/autorun/gyro_5008pm.lua
AddCSLuaFile()

local VehicleName = "PM - 5008 police municipale "

local EMV = {}

EMV.Siren = "w4nou_pn"
EMV.Skin = 6
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Vega SIDE NO BACK",
		Scale = 1.03,
		Pos = Vector( 0, -10, 78.5 ),
		Ang = Angle( 0, 180, 3 ),
	},
    {
		ID = "Whelen Ion",
		Scale = 0.7,
		Pos = Vector( 12.5, 116.5, 28.5 ),
		Ang = Angle( 0, -6, 0 ),
        Color1 = "BLUE",
        Phase = "A",
	},
    {
		ID = "Whelen Ion",
		Scale = 0.7,
		Pos = Vector( -12, 116.5, 28.5 ),
		Ang = Angle( 0, 6, 0 ),
        Color1 = "BLUE",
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
	Category = "Laurent ",
	Author = "Laurent Teli",
	Model = "models/azok30/peugeot_5008_2018.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/peugeot_5008_2018.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "pm_-_5008_police_municipale__522021254", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

