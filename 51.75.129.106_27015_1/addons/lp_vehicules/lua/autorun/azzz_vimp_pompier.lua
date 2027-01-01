-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_vimp_pompier.lua
AddCSLuaFile()

local VehicleName = "VIMP - Pompier"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 2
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
		Pos = Vector( 0, 6.1, 70.6 ),
		Ang = Angle( 8, 90, 0 ),
        BodyGroups = {
            {0,0},
            {1,1}
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( -33.2, -108, 88.5 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,0},
            {1,1}
        }
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} },
		},
	Traffic = {
    { Name = "NONE", Stage = "", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/rytrak/landgrimp.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/landgrimp.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "vimp_pompier", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

