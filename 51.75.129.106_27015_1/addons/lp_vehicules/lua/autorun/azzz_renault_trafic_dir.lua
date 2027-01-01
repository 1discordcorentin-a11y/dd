-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_trafic_dir.lua
AddCSLuaFile()

local VehicleName = "Renault Trafic - DIR"

local EMV = {}

EMV.Siren = "ambulance"
EMV.Skin = 3
EMV.Color = Color(255,255,255)

EMV.Props = {
    {
		Model = "models/monilac/pmv/pmv_orange.mdl",
		Pos = Vector( 63, -220, 89 ),
		Ang = Angle( 0, 0, 0 ),
        Scale = 5,
		Skin = 1
	},
	{
		Model = "models/w4nou/triflash/triflash_accident.mdl",
		Pos = Vector( 0, -65, 100.2 ),
		Ang = Angle( -90, -90, 0 ),
        Scale = 2.5,
		Skin = 1
	},
	{
		Model = "models/w4nou/triflash/triflash_accident.mdl",
		Pos = Vector( 0, -65, 100.2 ),
		Ang = Angle( -90, -90, 0 ),
        Scale = 2.5,
		Skin = 0
    },
    {
		Model = "models/w4nou/triflash/triflash_accident.mdl",
		Pos = Vector( 0, -65, 100.2 ),
		Ang = Angle( -90, -90, 0 ),
        Scale = 2.5,
		Skin = 2
    },
    {
		Model = "models/w4nou/triflash/triflash_accident.mdl",
		Pos = Vector( 0, -65, 100.2 ),
		Ang = Angle( -90, -90, 0 ),
        Scale = 2.5,
		Skin = 3
    },
    {
		Model = "models/w4nou/triflash/triflash_accident.mdl",
		Pos = Vector( 0, -65, 100.2 ),
		Ang = Angle( -90, -90, 0 ),
		Scale = 2.5,
		Skin = 4
    },
	{
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 0
    },
    {
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 1
	},
	{
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 6
	},
	{
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 5
	},
	{
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 2
	},
	{
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 3
	},
	{	
		Model = "models/w4nou/pmv_fr/pmv_fr.mdl",
		Pos = Vector( -7, -95, 87.6 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 1.94,
		Skin = 4
	},
}

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
}

EMV.Selections = {
    {
        Name = "Triflash",
        Options = {
            { Name = "Off"},
			{ Name = "Off Attention",Auto = {}, Props = {2} },
            { Name = "On Attention", Auto = {1}, Props = {0}},
            { Name = "Off Accident",Auto = {}, Props = {3} },
            { Name = "On Accident", Auto = {2}, Props = {0}},
            { Name = "Off Bouchon",Auto = {}, Props = {4} },
            { Name = "On Bouchon", Auto = {3}, Props = {0}},
            { Name = "Off Retrecissement",Auto = {}, Props = {5} },
            { Name = "On Retrecissement", Auto = {4}, Props = {0}},
            { Name = "Off Travaux",Auto = {}, Props = {6} },
			{ Name = "On Travaux", Auto = {5}, Props = {0}}
        }
	},
    {
        Name = "Panneau à Message Variable",
        Options = {
			{ Name = "Off", Props = {7}},
			{ Name = "--->", Props = {12}},
			{ Name = "<---", Props = {13}},
			{ Name = "<-->", Props = {11}},
			{ Name = "Accident", Props = {8}},
			{ Name = "Bouchon", Props = {10}},
			{ Name = "Travaux", Props = {9}}
        }
	},
	{
        Name = "Gyrophare",
        Options = {
			{ Name = "Bleu + Orange",Auto = {6,7,8}},
			{ Name = "Orange",Auto = {7,8,9}},
			{ Name = "Bleu",Auto = {6,10,11}},
        }
	},
	{
        Name = "Feux de pénetration",
        Options = {
			{ Name = "Orange",Auto = {14,15}},
			{ Name = "Bleu",Auto = {12,13}},
			{ Name = "Off",Auto = {}}
        }
	},
	{
        Name = "Support PMV",
        Options = {
			{ Name = "On", Props = {1}},
        }
	},
}

EMV.Auto = {
    {
		ID = "Triflash Attention W4nou",
		Scale = 2.5,
		Pos = Vector( -1, -88, 127.5 ),
		Ang = Angle( 0, -90, 0 )
	},
	{
		ID = "Triflash Accident W4nou",
		Scale = 2.5,
		Pos = Vector( -1, -88, 127.5 ),
		Ang = Angle( 0, -90, 0 )
    },
    {
		ID = "Triflash Bouchon W4nou",
		Scale = 2.5,
		Pos = Vector( -1, -88, 127.5 ),
		Ang = Angle( 0, -90, 0 )
    },
    {
		ID = "Triflash Retrecissement W4nou",
		Scale = 2.5,
		Pos = Vector( -1, -88, 127.5 ),
		Ang = Angle( 0, -90, 0 )
    },
    {
		ID = "Triflash Travaux W4nou",
		Scale = 2.5,
		Pos = Vector( -1, -88, 127.5 ),
		Ang = Angle( 0, -90, 0 )
	},
	{
		ID = "Federal Signal UltraStar",
		Scale = 1,
		Pos = Vector( 0, 18, 89.2 ),
		Ang = Angle( 2, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar Amber",
		Scale = 1,
		Pos = Vector( -36, -90, 102.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar Amber",
		Scale = 1,
		Pos = Vector( 33.7, -90, 102.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar Amber",
		Scale = 1,
		Pos = Vector( 0, 18, 89.2 ),
		Ang = Angle( 2, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar",
		Scale = 1,
		Pos = Vector( -36, -90, 102.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar",
		Scale = 1,
		Pos = Vector( 33.7, -90, 102.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -14, 119, 32 ),
		Ang = Angle( 0, -84, 0 ),
		Color1= "BLUE",
		Phases = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 14, 119, 32 ),
		Ang = Angle( 0, -99, 0 ),
		Color1= "BLUE"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -14, 119, 32 ),
		Ang = Angle( 0, -84, 0 ),
		Color1= "AMBER",
		Phases = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 14, 119, 32 ),
		Ang = Angle( 0, -99, 0 ),
		Color1= "AMBER"
	},
}

EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "LENT", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "RAPIDE", Stage = "D", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - DIR",
	Author = "Ayatoo",
	Model = "models/rytrak/renault_trafic.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/rytrak/renault_trafic_p.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_trafic_dir", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end
