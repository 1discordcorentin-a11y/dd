-- oink.industries
-- lua source: lua/sligwolf_addons/cranetrain/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling

local addon = SLIGWOLF_ADDON

local function funcDockCraneToTrain(...)
	addon:DockCraneToTrain(...)
end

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
		name = "Light_Front",
		attachment = "l1",
		type = "light",
	},
	{
		name = "Glow_Front01",
		attachment = "gw1",
		color = CONSTANTS.colorFrontLight,
		size = 50,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Front02",
		attachment = "gw2",
		color = CONSTANTS.colorFrontLight,
		size = 50,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Front03",
		attachment = "gw3",
		color = CONSTANTS.colorFrontLight,
		size = 50,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Front04",
		attachment = "gw4",
		color = CONSTANTS.colorFrontLight,
		size = 50,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Back01",
		attachment = "gr1",
		color = CONSTANTS.colorRearLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Back02",
		attachment = "gr2",
		color = CONSTANTS.colorRearLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard01",
		attachment = "go1",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard02",
		attachment = "go2",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard03",
		attachment = "go3",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard04",
		attachment = "go4",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard05",
		attachment = "go5",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard06",
		attachment = "go6",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard07",
		attachment = "go7",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Hazzard08",
		attachment = "go8",
		color = CONSTANTS.colorIndicatorLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetrain/ca14/train/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetrain/ca14/train/class_regular/seat.mdl",
		type = "seatGroup",
	},
	{
		name = "Button_DockCraneToTrain01",
		attachment = "button1",
		model = CONSTANTS.mdlControlpanel,
		func = funcDockCraneToTrain,
		type = "button",
	},
	{
		name = "Button_DockCraneToTrain02",
		attachment = "button2",
		model = CONSTANTS.mdlControlpanel,
		func = funcDockCraneToTrain,
		type = "button",
	},
	{
		name = "Slider01",
		attachment = "sl1",
		model = CONSTANTS.mdlSlider,
		blocked = false,
		type = "slider",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Slider02",
		attachment = "sl2",
		model = CONSTANTS.mdlSlider,
		blocked = false,
		type = "slider",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "AnimatedWheel",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetrain/ca14/train/gauge_phx/wheels_phx.mdl",
		size = 14,
		restrate = 25,
		type = "animatedWheel",
	},
	{
		name = "Connector_Front",
		attachment = "cp2",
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
		attachment = "bp2",
		model = CONSTANTS.mdlConnectorButton,
		connectorDirection = "Front",
		type = "connectorButton",
	},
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
	{
		name = "Animatable_Stalks",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetrain/ca14/train/class_regular/stalks.mdl",
		type = "animatable",
	},
}

local components_crane = {
	{
		name = "Camera_Hook",
		attachment = "hook_cam",
		model = CONSTANTS.mdlCube1,
		forceThirdperson = true,
		allowRotation = true,
		defaultDistance = -0.9,
		type = "camera",
	},
	{
		name = "Prop_Hook",
		attachment = "hook",
		solid = SOLID_NONE,
		collision = COLLISION_GROUP_WORLD,
		nodraw = true,
		blocked = true,
		blockAllTools = true,
		mass = 1000,
		model = "models/sligwolf/base/unique/sw_cube_128x128x128.mdl",
		type = "prop",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Decor_ArmPhysic01",
		attachment = "arm1",
		selfAttachment = "arm",
		collision = COLLISION_GROUP_NONE,
		blocked = true,
		blockAllTools = true,
		model = "models/sligwolf/cranetrain/ca14/crane/armphys_1.mdl",
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic02",
		attachment = "arm2",
		selfAttachment = "arm",
		collision = COLLISION_GROUP_NONE,
		blocked = true,
		blockAllTools = true,
		model = "models/sligwolf/cranetrain/ca14/crane/armphys_2.mdl",
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic03",
		attachment = "arm3",
		selfAttachment = "arm",
		collision = COLLISION_GROUP_NONE,
		blocked = true,
		blockAllTools = true,
		model = "models/sligwolf/cranetrain/ca14/crane/armphys_3.mdl",
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic04",
		attachment = "arm4",
		selfAttachment = "arm",
		collision = COLLISION_GROUP_NONE,
		blocked = true,
		blockAllTools = true,
		model = "models/sligwolf/cranetrain/ca14/crane/armphys_4.mdl",
		type = "decor",
	},
}

local components = {}

components["components_train"] = components_train
components["components_crane"] = components_crane

return components


