-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_peugeot_308_2_bac.lua
AddCSLuaFile()

local VehicleName = "Peugeort 308 2 - BAC"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
}

EMV.Selections = {
    {
        Name = "Gyrophare",
        Options = {
            { Name = "toit", Auto = { 1 } },
            { Name = "tableau de bord", Auto = { 2 } },
            { Name = "rien" },
        },
    }
}

EMV.Auto = {
	{
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( 18, 0, 60 ),
		Ang = Angle( -10, 270, -5 )
    },
    {
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( 0, 33,40 ),
		Ang = Angle( 5, 270, 0 )
    }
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
	Category = "Paris 75 Rôleplay - BAC",
	Author = "Ayatoo",
	Model = "models/azok30/peugeot_308_2.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/peugeot_308_2.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "peugeot_308_bac", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

