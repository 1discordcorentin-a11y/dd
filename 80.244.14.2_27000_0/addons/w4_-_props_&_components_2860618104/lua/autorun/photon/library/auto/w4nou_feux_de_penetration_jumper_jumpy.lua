-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_feux_de_penetration_jumper_jumpy.lua
AddCSLuaFile()

local name = "Feux Penetration Jumper Jumpy"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/feux_de_penetration_jumper_jumpy.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar"
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "WHITE"
}


COMPONENT.Meta = {
	feux = {
		AngleOffset = -90,
		W = 7.5,
		H = 7.5,
		Sprite = "sprites/emv/circular_src",
		WMult = 1,
		Scale = 1
    },
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 2,0 ), Angle( 0, 0, 0 ), "feux" }
}

COMPONENT.Sections = {
	["feux_penetration"] = {
			[1] =	{{1,"WHITE", {-16, 0, 10}}},	
			[2] =	{{1,"WHITE", {16, 0, 10}}},	
	},
}

COMPONENT.Patterns = {
	["feux_penetration"] = {
		["code1"] = {
			1
		},
		["code1A"] = {
			1
		},
		["code1B"] = {
			2
		},
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["feux_penetration"] = "code1",
			},
			M2 = {
				["feux_penetration"] = "code1",
			},
			M3 = {
				["feux_penetration"] = "code1",
			},
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
