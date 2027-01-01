-- oink.industries
-- lua source: lua/autorun/passat_banalise_banalise.lua
AddCSLuaFile()

local VehicleName = "Banalisee - Passat Berline"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(50,50,50)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
}

EMV.Selections ={ 
    {
        Name = "Gyroled",
        Options = {
            { Name = "Boite à gants", },
            { Name = "Tableau de Bord", Auto = {2}},
            { Name = "Toit", Auto = {1},Props = {1}},
        }
    },
    {
        Name = "Pare Soleil",
        Options = {
            { Name = "Ranger", Props = {4}},
            { Name = "Sortie", Props = {5}},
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
            { Name = "Sortie", Auto = {5}},
        }
    },
    {
        Name = "Plaque immatriculation",
        Options = {
            { Name = "Plaque immatriculation", Props = {2,3}},
            { Name = "Pas de Plaque immatriculation",},
        }
    },
}

EMV.Props = {
	{
		Model = "models/w4nou/cable_gyro_308.mdl",
		Pos = Vector( 3.5, 8, -5.5),
		Ang = Angle( 0, 0, 0),
		Scale = 1,
		Skin = 0
	},
    {
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( 0, 111.5, 16.3 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fq-941-kx",
		},
    },
    {
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( 0, -114.3, 18.8 ),
		Ang = Angle( 0, 180, 0 ),
        Scale = 1,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fq-941-kx",
		},
    },
    {
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 15, 10, 58.5),
        Ang = Angle( 2, 0, -110),
        Scale = 1 ,
        Skin = 0
    },
    {
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 15, 17, 48 ),
        Ang = Angle( 3, 0, 0),
        Scale = 1 ,
        Skin = 0
    },
}

EMV.Auto = {
    {
        ID = "W4 - Mercura Gyroled Classic",
        Scale = 1,
		Pos = Vector( 24, 15.3, 58.8 ),
		Ang = Angle( 9, 0, -17 ),
		BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
    },
    {
        ID = "W4 - Mercura Gyroled Classic",
        Scale = 1,
		Pos = Vector( 19, 40.5, 40 ),
		Ang = Angle( 0, 0, 2 ),
		BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
    },
    {
        Color1 = "BLUE",
        ID = "Federal Signal MicroPulse",
        Scale = 0.6,
		Pos = Vector( 10, 105, 24.95),
		Ang = Angle( -1, -3, 0 )
    },
    {
        Color1 = "BLUE",
        ID = "Federal Signal MicroPulse",
        Scale = 0.6,
		Pos = Vector( -10, 105, 24.95 ),
		Ang = Angle( 1, 3, 5 )
    },
    {
		Color1 = "BLUE",
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Pos = Vector( 0, 44.5, 42 ),
		Ang = Angle( 0, 90, 0)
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
	Category = "Raytor",
	Author = "Pascal Gato I Bakari Biceps",
	Model = "models/rytrak/vw_passat_rytrak.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/vw_passat_rytrak.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "banalisee_-_passat_berline_238419557", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

