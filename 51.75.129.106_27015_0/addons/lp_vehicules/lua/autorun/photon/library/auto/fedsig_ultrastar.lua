-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/auto/fedsig_ultrastar.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"

local name = "Federal Signal UltraStar"

local COMPONENT = {}

COMPONENT.Model = "models/creator_2013/fedsig_ultrastar/fedsig_ultrastar.mdl"
COMPONENT.Skin = 0
COMPONENT.Lightbar = true
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"

COMPONENT.Meta = {
	fedsig_ultrastar_light = {
		AngleOffset = -90,
		W = 2.5,
		H = 6,
		Sprite = "sprites/emv/tdm_halogen",
		Scale = 1.5,
		WMult = 2.5,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 1.5, 2.5 ), Angle( 0, 0, 0 ), "fedsig_ultrastar_light" },
	[2] = { Vector( -1.5, 0, 2.5 ), Angle( 0, 90, 0 ), "fedsig_ultrastar_light" },

	[3] = { Vector( 0, -1.5, 2.5 ), Angle( 0, 180, 0 ), "fedsig_ultrastar_light" },
	[4] = { Vector( 1.5, 0, 2.5 ), Angle( 0, -90, 0 ), "fedsig_ultrastar_light" },

}

COMPONENT.Sections = {
	["fedsig_ultrastar_light"] = {
		[1] = {
			{ 1, B }, { 2, B },
			{ 3, B }, { 4, B },
		},
	},
}

COMPONENT.Patterns = {
	["fedsig_ultrastar_light"] = {
		["code1"] = { 1, 1, 0, 0, 0 },
		["code1A"] = { 1, 1, 0, 0, 0 },
		["code1B"] = { 0, 0, 0, 1, 1 },
		["code2"] = { 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0 },
		["code2A"] = { 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0 },
		["code2B"] = { 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1 },
		["code3"] = { 1, 1, 0, 1, 1, 0, 0, 0 },
		["code3A"] = { 1, 1, 0, 1, 1, 0, 0, 0 },
		["code3B"] = { 0, 0, 0, 1, 1, 0, 1, 1 },
	},
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["fedsig_ultrastar_light"] = "code1",
			},
			M2 = {
				["fedsig_ultrastar_light"] = "code2",
			},
			M3 = {
				["fedsig_ultrastar_light"] = "code3",
			}
	},
	Auxiliary = {},
}

EMVU:AddAutoComponent( COMPONENT, name )

local COMPONENT2 = table.Copy(COMPONENT)
local name2 = "Federal Signal UltraStar Red"

COMPONENT2.Skin = 1
COMPONENT2.Sections.fedsig_ultrastar_light = {
	[1] = {
		{ 1, R }, { 2, R },
		{ 3, R }, { 4, R },
	},
}

EMVU:AddAutoComponent( COMPONENT2, name2 )

local COMPONENT3 = table.Copy(COMPONENT)
local name3 = "Federal Signal UltraStar Amber"

COMPONENT3.Skin = 2
COMPONENT3.Sections.fedsig_ultrastar_light = {
	[1] = {
		{ 1, A }, { 2, A },
		{ 3, A }, { 4, A },
	},
}

EMVU:AddAutoComponent( COMPONENT3, name3 )

local COMPONENT4 = table.Copy(COMPONENT)
local name4 = "Federal Signal UltraStar Green"

COMPONENT4.Skin = 3
COMPONENT4.Sections.fedsig_ultrastar_light = {
	[1] = {
		{ 1, G }, { 2, G },
		{ 3, G }, { 4, G },
	},
}

EMVU:AddAutoComponent( COMPONENT4, name4 )

