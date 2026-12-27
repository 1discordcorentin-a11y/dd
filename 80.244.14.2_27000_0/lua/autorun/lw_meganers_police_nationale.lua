-- oink.industries
-- lua source: lua/autorun/lw_meganers_police_nationale.lua
AddCSLuaFile()

EMV_DEBUG = false

local name = "Renault Megane RS Police Nationale"

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local EMV = {}

EMV.Siren = 13

EMV.Color = nil
EMV.Skin = 11

EMV.BodyGroups = {
	{ 0, 1 }
}

EMV.Props = {
	{
		Model = "models/mrssx/rampe_mlx4.mdl",
		Scale = 1.1,
		Pos = Vector(0, 152, 68),
		Ang = Angle( 0, 90, 0),
		Skin = 1,
		BodyGroups = {
			{ 0, 0 },
		},
	},		
}

EMV.Meta = {
	gyro = {
		AngleOffset = "R",
		W = 4,
		H = 2,
		Sprite = "sprites/emv/circular_src",
		WMult = 1.8,
		Scale = 1.3,
		VisRadius = 0,
		Speed = 6.3,
	},
	rear = {
		AngleOffset = -90,
		W = 5,
		H = 5,
		Sprite = "sprites/emv/fs_valor",
		Scale = 0.7,
		WMult = 1.5
	},
}

EMV.Positions = {
	[1] = { Vector(  11.7, -13, 72 ), Angle( 0, 0, 0 ), "gyro" },	
	[2] = { Vector(  20, -13, 72 ), Angle( 0, 0, 0 ), "gyro" },	
	[3] = { Vector(  -11.7, -13, 72 ), Angle( 0, 180, 0 ), "gyro" },	
	[4] = { Vector(  -20, -13, 72 ), Angle( 0, 180, 0 ), "gyro" },

	[5] = { Vector(  -2.8, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
	[6] = { Vector(  2.8, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
	[7] = { Vector(  -8.8, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
	[8] = { Vector(  8.8, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
	[9] = { Vector(  -14.3, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
	[10] = { Vector(  14.3, -17.9, 71 ), Angle( 0, 180, 0 ), "rear" },	
}

EMV.Sections = {
	["lightbar"] = {
		{ {1,B},{2,B},{3,B},{4,B} }
	},
	["rear"] = {
		{ {5,A},{6,A},{7,A},{8,A},{9,A},{10,A} },

		{ {5,A},{6,A} },
		{ {7,A},{8,A} },
		{ {9,A},{10,A} },

		{ {10,A} },
		{ {8,A} },
		{ {6,A} },
		{ {5,A} },
		{ {7,A} },
		{ {9,A} },
	}
}

EMV.Patterns = {
	["lightbar"] = {
		["default"] = {
			1
		}
	},
	["rear"] = {
		["stop"] = {
			1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0
		},
		["centre"] = {
			2,2,2,2,2,2,3,3,3,3,3,3,4,4,4,4,4,4,4,4,4
		},
		["gauche"] = {
			5,5,5,5,5,5,6,6,6,6,6,6,7,7,7,7,7,7,8,8,8,8,8,8,9,9,9,9,9,9,10,10,10,10,10,10
		},
		["droite"] = {
			10,10,10,10,10,10,9,9,9,9,9,9,8,8,8,8,8,8,7,7,7,7,7,7,6,6,6,6,6,6,5,5,5,5,5,5
		},
		["aucun"] = {
			0
		},
	},
}


EMV.Sequences = {
	Sequences = {
		{
			Name = "ALL",
			Components = {
				["lightbar"] = "default",
				["rear"] = "aucun"
			}
		},
	},
	Traffic = {
	{
			Name = "<<< <<<",
			Components = {
				["rear"] = "gauche",
			}
	},
	{
			Name = "<<< >>>",
			Components = {
				["rear"] = "centre",
			}
	},
	{
			Name = ">>> >>>",
			Components = {
				["rear"] = "droite",
			}
	},
	{
			Name = "--- ---",
			Components = {
				["rear"] = "stop",
			}
	},
}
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
				// Required information
				Name =	name,
				Class = "prop_vehicle_jeep",
				Category = "MrSsX Vehicles",

				// Optional information
				Author = "LoneWolfie, Schmal, MrSsX",
				Information = "vroom vroom",
				Model =	"models/lonewolfie/ren_meganers.mdl",

			
				KeyValues = {				
						vehiclescript =	"scripts/vehicles/lwcars/ren_meganers.txt"
					    },
				IsEMV = true,
				EMV = EMV,
				HasPhoton = true,
				Photon = PI

}

list.Set( "Vehicles", V.Name, V )

if EMVU then EMVU:OverwriteIndex( name, EMV ) end
if Photon then Photon:OverwriteIndex( name, PI ) end
