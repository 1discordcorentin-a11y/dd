-- oink.industries
-- lua source: lua/autorun/crsk_audi_s5_2017_bac_by_azok30.lua
-- ###############################################################################################################################################################
-- ##																																							##
-- ##																																							##
-- ##	Script public, créer par Azok30, cependant, si toute modification et re-publication doit avoir lieu, il est obligatoire de notifié mon compte Steam		##
-- ##															en tant que créateur de l'objet.																##
-- ##																																							##
-- ##		© Copyright - 2017 - Création originale effectuée par Azok30, toute copie, re-upload, modification sans autorisation est strictement interdit.		##
-- ##																																							##
-- ##																																							##
-- ###############################################################################################################################################################

AddCSLuaFile()

local VehicleName = "BAC - Audi S5 2017"

local EMV = {}

EMV.Siren = 13
EMV.Skin = 0
EMV.Color = nil

EMV.BodyGroups = {}

EMV.Auto = {
	-- Phares avant
	{
		ID = "Whelen Ion Blue",
		Scale = 0,
		Pos = Vector( 29.7, 94.46, 30.27 ),
		Ang = Angle( 0, 0, 0 )
	},
	{
		ID = "Whelen Ion Blue",
		Scale = 0,
		Pos = Vector( -29.7, 94.46, 30.27 ),
		Ang = Angle( 0, 0, 0 )
	},
	-- Pare-brise avant
	{
		ID = "Whelen Ion Blue",
		Scale = 1,
		Pos = Vector( 23.42, 10.32, 57.86 ),
		Ang = Angle( 0, 0, 0 )
	},
	{
		ID = "Whelen Ion Blue",
		Scale = 1,
		Pos = Vector( -23.42, 10.32, 57.86 ),
		Ang = Angle( 0, 0, 0 )
	},
	-- Pare-brise arrière
	{
		ID = "Whelen Ion Blue",
		Scale = 1,
		Pos = Vector( -21.1, -53.86, 56.87 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Ion Blue",
		Scale = 1,
		Pos = Vector( 21.1, -53.86, 56.87 ),
		Ang = Angle( 0, 180, 0 )
	},
	-- Phares arrière
	{
		ID = "Whelen Ion Blue",
		Scale = 0,
		Pos = Vector( -30.74, -104.43, 20.92 ),
		Ang = Angle( 0, 180, 0 )
	},
	{
		ID = "Whelen Ion Blue",
		Scale = 0,
		Pos = Vector( 30.74, -104.43, 20.92 ),
		Ang = Angle( 0, 180, 0 )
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
	Category = "Azok30's Creations",
	Author = "Azok30 - www.publicrp.fr",
	Model = "models/crsk_autos/audi/s5_2017.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/crsk_autos/crsk_audi_s5_2017.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( name, EMV ) end
if Photon then Photon:OverwriteIndex( name, PI ) end
