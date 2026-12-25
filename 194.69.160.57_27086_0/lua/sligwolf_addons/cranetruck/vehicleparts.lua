-- oink.industries
-- lua source: lua/sligwolf_addons/cranetruck/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local addon = SLIGWOLF_ADDON

local function funcDockCraneToTruck(...)
	addon:DockCraneToTruck(...)
end

local components_truck = {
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
		name = "Glow_Back03",
		attachment = "gr3",
		color = CONSTANTS.colorRearLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_Back04",
		attachment = "gr4",
		color = CONSTANTS.colorRearLight,
		enlarge = 20,
		type = "glow",
	},
	{
		name = "Glow_IndicatorLeft01",
		attachment = "il1",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorLeft02",
		attachment = "il2",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorLeft03",
		attachment = "il3",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorLeft04",
		attachment = "il4",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorLeft05",
		attachment = "il5",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorRight01",
		attachment = "ir1",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorRight02",
		attachment = "ir2",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorRight03",
		attachment = "ir3",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorRight04",
		attachment = "ir4",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Glow_IndicatorRight05",
		attachment = "ir5",
		color = CONSTANTS.colorIndicatorLight,
		type = "glow",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetruck/cu14/truck/glass.mdl",
		type = "decor",
	},
	{
		name = "Animatable_Stalk",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetruck/cu14/truck/stalks.mdl",
		type = "animatable",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/cranetruck/cu14/truck/seats.mdl",
		type = "seatGroup",
	},
	{
		name = "Button01",
		attachment = "right",
		model = CONSTANTS.mdlControlpanel,
		func = funcDockCraneToTruck,
		type = "button",
	},
	{
		name = "Button02",
		attachment = "left",
		model = CONSTANTS.mdlControlpanel,
		func = funcDockCraneToTruck,
		type = "button",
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
		attachment = "hook1",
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
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_1.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic02",
		attachment = "arm2",
		selfAttachment = "arm",
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_2.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic03",
		attachment = "arm3",
		selfAttachment = "arm",
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_3.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic04",
		attachment = "arm4",
		selfAttachment = "arm",
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_4.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic05",
		attachment = "arm5",
		selfAttachment = "arm",
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_5.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
	{
		name = "Decor_ArmPhysic06",
		attachment = "arm6",
		selfAttachment = "arm",
		model = "models/sligwolf/cranetruck/cu14/crane/armphys_6.mdl",
		nodraw = false,
		collision = COLLISION_GROUP_NONE,
		type = "decor",
	},
}

local components = {}

components["components_truck"] = components_truck
components["components_crane"] = components_crane

return components


