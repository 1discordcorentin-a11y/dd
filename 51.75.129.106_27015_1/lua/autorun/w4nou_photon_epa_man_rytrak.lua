-- oink.industries
-- lua source: lua/autorun/w4nou_photon_epa_man_rytrak.lua
AddCSLuaFile()

local VehicleName = "MAN - EPA"

local EMV = {}

EMV.Siren = 14
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- gilet
	{ 2, 0 }, -- cone
	{ 3, 0 }, -- clamped1
	{ 4, 0 }, -- clamped2
	{ 5, 0 }, -- clamped3
	{ 6, 0 }, -- clamped4
	{ 7, 0 }, -- clamped5
	{ 8, 0 }, -- clamped6
	{ 9, 0 }, -- clamped7
	{ 10, 0 }, -- clamped8
	{ 11, 0 }, -- clamped9
	{ 12, 0 }, -- clamped10
	{ 13, 0 }, -- clamped11
	{ 14, 0 }, -- clamped12
}

EMV.Auto = {
	{
		ID = "Dome Light Blue",
		Scale = 0,
		Pos = Vector( -34, 127, 102 ),
		Ang = Angle( 0, 0, 0 )
    },
    {
		ID = "Dome Light Blue",
		Scale = 0,
		Pos = Vector( 31, 127, 102 ),
        Ang = Angle( 0, 0, 0 ),
        Phase = "A"
    },
    {
		ID = "Dome Light Blue",
		Scale = 0,
		Pos = Vector( 32, -135, 94 ),
        Ang = Angle( 0, 0, 0 ),
        Phase = "A"
    },
    {
		ID = "Whelen Ion",
		Scale = 1.25,
		Pos = Vector( 18.5, 152.5, 34 ),
        Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "A"
    },
    {
		ID = "Whelen Ion",
		Scale = 1.25,
		Pos = Vector( -18.5, 152.5, 34 ),
        Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "B"
    },
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 0, 190, 122.5 ),
        Ang = Angle( 0, 0, 0 ),
        Color1 = "AMBER"
    },
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -31.5, -157.5, 39.5 ),
        Ang = Angle( 0, 180, 0 ),
        Color1 = "BLUE",
        Phase = "A"
    },
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 32.5, -157.5, 39.5 ),
        Ang = Angle( 0, 180, 0 ),
        Color1 = "BLUE",
        Phase = "B"
    },
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 14, -165, 101 ),
        Ang = Angle( 90, 180, 0 ),
        Color1 = "AMBER",
        Phase = "B"
    },
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -14.5, -165, 101 ),
        Ang = Angle( 90, 180, 0 ),
        Color1 = "AMBER",
        Phase = "A"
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
	Category = "W4nou",
	Author = "W4nou",
	Model = "models/rytrak/rytrak_epsa.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/rytrak_epsa.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

