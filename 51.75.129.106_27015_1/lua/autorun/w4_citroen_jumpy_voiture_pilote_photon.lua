-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_voiture_pilote_photon.lua
AddCSLuaFile()

local VehicleName = "Citroen Jumpy - Voiture Pilote"

local EMV = {}

EMV.Siren = 0
EMV.Skin = 13
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- bumper
	{ 2, 0 }, -- roof_galerie
	{ 3, 1 }, -- license_plate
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


EMV.Props = {
	{
		Model = "models/w4nou/panneau_convoi.mdl",
		Pos = Vector( 0, -65, 79.5+5 ),
		Ang = Angle( 0, 90, 0 ),
		Scale = 1,
	},
    {
		Model = "models/w4nou/antenne.mdl",
		Pos = Vector( 0, -35, 79.5+5 ),
		Ang = Angle( 0, 90, 0 ),
		Scale = 1,
	},
}

EMV.Auto = {
    {
		ID = "Code 3 RX2700",
		Scale = 1,
		Pos = Vector( 0, 0, 85 ),
		Ang = Angle( 0, 90, 0 ),
        Color1 = "AMBER",
        Color2 = "AMBER",
        SubMaterials = {
            ["3"] = "models/w4nou/shared_texture/orange",
        },
        BodyGroups = {
	        { 1, 0 },
            { 2, 1 }
        }
	},
    {
		ID = "Tomar 200S Rear",
		Scale = .9,
		Pos = Vector( 0, -67, 81+5 ),
		Ang = Angle( 0, -90, 0 ),
        Color1 = "AMBER",
        Color2 = "AMBER",
        SubMaterials = {
            ["2"] = "models/w4nou/shared_texture/orange_glass",
        },
	},
	{
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( 30, -65, 79+5 ),
		Ang = Angle( 0, 90, 0 ),
        Color1 = "AMBER",
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/orange_glass",
        }
	},
    {
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( -30, -65, 79+5 ),
		Ang = Angle( 0, 90, 0 ),
        Color1 = "AMBER",
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/orange_glass",
        }
	},
     {
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -15, 101, 39.75+2.25 ),
		Ang = Angle( 0, -80, 0 ),
        Color1 = "AMBER"
	},
    {
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 15, 101, 39.75+2.25 ),
		Ang = Angle( 0, -100, 0 ),
        Color1 = "AMBER"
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
	Category = "W4nou",
	Author = "W4nou",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "citroen_jumpy_-_voiture_pilote_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

