-- oink.industries
-- lua source: lua/autorun/megane_4_crs.lua
AddCSLuaFile()

local VehicleName = "P.N. CRS - Renault Megane 4 Estate GT"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 4
EMV.Color = Color(255,255,255)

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
	{ 9, 0 }, -- clamped9
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = 0.80,
		Pos = Vector( 0, -3.8, 63.64 ),
		Ang = Angle( 0, 180, 3.94 ),
	}
}

EMV.Props = {
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 0, -35, 67.7 ),
		Ang = Angle( 0, 0, 2 ),
		Scale = 1.1,
		Skin = 0,
		Bodygroups = {
			{ 1, 1 }
		}	
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "-  -", Stage = "W1", Components = {}, Disconnect = {} },
		{ Name = "----", Stage = "W2", Components = {}, Disconnect = {} },
		{ Name = "<<<<", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "<<>>", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = ">>>>", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Quentin's Cars",
	Author = "Quentin.",
	Model = "models/azok30/renault_megane_4_estate_gt.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_megane_4_estate_gt.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "pn_crs_-_ren_meg4_175094757", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

