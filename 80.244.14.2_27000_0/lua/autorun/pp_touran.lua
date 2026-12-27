-- oink.industries
-- lua source: lua/autorun/pp_touran.lua
AddCSLuaFile()

local VehicleName = "P.P. - Volkswagen Touran"

local EMV = {}

EMV.Siren = 13
EMV.Skin = "models/metrohd/vw_touran/prefe"
EMV.Color = Color(255,255,255)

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

EMV.Props = {}

EMV.Auto = {
	{
		ID = "Mercura Vega Mini",
		Scale = 1,
		Pos = Vector( 0, -8, 85 ),
		Ang = Angle( 0, 180, 4 )
	},
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 6, 58, 56.5 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	},
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( -6, 58, 56.5 ),
		Ang = Angle( 0, 90, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	},
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( -26, 55.7, 56.5 ),
		Ang = Angle( 0, 100, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	},
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 26, 55.7, 56.5 ),
		Ang = Angle( 0, 80, 0 ),
		Color1 = "BLUE",
		Color2 = "BLUE"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -10, 108.5, 36.5 ),
		Ang = Angle( 0, -85, 0 ),
		Color1= "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 10, 108.5, 36.5 ),
		Ang = Angle( 0, -95, 0 ),
		Color1= "BLUE",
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
	Model = "models/metrohd/vw_touran.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_touran.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "p.p._-_volkswagen_touran_175094757", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

