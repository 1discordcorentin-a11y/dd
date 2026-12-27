-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/triflash_retrecissement.lua
AddCSLuaFile()

local A = "AMBER"

local name = "Triflash Retrecissement W4nou"

local COMPONENT = {}

COMPONENT.Model = "models/w4nou/triflash/triflash_accident.mdl"
COMPONENT.Skin = 3
COMPONENT.NotLegacy = true
COMPONENT.Category = "Exterior"


COMPONENT.Meta = {
	triflash_accident_amber_w4nou = {
		AngleOffset = -90,
		W = 5,
		H = 5,
		Sprite = "sprites/emv/triflash_accident_amber_w4nou",
		WMult = 2,
		Scale = .5,
		EmitArray = {
			Vector( 1.5, 0, 0 ),
			Vector( 0, 0, 0 ),
			Vector( -1.5, 0, 0 )
		}
	}
}
COMPONENT.Positions = {

	[1] = { Vector( 2.8, 0, 3.2 ), Angle( 0, -90, 0 ), "triflash_accident_amber_w4nou" },
	[2] = { Vector( 2.8, 7.25, -8.25 ), Angle( 0, -90, 0 ), "triflash_accident_amber_w4nou" },

	[3] = { Vector( 2.8, -7.25, -8.25 ), Angle( 0, -90, 0 ), "triflash_accident_amber_w4nou" },

}

COMPONENT.Sections = {
	 ["triflash_main"] = {
		[1] = { { 1 , A } },
		[2] = { { 2 , A } , { 3 , A } },
		[3] = { { 1 , A} , { 2 , A }, { 3 , A } },
		[4] = { }
	}
}

COMPONENT.Patterns = {
 	["triflash_main"] = {
		["alternate"] = { 1,1,2,2 },
		["all"] = { 3,3,3 },
		["none"] = { 4 },
		["alternate 2"] = { 3,3,0,3,0,2,1,3,1,2}
	 }
}

COMPONENT.Modes = {
	Primary = {
			M1 = { ["triflash_main"] = "none", },
			M2 = { ["triflash_main"] = "none", },
			M3 = { ["triflash_main"] = "none", }
	},
	Auxiliary = {
		L = { ["triflash_main"] = "alternate", },
		D = { ["triflash_main"] = "alternate 2", },
		R = { ["triflash_main"] = "alternate", }
},
	Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )
