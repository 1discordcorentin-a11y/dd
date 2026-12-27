-- oink.industries
-- lua source: addons/[photon]_skoda_karoq_-_police_nationale_2000331021/lua/autorun/micka_skoda_karoq_police.lua
AddCSLuaFile()

local VehicleName = "POLICE - Skoda Karoq"

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local EMV = {}

EMV.Siren = 13

EMV.Color = nil
EMV.Skin = 7

EMV.BodyGroups = {
	{ 0, 1 }
}

EMV.Props = {
	{
		Model = "models/codeandmodeling_mickael_peterson2/antenne.mdl",
		Scale = 1,
		Pos = Vector(0, -90, 77),
		Ang = Angle( -5, 90, 3),
		Skin = 2,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	}
}

EMV.Auto = {
	{
		ID = "Mercura Vega",
		Scale = 0.79,
		Pos = Vector( 0, -22, 75.96 ),
		Ang = Angle( 0, 180, 2 ),
		Color1 = "BLUE"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.79,
		Pos = Vector( 12.21, 91, 35.37 ),
		Ang = Angle( 0, -6.38, 6.89 ),
		Color1 = "BLUE"
	},
	{
		ID = "Whelen Ion",
		Scale = 0.79,
		Pos = Vector( -12.21, 91, 35.37 ),
		Ang = Angle( 0, 6.38, 6.89 ),
		Color1 = "BLUE"
	},
}

EMV.Sequences = {
    Sequences = {
        { Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
        { Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
        { Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "Warn", Stage = "W1", Components = {}, Disconnect = {} },
        { Name = "----", Stage = "W2", Components = {}, Disconnect = {} },
        { Name = "<<<<", Stage = "L", Components = {}, Disconnect = {} },
        { Name = ">><<", Stage = "D", Components = {}, Disconnect = {} },
        { Name = ">>>>", Stage = "R", Components = {}, Disconnect = {} }
    }
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "FrenchMods",
	Author = "Mickael Peterson",
	Model = "models/crsk_autos/skoda/karoq_2018.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/crsk_autos/crsk_skoda_karoq_2018.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end
