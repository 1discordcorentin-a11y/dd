-- oink.industries
-- lua source: lua/autorun/alexandrenoel.lua
AddCSLuaFile()

local VehicleName = "Mercedes-Benz Vito Securiter"

local EMV = {}

EMV.Siren = 0
EMV.Skin = 3
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- MetroHD
	{ 1, 0 }, -- merc_v_1
	{ 2, 0 }, -- merc_v_2
	{ 3, 0 }, -- merc_v_3
	{ 4, 0 }, -- merc_v_4
	{ 5, 0 }, -- merc_v_5
	{ 6, 0 }, -- merc_v_6
	{ 7, 0 }, -- merc_v_7
	{ 8, 0 }, -- merc_v_8
	{ 9, 0 }, -- Badges
	{ 10, 0 }, -- Dark Rear Windows
	{ 11, 0 }, -- Emergency Lights
	{ 12, 0 }, -- Equipment
	{ 13, 0 }, -- Roof Rails
}

EMV.Auto = {
	{
		ID = "Dome Light Amber",
		Scale = 1,
		Pos = Vector( 0, 10, 85.4 ),
		Ang = Angle( 0, 90, 0 ),
		Phase = "A"
	},
	{
		ID = "Dome Light Amber",
		Scale = 1,
		Pos = Vector( 24.57, -100, 83.74 ),
		Ang = Angle( 0, 90, 0 ),
		Phase = "B",
	},
	{
		ID = "Dome Light Amber",
		Scale = 1,
		Pos = Vector( -24.57, -100, 83.74 ),
		Ang = Angle( 0, 90, 0 ),
		Phase = "B"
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
	Category = "Alexandre Noel",
	Author = "? Alexandre Noel™ ?",
	Model = "models/metrohd/merc_v.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/merc_v.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

