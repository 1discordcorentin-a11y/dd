-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_yamaha_zodiac_ppp_pariscity.lua
AddCSLuaFile()

local VehicleName = "Yamaha Zodiac - PPP"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 7
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
}

EMV.SubMaterials = {
	["1"] = "models/w4nou/yamaha_zodiac_f15/color_sub_mat_bsp",
	["2"] = "models/w4nou/yamaha_zodiac_f15/yamaha_f15_cap_sub_mat_bpp",
}

EMV.Auto = {
	{
		ID = "W4 - Mercura Gyroled Classic",
		Scale = 1,
		Pos = Vector( 25, -60, 64 ),
		Ang = Angle( 0, 0, 0 ),
        BodyGroups = {
            {0,4},
            {1,3}
        }
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "GYROPHARE", Stage = "M1", Components = {}, Disconnect = {} },
	},
	Traffic = {
		{ Name = "NONE", Stage = "L", Components = {}, Disconnect = {} },
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_airboat",
	Category = "W4nou | Paris 75 Rôleplay",
	Author = "W4nou",
	Model = "models/w4nou/yamaha_zodiac_f15.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_yamaha_zodiac_f15.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "yamaha_zodiac_-_ppp_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

