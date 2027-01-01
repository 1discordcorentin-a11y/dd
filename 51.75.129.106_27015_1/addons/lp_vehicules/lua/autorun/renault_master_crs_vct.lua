-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/renault_master_crs_vct.lua
AddCSLuaFile()

local VehicleName = "Renault Master - VCT"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 7
EMV.Color = Color(255,255,255)

EMV.Selections = {
    {
        Name = "Store",
        Options = {
			{ Name = "Rangé",Props = {5}},
			{ Name = "Déployé",Props = {6}},
        }
	},
	{
        Name = "Autre",
        Options = {
			{ Name = "Activé",Auto = {1,2,3,4,5,6},Props = {1,2,3,4,7}},
        }
	},
}

EMV.Props = {
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 0, -4, 104 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.2,
	},
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( -15, -70, 104 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.2,
	},
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 15, -70, 104 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.2,
	},
	{
		Model = "models/w4nou/aeration_vsav.mdl",
		Pos = Vector( 0, -40, 104.8),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1,
	},
	{
		Model = "models/w4nou/store_vehicule.mdl",
		Pos = Vector( 78.8, -88, 10 ),
		Ang = Angle( 0, 180, 0 ),
		Scale = 1,
	},
	{
		Model = "models/w4nou/store_vehicule.mdl",
		Pos = Vector( 78.8, -88, 10 ),
		Ang = Angle( 0, 180, 0 ),
		Scale = 1,
		BodyGroups = {
			{ 1, 1 }
		}
	},
	{
		Model = "models/w4nou/mat_6m.mdl",
		Pos = Vector( 18, -94, 100.7 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 0.8,
		BodyGroups = {
            {1,1},
        }
	},
}

EMV.SubMaterials = {
	["0"] = "models/w4nou/shared_texture/black",
	["11"] = "models/w4nou/renault_master_2017/skin7",
	["8"] = "models/w4nou/inetvu_1200/black_metal",
	["9"] = "models/w4nou/shared_texture/black",
}

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- car
	{ 2, 0 }, -- car
	{ 3, 0 }, -- license_plate
	{ 4, 0 }, -- bumper
	{ 5, 0 }, -- antenna
	{ 6, 0 }, -- back
	{ 7, 1 }, -- side
	{ 8, 0 }, -- clamped1
	{ 9, 0 }, -- clamped2
	{ 10, 0 }, -- clamped3
	{ 11, 0 }, -- clamped4
	{ 12, 0 }, -- clamped5
	{ 13, 0 }, -- clamped6
	{ 14, 0 }, -- clamped7
	{ 15, 0 }, -- clamped8
	{ 16, 0 }, -- clamped9
	{ 17, 0 }, -- clamped10
}

EMV.Auto = {
	{
		ID = "Whelen Tir3",
		Scale = 0.9,
		Pos = Vector( -11, 110.5, 33 ),
		Ang = Angle( 0, -87, 0 ),
		Color1 = "BLUE",
		Phase = "A"
	},
	{
		ID = "Whelen Tir3",
		Scale = 0.9,
		Pos = Vector( 11, 110.5, 33 ),
		Ang = Angle( 0, -97, 0 ),
		Color1 = "BLUE",
		Phase = "B"
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.85,
		Pos = Vector( 24, 14, 103 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.85,
		Pos = Vector( -24, 14, 103 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.85,
		Pos = Vector( 18, -104, 103 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 0.85,
		Pos = Vector( -24, -104, 103 ),
		Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            {0,1},
        }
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
	Category = "Paris 75 Rôleplay - CRS",
	Author = "Ayatoo",
	Model = "models/w4nou/renault_master_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_renault_master_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "crs_master_vct", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

