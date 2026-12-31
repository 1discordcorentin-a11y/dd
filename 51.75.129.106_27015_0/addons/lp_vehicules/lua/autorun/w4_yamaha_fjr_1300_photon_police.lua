-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_yamaha_fjr_1300_photon_police.lua
AddCSLuaFile()

local VehicleName = "Yamaha FJR 1300 - Police Nationale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Body
	{ 1, 0 }, -- Police Equipment
	{ 2, 0 }, -- Wheels
	{ 3, 0 }, -- clamped1
	{ 4, 0 }, -- clamped2
	{ 5, 0 }, -- clamped3
	{ 6, 0 }, -- clamped4
	{ 7, 0 }, -- clamped5
	{ 8, 0 }, -- clamped6
	{ 9, 0 }, -- clamped7
	{ 10, 0 }, -- clamped8
}

EMV.SubMaterials = {
	["6"] = "models/w4_reskin_yogi/yamaha_fjr1300/skin3",
}

EMV.Props = {
	{
		Model = "models/w4nou/mat_moto.mdl",
		Pos = Vector( 6.75, -45, 40 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = .6
	},
}

EMV.Auto = {
	{
		ID = "Federal Signal - LM 400",
		Scale = .6,
		Pos = Vector( 6.75, -45, 58.7 ),
		Ang = Angle( 0, 0, 0 )
	},
    {
		ID = "Whelen Ion",
		Scale = .6,
		Pos = Vector( 9.6,32.5, 42 ),
		Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "A"
	},
    {
		ID = "Whelen Ion",
		Scale = .6,
		Pos = Vector( -10,32.5, 42 ),
		Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "B"
	},
    {
		ID = "Whelen Ion",
		Scale = .6,
		Pos = Vector( 9.6,32.5, 40.75),
		Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "A"
	},
    {
		ID = "Whelen Ion",
		Scale = .6,
		Pos = Vector( -10,32.5, 40.75 ),
		Ang = Angle( 0, 0, 0 ),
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
	Category = "W4nou - Paris 75 Rôleplay",
	Author = "W4nou",
	Model = "models/Dreams/yamaha_fjr1300.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/Dreams_fjr1300.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "yamaha_-_police_nationale_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

