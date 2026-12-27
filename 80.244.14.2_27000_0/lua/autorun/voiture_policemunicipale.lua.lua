-- oink.industries
-- lua source: lua/autorun/voiture_policemunicipale.lua.lua
AddCSLuaFile()

local VehicleName = "Citroen C4 Police Municipale"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 9
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- Body
	{ 1, 0 }, -- misc
	{ 2, 0 }, -- frontbumper
	{ 3, 1 }, -- skirts
	{ 4, 0 }, -- rearbumper
	{ 5, 0 }, -- hood
	{ 6, 0 }, -- wheel
	{ 7, 0 }, -- headlight
	{ 8, 0 }, -- rearlight
}

EMV.Auto = {
	{
		ID = "Code 3 RX2700 Blue",
		Scale = 0.78,
		Pos = Vector( 0, -19.29, 68.78 ),
		Ang = Angle( 1.45, 90, 0 )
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
	Category = "Alex Noel™",
	Author = "Alex Noel™",
	Model = "models/tdmcars/cit_c4.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/tdmcars/c4.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

