-- oink.industries
-- lua source: lua/autorun/paolo_renaultraficw4_pn_ps_refl.lua
AddCSLuaFile()

local VehicleName = "Renault Trafic PS - Réfléctif"

local EMV = {}

EMV.Siren = "w4nou_pn"
EMV.Skin = "models/w4nou/renault_trafic_2015/skinps_refl"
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

EMV.Auto = {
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
	{
        ID = "Mercura MLX4 - Police",
        Scale = 1,
        Pos = Vector( 0, -28, 82.25 ),
        Ang = Angle( 0, 90, 0 ),
        BodyGroups = {
            { 0, 1 },
		}
    },
}

EMV.Props = {
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector( 0, -51.75, 89.1 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1.5,
	},
}

EMV.Sequences = {
	Sequences = {
		{ Name = "Gyro ON", Stage = "M1", Components = {}, Disconnect = {} },
	},
	Traffic = {
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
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
list.Set( "Vehicles", "renault_trafic_ps_refl_448877251", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

