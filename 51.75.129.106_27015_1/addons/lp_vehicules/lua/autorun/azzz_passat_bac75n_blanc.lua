-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_passat_bac75n_blanc.lua
AddCSLuaFile()

local VehicleName = "Bac75N - VW Passat - Blanc"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 6
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- MetroHD
	{ 1, 0 }, -- vw_passat_variant_1
	{ 2, 0 }, -- vw_passat_variant_2
	{ 3, 0 }, -- vw_passat_variant_3
	{ 4, 0 }, -- vw_passat_variant_4
	{ 5, 0 }, -- vw_passat_variant_5
	{ 6, 0 }, -- vw_passat_variant_6
	{ 7, 0 }, -- vw_passat_variant_7
	{ 8, 0 }, -- vw_passat_variant_8
	{ 9, 0 }, -- vw_passat_variant_9
	{ 10, 0 }, -- vw_passat_variant_10
	{ 11, 0 }, -- vw_passat_variant_11
	{ 12, 0 }, -- vw_passat_variant_12
	{ 13, 0 }, -- Roof
	{ 14, 0 }, -- Rear Windows
	{ 15, 0 }, -- Police LED's
	{ 16, 0 }, -- Roof Rails
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = .80,
		Pos = Vector( 0, -10, 72 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Ion",
		Scale = .81,
		Pos = Vector( 10, 115.2, 31.5 ),
		Ang = Angle( 0, -5, 15),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -10, 115.2, 31.5 ),
		Ang = Angle( 0, 5, 15 ),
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
	Category = "Paris 75 Rôleplay - BAC",
	Author = "Ayatoo",
	Model = "models/metrohd/vw_passat_variant.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_passat_variant.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

