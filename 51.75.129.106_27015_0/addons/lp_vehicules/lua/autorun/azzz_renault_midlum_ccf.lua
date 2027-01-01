-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_midlum_ccf.lua
AddCSLuaFile()

local VehicleName = "CCF - Pompier"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 1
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
		Pos = Vector( -0.9, 81.5, 65.9),
		Ang = Angle( 0, -41, -5 )
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( 0.2, 86.5, 96 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,2},
            {1,1}
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.9,
		Pos = Vector( -1.2, -102.6, 73 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,0},
            {1,1}
        }
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 23, 101, 47 ),
		Ang = Angle( 0, -90, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -23, 101, 47 ),
		Ang = Angle( 0, -90, 0 ),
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
	Model = "models/rytrak/rytrak_ccf.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/rytrak_ccf.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "ccf", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

