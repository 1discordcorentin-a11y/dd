-- oink.industries
-- lua source: lua/autorun/vhltest.lua
AddCSLuaFile()

local VehicleName = "VHLTEST"

local EMV = {}

EMV.Siren = "dt_pn"
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
}

EMV.Auto = {
	{
		ID = "BERKEYZ - GYRO GOUTE",
		Scale = 1.2,
		Pos = Vector( 19, 7, 64 ),
		Ang = Angle( 12.5, 50, 0 )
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
	Category = "ATEST",
	Author = "[Uranium] Berkeyz [iFIve]",
	Model = "models/azok30/renault_scenic_2.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/azok30/renault_scenic_2.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "vhltest_169767209", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

