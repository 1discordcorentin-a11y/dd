-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_taxi_paris.lua
AddCSLuaFile()

local B = "BLUE"

local name = "Taxi Paris"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/roof_sign_taxi_g7.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}

COMPONENT.Meta = {
	taxi = {
		AngleOffset = -90,
		W = 12.5,
		H = 5,
		Sprite = "sprites/emv/square",
		WMult = 2,
		Scale = 2
    },
}

COMPONENT.Positions = {

	[1] = { Vector( 2.35, 0, 9.5 ), Angle( 0, 180, 0 ), "taxi" },
	[2] = { Vector( -2.35, 0, 9.5 ), Angle( 0, 0, 0 ), "taxi" },
	[3] = { Vector( 2.35, 0, 9.5 ), Angle( 0, 180, 0 ), "taxi" },
	[4] = { Vector( -2.35, 0, 9.5 ), Angle( 0, 0, 0 ), "taxi" },
}

COMPONENT.Sections = {
	["taxi_sign"] = {
			[1] =	{{1,"GREEN"},{2,"GREEN"}},
			[2] =	{{3,"RED"},{4,"RED"}},		
	}
}

COMPONENT.Patterns = {
	["taxi_sign"] = {
		["dispo"] = {
			1
		},
		["indispo"] = {
			2
		},
		["none"] = {
			0
		}
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["taxi_sign"] = "dispo",
			},
			M2 = {
				["taxi_sign"] = "indispo",
			},
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
