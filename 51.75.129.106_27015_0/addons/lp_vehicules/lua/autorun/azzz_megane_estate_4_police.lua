-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_megane_estate_4_police.lua
AddCSLuaFile()

local VehicleName = "Renault Megane 4 Estate - Police"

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

EMV.Auto = {
	{
		ID = "W4nou - Control Panel",
		Scale = 1,
		Pos = Vector( 1, 35, 37),
		Ang = Angle( 0, 0, -15 )
	},
	{
		ID = "Mercura Vega",
		Scale = 0.80,
		Pos = Vector( 0, -3.8, 63.64 ),
		Ang = Angle( 0, 180, 3.94 ),
	},
}

EMV.Props = {
	{
		Model = "models/mrssx/gps_police.mdl",
		Pos = Vector( 0, -35, 65.50 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1,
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
        { Name = "ATTENTION", Stage = "C", Components = {}, Disconnect = {} },
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
        { Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} },
	},
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Police",
	Author = "Ayatoo",
	Model = "models/azok30/renault_megane_4_estate_gt.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_megane_4_estate_gt.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_megane_4_estate_police", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

