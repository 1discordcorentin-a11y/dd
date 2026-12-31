-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/codeandmodeling_mp_mondeo_pn.lua
AddCSLuaFile()

local VehicleName = "POLICE - Ford Mondeo"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 4
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Body
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
	{ 8, 0 }, -- clamped8
}

EMV.Props = {
	{
		Model = "models/codeandmodeling_mickael_peterson2/antenne.mdl",
		Scale = 1,
		Pos = Vector(0, -50, 79.5),
		Ang = Angle(0, 0, 10)
	}
}

EMV.Auto = {
	{
		ID = "Federal Signal Legend Blue",
		Scale = 1,
		Pos = Vector( 0, -0.56, 81.03 ),
		Ang = Angle( 3, 90, 0 )
	},
    {
        ID = "Whelen 700",
        Scale = 0.92,
        Pos = Vector( 30.18, 115.66, 26.17 ),
        Ang = Angle( -6.01, -23.69, -90 ),
        Color1 = "BLUE"
    },
    {
        ID = "Whelen 700",
        Scale = 0.92,
        Pos = Vector( -29.7, 116.52, 26.17 ),
        Ang = Angle( 6.01, 23.69, -90 ),
        Color1 = "BLUE"
    },
    {
        ID = "Small Front Interior Trio",
        Scale = 1.3,
        Pos = Vector( 0, 56.92, 58.93 ),
        Ang = Angle( 0, -90, 0 ),
        Color1 = "BLUE",
        Color1 = "WHITE"
    },
	{
        ID = "TDM Rear Interior Lightbar",
        Scale = 1,
        Pos = Vector( 0, -60, 70 ),
        Ang = Angle( 0, -90, 0 ),
        Color1 = "BLUE",
        Color2 = "BLUE",
        Color3 = "BLUE"
    }
}
 
 
EMV.Sequences = {
    Sequences = {
        { Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
        { Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
        { Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
    },
    Traffic = {
        { Name = "AUCUN", Stage = "L", Components = {}, Disconnect = {} }
    }
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Mickael Peterson",
	Author = "CODE AND MODELING",
	Model = "models/smcars/2017_ford_mondeo.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/supercars/sm_mondeo17.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end
