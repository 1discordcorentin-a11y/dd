-- oink.industries
-- lua source: lua/autorun/skodabaccrame.lua
AddCSLuaFile()

local VehicleName = "Skoda Octavia - Banalisée"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(220,220,220)

EMV.BodyGroups = {
	{ 0, 0 }, -- body
	{ 1, 0 }, -- clamped11
	{ 2, 0 }, -- clamped12
	{ 3, 1 }, -- Badge (Logo)
	{ 4, 0 }, -- Badge (Trunk)
	{ 5, 2 }, -- Badge (vRS)
	{ 6, 0 }, -- Bumper (Front)
	{ 7, 0 }, -- Bumper (Rear)
	{ 8, 0 }, -- Multimedia display
	{ 9, 0 }, -- Headlight sticker
	{ 10, 0 }, -- Roof
	{ 11, 3 }, -- Spoiler
	{ 12, 0 }, -- Window tint (Windshield)
	{ 13, 0 }, -- Window tint (Front)
	{ 14, 0 }, -- Window tint (Rear)
	{ 15, 0 }, -- clamped1
	{ 16, 0 }, -- clamped2
	{ 17, 0 }, -- clamped3
	{ 18, 0 }, -- clamped4
}

EMV.Selections =
{   
    {
        Name = "Gyroled",
        Options = {
            { Name = "Boite à gants", },
            { Name = "Tableau de Bord", Auto = {5}},
            { Name = "Toit", Auto = {1},Props = {3}},
        }
    },
    {
        Name = "Pare Soleil",
        Options = {
            { Name = "Ranger", Props = {2}},
            { Name = "Sortie", Props = {1}},
        }
    },
    {
        Name = "Dashlight",
        Options = {
            { Name = "Ranger", },
            { Name = "Sortie", Auto = {4}},
        }
    },
    {
        Name = "Feu de Pénétration",
        Options = {
            { Name = "Ranger", },
            { Name = "Sortie", Auto = {2,3}},
        }
    },
    {
        Name = "Plaque d'immatriculataion",
        Options = {
            { Name = "Installée", Props = {4,5}},
        }
    },
    {
        Name = "Roue de Secours",
        Options = {
            { Name = "Installée", Props = {6,7,8,9}},
        }
    },
}

EMV.Auto = 
{
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( 24.6, 8, 68.3),
		Ang = Angle( 6, 0, -10),
        BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
	},
        {
		Color1 = "BLUE",
		ID = "Whelen Ion",
		Scale = 0.3,
		Pos = Vector( -10, 114.2, 27 ),
		Ang = Angle( 0, 5, 0 )
	},
    {
		Color1 = "BLUE",
		ID = "Whelen Ion",
		Scale = 0.3,
		Pos = Vector( 10, 114.2, 27 ),
		Ang = Angle( 0, -5, 0 )
	},
    {
		Color1 = "BLUE",
        ID = "Federal Signal Viper Dual",
        Scale = 1,
		Pos = Vector( 0, 47.8, 49),
        Ang = Angle( 0, 90, 0)
    },
    {
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( 10, 45, 47.5),
		Ang = Angle( 0, 0, 4),
        BodyGroups = {
			{ 0, 3 },
			{ 1, 0},
        },
	},
}   

EMV.Props = {
    {
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 15 , 17.2, 56 ),
        Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 0
    },
	{
        Model = "models/w4nou/pare_soleil.mdl",
        Pos = Vector( 15 , 10, 66.8 ),
        Ang = Angle( 5, -5, 250 ),
        Scale = 1,
        Skin = 0
    },
    {
        Model = "models/w4nou/cable_gyro_308.mdl",
        Pos = Vector( 4.5 , 1, 4),
        Ang = Angle( 0, 0, 0 ),
        Scale = 1,
        Skin = 0
    },
    {
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( 0, 116, 22 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 0.9,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fq-775-lb",
		},
    },
    {
        Model = "models/w4nou/french_license_plate_front.mdl",
		Pos = Vector( -0.2, -111.8, 39),
		Ang = Angle( 0, 180, 18 ),
        Scale = 0.9,
        Skin = 0,
		SubMaterials = {
			["0"] = "models/raytor/fq-775-lb",
		},
    },
    {
        Model= "models/lonewolfie/wheels/wheel_2015chargerpolice.mdl", 
        Pos = Vector( 4 , 0 , 0),
        Ang = Angle( 0, 90 , 0 ),
        Scale = 0.96,
        Skin = 0,
        AttachmentMerge = "wheel_fr",
        HideBone = "Koleso_FR",
        OffsetBone = "Os_FR",
        OffsetBoneAng = Angle(0,0,0),
        OffsetBonePos = Vector(0,0,0),
    },
	    {
        Model= "models/lonewolfie/wheels/wheel_2015chargerpolice.mdl", 
        Pos = Vector( 4,0,0),
        Ang = Angle( 0, 90 , 0 ),
        Scale = 0.96,
        Skin = 0,
        AttachmentMerge = "wheel_rr",
        HideBone = "Koleso_RR",
        OffsetBone = "Os_RR",
        OffsetBoneAng = Angle(0,0,0),
        OffsetBonePos = Vector(0,0,0),
    },
	{
        Model= "models/lonewolfie/wheels/wheel_2015chargerpolice.mdl", 
        Pos = Vector( -4,0,0),
        Ang = Angle( 0, 270 , 0 ),
        Scale = 0.96,
        Skin = 0,
        AttachmentMerge = "wheel_rl",
        HideBone = "Koleso_RL",
        OffsetBone = "Os_RL",
        OffsetBoneAng = Angle(0,0,0),
        OffsetBonePos = Vector(0,0,0),
    },
	{
        Model= "models/lonewolfie/wheels/wheel_2015chargerpolice.mdl", 
        Pos = Vector( -4,0,0),
        Ang = Angle( 0, 270 , 0 ),
        Scale = 0.96,
        Skin = 0,
        AttachmentMerge = "wheel_fl",
        HideBone = "Koleso_FL",
        OffsetBone = "Os_FL",
        OffsetBoneAng = Angle(0,0,0),
        OffsetBonePos = Vector(0,0,0),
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
	Author = "Raytor",
	Model = "models/crsk_autos/skoda/octavia_vrs_2018.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/crsk_autos/crsk_skoda_octavia_vrs_2018.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "skoda_octavia_-_banalise_238419557", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

