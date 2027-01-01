-- oink.industries
-- lua source: lua/autorun/clioivbac.lua
AddCSLuaFile()

local VehicleName = "Clio IV BAC"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
}

EMV.Auto = {
	[1] = {
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( 20, 6, 59 ),
		Ang = Angle( 10, 60, 0 )
	},
	[2] = {
		ID = "Mercura M80",
		Scale = 0.9,
		Pos = Vector( 20, 41.5, 41 ),
		Ang = Angle( 0, 90, 0 )
	},
	[3] = {
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 0, 47, 42 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	}
}

EMV.Props = {
	[1] = {
		Model = "models/w4nou/cable_gyro_308.mdl",
		Scale = 1,
		Pos = Vector( -1, 0, -4.5 ),
		Ang = Angle( 0, 0, 0),
		Skin = 2,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	},
	[2] = {
		Model = "models/w4nou/cable_gyro_308_2.mdl",
		Scale = 0.9,
		Pos = Vector( -5, 15, -1 ),
		Ang = Angle( 0, -30, 0),
		Skin = 2,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	},
	[3] = {
		Model = "models/w4nou/pare_soleil.mdl",
		Scale = 0.9,
		Pos = Vector( 15, 10, 48 ),
		Ang = Angle( 3, 0, 0),
		Skin = 0,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	}
}

EMV.Selections = { -- structured and flexible version of presets designed to mimic bodygroups
	{
		Name = "Gyrophare Toit",
		Options = {
			{ Category = "Gyrophare Toit", Name = "Sur le toit", Auto = { 1 }, Props = { 1 } },
			{ Category = "Gyrophare Toit", Name = "Sur le tableau de bord", Auto = { 2 }, Props = { 2 } },
			{ Name = "None" },
		}
	},
	{
		Name = "Gyrophares Centraux",
		Options = {
			{ Category = "Pare Soleil", Name = "Déployé", Auto = { 3 } },
			{ Name = "None" },
		}
	},
	{
		Name = "Pare Soleil",
		Options = {
			{ Category = "Pare Soleil", Name = "Déployé", Props = { 3 } },
			{ Name = "None" },
		}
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
	Category = "Tanmo's Vehicules",
	Author = "[ORP] Tanmo",
	Model = "models/azok30/renault_clio_4.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_clio_4.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "tanmo_clio_iv_bac", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

