-- oink.industries
-- lua source: lua/autorun/photon/library/auto/tanmo_whelenion.lua
AddCSLuaFile()

local name = "Whelen Ion Tanmo"

local COMPONENT = {}

COMPONENT.Model = "models/schmal/whelen_ion.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "WHITE",
	[2] = "GREEN",
	[3] = "RED"
}

COMPONENT.Meta = {
	auto_ion_left = {
		AngleOffset = 0,
		W = 6.9,
		H = 6.9,
		WMult = 1.5,
		Sprite = "sprites/emv/whelen_ion_left",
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
		Sprite = "sprites/emv/whelen_ion_right",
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
	["ion_full"] = {
		[1] = {
			{ 1, "_2" }, { 2, "_2" }
		},
		[2] = {
			{ 1, "_3" }, { 2, "_3" }
		},
		[3] = {
			{ 1, "_1" }, { 2, "_1" }
		}
	}
}

COMPONENT.Patterns = {
	["ion_full"] = {
		["green"] = { 1 },
		["red"] = { 2 },
		["off"] = { 3 }
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["ion_full"] = "green", },
		M2 = { ["ion_full"] = "red", },
		M3 = { ["ion_full"] = "off", },
		ALERT = {  },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
