-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_titus_raid.lua
AddCSLuaFile()

local VehicleName = "Titus - RAID"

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
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( 17, 155, 63.7),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( -17, 155, 63.7),
		Ang = Angle( 0, 0, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( -50, 133, 58),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( 50, 133, 58),
		Ang = Angle( 0, 270, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( -50, -33.7, 67.1),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( -50, -130, 63.5),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( 50, -33.7, 67.1),
		Ang = Angle( 0, 270, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( 50, -130, 63.5),
		Ang = Angle( 0, 270, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( 41.4, -132, 70.8),
		Ang = Angle( 0, 180, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.8,
		Pos = Vector( -41.4, -132, 70.8),
		Ang = Angle( 0, 180, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} },
		},
	Traffic = {
    { Name = "NONE", Stage = "", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - RAID",
	Author = "Ayatoo",
	Model = "models/tom/vehicules/titus.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/tom/titus.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "titus_raid", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end
