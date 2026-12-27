-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_w4nou_whelen_dominator_reversed_smu_38.lua
AddCSLuaFile()

local name = "W4 Whelen Dominator 8 SAMU 38"

local W = "S_WHITE"
local COMPONENT = {}

COMPONENT.Model = "models/sentry/props/dominator8.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Category = "Lightbar" 
COMPONENT.Bodygroups = {}
COMPONENT.DefaultColors = {
	[1] = "AMBER",
}

COMPONENT.Meta = {
	dominator = {
		AngleOffset = -90,
		W = 3.2,
		H = 3.2,
		Sprite = "sentry/props/dominator/tir3_sprite",
		WMult = .5,
		Scale = .36,
		EmitArray = {
			Vector( -1, 0, 0 ),
			Vector( 0, 0, 0 ),
			Vector( 1, 0, 0 ),
		}
	},
}

COMPONENT.Positions = {
	[1] = { Vector( -0.2, -14.75, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[2] = { Vector( -0.2, 14.75, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[3] = { Vector( -0.2, -10.52, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[4] = { Vector( -0.2, 10.52, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[5] = { Vector( -0.2, -6.33, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[6] = { Vector( -0.2, 6.33, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[7] = { Vector( -0.2, -2.14, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
	[8] = { Vector( -0.2, 2.14, 0.01 ), Angle( 0, 0, 0 ), "dominator" },
}

COMPONENT.Sections = {
	["auto_dom"] = {
		[1] = { { 1, "_1"},{ 3, "_1"},{ 5, "_1"},{ 7, "_1"}, },
		[2] = { { 2, "_1"},{ 4, "_1"},{ 6, "_1"},{ 8, "_1"}, },
		[3] = { { 1, "_1"},{ 2, "_1"},{ 3, "_1"},{ 4, "_1"},{ 5, "_1"},{ 6, "_1"},{ 7, "_1"},{ 8, "_1"}, },
	},
}

COMPONENT.Patterns = {
	["auto_dom"] = {
		["code1"] = { 1,1,1,1,2,2,2,2 },
		["code2"] = { 1,1,2,2 },
		["code3"] = { 1,1,2,2,0,0,3,3,0,0,3,3,0,0 },
	},
}


COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_dom"] = "code1", },
		M2 = { ["auto_dom"] = "code2", },
		M3 = { ["auto_dom"] = "code3", },
	},
	Auxiliary = {	},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

