-- oink.industries
-- lua source: lua/autorun/lw_sprinter_bri.lua
AddCSLuaFile()

local VehicleName = "Mercedes Sprinter BRI"
local B = "BLUE"
local EMV = {}

EMV.Siren = 13
EMV.Color = Color(255,255,255)
EMV.Skin = nil

EMV.BodyGroups = {
	{ 3, 0 }
}

EMV.Props = {
	{
		Model = "models/schmal/dome_light.mdl",
		Scale = 1,
		Pos = Vector(20, -95, 107),
		Ang = Angle( 0, 90, 0),
		Skin = 2,
		BodyGroups = {
			{ 0, 0 },
		},
	},	
	{
		Model = "models/schmal/dome_light.mdl",
		Scale = 1,
		Pos = Vector(-20, -95, 107),
		Ang = Angle( 0, 90, 0),
		Skin = 2,
		BodyGroups = {
			{ 0, 0 },
		},
	},	
	{
		Model = "models/schmal/dome_light.mdl",
		Scale = 1,
		Pos = Vector(0, 22, 107),
		Ang = Angle( 0, -90, 0),
		Skin = 2,
		BodyGroups = {
			{ 0, 0 },
		},
	},
}

EMV.Meta = {
	gyro = {
		AngleOffset = "R",
		W = 5,
		H = 7,
		Sprite = "sprites/emv/circular_src",
		Scale = 2,
		WMult = 1.5,
		Speed = 5
	},
}

EMV.Positions = {
	[1] = { Vector(  -20, -95, 110 ), Angle( 0, 0, 0 ), "gyro" },	
	[2] = { Vector(  20, -95, 110 ), Angle( 0, 0, 0 ), "gyro" },	
	[3] = { Vector(  0, 22, 110 ), Angle( 0, 180, 0 ), "gyro" },
}

EMV.Sections = {
	["gyro"] = {
		{ {1,B},{2,B},{3,B}}
	},
}

EMV.Patterns = {
	["gyro"] = {
		["alt"] = {
			1
		},
	},
}
if SERVER then
	hook.Add( "OnEntityCreated", "lw_bri_truck", function( veh )
		timer.Simple( 0., function()
			if IsValid( veh ) and veh.VehicleTable then
				if veh.VehicleTable.Name == "Mercedes Sprinter BRI" then
					veh:SetSubMaterial( 5, "models/lonewolfiescars/merc_sprinter_swb_skins/mercedes_sprinter_bri" )
				end
			end
		end )
	end )
end
EMV.Sequences = {
	Sequences = {
		{
			Name = "CODE 1",
			Components = {
				["gyro"] = "alt",
			}
		},
	},
}

local PI = {}

PI.Meta = {
	
}

PI.Positions = {
	
}

PI.States = {}

PI.States.Headlights = {}
PI.States.Brakes = {}
PI.States.Blink_Left = {}
PI.States.Blink_Right = {}
PI.States.Reverse = {}
PI.States.Running = {}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "MrSsX Vehicles",
	Author = "MrSsX",
	Model = "models/lonewolfie/merc_sprinter_swb.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/LWCars/merc_sprinter_swb.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", VehicleName, V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

