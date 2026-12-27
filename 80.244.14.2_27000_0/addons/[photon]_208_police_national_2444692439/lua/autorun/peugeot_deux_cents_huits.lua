-- oink.industries
-- lua source: addons/[photon]_208_police_national_2444692439/lua/autorun/peugeot_deux_cents_huits.lua
AddCSLuaFile()

local VehicleName = "208 - Police Nationnale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 6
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
		ID = "Federal Signal Integrity",
		Scale = 0.79,
		Pos = Vector( 0, -7, 59.5 ),
		Ang = Angle( 3, 90, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	}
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
	Category = "Loui's | Vehicules",
	Author = "Loui'S",
	Model = "models/azok30/peugeot_208_2020.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/peugeot_208_2020.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "loui's_208_police_nationnal", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

