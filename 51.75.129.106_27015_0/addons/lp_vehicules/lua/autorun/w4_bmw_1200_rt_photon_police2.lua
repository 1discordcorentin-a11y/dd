-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/w4_bmw_1200_rt_photon_police2.lua
AddCSLuaFile()

local VehicleName = "BMW 1200 RT - Police Nationale 2"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Body
	{ 1, 0 }, -- Body1
	{ 2, 0 }, -- Body2
	{ 3, 0 }, -- Body3
	{ 4, 1 }, -- Police Blinkers
	{ 5, 0 }, -- Steer
	{ 6, 0 }, -- Sus
	{ 7, 0 }, -- Wheels
}

EMV.SubMaterials = {
	["0"] = "models/w4_reskin_yogi/bmw_1200rt/skin4",
}

EMV.Props = {
	{
		Model = "models/w4nou/mat_moto.mdl",
		Pos = Vector( 10, -40, 40 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = .6
	},
    {
		Model = "models/hunter/blocks/cube025x125x025.mdl",
		Pos = Vector( 10, 25, 43.5),
		Ang = Angle( 0, 90, -45 ),
		Scale =  Vector( 0.05, 0.1, 0.05),
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/black"
        } 
	},
    {
		Model = "models/hunter/blocks/cube025x125x025.mdl",
		Pos = Vector( 11.5, 25, 43.5),
		Ang = Angle( 0, 90, -45 ),
		Scale =  Vector( 0.05, 0.1, 0.05),
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/black"
        } 
	},
    {
		Model = "models/hunter/blocks/cube025x125x025.mdl",
		Pos = Vector( -10, 24.5, 43.5),
		Ang = Angle( 0, -90, -45 ),
		Scale =  Vector( 0.05, 0.1, 0.05),
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/black"
        } 
	},
    {
		Model = "models/hunter/blocks/cube025x125x025.mdl",
		Pos = Vector( -11.5, 24.5, 43.5),
		Ang = Angle( 0, -90, -45 ),
		Scale =  Vector( 0.05, 0.1, 0.05),
        SubMaterials = {
            ["0"] = "models/w4nou/shared_texture/black"
        } 
	},
	{
		Model = "models/props/cs_office/fire_extinguisher.mdl",
		Pos = Vector( 12.5, -23,17.5 ),
		Ang = Angle( 0, 180, 25 ),
		Scale = .65
	},
}

EMV.Auto = {
	{
		ID = "Federal Signal - LM 400",
		Scale = .85,
		Pos = Vector( 10, -40, 58.5 ),
		Ang = Angle( 0, 90, 0 )
	},
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( -14, 25, 47.5 ),
		Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE",
        Phase = "A"
	},
    {
		ID = "Whelen Ion",
		Scale = 1,
		Pos = Vector( 14, 25, 47.5 ),
		Ang = Angle( 0, 0, 0 ),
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
		{ Name = "LEFT", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "RIGHT", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "W4nou - Paris 75 Rôleplay",
	Author = "W4nou",
	Model = "models/cardacane/bmw_1200rt.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/bmw1200rt.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "bmw_-_police_nationale2_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

