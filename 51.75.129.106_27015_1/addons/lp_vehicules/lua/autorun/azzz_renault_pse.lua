-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_pse.lua
AddCSLuaFile()

local VehicleName = "PSE - Pompier"

local EMV = {}

EMV.Siren = "pompier"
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
	{ 10, 0 }, -- clamped10
	{ 11, 0 }, -- clamped11
	{ 12, 0 }, -- clamped12
}

EMV.Auto = {
	{
		ID = "W4nou - Control Panel",
		Scale = 1,
		Pos = Vector( -14.8, 119.8, 60.6),
		Ang = Angle( -1, -15, -10 )
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( 15.9, 108, 93.4 ),
		Ang = Angle( 1, 90, 0 ),
        BodyGroups = {
            {0,2},
            {1,1}
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( -31, 108, 93.1 ),
		Ang = Angle( 1, 90, 0 ),
        BodyGroups = {
            {0,2},
            {1,1}
        }
	},
	{
		ID = "Mercura MLX4 - Pompier",
		Scale = 0.7,
		Pos = Vector( 5, -117, 98.6 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -22, 132.8, 42.7 ),
		Ang = Angle( 0, -86.5, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 7, 132.8, 42.7 ),
		Ang = Angle( 0, -93.5, 0 ),
		Color1 = "BLUE",
		Phase = "B"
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
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/rytrak/rytrak_pse_rib.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/rytrak_pse_rib.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "pse", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end


