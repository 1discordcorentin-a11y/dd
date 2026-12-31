-- oink.industries
-- lua source: lua/autorun/bleeu_renault_d14_flatbed_photon.lua
local EMV = {}

EMV.Siren = 0
EMV.Skin = 3
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- flatbed
	{ 2, 0 }, -- sun_visor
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
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Vega Service NB",
		Scale = 1,
		Pos = Vector( 0, 130, 125.5 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "W4 - Mercura Vega Service NB",
		Scale = 1,
		Pos = Vector( 0, 40, 126 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -20, 169.5, 61 ),
		Ang = Angle( 0, -90, 0 ),
		Phase = "A",
		Color1 = "AMBER"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 20, 169.5, 61 ),
		Ang = Angle( 0, -90, 0 ),
		Phase = "B",
		Color1 = "AMBER"
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "GYROPHARE", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "NONE", Stage = "N", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = "Renault D14  - Feu Vert Assistance",
	Class = "prop_vehicle_jeep",
	Category = "Bleeu",
	Author = "W4nou | Bleeu",
	Model = "models/w4nou/renault_d14_flatbed.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_renault_d14_flatbed.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set("Vehicles", "w4_renault_d14_flatbed_photon", V)
