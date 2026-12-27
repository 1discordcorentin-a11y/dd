-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_mercura_quartz.lua
AddCSLuaFile()

local name = "Mercura Quartz"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_quartz.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = "WHITE"
}


COMPONENT.Meta = {
	quartz = {
		AngleOffset = 0,
		W = 1.75,
		H = 1.75,
		Sprite = "sprites/emv/mercura_quartz",
		WMult = 1,
		Scale = 1,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
    },
}

COMPONENT.Positions = {

	[1] = { Vector( -0.2, 0,0 ), Angle( 0, 0, 0 ), "quartz"},
}

COMPONENT.Sections = {
	["quartz"] = {
			[1] =	{{1,"_1"}},	
	},
}

COMPONENT.Patterns = {
	["quartz"] = {
		["code1"] = {
			1,1,0,0
		},
		["code1A"] = {
			1,1,0,0
		},
		["code1B"] = {
			0,0,1,1
		},
		["code2"] = {
			1,0
		},	
		["code2A"] = {
			1,0
		},
		["code2B"] = {
			0,1
		},
	}
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["quartz"] = "code1",
			},
			M2 = {
				["quartz"] = "code2",
			},
			M3 = {
				["quartz"] = "code2",
			},
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )
