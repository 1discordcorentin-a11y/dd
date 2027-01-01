-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_renault_master_vtu.lua
AddCSLuaFile()

local VehicleName = "Renault Master VTU - Pompier"

local EMV = {}

EMV.Siren = "pompier"
EMV.Skin = 1
EMV.Color = Color(255,255,255)

EMV.Props = {
    {
		Model = "models/mike/echelle.mdl",
		Pos = Vector( 2, -30, 17 ),
		Ang = Angle( 0, -90, 0 ),
		Scale = 4,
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
}

EMV.Auto = {
	{
		ID = "Federal Signal UltraStar",
		Scale = 1,
		Pos = Vector( 1.5, -118, 105 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Federal Signal UltraStar",
		Scale = 1,
		Pos = Vector( 1.5, 1, 104 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( -9.6, 104, 27 ),
		Ang = Angle( 0, 275, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 1,
		Pos = Vector( 9.6, 104, 27 ),
		Ang = Angle( 0, 265, 0 ),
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
		{ Name = "NONE", Stage = "", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay - Pompier",
	Author = "Ayatoo",
	Model = "models/azok30/renault_master_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_master_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "master_vtu_pompiers", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

