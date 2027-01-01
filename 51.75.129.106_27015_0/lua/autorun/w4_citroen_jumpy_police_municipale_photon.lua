-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_police_municipale_photon.lua
AddCSLuaFile()

local VehicleName = "Citroen Jumpy - Police Munipale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 10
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

EMV.Auto = {
	{
		ID = "Mercura MLX4",
		Scale = .8,
		Pos = Vector( 0, -25, 81 ),
		Ang = Angle( 0, 90, 0 ),
		Skin = 3,
        SubMaterials = {
	        ["8"] = "models/w4nou/shared_texture/blue_glass",
	        ["5"] = "models/w4nou/shared_texture/grey_rim"
        }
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
	},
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
list.Set( "Vehicles", "citroen_jumpy_-_police_munipale_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

