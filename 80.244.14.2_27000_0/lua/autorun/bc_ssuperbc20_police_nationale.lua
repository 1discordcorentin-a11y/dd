-- oink.industries
-- lua source: lua/autorun/bc_ssuperbc20_police_nationale.lua
AddCSLuaFile()

local VehicleName = "PN - SSUPERB20"

local EMV = {}

EMV.Siren = "dt_pn"
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- refract
	{ 2, 0 }, -- clearglass
	{ 3, 0 }, -- null
	{ 4, 0 }, -- Skineable Window
	{ 5, 0 }, -- clamped1
	{ 6, 0 }, -- clamped2
	{ 7, 0 }, -- clamped3
	{ 8, 0 }, -- clamped4
	{ 9, 0 }, -- clamped5
	{ 10, 0 }, -- clamped6
	{ 11, 0 }, -- clamped7
	{ 12, 0 }, -- clamped8
	{ 13, 0 }, -- clamped9
	{ 14, 0 }, -- clamped10
}

EMV.SubMaterials = {
    ["10"] = "models/berkeyz_creations/ssuperb20_policenationale_new/ssuperb20",
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Vega SIDE 1",
		Scale = 0.966,
		Pos = Vector( 0, -18, 83.3 ),
		Ang = Angle( 0, 180, 2 ),
		BodyGroups = {
			{ 2, 2 },
			{ 4, 3 },
		}
	},
    
	{
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( 31, 44, 55 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		BodyGroups = {
			{ 1, 1 },
		}
	},
	{
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( -31, 44, 55 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		BodyGroups = {
			{ 1, 1 },
		}
	},
    {
        ID = "Whelen Ion",
        Scale = 0.8, 
        Pos = Vector( -9, -124.8, 47 ),
        Ang = Angle( 0, 180, 0 ),
        Color1 = "BLUE", 
    },
    {
        ID = "Whelen Ion",
        Scale = 0.8, 
        Pos = Vector( 9, -124.8, 47 ),
        Ang = Angle( 0, 180, 0 ),
        Color1 = "BLUE", 
    },
}

EMV.Props = { 
	{ 
        Model = "models/w4nou/antenne.mdl",
        Pos = Vector( 0, -73, 76 ),
        Ang = Angle( 0, 90, 0 ),
        Scale = 1,
    },
	{
		Model = "models/w4nou/gps_balise.mdl",
        Scale = 1.4,
		Pos = Vector( 0, -58, 80.8 ),
		Ang = Angle( 1, -90, 0 ),
		Color = Color( 125, 127, 124 ),
    },
}

EMV.Sequences = {
	Sequences = {
		{ Name = "C2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "C3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "-----", Stage = "W", Components = {}, Disconnect = {} },
		{ Name = "<<<<<", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = ">>>>>", Stage = "R", Components = {}, Disconnect = {} },
		{ Name = "<<->>", Stage = "D", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Berkeyz | Creations",
	Author = "Berkeyz Creations",
	Model = "models/dannio/superbc.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/dannio/superbc.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "pn_-_ssuperb20_169767209", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

