-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_ar_pompier.lua
AddCSLuaFile()

local VehicleName = "Ambulance Réanimation - Pompier"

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
}

EMV.Auto = {
	{
		ID = "W4nou - Control Panel",
		Scale = 0.9,
		Pos = Vector( -2.8, 54, 51.8),
		Ang = Angle( 0, 0, -20 )
	},
	{
		ID = "W4 - Mercura Vega",
		Scale = 1.1,
		Pos = Vector( 1, 18, 90.2 ),
		Ang = Angle( 0, 180, 0 ),
	},
	{
		ID = "W4 - Mercura Vega",
		Scale = 1.1,
		Pos = Vector( 1, 18, 90.2 ),
		Ang = Angle( 0, 180, 0 ),
	},
	{
		ID = "Mercura MLX4 - Pompier",
		Scale = 0.9,
		Pos = Vector( 1, -120, 91 ),
		Ang = Angle( 0, 90, 0 ),
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -8, 99.4, 34 ),
		Ang = Angle( 0, -82, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 10, 99.4, 34 ),
		Ang = Angle( 0, -96, 0 ),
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
        { Name = "ATTENTION", Stage = "C", Components = {}, Disconnect = {} },
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
        { Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} },
	},
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/rytrak/renault_master_pompier_rytrak.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/renault_master_pompier_rytrak.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_ar_pompier", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

