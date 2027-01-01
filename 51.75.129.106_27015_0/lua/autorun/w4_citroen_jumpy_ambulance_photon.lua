-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_ambulance_photon.lua
AddCSLuaFile()

local VehicleName = "Citroen Jumpy - Ambulance"

local EMV = {}

EMV.Siren = "hella_rtk_7_fr_ambulance"
EMV.Skin = 2
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 1 }, -- bumper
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
EMV.SubMaterials = {
	["7"] = "models/w4nou/citroen_jumpy_2017/skin2",
}

EMV.Auto = {
	{
		ID = "Whelen Legacy",
		Scale = 1.1,
		Pos = Vector( 0, -4, 84 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	},
    {
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( 0, -65, 82.5 ),
		Ang = Angle( 0, 90, 0 )
	},
    {
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -15, 101, 39.75+2.25 ),
		Ang = Angle( 0, -80, 0 ),
        Color1 = "BLUE"
	},
    {
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 15, 101, 39.75+2.25 ),
		Ang = Angle( 0, -100, 0 ),
        Color1 = "BLUE"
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
list.Set( "Vehicles", "citroen_jumpy_-_ambulance_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

