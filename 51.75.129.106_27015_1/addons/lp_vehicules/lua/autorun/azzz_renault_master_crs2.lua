-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_master_crs2.lua
AddCSLuaFile()

local VehicleName = "Renault Master Van - CRS"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 1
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
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( 18, 31, 107 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( -28.5, 31, 107 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( -5, -116, 107.1 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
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
	Category = "Paris 75 Rôleplay - CRS",
	Author = "Ayatoo",
	Model = "models/rytrak/renaultmaster.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/renaultmaster.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_master_van_crs_194695431", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

