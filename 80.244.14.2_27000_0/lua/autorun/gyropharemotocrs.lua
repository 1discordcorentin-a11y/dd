-- oink.industries
-- lua source: lua/autorun/gyropharemotocrs.lua
AddCSLuaFile()

local VehicleName = "Moto Police Nationale CRS"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 4
EMV.Color = Color(255,255,255)

EMV.Props = {
    {
        Model = "models/props_trainstation/trainstation_column001.mdl",
        Pos = Vector( 6.5, -44, 20 ),
        Ang = Angle( 0, 0, 0),
        Scale = 0.13,
        Skin = 0,
        Color = Color(0,8,33),
        Bodygroups = {
            { 1, 1 }
        }
    },
	{
        Model = "models/w4nou/mercura_m80.mdl",
        Pos = Vector( 6.5, -44, 52 ),
        Ang = Angle( 0, 0, 0),
        Scale = 0.12,
        Skin = 0,
        Bodygroups = {
            { 1, 1 }
        }
    }
}

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
}

EMV.Auto = {
	{
		ID = "Gyroled Bleu",
		Scale = 0.80,
		Pos = Vector( 6.5, -44, 52.5 ),
		Ang = Angle( 0, 90, 0 )
	},
	{
		ID = "Whelen 400 Series New",
		Scale = 0.61,
		Pos = Vector( -14.06, 24.83, 38 ),
		Ang = Angle( 0, -80, 0 ),
		Phase = "A",
		Color1 = "BLUE",
		Color2 = "BLUE"		
	},
	{
		ID = "Whelen 400 Series New",
		Scale = 0.61,
		Pos = Vector( 14.06, 24.83, 38 ),
		Ang = Angle( 0, -100, 0 ),	
		Phase = "B",	
		Color1 = "BLUE",
		Color2 = "BLUE"
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "GYRO", Stage = "M1", Components = {}, Disconnect = {} }
	},
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Garry's Reskin",
	Author = "Honiga - BlackWun",
	Model = "models/azok30/victor_moto.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/victor_moto.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

