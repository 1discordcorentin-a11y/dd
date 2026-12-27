-- oink.industries
-- lua source: lua/autorun/cmmasterpnc.lua
AddCSLuaFile()

local VehicleName = "Renault Master Police Nationale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 4
EMV.Color = Color(255,255,255)

EMV.Props = {
	{
        Model = "models/w4nou/flu/flu_croix_up.mdl",
        Pos = Vector( 0, -175, 11.5 ),
		Ang = Angle( 90, 90, 0 ),
        Scale = 0.9
    },
	{
        Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
        Pos = Vector( -5.18, -120, 96),
        Ang = Angle( 0, -90, 0 ),
        Scale = 1.66,
        Skin = 6
    },
    {
        Model = "models/alilou901/shared_props/crs_pc.mdl",
        Pos = Vector( 15, 101, 20),
        Ang = Angle( 0, 90, 0 ),
        Scale = 0.55,
        Skin = 6
    },
	{
        Model = "models/alilou901/shared_props/crs_pc.mdl",
        Pos = Vector( -15, 101, 20),
        Ang = Angle( 0, 90, 0 ),
        Scale = 0.55,
        Skin = 6
    },
	{
        Model = "models/w4nou/gps_balise.mdl",
        Pos = Vector( 0, -22, 102),
        Ang = Angle( 0, 0, 0 ),
        Scale = 1.2,
        Skin = 6
	},
	{
        Model = "models/alilou901/shared_props/crs_cube.mdl",
        Pos = Vector( 0, -90, 102.80),
        Ang = Angle( 0, 0, 0 ),
        Scale = 0.90,
        Skin = 6
	},
	{
        Model = "models/alilou901/shared_props/crs_cube.mdl",
        Pos = Vector( 0, -80, 102.81),
        Ang = Angle( 0, 0, 0 ),
        Scale = 0.90,
        Skin = 6
    }
}

EMV.SubMaterials = {
	["26"] = "models/azok30/peugeot_expert_2017/loxmi"
}

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
	{ 8, 0 }, -- clamped8
}

EMV.Auto = {
	{
		ID = "Dome Light Blue",
		Scale = 1,
		Pos = Vector( 0, 0, 98.5 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "Gyroled Bleu",
		Scale = 1,
		Pos = Vector( 28, -119.5, 108.5 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "Gyroled Bleu",
		Scale = 1,
		Pos = Vector( -28, -119.5, 108.5 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "FLU Main w4nou",
		Scale = 0.70,
		Pos = Vector( 0, -40, 61.5 ),
		Ang = Angle( 0, 90, 0 ),
	}
}

EMV.Sequences = {
	Sequences = {
		{ Name = "GYRO", Stage = "M1", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Garry's Reskin",
	Author = "BlackWun",
	Model = "models/azok30/renault_master_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_master_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

