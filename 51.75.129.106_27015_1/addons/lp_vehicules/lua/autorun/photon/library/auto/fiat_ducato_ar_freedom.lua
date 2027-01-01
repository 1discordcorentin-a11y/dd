-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/photon/library/auto/fiat_ducato_ar_freedom.lua
AddCSLuaFile()

local A = "AMBER"
local R = "RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"

local name = "Fiat Ducato AR"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/whelen_freedom.mdl"
COMPONENT.Lightbar = true
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.Category = "Lightbar"
COMPONENT.DefaultColors = {
	[1] = R,
	[2] = B,
	[3] = A,
	[4] = A,
}

COMPONENT.Meta = {
	freedom_front = {
		AngleOffset = -90,
		W = 6,
		H = 6,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 1.5,
		Scale = 1
	},
	freedom_front_corner = {
		AngleOffset = -90,
		W = 7,
		H = 6,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 1.5,
		Scale = 1
	},
	freedom_back = {
		AngleOffset = 90,
		W = 6,
		H = 6,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 1.5,
		Scale = 1
	},
	freedom_back_corner = {
		AngleOffset = 90,
		W = 7,
		H = 6,
		Sprite = "sprites/emv/emv_whelen_src",
		WMult = 1.5,
		Scale = 1
	},
}

COMPONENT.Positions = {

	[1] = { Vector( -30.4, 14.35, 110.25 ), Angle( 0, 0, 0 ), "freedom_front" },
	[2] = { Vector(-30.4, 14.35, 111.5), Angle( 0, 0, 0 ), "freedom_front" },

	[3] = { Vector( -30.4, -14.35, 110.25 ), Angle( 0, 0, 0 ), "freedom_front" },
	[4] = { Vector(-30.4, -14.35, 111.5 ), Angle( 0, 0, 0 ), "freedom_front" },

	[5] = { Vector( -30.4, 30, 110.25 ), Angle( 0, 0, 0 ), "freedom_front" },
	[6] = { Vector( -30.4, 30, 111.5 ), Angle( 0, 0, 0 ), "freedom_front" },

	[7] = { Vector( -30.4, -30, 110.25 ), Angle( 0, 0, 0 ), "freedom_front" },
	[8] = { Vector( -30.4, -30, 111.5 ), Angle( 0, 0, 0 ), "freedom_front" },

	[9] = { Vector( -28.8, 44.4, 110.25 ), Angle( 0, -30, 0 ), "freedom_front_corner" },
	[10] = { Vector( -28.8, 44.4, 111.5 ), Angle( 0, -30, 0 ), "freedom_front_corner" },

	[11] = { Vector( -28.8, -44.4, 110.25 ), Angle( 0, 30, 0 ), "freedom_front_corner" },
	[12] = { Vector( -28.8, -44.4, 111.5 ), Angle( 0, 30, 0 ), "freedom_front_corner" },

	[13] = { Vector( 147.5, 0, 110.25 ), Angle( 0, 0, 0 ), "freedom_back" },
	[14] = { Vector( 147.5, 0, 111.5 ), Angle( 0, 0, 0 ), "freedom_back" },

	[15] = { Vector( 147.5, 26, 110.25 ), Angle( 0, 0, 0 ), "freedom_back" },
	[16] = { Vector( 147.5, 26, 111.5 ), Angle( 0, 0, 0 ), "freedom_back" },

	[17] = { Vector( 147.5, -26, 110.25 ), Angle( 0, 0, 0 ), "freedom_back" },
	[18] = { Vector( 147.5, -26, 111.5 ), Angle( 0, 0, 0 ), "freedom_back" },

	[19] = { Vector( 146, 44.4, 110.25 ), Angle( 0, 30, 0 ), "freedom_back_corner" },
	[20] = { Vector( 146, 44.4, 111.5 ), Angle( 0, 30, 0 ), "freedom_back_corner" },

	[21] = { Vector( 146, -44.4, 110.25 ), Angle( 0, -30, 0 ), "freedom_back_corner" },
	[22] = { Vector( 146, -44.4, 111.5 ), Angle( 0, -30, 0 ), "freedom_back_corner" },
}

COMPONENT.Sections = {
	["auto_whelen_ultra_freedom"] = {
		[1] = {
			{ 1, B }, { 2, B }, { 5, B }, { 6, B }, { 9, B }, { 10, B }, { 17, B }, { 18, B }, { 21, B }, { 22, B },
		},
		[2] = {
			{ 3, B }, { 4, B }, { 7, B }, { 8, B }, { 11, B }, { 12, B }, { 15, B }, { 16, B }, { 19, B }, { 20, B },
		},
		[3] = {
			{ 1, B }, { 2, B }, { 3, B }, { 4, B }, { 5, B }, { 6, B }, { 7, B }, { 8, B }, { 9, B }, { 10, B }, { 11, B }, { 12, B },
			{ 15, B }, { 16, B }, { 17, B }, { 18, B }, { 19, B }, { 20, B }, { 21, B }, { 22, B },
		},
		[4] = {
			{ 1, B }, { 2, B }, { 3, B }, { 4, B }, { 5, B }, { 6, B }, { 7, B }, { 8, B }, { 9, B }, { 10, B }, { 11, B }, { 12, B }, { 13, B }, { 14, B },
			{ 15, B }, { 16, B }, { 17, B }, { 18, B }, { 19, B }, { 20, B }, { 21, B }, { 22, B },
		},
	},
	["auto_whelen_ultra_freedom_traffic"] = {
		[1] = { { 13, A }, { 14, A }, { 15, A },{ 16, A },{ 17, A },{ 18, A }, },
		[2] = { { 13, A }, { 14, A }, { 15, A },{ 16, A },{ 17, A },{ 18, A }, },
	},
}

COMPONENT.Patterns = {
	["auto_whelen_ultra_freedom"] = {
		["code1"] = { 1, 1, 1, 0, 2, 2, 2, 0 },
		["code2"] = { 1, 0, 1, 1, 1, 2, 0, 2, 2, 2 },
		["code3"] = { 1, 0, 1, 2, 0, 2 },
	},
	["auto_whelen_ultra_freedom_traffic"] = {
		["warn"] = { 1,1,1,1,0,0,0,0 },
		["none"] = { 0 }
	},
}

COMPONENT.Modes = {
	Primary = {
			M1 = {
				["auto_whelen_ultra_freedom"] = "code1",
				["auto_whelen_ultra_freedom_traffic"] = "none",
			},
			M2 = {
				["auto_whelen_ultra_freedom"] = "code2",
				["auto_whelen_ultra_freedom_traffic"] = "none",
			},
			M3 = {
				["auto_whelen_ultra_freedom"] = "code3",
				["auto_whelen_ultra_freedom_traffic"] = "none",
			}
		},
	Auxiliary = {
			W = { ["auto_whelen_ultra_freedom_traffic"] = "warn" },
		},
}

EMVU:AddAutoComponent( COMPONENT, name )
