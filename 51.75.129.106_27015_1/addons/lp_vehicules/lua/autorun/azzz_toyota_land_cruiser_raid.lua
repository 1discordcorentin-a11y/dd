-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/azzz_toyota_land_cruiser_raid.lua
AddCSLuaFile()

local VehicleName = "Toyota - Land Cruiser - RAID"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = Color(0,0,0)

EMV.BodyGroups = {
	{ 0, 0 }, -- body
	{ 1, 0 }, -- 123
	{ 2, 0 }, -- 1234
	{ 3, 1 }, -- 60th Anniversary badge
	{ 4, 2 }, -- Bullbar
	{ 5, 0 }, -- Grille
	{ 6, 0 }, -- Hood deflector
	{ 7, 1 }, -- Lights tinting front
	{ 8, 0 }, -- Lights tinting rear
	{ 9, 1 }, -- Model lettering
	{ 10, 0 }, -- Multimedia
	{ 11, 2 }, -- Rear bumper guards
	{ 12, 0 }, -- Roof bars
	{ 13, 1 }, -- Running boards
	{ 14, 1 }, -- Tow hitch
	{ 15, 1 }, -- Toyota logos
	{ 16, 1 }, -- V8 logo
	{ 17, 1 }, -- Window tinting front
	{ 18, 1 }, -- Window tinting rear
	{ 19, 0 }, -- Wheels front
	{ 20, 0 }, -- Wheels rear
	{ 21, 0 }, -- clamped1
	{ 22, 0 }, -- clamped2
	{ 23, 0 }, -- clamped3
	{ 24, 0 }, -- clamped4
	{ 25, 0 }, -- clamped5
	{ 26, 0 }, -- clamped6
	{ 27, 0 }, -- clamped7
	{ 28, 0 }, -- clamped8
}

EMV.Auto = {
	{
		ID = "FireBall Blue W4nou",
		Scale = 1,
		Pos = Vector( 20, 20, 91 ),
		Ang = Angle( -13, -70, 0 )
	}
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
	Category = "Paris 75 Rôleplay - RAID",
	Author = "W4nou",
	Model = "models/crsk_autos/toyota/landcruiser_200_2013_black.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/crsk_autos/crsk_toyota_landcruiser_200_2013_black.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "toyota_land_cruiser_raid", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

