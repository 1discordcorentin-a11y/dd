-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_vw_multivan_raid.lua
AddCSLuaFile()

local VehicleName = "Volkswagen - Multivan - RAID"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(0,0,0)

EMV.BodyGroups = {
	{ 0, 0 }, -- MetroHD
	{ 1, 0 }, -- vw_multivan_1
	{ 2, 0 }, -- vw_multivan_2
	{ 3, 0 }, -- vw_multivan_3
	{ 4, 0 }, -- vw_multivan_4
	{ 5, 0 }, -- vw_multivan_5
	{ 6, 0 }, -- vw_multivan_6
	{ 7, 0 }, -- vw_multivan_7
	{ 8, 0 }, -- vw_multivan_8
	{ 9, 0 }, -- vw_multivan_9
	{ 10, 0 }, -- vw_multivan_10
	{ 11, 1 }, -- Rear Windows
	{ 12, 1 }, -- Plastic Side Trim
	{ 13, 0 }, -- Emergency Lights
	{ 14, 0 }, -- Emergency LEDs
	{ 15, 0 }, -- Plastic Front Bumper
	{ 16, 0 }, -- Plastic Rear Bumper
	{ 17, 1 }, -- Badges
	{ 18, 0 }, -- Plastic Mirrors
}

EMV.Auto = {
	{
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( 25, 20, 95.5 ),
		Ang = Angle( -4, -70, -3 )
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
	Category = "Paris 75 Rôleplay - RAID",
	Author = "W4nou",
	Model = "models/metrohd/vw_multivan.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_multivan.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "vw_multivan_raid", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

