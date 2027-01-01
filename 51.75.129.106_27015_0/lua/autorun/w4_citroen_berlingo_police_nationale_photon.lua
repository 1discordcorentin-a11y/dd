-- oink.industries
-- lua source: lua/autorun/w4_citroen_berlingo_police_nationale_photon.lua
AddCSLuaFile()

local VehicleName = "Citroen Berlingo - Police Nationale"

local EMV = {}

EMV.Siren = "w4nou_pn"
EMV.Skin = 2
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- car
	{ 2, 0 }, -- car
	{ 3, 1 }, -- roof_bar
	{ 4, 0 }, -- back_text
	{ 5, 0 }, -- clamped1
	{ 6, 0 }, -- clamped2
	{ 7, 0 }, -- clamped3
	{ 8, 0 }, -- clamped4
	{ 9, 0 }, -- clamped5
	{ 10, 0 }, -- clamped6
}

EMV.Props = {
	{
		Model = "models/w4nou/gps_balise.mdl",
		Pos = Vector(  0, -40, 77.25 ),
		Ang = Angle( 0, 0, 0 ),
		Scale = 1,
        SubMaterials = {
	        ["0"] = "models/w4nou/shared_texture/skin",
        }
	},
    {
        Model = "models/w4nou/roue_de_secours.mdl", 
        Pos = Vector( -2 , 0 , 0),
        Ang = Angle( 90, 0 , 0 ),
        Scale = .95,
        Skin = 0,
        AttachmentMerge = "wheel_fl", --attachment point to parent to, strictly defined by source. common values are wheel_fl, wheel_fr, wheel_rl, wheel_rr
        HideBone = "fl_wheel", --hide bones if completely replacing the model, varies by model author
        OffsetBone = "fl_axle",
        OffsetBoneAng = Angle(0,0,0),
        OffsetBonePos = Vector(0,0,0)
    },
}

EMV.Auto = {
	{
		ID = "Mercura MLX4",
		Scale = .74,
		Pos = Vector( 0, -15, 74.25 ),
		Ang = Angle( 3, 90, 0 ),
		Skin = 1,
        SubMaterials = {
	        ["8"] = "models/w4nou/shared_texture/blue_glass",
	        ["5"] = "models/w4nou/shared_texture/grey_rim"
        }
	}
}


EMV.Sequences = {
	Sequences = {
		{ Name = "GYROPHARE", Stage = "M1", Components = {}, Disconnect = {} },
	},
	Traffic = {
		{ Name = "ATTENTION", Stage = "C", Components = {}, Disconnect = {} },
		{ Name = "GAUCHE", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGENCE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "DROITE", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Model = "models/w4nou/citroen_berlingo_2011.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/w4nou/w4_citroen_berlingo_2011.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "citroen_berlingo_-_police_nationale_103075219", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

