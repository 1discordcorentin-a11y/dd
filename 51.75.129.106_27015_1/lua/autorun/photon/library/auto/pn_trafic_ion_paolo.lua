-- oink.industries
-- lua source: lua/autorun/photon/library/auto/pn_trafic_ion_paolo.lua
AddCSLuaFile()

local name = "Ion Police Trafic Paolo"

local COMPONENT = {}

COMPONENT.Model = "models/sentry/props/ion_photon.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE"
}

COMPONENT.Meta = {
	auto_ion_left = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1.5,
		Sprite = "sprites/emv/whelen_ion_left_new",
		Scale = .66,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
	auto_ion_right = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1.5,
		Sprite = "sprites/emv/whelen_ion_right_new",
		Scale = .66,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_left" },
	[2] = { Vector( -1.46, 0.5, 0 ), Angle( 0, 0, 0 ), "auto_ion_right" },

}

COMPONENT.Sections = {
	["auto_ion"] = {
		[1] = { { 1, "_1", .88 }, { 2, "_1", .88 },  }
	},
}

COMPONENT.Patterns = {
	["auto_ion"] = {
		["stage1"] = { 1, 1, 1, 1, 1, 0, 0, 0, 0, 0,  },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_ion"] = "stage1", },
		M2 = { ["auto_ion"] = "stage1", },
		M3 = { ["auto_ion"] = "stage1", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
