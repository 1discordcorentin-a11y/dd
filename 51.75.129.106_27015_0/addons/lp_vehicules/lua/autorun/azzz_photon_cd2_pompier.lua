-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_photon_cd2_pompier.lua
AddCSLuaFile()

local VehicleName = "CD 2 - Pompier"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 1 }, -- CONES
	{ 2, 0 }, -- clamped1
	{ 3, 0 }, -- clamped2
	{ 4, 0 }, -- clamped3
	{ 5, 0 }, -- clamped4
	{ 6, 0 }, -- clamped5
}

EMV.Auto = {
    {
		ID = "Dome Light Blue",
		Scale = 2.3,
		Pos = Vector( -0, 120, 106 ),
		Ang = Angle( 0, 90, 0 )
    },
    {
		ID = "Dome Light Blue",
		Scale = 2.4,
		Pos = Vector( 20, 13.5, 130.7 ),
		Ang = Angle( 0, 90, 0 ),
    },
    {
		ID = "Dome Light Blue",
		Scale = 2.4,
		Pos = Vector( -40, -160, 111.5 ),
		Ang = Angle( 0, 90, 0 )
    },
    {
		ID = "Dome Light Blue",
		Scale = 2.4,
		Pos = Vector( 40, -160, 111.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen Ion",
		Scale = 1.5,
		Pos = Vector( 22, 165.5, 41.5),
		Ang = Angle( 0, -3, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "Whelen Ion",
		Scale = 1.5,
		Pos = Vector( -23, 165.5, 41.5),
		Ang = Angle( 0, 3, 0 ),
		Color1 = "BLUE",
		Phase = "A"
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
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/azok30/renault_midlum_300_fsr.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_midlum_300_fsr.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "cd_2_-_pompier_194695431", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

