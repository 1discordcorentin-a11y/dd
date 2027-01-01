-- oink.industries
-- lua source: lua/autorun/photon/library/auto/berkeyz_gyro_goute.lua
AddCSLuaFile()

local B = "BLUE"
local A = "AMBER"

local name = "BERKEYZ - GYRO GOUTE"

local COMPONENT = {}

COMPONENT.Model = "models/berkeyz/gyro_1.mdl"
COMPONENT.Skin = 1
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ForwardTranslation = true
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"

COMPONENT.Meta = {
	auto_fedsig_sentry_a = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = -8,
		W = 5,
		H = 6,
		Sprite = "sprites/emv/visionslr",
		Scale = 1.5,
		WMult = 1.5,
	},
	auto_fedsig_sentry_b = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -9,
		W = 5,
		H = 7,
		Sprite = "sprites/emv/visionslr",
		Scale = 1.5,
		WMult = 1.5,
    },
    auto_fedsig_sentry_c = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = -90,
		Speed = 100,
		W = 5,
		H = 7,
		Sprite = "sprites/emv/visionslr",
		Scale = 1,
		WMult = 1,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -1.5, 0, -0.2 ), Angle( 0, -90, 0 ), "auto_fedsig_sentry_a" },
    [2] = { Vector( -1.5, 0, -0.2 ), Angle( 0, -90, 0 ), "auto_fedsig_sentry_b" },
    [3] = { Vector( -1.5, 0, -0.2), Angle( 0, -90, 0 ), "auto_fedsig_sentry_c" },

}

COMPONENT.Sections = {
	["auto_fedsig_sentry"] = {
		[1] = { { 1, B } },
        [2] = { { 2, B } },
        [3] = { { 3, B } },
	},
}

COMPONENT.Patterns = {
	["auto_fedsig_sentry"] = {
		["mode1"] = { 1, 1, 1 },
		["mode1A"] = { 1, 1 },
		["mode1B"] =  { 1, 1 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["auto_fedsig_sentry"] = "mode1", },
		M2 = { ["auto_fedsig_sentry"] = "mode1A", },
		M3 = { ["auto_fedsig_sentry"] = "mode1B", }
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

