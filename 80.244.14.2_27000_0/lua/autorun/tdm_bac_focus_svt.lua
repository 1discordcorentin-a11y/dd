-- oink.industries
-- lua source: lua/autorun/tdm_bac_focus_svt.lua
AddCSLuaFile()

EMV_DEBUG = false


local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"

local EMV = {}


local name = "BAC Ford Focus"
local GYRO_Y = 34
local GYRO_Z = 48
local model = "models/tdmcars/for_focussvt.mdl"
local script = "scripts/vehicles/tdmcars/focussvt.txt"


EMV.Siren = 13

EMV.Color = nil
EMV.Skin = 0

EMV.BodyGroups = {
	{ 0, 1 }
}

EMV.Props = {
	{
		Model = "models/schmal/dome_light.mdl",
		Scale = 1,
		Pos = Vector(0, GYRO_Y, GYRO_Z),
		Ang = Angle( 0, 0, 0),
		Skin = 2,
		BodyGroups = {
			{ 1, 1 },
		},
		Color = Color( 255, 255, 255 )
	},	
}

EMV.Meta = {
	gyro = {
		AngleOffset = "R",
		W = 5,
		H = 7,
		Sprite = "sprites/emv/led_single",
		Scale = 3,
		Speed = 10,
	}
}

EMV.Positions = {
	[1] = { Vector(0, GYRO_Y, GYRO_Z+3.5), Angle(0,0,0), "gyro" },	
}


EMV.Sections = {
	["gyro"] = {
		{ {1,B} }
	}
}

EMV.Patterns = {
	["gyro"] = {
		["default"] = {
			1
		}
	}
}


EMV.Sequences = {
	Sequences = {
		{
			Name = "GYROPHARE",
			Components = {
				["gyro"] = "default"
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
				Author = "TDM, MrSsX, Schmal",
				Information = "vroom vroom",
				Model =	model,

			
				KeyValues = {				
						vehiclescript =	script
					    },
				IsEMV = true,
				EMV = EMV,
				HasPhoton = true,
				Photon = PI

}

list.Set( "Vehicles", V.Name, V )

if EMVU then EMVU:OverwriteIndex( name, EMV ) end
if Photon then Photon:OverwriteIndex( name, PI ) end
