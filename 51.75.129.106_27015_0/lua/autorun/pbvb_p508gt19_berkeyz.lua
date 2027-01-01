-- oink.industries
-- lua source: lua/autorun/pbvb_p508gt19_berkeyz.lua
AddCSLuaFile()

local VehicleName = "PRE - P508"

local EMV = {}

EMV.Siren = "dt_pn"
EMV.Skin = 0
EMV.Color = Color(0,0,0)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- 508_plaque
	{ 2, 0 }, -- clamped1
	{ 3, 0 }, -- clamped2
	{ 4, 0 }, -- clamped3
	{ 5, 0 }, -- clamped4
	{ 6, 0 }, -- clamped5
	{ 7, 0 }, -- clamped6
}

EMV.SubMaterials = {
    ["5"] = "models/berkeyz/shared/vitres", 
	["7"] = "models/peugeot_508_gt_2019/bc_p50819bpv", 
}

EMV.Auto = {
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 0, 40.5, 41 ),
		Ang = Angle( 0, 90, 0 ),
        Color1 = "RED",
        Color2 = "RED",
	},
    {
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( 28, 35, 41 ),
		Ang = Angle( 0, 75, 0 ),
        Color1 = "BLUE",
	},
    {
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( -28, 35, 41 ),
		Ang = Angle( 0, 115, 0 ),
        Color1 = "BLUE",
        Color2 = "BLUE",
        Phase = "A",
	},
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -10, 107, 22 ),
		Ang = Angle( 0, 10, 0 ),
        Color1 = "BLUE",
        Phase = "A",
	},
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 10, 107, 22 ),
		Ang = Angle( 0, -10, 0 ),
        Color1 = "BLUE",
	},
    {
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( 17.5, -74, 50.1 ),
		Ang = Angle( 0, 270, 0 ),
        Color1 = "BLUE",
	},
    {
		ID = "Federal Signal Viper",
		Scale = 1,
		Pos = Vector( -17.5, -74, 50.1 ),
		Ang = Angle( 0, 270, 0 ),
        Color1 = "BLUE",
        Color2 = "BLUE",
        Phase = "A",
	},
}

EMV.Props = {
    {
		Model = "models/berkeyz/p5008azok30_drapeaufr/p5008azok30_drapeaufr.mdl",
		Pos = Vector( 7, -45.5, -12 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 1,
	},
    {
		Model = "models/berkeyz/p5008azok30_drapeaufr/p5008azok30_drapeaufr.mdl",
		Pos = Vector( -76, -45.5, -12 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 1,
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
	},
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Berkeyz | Creations",
	Author = "Berkeyz",
	Model = "models/azok30/peugeot_508_gt_2019.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/peugeot_508_gt_2019.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "p508gt19_169767209", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

