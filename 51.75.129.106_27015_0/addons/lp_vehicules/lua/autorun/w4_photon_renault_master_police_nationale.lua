-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_photon_renault_master_police_nationale.lua
AddCSLuaFile()

local VehicleName = "Renault Master - Police Nationale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 3
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
}

EMV.Selections = {
	{
        Name = "Feux de Pénétrations",
        Options = {
			{ Name = "Whelen Tir3", Auto = { 3,4 } },
			{ Name = "Désactivé", },
        },
	},
	{
        Name = "Boitier de Controle",
        Options = {
			{ Name = "Activé", Auto = { 1 }, },
			{ Name = "Désactivé", },
        },
	},
	{
        Name = "FLU/Rampe/gyroled",
        Options = {
			{ Name = "FLU", Auto = { 5,6,7,8 },Props = { 1,2 } },
			{ Name = "Mercura MLX4", Auto = { 2 },Props = { 1,3 } },
			{ Name = "Gyroled", Auto = { 9,10,11 },Props = { 1,4,3,5,6,7 } },
			{ Name = "Désactivé",Props = { 1 },  },
        },
	},
}

EMV.Props = {
    {
	  	Model = "models/w4nou/rytrak/renaultmaster_decals.mdl",
	  	Pos = Vector( 0, 0, 0 ),
	 	Ang = Angle( 0, 0, 0 ),
	 	Scale = 1.0025,
		SubMaterials = {
			["0"] = "models/rytrak/renaultmaster/skin3_decals"
		}
	},
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 10, 10, 108.75 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.35,
	},
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( -5.25, 30, 108 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.25,
	},
	{
		Model = "models/w4nou/rytrak/renaultmaster_vitre.mdl",
		Pos = Vector( 0, 0, 0 ),
	   Ang = Angle( 0, 0, 0 ),
	   Scale = 1,
	},
	{
		Model = "models/w4nou/support_gyroled.mdl",
		Pos = Vector( -5.25, 57.5, 99.6 ),
		Ang = Angle( 0, 90, 0 ),
		Scale = 1,
	},
	{
		Model = "models/w4nou/support_gyroled.mdl",
		Pos = Vector( 40, -115, 99 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1,
	},
	{
		Model = "models/w4nou/support_gyroled.mdl",
		Pos = Vector( -51,  -115, 99 ),
		Ang = Angle( 0, 180, 0 ),
		Scale = 1,
	},
}

EMV.SubMaterials = {
	["3"] = "models/rytrak/shared/glass"
}
EMV.Auto = {
	{
		ID = "W4nou - Control Panel",
		Scale = 1,
		Pos = Vector( -3, 70, 50),
		Ang = Angle( 0, 0, -15 )
	},
	{
		ID = "Mercura MLX4 - Police",
		Scale = .975,
		Pos = Vector( -5.25, -45, 102 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -5.25-20, 125.5, 31.25 ),
		Ang = Angle( 0, -83.5, -2.5 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -5.25+20, 125.5, 31.25 ),
		Ang = Angle( 0, -96.5, 2.5 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Flu Police Nationale",
		Scale = 1.075,
		Pos = Vector( -5.25, -110, 112 ),
		Ang = Angle( 0, 90, 0 ),
		Color = Color(255, 255, 255)
	},
	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( -43.5, -115, 110 ),
		Ang = Angle( 0, 0, 0 ),
		Phase = "A"
	},
	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( 33, -115, 110 ),
		Ang = Angle( 0, 0, 0 ),
		Phase = "B"
	},
	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( -5.25, 25, 105 ),
		Ang = Angle( 0, 0, 0 ),
	},	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( -51, -115, 99.35 ),
		Ang = Angle( 0, 0, 0 ),
		Phase = "A"
	},
	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( 40, -115, 99.35 ),
		Ang = Angle( 0, 0, 0 ),
		Phase = "B"
	},
	{
		ID = "Mercura Gyroled",
		Scale = 1.25,
		Pos = Vector( -5.25, 57.5, 100 ),
		Ang = Angle( 0, 0, 0 ),
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGENCE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Model = "models/rytrak/renaultmaster.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/renaultmaster.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_master_-_police_nationale_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

