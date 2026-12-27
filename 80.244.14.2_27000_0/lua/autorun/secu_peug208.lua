-- oink.industries
-- lua source: lua/autorun/secu_peug208.lua
AddCSLuaFile()

local VehicleName = "SÉCU - Peugeot 208"

local EMV = {}

EMV.Siren = 0
EMV.Skin = 7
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
		ID = "Mercura MLX4 Sécurité",
		Scale = 0.67,
		Pos = Vector( 0, -13, 55.65 ),
		Ang = Angle( 2, 90, 0 )
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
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
	Model = "models/azok30/peugeot_208_2020.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/peugeot_208_2020.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "secu_peug208", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

