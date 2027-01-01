-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_duster_pompier.lua
AddCSLuaFile()

local VehicleName = "Duster - VLR - BSPP"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 5
EMV.SubMaterials = {
    ["11"] = "dannio/duster18/retro",
}
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- refract
	{ 2, 0 }, -- clearglass
	{ 3, 0 }, -- Null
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
	{ 15, 0 }, -- clamped11
}

EMV.Props = {
    {
        Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 0, -52, 81.2),
		Ang = Angle( -2, 90, 0 ),
        Scale = 1.1,
        Skin = 0,
        Color = Color( 225, 0, 0),
    },
    {
        Model = "models/w4nou/prise_vsav_5_marechal_2.mdl",
		Pos = Vector( -38, 50, 48),
		Ang = Angle( -25, 180, 0 ),
        Scale = 0.75,
        Skin = 0
    },
}

EMV.Auto = {
	{
        Color1 = "BLUE",
		ID = "Whelen Legacy Blue",
		Scale = 0.87,
		Pos = Vector( 0, -20, 83 ),
		Ang = Angle( 2, 90, 0 )
	},
    {
        ID = "W4nou - Control Panel",
        Scale = 0.8,
        Pos = Vector( 0, 33.8, 52.5),
        Ang = Angle( 0, -15, -10)
    },
	{
		Color1 = "BLUE",
        ID = "Whelen Ion",
        Scale = 0.8,
        Pos = Vector( 9.5, 102.32, 40),
        Ang = Angle( 0, -5, 10)
    },
	{
		Color1 = "BLUE",
        ID = "Whelen Ion",
        Scale = 0.8,
        Pos = Vector( -9.5, 102.32, 40),
        Ang = Angle( 0, 5, 10)
    },
	{
		Color1 = "BLUE",
        ID = "Federal Signal Viper Dual",
        Scale = 1,
		Pos = Vector( 0, 42, 56.5),
        Ang = Angle( 0, 90, 0)
    },
}


EMV.Sequences = {
	Sequences = {
		{ Name = "Gyrophare 1", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "Gyrophare 2", Stage = "M1", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "<--", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "<->", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "-->", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Raytor",
	Model = "models/dannio/duster18.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/dannio/duster18.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "duster_-_vlr_-_bsp_238419557", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

