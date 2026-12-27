-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/flu_spot.lua
  
AddCSLuaFile()

local W = "WHITE"

local name = "FLU Spot w4nou"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/FLU/FLU_spot.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = W
}

COMPONENT.Meta = {
	FLU_spotlight = {
		AngleOffset = 0,
		W = 7.5,
		H = 7.5,
		WMult = .9,
		Sprite = "sprites/emv/emv_1x3",
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	}
}

COMPONENT.Positions = {

	[1] = { Vector( 42, -19, 56.75 ), Angle( 0, -90, -10 ), "FLU_spotlight" },

}

COMPONENT.Sections = {
	["FLU_spotlight"] = {
		[1] = { { 1, "_1" } }
	},
}

COMPONENT.Patterns = {
	["FLU_spotlight"] = {
		["none"] = { 0 }
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_whelen_spotlight"] = "none" },
		M2 = {},
		M3 = {}
	},
	Auxiliary = {},
	Illumination = {
		T = {
			{ 1, W }
		}
	}
}

EMVU:AddAutoComponent( COMPONENT, name )
