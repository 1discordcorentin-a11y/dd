-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/codeandmodeling_mp_508_bac.lua
AddCSLuaFile()

local VehicleName = "BAC N - Peugeot 508"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 6
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- body
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
}

EMV.Props = {
	{
		Model = "models/codeandmodeling_mickael_peterson2/mini_gyro.mdl",
		Scale = 1,
		Pos = Vector(0, 0, 69),
		Ang = Angle(5, 90, 0)
	},
	{
		Model = "models/codeandmodeling_mickael_peterson/pare_soleil_police.mdl",
		Scale = 1,
		Pos = Vector(18, 13, 55),
		Ang = Angle(10, 92, 0)
	}
}

EMV.Auto = {
    {
        ID = "Dome Light Blue",
        Scale = 0,
        Pos = Vector( 5, 0, 69 ),
        Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE"
    },
    {
        ID = "Dome Light Blue",
        Scale = 0,
        Pos = Vector( -5, 0, 69 ),
        Ang = Angle( 0, 0, 0 ),
        Color1 = "BLUE"
    },
    {
        ID = "Small Front Interior Trio",
        Scale = 1.3,
        Pos = Vector( 0, 45, 44.5 ),
        Ang = Angle( 0, -90, 0 ),
        Color1 = "BLUE",
        Color1 = "WHITE"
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
	Model =	"models/crsk_autos/peugeot/508_2011.mdl",
	KeyValues = {vehiclescript = "scripts/vehicles/crsk_autos/crsk_peugeot_508_2011.txt"},
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end
