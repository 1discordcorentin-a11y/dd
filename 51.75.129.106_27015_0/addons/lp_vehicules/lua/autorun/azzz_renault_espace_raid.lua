-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_espace_raid.lua
AddCSLuaFile()

local VehicleName = "Renault Espace 3 - RAID"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
}

EMV.Selections = {
    {
        Name = "Gyrophare",
        Options = {
            { Name = "Toit", Auto = { 1 } },
            { Name = "Tableau de bord", Auto = { 2 } },
            { Name = "Aucun" },
        },
    }
}

EMV.Auto = {
    {
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( 8, 6, 77.3 ),
		Ang = Angle( 0, 270, 0 )
    },
    {
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( -10, 50, 50 ),
		Ang = Angle( -10, 270, 0 )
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
	Category = "Paris 75 Rôleplay - RAID",
	Author = "Ayatoo",
	Model = "models/mike/pariscity_roleplay/renault_espace_3.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/mike/azzz_renault_espace_3.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_espace_3_-_raid_194695431", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

