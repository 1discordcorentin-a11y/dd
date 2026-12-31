-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_megane_banalise.lua
AddCSLuaFile()

local VehicleName = "Renault Megane 4 Estate - Banalisé"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.Props = {
    {
        Model = "models/elkayaco/pare_soleil_paris_city.mdl",
        Pos = Vector( 19 , 27 , 55 ),
        Ang = Angle( 4, -4, 61 ),
        Scale = 0.8
    },
}

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
	{ 8, 0 }, -- clamped8
	{ 9, 0 }, -- clamped9
}

EMV.Selections = {
	{
        Name = "Gyrophare",
        Options = {
        	{ Name = "Toit", Auto = { 2,3 }},
            { Name = "Tableau de bord", Auto = { 1 }},
            { Name = "Désactivé" },
        },
	},
	{
        Name = "Par Soleil",
        Options = {
            { Name = "Désactivé"},
            { Name = "Activé", Props = { 1 } },
        },
    },
}

EMV.Auto = {
	{
		ID = "Gyroled Bleu",
		Scale = 1,
		Pos = Vector( 0, 48, 45.2 ),
		Ang = Angle( 10, 90, 0 )
	},
	{
		ID = "Gyroled Bleu",
		Scale = 1,
		Pos = Vector( 23.15, 9, 62 ),
		Ang = Angle( 9, 90, 4 )
	},
	{
		ID = "Federal Signal Viper Dual",
		Scale = 1,
		Color1 = "BLUE",
		Color2 = "BLUE",
		Pos = Vector( 0, 50.08, 45.61 ),
		Ang = Angle( 0, 90, 0 )
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} }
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
	Category = "Paris 75 Rôleplay - BAC",
	Author = "Ayatoo",
	Model = "models/azok30/renault_megane_4_estate_gt.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_megane_4_estate_gt.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "megane_4_banalise", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

