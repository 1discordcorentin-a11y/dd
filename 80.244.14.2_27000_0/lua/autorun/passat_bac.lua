-- oink.industries
-- lua source: lua/autorun/passat_bac.lua
AddCSLuaFile()

local VehicleName = "Passat Bac"

local EMV = {}

EMV.Siren = 15
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Body
	{ 1, 0 }, -- vw_passat_variant_1
	{ 2, 0 }, -- vw_passat_variant_2
	{ 3, 0 }, -- vw_passat_variant_3
	{ 4, 0 }, -- vw_passat_variant_8
	{ 5, 0 }, -- vw_passat_variant_9
	{ 6, 0 }, -- vw_passat_variant_11
	{ 7, 0 }, -- vw_passat_variant_12
	{ 8, 0 }, -- vw_passat_variant_13
	{ 9, 0 }, -- vw_passat_variant_14
	{ 10, 0 }, -- vw_passat_variant_15
	{ 11, 0 }, -- vw_passat_variant_16
	{ 12, 0 }, -- Police Roof
	{ 13, 0 }, -- Rear Windows
	{ 14, 0 }, -- Police LED's
}

EMV.Auto = {
	{
		ID = "Federal Signal Hotfoot",
		Scale = 1,
		Pos = Vector( -13.67, 112.81, 32.42 ),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE"
	},
	{
		ID = "Federal Signal Hotfoot",
		Scale = 1,
		Pos = Vector( 13.67, 112.81, 32.42 ),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE"
	},
	{
		ID = "Federal Signal Hotfoot",
		Scale = 1,
		Pos = Vector( 0, 48.21, 50.95),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE"
		},
		{
		ID = "Federal Signal Hotfoot",
		Scale = 0.6,
		Pos = Vector( 21.4, -111.25, 44.15),
		Ang = Angle( 0, 190, 0 ),
		Color1 = "BLUE"

	},
	{
		ID = "Federal Signal Hotfoot",
		Scale = 0.6,
		Pos = Vector( -21.4, -111.25, 44.15),
		Ang = Angle( 0, 170, 0 ),
		Color1 = "BLUE"

	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Siwa's Vehicules",
	Author = "Siwa",
	Model = "models/metrohd/vw_passat_variant.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_passat_variant.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

