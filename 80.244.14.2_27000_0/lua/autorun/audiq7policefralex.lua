-- oink.industries
-- lua source: lua/autorun/audiq7policefralex.lua
AddCSLuaFile()

local VehicleName = "Audi Q7 Police Nationale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 10
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- audi_q7_14
	{ 1, 0 }, -- audi_q7_1
	{ 2, 0 }, -- audi_q7_2
	{ 3, 0 }, -- audi_q7_3
	{ 4, 0 }, -- audi_q7_4
	{ 5, 0 }, -- audi_q7_5
	{ 6, 0 }, -- audi_q7_6
	{ 7, 0 }, -- audi_q7_7
	{ 8, 0 }, -- audi_q7_8
	{ 9, 0 }, -- audi_q7_9
	{ 10, 0 }, -- audi_q7_10
	{ 11, 0 }, -- audi_q7_11
	{ 12, 0 }, -- audi_q7_12
	{ 13, 0 }, -- audi_q7_13
	{ 14, 1 }, -- Antenna skin colour
	{ 15, 1 }, -- Dark rear windows
	{ 16, 0 }, -- ELS leds
	{ 17, 0 }, -- ELS roof
	{ 18, 0 }, -- Front splitter
	{ 19, 0 }, -- Remove side badges
	{ 20, 0 }, -- Remove badge front
	{ 21, 0 }, -- Remove badges rear
	{ 22, 1 }, -- Trunk cabinet
	{ 23, 0 }, -- Wing
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = 0.83,
		Pos = Vector( 0, -15, 81 ),
		Ang = Angle( 0, 180, 0 )
	},
    {
		ID = "W4nou - Control Panel",
		Scale = 0.8,
		Pos = Vector( 0, 32, 55 ),
		Ang = Angle( 0, 0, 0 )
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "AlexCars",
	Author = "alexistb2904",
	Model = "models/metrohd/audi_q7_2020.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/audi_q7_2020.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "audi_q7_police_nationale", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

