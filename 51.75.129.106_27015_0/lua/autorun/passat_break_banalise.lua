-- oink.industries
-- lua source: lua/autorun/passat_break_banalise.lua
AddCSLuaFile()

local VehicleName = "Banalise - Passat Break "

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(200,200,200)

EMV.BodyGroups = {
	{ 0, 0 }, -- MetroHD
	{ 1, 0 }, -- vw_passat_variant_1
	{ 2, 0 }, -- vw_passat_variant_2
	{ 3, 0 }, -- vw_passat_variant_3
	{ 4, 0 }, -- vw_passat_variant_4
	{ 5, 0 }, -- vw_passat_variant_5
	{ 6, 0 }, -- vw_passat_variant_6
	{ 7, 0 }, -- vw_passat_variant_7
	{ 8, 0 }, -- vw_passat_variant_8
	{ 9, 0 }, -- vw_passat_variant_9
	{ 10, 0 }, -- vw_passat_variant_10
	{ 11, 0 }, -- vw_passat_variant_11
	{ 12, 0 }, -- vw_passat_variant_12
	{ 13, 0 }, -- vw_passat_variant_13
	{ 14, 0 }, -- vw_passat_variant_14
	{ 15, 1 }, -- Antenna
	{ 16, 0 }, -- Badge front
	{ 17, 0 }, -- Badge rear
	{ 18, 1 }, -- Roof
	{ 19, 1 }, -- Rear Windows
	{ 20, 0 }, -- Police LED's
	{ 21, 0 }, -- Police lights roof
	{ 22, 0 }, -- Roof Rails
}

EMV.Selections ={ 
    {
        Name = "Gyroled",
        Options = {
            { Name = "Boite à gants", },
            { Name = "Tableau de Bord", Auto = {6}},
            { Name = "Toit", Auto = {5},Props = {1}},
        }
    },
    {
        Name = "Pare Soleil",
        Options = {
            { Name = "Ranger", Props = {2}},
            { Name = "Sortie", Props = {3}},
        }
    },
    {
        Name = "Feu de Pénétration",
        Options = {
            { Name = "Ranger", },
            { Name = "Sortie", Auto = {3,4}},
        }
    },
    {
        Name = "Dashlight",
        Options = {
            { Name = "Ranger", },
            { Name = "Sortie", Auto = {1}},
        }
    },
	{
        Name = "Control Panel",
        Options = {
            { Name = "Ranger", },
            { Name = "Sortie", Auto = {2}},
        }
    },
    {
        Name = "Plaque immatriculation",
        Options = {
            { Name = "Plaque immatriculation", Props = {4,5}},
            { Name = "Pas de Plaque immatriculation",},
        }
    },
}

EMV.Props = {
    {
        Model = "models/w4nou/cable_gyro_308.mdl",
        Pos = Vector( 0, 2, 8.5),
        Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 0
    },
    {
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 17, 8, 69),
        Ang = Angle( 2, 0, -100),
        Scale = 1 ,
        Skin = 0
    },
    {
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 17, 18, 61 ),
        Ang = Angle( 2, 0, 0),
        Scale = 1 ,
        Skin = 0
    },
	{
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( -0.2, -112.8, 35.8 ),
		Ang = Angle( 0, 180, 10 ),
        Scale = 1,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fx-910-lb",
		},
    },
	{
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( 0, 117.6, 25.5 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fx-910-lb",
		},
    },
}    

EMV.Auto = {
    {
		Color1 = "BLUE",
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 0, 51.7, 52.7 ),
		Ang = Angle( 0, 90, 0)
	},
    {
        ID = "W4nou - Control Panel",
        Scale = 1,
		Pos = Vector( 10, 39.5, 45 ),
		Ang = Angle( 0, 0, -25 )
    },
    {
        Color1 = "BLUE",
        ID = "Whelen Ion",
        Scale = 0.6,
		Pos = Vector( 10, 114, 34.3 ),
		Ang = Angle( 0, -3, 5 ),
        Phase = "A"
    },
    {
        Color1 = "BLUE",
        ID = "Whelen Ion",
        Scale = 0.6,
		Pos = Vector( -10, 114, 34.3 ),
		Ang = Angle( 0, 3, 5 ),
        Phase = "B"
    },
    {
        ID = "W4 - Mercura Gyroled Classic",
        Scale = 1,
		Pos = Vector( 21, 10, 72.3 ),
		Ang = Angle( -3, -45, -12),
		BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
    },
	{
        ID = "W4 - Mercura Gyroled Classic",
        Scale = 1,
		Pos = Vector( 15, 55, 49 ),
		Ang = Angle( 0, 0, 15 ),
		BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
    },
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M1", Components = {}, Disconnect = {} },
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
	Category = "Raytor",
	Author = "Raytor",
	Model = "models/metrohd/vw_passat_variant.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/metrohd/vw_passat_variant.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "banalise_-_passat_break_238419557", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

