-- oink.industries
-- lua source: lua/autorun/crsk_308_autoecole_azok30.lua
--[[
							 _    ____   ___  _        _____                _   _                 
			 /\             | |  |___ \ / _ \( )      / ____|              | | (_)                
			/  \    _______ | | __ __) | | | |/ ___  | |     _ __ ___  __ _| |_ _  ___  _ __  ___ 
		   / /\ \  |_  / _ \| |/ /|__ <| | | | / __| | |    | '__/ _ \/ _` | __| |/ _ \| '_ \/ __|
		  / ____ \  / / (_) |   < ___) | |_| | \__ \ | |____| | |  __/ (_| | |_| | (_) | | | \__ \
		 /_/    \_\/___\___/|_|\_\____/ \___/  |___/  \_____|_|  \___|\__,_|\__|_|\___/|_| |_|___/

		 
						Script public mis à disposition de la communauté Garry's Mod,
						  toute modification, re-publication ou autre est interdite
								sauf si autorisation de son auteur (Azok30).

					________________________________________________________________

					
								STEAM_0:1:111566619 - 76561198183398967
								  http://steamcommunity.com/id/Azok30/
								  
					________________________________________________________________
					
						2015 - 2017 © Azok30's Creations - Tous droits réservés.
						

]]
AddCSLuaFile()

local VehicleName = "AUTO ECOLE - Peugeot 308"

local EMV = {}

EMV.Siren = 0
EMV.Skin = 8
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {}

EMV.Auto = {}

EMV.Props = {
	{
		Model = "models/autoecole_prop/autoecole_prop.mdl",
		Scale = 3,
		Pos = Vector(0, -61, 72.8),
		Ang = Angle( 0, 0, 5),
		Skin = 2,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	},	
}

EMV.Sequences = {
	Sequences = {
		{ Name = "AUCUN", Stage = "M1", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "AUCUN", Stage = "L", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "Azok30's Creations",
	Author = "Azok30",
	Model = "models/crsk_autos/peugeot/308gti_2011.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/crsk_autos/crsk_peugeot_308gti_2011.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

