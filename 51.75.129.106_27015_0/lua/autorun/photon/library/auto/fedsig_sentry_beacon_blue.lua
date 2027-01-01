-- oink.industries
-- lua source: lua/autorun/photon/library/auto/fedsig_sentry_beacon_blue.lua
AddCSLuaFile()

local B = "BLUE"
local A = "AMBER"

local name = "BERKEYZ - Federal Signal Sentry Beacon Blue"

local COMPONENT = {}

COMPONENT.Model = "models/Berkeyz/federal_signal_sentry_beacon_blue/federal_signal_sentry_beacon_blue.mdl"
COMPONENT.Skin = 2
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
		W = 4,
		H = 4,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.25,
		WMult = 1,
	},
	auto_fedsig_sentry_b = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -9,
		W = 4,
		H = 4,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.25,
		WMult = 1,
    },
    auto_fedsig_sentry_c = {
		NoLegacy = true,
		AngleOffset = "R",
		DirAxis = "Up",
		DirOffset = 90,
		Speed = -10,
		W = 4,
		H = 4,
		Sprite = "sprites/emv/visionslr",
		Scale = 2.25,
		WMult = 1,
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 0, 0, 1.5 ), Angle( 0, -90, 0 ), "auto_fedsig_sentry_a" },
    [2] = { Vector( 0, 0, 1.5 ), Angle( 0, -90, 0 ), "auto_fedsig_sentry_b" },
    [3] = { Vector( 0, 0, 1.5 ), Angle( 0, -90, 0 ), "auto_fedsig_sentry_c" },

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
		["mode1"] = { 1 },
		["mode1A"] = { 2 },
		["mode1B"] = { 3 },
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

