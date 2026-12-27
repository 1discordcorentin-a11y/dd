-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/fireball_blue_w4nou.lua
AddCSLuaFile()

local B = "BLUE"

local name = "FireBall Blue W4nou"

local COMPONENT = {}

COMPONENT.Model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {{ 1, 1 },{ 2, 0 }}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
}

COMPONENT.Meta = {
	auto_dome_a = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = 8,
		W = 6,
		H = 5,
		Sprite = "sprites/emv/visionslr",
		Scale = 1,
		WMult = 1,
	},
	auto_dome_b = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -8,
		W = 6,
		H = 5,
		Sprite = "sprites/emv/visionslr",
		Scale = 1,
		WMult = 1,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -1.75, 0, -1 ), Angle( 0, 0, 0 ), "auto_dome_a" },
	[2] = { Vector( -1.75, 0, -1 ), Angle( 0, 0, 0 ), "auto_dome_b" },

}

COMPONENT.Sections = {
	["auto_light_dome"] = {
		[1] = { { 1, "_1" } },
		[2] = { { 2, "_1" } },
	},
}

COMPONENT.Patterns = {
	["auto_light_dome"] = {
		["mode1"] = { 1 },
		["mode1A"] = { 1 },
		["mode1B"] = { 2 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_light_dome"] = "mode1", },
		M2 = { ["auto_light_dome"] = "mode1", },
		M3 = { ["auto_light_dome"] = "mode1", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
