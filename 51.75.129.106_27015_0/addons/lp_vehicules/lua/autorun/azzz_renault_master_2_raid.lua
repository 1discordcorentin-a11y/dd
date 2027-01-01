-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_master_2_raid.lua
AddCSLuaFile()

local VehicleName = "Renault Master Van - RAID"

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
}

EMV.Auto = {
  {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 12, 124.2, 32.75),
		Ang = Angle( -7, -7, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -24, 124.2, 32.75),
		Ang = Angle( 7, 7, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Mercura MLX4 - Police",
		Scale = 1,
		Pos = Vector( -5, -30, 102.8 ),
		Ang = Angle( 0, 90, 0 ),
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
	Category = "Paris 75 Rôleplay - RAID",
	Author = "w4nou",
	Model = "models/rytrak/renaultmaster.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/renaultmaster.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_master_van_raid", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

