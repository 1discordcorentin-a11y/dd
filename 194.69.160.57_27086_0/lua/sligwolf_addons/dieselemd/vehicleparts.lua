-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling

local bogieMdl = "models/sligwolf/dieselemd/sd402/gauge_phx/sd402_bogie_phx_main.mdl"
local wheelMdl = "models/sligwolf/dieselemd/sd402/gauge_phx/wheels_phx.mdl"
local displayMdl = "models/sligwolf/dieselemd/sd402/class_regular/display.mdl"
local sideDisplayMdl = "models/sligwolf/dieselemd/sd402/class_regular/display_side.mdl"

local doorSnd = SLIGWOLF_ADDON:GetSoundScriptName("door")

local slider01 = {
	name = "Slider01",
	attachment = "sl1",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local slider02 = {
	name = "Slider02",
	attachment = "sl2",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local animatedWheel = {
	name = "AnimatedWheel",
	attachment = "self",
	model = wheelMdl,
	size = 16,
	restrate = 25,
	type = "animatedWheel",
}

local bogieLadder = {
	name = "Decor_BogieLadder",
	attachment = "self",
	model = "models/sligwolf/dieselemd/sd402/class_regular/ladder_bogie.mdl",
	collision = COLLISION_GROUP_NONE,
	shadow = false,
	nodraw = true,
	type = "decor",
}

local components_train = {
	{
		name = "Camera_Right",
		attachment = "c1",
		model = CONSTANTS.mdlCube1,
		type = "camera",
	},
	{
		name = "Camera_Back",
		attachment = "c2",
		model = CONSTANTS.mdlCube1,
		type = "camera",
	},
	{
		name = "Camera_Left",
		attachment = "c3",
		model = CONSTANTS.mdlCube1,
		type = "camera",
	},
	{
		name = "Camera_Front",
		attachment = "c4",
		model = CONSTANTS.mdlCube1,
		type = "camera",
	},
	{
		name = "Light_FrontForward",
		attachment = "l1",
		type = "light",
	},
	{
		name = "Glow_FrontForward01",
		attachment = "gfw1",
		color = CONSTANTS.colorFrontLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_FrontForward02",
		attachment = "gfw2",
		color = CONSTANTS.colorFrontLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_BackForward01",
		attachment = "gbr1",
		color = CONSTANTS.colorRearLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_BackForward02",
		attachment = "gbr2",
		color = CONSTANTS.colorRearLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Light_FrontBackward",
		attachment = "l2",
		type = "light",
	},
	{
		name = "Glow_FrontBackward01",
		attachment = "gbw1",
		color = CONSTANTS.colorFrontLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_FrontBackward02",
		attachment = "gbw2",
		color = CONSTANTS.colorFrontLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_BackBackward01",
		attachment = "gfr1",
		color = CONSTANTS.colorRearLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_BackBackward02",
		attachment = "gfr2",
		color = CONSTANTS.colorRearLight,
		size = 40,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Decor_Ladder",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/ladder_train.mdl",
		collision = COLLISION_GROUP_NONE,
		shadow = false,
		nodraw = true,
		type = "decor",
	},
	{
		name = "Decor_Glass01",
		attachment = "g1",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/glass1.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass02",
		attachment = "g1",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/glass2.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass03",
		attachment = "g1",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/glass3.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass04",
		attachment = "g1",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/glass4.mdl",
		type = "decor",
	},
	{
		name = "Speedometer",
		attachment = "self",
		selfAttachment = "self",
		maxSpeed = 1750,
		model = "models/sligwolf/dieselemd/sd402/class_regular/speedo.mdl",
		type = "speedometer",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/seat.mdl",
		type = "seatGroup",
	},
	{
		name = "Display_FrontRight",
		attachment = "display_fr",
		model = displayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2",
		type = "display",
	},
	{
		name = "Display_FrontLeft",
		attachment = "display_fl",
		model = displayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2",
		type = "display",
	},
	{
		name = "Display_SideRight",
		attachment = "display_sr",
		model = sideDisplayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2_side",
		collision = COLLISION_GROUP_WORLD,
		type = "display",
	},
	{
		name = "Display_SideLeft",
		attachment = "display_sl",
		model = sideDisplayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2_side",
		collision = COLLISION_GROUP_WORLD,
		type = "display",
	},
	{
		name = "Display_BackRight",
		attachment = "display_br",
		model = displayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2",
		type = "display",
	},
	{
		name = "Display_BackLeft",
		attachment = "display_bl",
		model = displayMdl,
		scale = 0.25,
		functionName = "emd_sd40_2",
		collision = COLLISION_GROUP_WORLD,
		type = "display",
	},
	{
		name = "Door01",
		attachment = "d1",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/door.mdl",
		shadow = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door02",
		attachment = "d2",
		selfAttachment = "self",
		model = "models/sligwolf/dieselemd/sd402/class_regular/door.mdl",
		shadow = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Bogie01",
		attachment = "b1",
		selfAttachment = "bogie",
		model = bogieMdl,
		blocked = false,
		type = "bogie",
		constraints = {
			Axis = {
				lpos1 = CONSTANTS.vecUp,
			},
		},
		children = {
			slider01,
			slider02,
			animatedWheel,
			bogieLadder,
			{
				name = "Connector_Front",
				attachment = "cp1",
				connectortype = LIBCoupling.TYPE_TRAIN,
				mass = CONSTANTS.numConMass,
				connectorDirection = "Front",
				type = "connector",
				constraints = {
					Ballsocket = {},
				},
			},
			{
				name = "ConnectorButton_Front",
				attachment = "bp1",
				model = CONSTANTS.mdlConnectorButton,
				connectorDirection = "Front",
				type = "connectorButton",
			},
		},
	},
	{
		name = "Bogie02",
		attachment = "b2",
		selfAttachment = "bogie",
		model = bogieMdl,
		blocked = false,
		type = "bogie",
		constraints = {
			Axis = {
				lpos1 = CONSTANTS.vecUp,
			},
		},
		children = {
			slider01,
			slider02,
			animatedWheel,
			bogieLadder,
			{
				name = "Connector_Back",
				attachment = "cp1",
				connectortype = LIBCoupling.TYPE_TRAIN,
				mass = CONSTANTS.numConMass,
				connectorDirection = "Back",
				type = "connector",
				constraints = {
					Ballsocket = {},
				},
			},
			{
				name = "ConnectorButton_Back",
				attachment = "bp1",
				model = CONSTANTS.mdlConnectorButton,
				connectorDirection = "Back",
				type = "connectorButton",
			},
		},
	},
}

local components_bogie = {
	slider01,
	slider02,
	animatedWheel,
	bogieLadder,
	{
		name = "Connector_Front",
		attachment = "cp1",
		connectortype = LIBCoupling.TYPE_TRAIN,
		mass = CONSTANTS.numConMass,
		connectorDirection = "Front",
		type = "connector",
		constraints = {
			Ballsocket = {},
		},
	},
	{
		name = "ConnectorButton_Front",
		attachment = "bp1",
		model = CONSTANTS.mdlConnectorButton,
		connectorDirection = "Front",
		type = "connectorButton",
	},
}

local components = {}

components["components_train"] = components_train
components["components_bogie"] = components_bogie

return components


