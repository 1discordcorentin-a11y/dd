-- oink.industries
-- lua source: lua/autorun/paolo_renaultraficw4_pn_crs_refl.lua
AddCSLuaFile()

local VehicleName = "Renault Trafic CRS - Reflectif"

local EMV = {}

EMV.Siren = "w4nou_pn"
EMV.Skin = "models/w4nou/renault_trafic_2015/skincrs_refl"
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- car
	{ 2, 0 }, -- car
	{ 3, 1 }, -- license_plate
	{ 4, 0 }, -- antenna
	{ 5, 0 }, -- clamped1
	{ 6, 0 }, -- clamped2
	{ 7, 0 }, -- clamped3
	{ 8, 0 }, -- clamped4
	{ 9, 0 }, -- clamped5
	{ 10, 0 }, -- clamped6
	{ 11, 0 }, -- clamped7
	{ 12, 0 }, -- clamped8
	{ 13, 0 }, -- clamped9
	{ 14, 0 }, -- clamped10
	{ 15, 0 }, -- clamped11
	{ 16, 0 }, -- clamped12
}

EMV.SubMaterials = {
	["15"] = "paolo/shared/plate_77_paolo",
}

EMV.Props = {
	{
		Model = "models/w4nou/pare_buffle_crs_autoroute.mdl",
		Pos = Vector( 0, 123, 21 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = .9
	},
	{
		Model = "models/w4nou/support_gyroled.mdl",
		Pos = Vector( 37.5, -90, 90.4 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = Vector(0.9,0.9,1),
	},
	{
		Model = "models/w4nou/support_gyroled.mdl",
		Pos = Vector( -37.5, -90, 90.4 ),
		Ang = Angle( 0, 180, 0 ),
		Scale = Vector(0.9,0.9,1),
	},
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( -26, 25, 88.75 ),
		Ang = Angle( 0, 90, -3 ),
		Scale = 1.5,
	},
	{
		Model = "models/w4nou/deux_ton_vsav.mdl",
		Pos = Vector( 0, -1, 93 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = Vector(1,1,1.3),
		--Scale = 1.3,
	},
}

EMV.Auto = {
	{
		ID = "Flu Police Nationale",
		Scale = 1.05,
		Pos = Vector( 0, -85, 92.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( -37.9, -90, 93.75 ),
		Ang = Angle( 0, 180, 0 ),
		BodyGroups = {
			{ 0, 1 },
		},
	},
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( 37.9, -90, 93.75 ),
		Ang = Angle( 0, 180, 0 ),
		BodyGroups = {
			{ 0, 1 },
		},
	},
	{
        ID = "W4 - Mercura Gyroled Classic",
        Scale = 1,
        Pos = Vector( 0, 20, 90 ),
        Ang = Angle( 0, 0, 0 ),
        BodyGroups = {
            { 1, 3 },
		}
    },
	{
		ID = "Ion Police Trafic Paolo",
		Scale = 1,
		Pos = Vector( 13.5, 114.8, 34.15 ),
		Ang = Angle( -4, -4, 0 ),
	},
	{
		ID = "Ion Police Trafic Paolo",
		Scale = 1,
		Pos = Vector( -13.5, 114.8, 34.15 ),
		Ang = Angle( 4, 4, 0 ),
	},
}


EMV.Sequences = {
	Sequences = {
		{ Name = "Gyro ON", Stage = "M1", Components = {}, Disconnect = {} },
	},
	Traffic = {
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "FERMÉ", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Police Nationale - Paolo",
	Author = "PaoloLeDonuts",
	Model = "models/w4nou/renault_trafic_2015.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_renault_trafic_2015.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "renault_trafic_crs_refl_448877251", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

