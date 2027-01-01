-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_renault_master_2020_crs_photon.lua
AddCSLuaFile()

local VehicleName = "Renault Master 2020 - CRS"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 9
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- car
	{ 2, 0 }, -- car
	{ 3, 1 }, -- license_plate
	{ 4, 0 }, -- antenna
	{ 5, 0 }, -- clamped1
	{ 6, 0 }, -- clamped2
	{ 7, 0 }, -- clamped3
	{ 8, 0 }, -- clamped4
	{ 9, 0 }, -- clamped5
	{ 10, 0 }, -- clamped6
	{ 11, 0 }, -- clamped7
	{ 12, 0 }, -- clamped8
	{ 13, 0 }, -- clamped9
}

EMV.Auto = {
	{
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( 25, 10, 100.4 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( -25, 10, 100.4 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( 25, -110, 100.4 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Mercura M80",
		Scale = 1,
		Pos = Vector( -25, -110, 100.4 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 15, 111, 38.5 ),
		Ang = Angle( 0, -15, 0 ),
        Color1 = "BLUE",
        Phase = "A"
	},
	{
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -15, 111, 38.5 ),
		Ang = Angle( 0, 15, 0 ),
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
	Category = "W4nou | Liberty Paris RôlePlay",
	Author = "W4nou",
	Model = "models/w4nou/renault_master_2020.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_renault_master_2020.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_master_2020_-_crs_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

