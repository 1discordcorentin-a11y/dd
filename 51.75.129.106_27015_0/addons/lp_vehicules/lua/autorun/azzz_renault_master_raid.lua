-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_master_raid.lua
AddCSLuaFile()

local VehicleName = "Renault Master - RAID"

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
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
	{ 8, 0 }, -- clamped8
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = 1,
		Pos = Vector( 0, 0, 97 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Mercura Vega",
		Scale = 1,
		Pos = Vector( 0, -110, 98.2 ),
		Ang = Angle( 0, 180, 0 )
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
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
	Model = "models/azok30/renault_master_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_master_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "master_raid_police_121818914", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

