-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4_mercura_gyroled_classic.lua
AddCSLuaFile()

local name = "W4 - Mercura Gyroled Classic"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_gyroled_classic.mdl"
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
	gyroled = {
		AngleOffset = 0,
		W = 3,
		H = 3,
		WMult = .75,
		Sprite = "sprites/emv/led_single",
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 2.25, 0, 1.7 ), Angle( 0, -90, 0 ), "gyroled",1 },
	[2] = { Vector( 1.5, 1.5, 1.7 ), Angle( 0, -45, 0 ), "gyroled",1 },
	[3] = { Vector( 0, 2.25, 1.7 ), Angle( 0, 0, 0 ), "gyroled",1 },
	[4] = { Vector( -1.5, 1.5, 1.7 ), Angle( 0, 45, 0 ), "gyroled",1 },
	[5] = { Vector( -2.25, 0, 1.7 ), Angle( 0, 90, 0 ), "gyroled",1 },
	[6] = { Vector( -1.5, -1.5, 1.7 ), Angle( 0, 135, 0 ), "gyroled",1 },
	[7] = { Vector( 0, -2.25, 1.7 ), Angle( 0, 180, 0 ), "gyroled",1 },
	[8] = { Vector( 1.5, -1.5, 1.7 ), Angle( 0, 180+45, 0 ), "gyroled",1 },
}

COMPONENT.Sections = {
	["gyroled"] = {
		[1] = { { 1, "_1" }, { 2, "_1" },{ 3, "_1" }, { 4, "_1" },{ 5, "_1" }, { 6, "_1" },{ 7, "_1" }, { 8, "_1" }  },
        [2] = { { 8, "_1" }  },
		[3] = { { 7, "_1" }  },
		[4] = { { 6, "_1" }  },
		[5] = { { 5, "_1" }  },
		[6] = { { 4, "_1" }  },
		[7] = { { 3, "_1" }  },
		[8] = { { 2, "_1" }  },
		[9] = { { 1, "_1" }  }
	},
}

COMPONENT.Patterns = {
	["gyroled"] = {
		["all"] = { 1 },
		["rota"] = { 2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["gyroled"] = "rota", },
		M2 = { ["gyroled"] = "rota", },
		M3 = { ["gyroled"] = "rota", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Gyroled Classe 2"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_gyroled_classic.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
    {1,1}
}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE"
}

COMPONENT.Meta = {
	gyroled = {
		AngleOffset = 0,
		W = 3,
		H = 3,
		WMult = .75,
		Sprite = "sprites/emv/led_single",
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 2.25, 0, 1.7 ), Angle( 0, -90, 0 ), "gyroled",1 },
	[2] = { Vector( 1.5, 1.5, 1.7 ), Angle( 0, -45, 0 ), "gyroled",1 },
	[3] = { Vector( 0, 2.25, 1.7 ), Angle( 0, 0, 0 ), "gyroled",1 },
	[4] = { Vector( -1.5, 1.5, 1.7 ), Angle( 0, 45, 0 ), "gyroled",1 },
	[5] = { Vector( -2.25, 0, 1.7 ), Angle( 0, 90, 0 ), "gyroled",1 },
	[6] = { Vector( -1.5, -1.5, 1.7 ), Angle( 0, 135, 0 ), "gyroled",1 },
	[7] = { Vector( 0, -2.25, 1.7 ), Angle( 0, 180, 0 ), "gyroled",1 },
	[8] = { Vector( 1.5, -1.5, 1.7 ), Angle( 0, 180+45, 0 ), "gyroled",1 },

	[9] = { Vector( 1.9, 0.95, 3.5 ), Angle( 0, -90+25, 0 ), "gyroled",1 },
	[10] = { Vector( 0.65, 2, 3.5 ), Angle( 0, -45+25, 0 ), "gyroled",1 },
	[11] = { Vector( -0.95, 1.9, 3.5 ), Angle( 0, 0+25, 0 ), "gyroled",1 },
	[12] = { Vector( -1.9, 0.65, 3.5 ), Angle( 0, 45+25, 0 ), "gyroled",1 },
	[13] = { Vector( -1.9, -0.95, 3.5 ), Angle( 0, 90+25, 0 ), "gyroled",1 },
	[14] = { Vector( -0.65, -1.9, 3.5 ), Angle( 0, 135+25, 0 ), "gyroled",1 },
	[15] = { Vector( 0.95, -1.9, 3.5 ), Angle( 0, 180+25, 0 ), "gyroled",1 },
	[16] = { Vector( 1.9, -0.65, 3.5 ), Angle( 0, 180+45+25, 0 ), "gyroled",1 },
}

COMPONENT.Sections = {
	["gyroled"] = {
		[1] = { { 1, "_1" }, { 2, "_1" },{ 3, "_1" }, { 4, "_1" },{ 5, "_1" }, { 6, "_1" },{ 7, "_1" }, { 8, "_1" },{ 9, "_1" }, { 10, "_1" },{ 11, "_1" }, { 12, "_1" },{ 13, "_1" }, { 14, "_1" },{ 15, "_1" }, { 16, "_1" },  },
		[2] = { { 1, "_1" }, { 9, "_1" } },
		[3] = { { 2, "_1" }, { 10, "_1" }  },
		[4] = { { 3, "_1" }, { 11, "_1" }  },
		[5] = { { 4, "_1" }, { 12, "_1" }  },
		[6] = { { 5, "_1" }, { 13, "_1" }  },
		[7] = { { 6, "_1" }, { 14, "_1" }  },
		[8] = { { 7, "_1" }, { 15, "_1" }  },
		[9] = { { 8, "_1" }, { 16, "_1" }  }
	},
}

COMPONENT.Patterns = {
	["gyroled"] = {
		["all"] = { 1 },
		["rota"] = { 2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["gyroled"] = "rota", },
		M2 = { ["gyroled"] = "rota", },
		M3 = { ["gyroled"] = "rota", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

local name = "W4 - Mercura Gyroled Classe 3"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/mercura_gyroled_classic.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {
    {1,2}
}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.Category = "Exterior"
COMPONENT.DefaultColors = {
	[1] = "BLUE",
	[2] = "BLUE"
}

COMPONENT.Meta = {
	gyroled = {
		AngleOffset = 0,
		W = 3,
		H = 3,
		WMult = .75,
		Sprite = "sprites/emv/led_single",
		Scale = 2,
		NoLegacy = true,
		DirAxis = "Up",
		DirOffset = 90
	},
}

COMPONENT.Positions = {

	[1] = { Vector( 2.25, 0, 1.7 ), Angle( 0, -90, 0 ), "gyroled",1 },
	[2] = { Vector( 1.5, 1.5, 1.7 ), Angle( 0, -45, 0 ), "gyroled",1 },
	[3] = { Vector( 0, 2.25, 1.7 ), Angle( 0, 0, 0 ), "gyroled",1 },
	[4] = { Vector( -1.5, 1.5, 1.7 ), Angle( 0, 45, 0 ), "gyroled",1 },
	[5] = { Vector( -2.25, 0, 1.7 ), Angle( 0, 90, 0 ), "gyroled",1 },
	[6] = { Vector( -1.5, -1.5, 1.7 ), Angle( 0, 135, 0 ), "gyroled",1 },
	[7] = { Vector( 0, -2.25, 1.7 ), Angle( 0, 180, 0 ), "gyroled",1 },
	[8] = { Vector( 1.5, -1.5, 1.7 ), Angle( 0, 180+45, 0 ), "gyroled",1 },

	[9] = { Vector( 1.9, 0.95, 3.5 ), Angle( 0, -90+25, 0 ), "gyroled",1 },
	[10] = { Vector( 0.65, 2, 3.5 ), Angle( 0, -45+25, 0 ), "gyroled",1 },
	[11] = { Vector( -0.95, 1.9, 3.5 ), Angle( 0, 0+25, 0 ), "gyroled",1 },
	[12] = { Vector( -1.9, 0.65, 3.5 ), Angle( 0, 45+25, 0 ), "gyroled",1 },
	[13] = { Vector( -1.9, -0.95, 3.5 ), Angle( 0, 90+25, 0 ), "gyroled",1 },
	[14] = { Vector( -0.65, -1.9, 3.5 ), Angle( 0, 135+25, 0 ), "gyroled",1 },
	[15] = { Vector( 0.95, -1.9, 3.5 ), Angle( 0, 180+25, 0 ), "gyroled",1 },
	[16] = { Vector( 1.9, -0.65, 3.5 ), Angle( 0, 180+45+25, 0 ), "gyroled",1 },

	[17] = { Vector( 1.9, 1.1, 6.8 ), Angle( 0, -90+35, 0 ), "gyroled",1 },
	[18] = { Vector( 0.55, 2.1, 6.8 ), Angle( 0, -45+35, 0 ), "gyroled",1 },
	[19] = { Vector( -1.1, 1.9, 6.8 ), Angle( 0, 0+25, 0 ), "gyroled",1 },
	[20] = { Vector( -2.1, 0.55, 6.8 ), Angle( 0, 45+25, 0 ), "gyroled",1 },
	[21] = { Vector( -1.9, -1.1, 6.8 ), Angle( 0, 90+25, 0 ), "gyroled",1 },
	[22] = { Vector( -0.55, -2.1, 6.8 ), Angle( 0, 135+25, 0 ), "gyroled",1 },
	[23] = { Vector( 1.1, -1.9, 6.8 ), Angle( 0, 180+25, 0 ), "gyroled",1 },
	[24] = { Vector( 2.1, -0.55, 6.8 ), Angle( 0, 180+45+25, 0 ), "gyroled",1 },
}

COMPONENT.Sections = {
	["gyroled"] = {
		[1] = { { 1, "_1" }, { 2, "_1" },{ 3, "_1" }, { 4, "_1" },{ 5, "_1" }, { 6, "_1" },{ 7, "_1" }, { 8, "_1" },{ 9, "_1" }, { 10, "_1" },{ 11, "_1" }, { 12, "_1" },{ 13, "_1" }, { 14, "_1" },{ 15, "_1" }, { 16, "_1" }, { 17, "_2" }, { 18, "_2" },{ 19, "_2" }, { 20, "_2" },{ 21, "_2" }, { 22, "_2" },{ 23, "_2" }, { 24, "_2" }, },
		[2] = { { 1, "_1" }, { 9, "_1" }, { 17, "_2" } },
		[3] = { { 2, "_1" }, { 10, "_1" }, { 18, "_2" }  },
		[4] = { { 3, "_1" }, { 11, "_1" }, { 19, "_2" }  },
		[5] = { { 4, "_1" }, { 12, "_1" }, { 20, "_2" }  },
		[6] = { { 5, "_1" }, { 13, "_1" }, { 21, "_2" }  },
		[7] = { { 6, "_1" }, { 14, "_1" }, { 22, "_2" }  },
		[8] = { { 7, "_1" }, { 15, "_1" }, { 23, "_2" }  },
		[9] = { { 8, "_1" }, { 16, "_1" }, { 24, "_2" }  }
	},
}

COMPONENT.Patterns = {
	["gyroled"] = {
		["all"] = { 1 },
		["rota"] = { 2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9 },
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = { ["gyroled"] = "rota", },
		M2 = { ["gyroled"] = "rota", },
		M3 = { ["gyroled"] = "rota", },
	},
	Auxiliary = {},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
