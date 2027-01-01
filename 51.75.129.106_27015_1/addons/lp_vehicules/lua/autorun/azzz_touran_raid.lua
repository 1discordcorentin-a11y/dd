-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_touran_raid.lua
AddCSLuaFile()

local VehicleName = "Volkswagen Touran - RAID"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(0,0,0)

EMV.BodyGroups = {
	{ 0, 0 }, -- MetroHD
	{ 1, 0 }, -- vw_touran_1
	{ 2, 0 }, -- vw_touran_2
	{ 3, 0 }, -- vw_touran_3
	{ 4, 0 }, -- vw_touran_4
	{ 5, 0 }, -- vw_touran_5
	{ 6, 0 }, -- vw_touran_6
	{ 7, 0 }, -- vw_touran_7
	{ 8, 0 }, -- vw_touran_8
	{ 9, 0 }, -- vw_touran_9
	{ 10, 0 }, -- vw_touran_10
	{ 11, 0 }, -- vw_touran_11
	{ 12, 0 }, -- vw_touran_12
	{ 13, 0 }, -- vw_touran_13
	{ 14, 0 }, -- vw_touran_14
	{ 15, 0 }, -- Antenna black
	{ 16, 0 }, -- ELS Led's
	{ 17, 0 }, -- ELS Roof
	{ 18, 1 }, -- Dark rear windows
	{ 19, 0 }, -- Sunroof
}

EMV.Selections = {
    {
        Name = "Gyrophare",
        Options = {
			{ Name = "Toit",Auto = {1},Props = {1}},
			{ Name = "Tableau de bord",Auto = {2}},
			{ Name = "Rangé",Auto = {}}
        }
	},
	{
        Name = "Pare - Soleil",
        Options = {
			{ Name = "Levé", Props = {2}},
            { Name = "Baissé", Props = {3}}
        }
    }
}

EMV.Props = {
	{
		Model = "models/w4nou/cable_gyro_308.mdl",
		Scale = 0.7,
		Pos = Vector( 15, 29, 32.5),
		Ang = Angle( 0, 0, 18)
	},
	{
		Model = "models/w4nou/pare_soleil.mdl",
		Scale = 1,
		Pos = Vector( 18, 20, 66.2),
		Ang = Angle( 3, 0, 0)
	},
	{
		Model = "models/w4nou/pare_soleil.mdl",
		Scale = 1,
		Pos = Vector( 18, 12, 76),
		Ang = Angle( 5, 0, -105)
	}
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( 29, 20, 79.2 ),
		Ang = Angle( 17, 90, 5 ),
        BodyGroups = {
            {0,1},
            {0,2}
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.8,
		Pos = Vector( 15, 49, 56.5 ),
		Ang = Angle( -5, 90, 1 ),
        BodyGroups = {
            {0,1},
            {0,2}
        }
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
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
	Category = "Paris 75 Rôleplay - RAID",
	Author = "Ayatoo",
	Model = "models/metrohd/vw_touran.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_touran.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "bac_-_volkswagen_touran_175094787", V )


