-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling

local bogieMdl = "models/sligwolf/metrotrain/br483/gauge_phx/br483_bogie_phx_main.mdl"
local doubledoorMdl = "models/sligwolf/metrotrain/br483/class_regular/door_double.mdl"
local singleGlassMdl = "models/sligwolf/metrotrain/br483/class_regular/glass_passenger_single.mdl"
local doubleGlassMdl = "models/sligwolf/metrotrain/br483/class_regular/glass_passenger_double.mdl"
local displayMdl = "models/sligwolf/metrotrain/br483/class_regular/display.mdl"

local doorSound = SLIGWOLF_ADDON:GetSoundScriptName("door")
local bogieCollision = COLLISION_GROUP_WORLD

local stalk = {
	name = "Prop_Stalk",
	attachment = "stalkpos",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/stalk.mdl",
	blocked = false,
	removeAllOnDelete = false,
	type = "prop",
	constraints = {
		Weld = {},
	},
}

local slider1 = {
	name = "Slider01",
	attachment = "sl1",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local slider2 = {
	name = "Slider02",
	attachment = "sl2",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local wheels = {
	name = "AnimatedWheel",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/gauge_phx/wheels_phx.mdl",
	size = 14,
	restrate = 25,
	type = "animatedWheel",
}

local bogie1 = {
	name = "Bogie01",
	attachment = "b1",
	selfAttachment = "self",
	model = bogieMdl,
	collision = bogieCollision,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1,
		slider2,
		wheels,
	},
}

local bogie2 = {
	name = "Bogie02",
	attachment = "b2",
	selfAttachment = "self",
	model = bogieMdl,
	collision = bogieCollision,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1,
		slider2,
		wheels,
	},
}

local double_door_R1 = {
	name = "Door_DoubleRight01",
	attachment = "door1",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local double_door_R2 = {
	name = "Door_DoubleRight02",
	attachment = "door2",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local double_door_R3 = {
	name = "Door_DoubleRight03",
	attachment = "door3",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local double_door_L1 = {
	name = "Door_DoubleLeft01",
	attachment = "door4",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local double_door_L2 = {
	name = "Door_DoubleLeft02",
	attachment = "door5",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local double_door_L3 = {
	name = "Door_DoubleLeft03",
	attachment = "door6",
	selfAttachment = "self",
	model = doubledoorMdl,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local door_cabin_middle_front = {
	name = "Door_CabindoorInteriorMiddle",
	attachment = "door_cabin_middle_front",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/cabindoor_middle.mdl",
	type = "door",
	constraints = {
		Weld = {},
	},
}

local door_cabin_left_front = {
	name = "Door_CabindoorExteriorLeft",
	attachment = "door_cabin_left_front",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/cabindoor_left.mdl",
	type = "door",
	constraints = {
		Weld = {},
	},
}

local door_cabin_right_front = {
	name = "Door_CabindoorExteriorRight",
	attachment = "door_cabin_right_front",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/cabindoor_right.mdl",
	type = "door",
	constraints = {
		Weld = {},
	},
}

local part_front = 	{
	name = "Decor_SecondaryColorpart",
	attachment = "partfront",
	selfAttachment = "self",
	collision = COLLISION_GROUP_WORLD,
	model = "models/sligwolf/metrotrain/br483/class_regular/partfront.mdl",
	boneMerge = true,
	type = "decor",
}

local part_middle = {
	name = "Decor_SecondaryColorpart",
	attachment = "partmiddle",
	selfAttachment = "self",
	collision = COLLISION_GROUP_WORLD,
	model = "models/sligwolf/metrotrain/br483/class_regular/partmiddle.mdl",
	boneMerge = true,
	type = "decor",
}

local part_back = {
	name = "Decor_SecondaryColorpart",
	attachment = "partfront",
	selfAttachment = "self",
	collision = COLLISION_GROUP_WORLD,
	model = "models/sligwolf/metrotrain/br483/class_regular/partback.mdl",
	boneMerge = true,
	type = "decor",
}

local console = {
	name = "Decor_ConsoleMain",
	attachment = "self",
	selfAttachment = "self",
	collision = COLLISION_GROUP_WORLD,
	model = "models/sligwolf/metrotrain/br483/class_regular/console.mdl",
	type = "decor",
}

local seat_group_front = {
	name = "SeatGroup",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/seatgroup_front.mdl",
	type = "seatGroup",
}

local seat_group_middle = {
	name = "SeatGroup",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/seatgroup_middle.mdl",
	type = "seatGroup",
}

local speedo = {
	name = "Speedometer",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/speedo.mdl",
	type = "speedometer",
}

local glass0_front = {
	name = "Decor_GlassFront",
	attachment = "glass0_front",
	selfAttachment = "self",
	model = "models/sligwolf/metrotrain/br483/class_regular/glass_front.mdl",
	type = "decor",
}

local glass0_right = {
	name = "Decor_GlassRight01",
	attachment = "glass0_right",
	selfAttachment = "self",
	model = singleGlassMdl,
	type = "decor",
}

local glass1_right = {
	name = "Decor_GlassRight02",
	attachment = "glass1_right",
	selfAttachment = "self",
	model = doubleGlassMdl,
	type = "decor",
}

local glass2_right = {
	name = "Decor_GlassRight03",
	attachment = "glass2_right",
	selfAttachment = "self",
	model = doubleGlassMdl,
	type = "decor",
}

local glass3_right = {
	name = "Decor_GlassRight04",
	attachment = "glass3_right",
	selfAttachment = "self",
	model = singleGlassMdl,
	type = "decor",
}

local glass0_left = {
	name = "Decor_GlassLeft01",
	attachment = "glass0_left",
	selfAttachment = "self",
	model = singleGlassMdl,
	type = "decor",
}

local glass1_left = {
	name = "Decor_GlassLeft02",
	attachment = "glass1_left",
	selfAttachment = "self",
	model = doubleGlassMdl,
	type = "decor",
}

local glass2_left = {
	name = "Decor_GlassLeft03",
	attachment = "glass2_left",
	selfAttachment = "self",
	model = doubleGlassMdl,
	type = "decor",
}

local glass3_left = {
	name = "Decor_GlassLeft04",
	attachment = "glass3_left",
	selfAttachment = "self",
	model = singleGlassMdl,
	type = "decor",
}

local lightcone_front = {
	name = "Light_Front",
	attachment = "light_front",
	type = "light",
}

local glowline_white = {
	name = "Glow_Front",
	attachment = "glow_white",
	color = CONSTANTS.colorFrontLight,
	size = 12,
	enlarge = 2,
	type = "glow",
	class = "sligwolf_metrotrain_glowline_white",
}

local glowline_red = {
	name = "Glow_Back",
	attachment = "glow_red",
	color = CONSTANTS.colorRearLight,
	size = 12,
	enlarge = 2,
	type = "glow",
	class = "sligwolf_metrotrain_glowline_red",
}

local display_exterior_front = {
	name = "Display_ExteriorFront",
	attachment = "display_front",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_interior_front = {
	name = "Display_InteriorFront",
	attachment = "display_interior_front",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_interior_front_wagon = {
	name = "Display_InteriorFront",
	attachment = "display_interior_front_wagon",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_interior_back = {
	name = "Display_InteriorBack",
	attachment = "display_interior_back",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_exterior_1 = {
	name = "Display_Exterior01",
	attachment = "display_exterior_right",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_exterior_2 = {
	name = "Display_Exterior02",
	attachment = "display_exterior_left",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_interior_1 = {
	name = "Display_Interior01",
	attachment = "display_interior_right",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local display_interior_2 = {
	name = "Display_Interior02",
	attachment = "display_interior_left",
	model = displayMdl,
	scale = 0.25,
	functionName = "br483c_front",
	type = "display",
}

local camera1 = {
	name = "Camera_Front",
	attachment = "cam_front",
	model = CONSTANTS.mdlCube1,
	type = "camera",
}

local camera2 = {
	name = "Camera_InteriorFront",
	attachment = "cam_interior_front",
	model = CONSTANTS.mdlCube1,
	type = "camera",
}

local connector_front = {
	name = "Connector_Front",
	attachment = "cp1",
	connectortype = LIBCoupling.TYPE_METROJOINT,
	mass = CONSTANTS.numConMass,
	connectorDirection = "Front",
	searchRadius = 32,
	type = "connector",
	constraints = {
		Ballsocket = {},
	},
}

local connector_back = {
	name = "Connector_Back",
	attachment = "cp2",
	connectortype = LIBCoupling.TYPE_METROJOINT,
	mass = CONSTANTS.numConMass,
	connectorDirection = "Front",
	searchRadius = 32,
	type = "connector",
	constraints = {
		Ballsocket = {},
	},
}

local components_front = {
	camera1,
	camera2,
	lightcone_front,
	glowline_white,
	glowline_red,
	console,
	part_front,
	seat_group_front,
	speedo,
	glass0_front,
	glass1_right,
	glass2_right,
	glass3_right,
	glass1_left,
	glass2_left,
	glass3_left,
	display_exterior_front,
	display_interior_front,
	display_interior_back,
	display_exterior_1,
	display_interior_1,
	display_exterior_2,
	display_interior_2,
	bogie1,
	bogie2,
	double_door_R1,
	double_door_R2,
	double_door_R3,
	double_door_L1,
	double_door_L2,
	double_door_L3,
	door_cabin_middle_front,
	door_cabin_left_front,
	door_cabin_right_front,
	connector_back,
}

local components_middle = {
	part_middle,
	seat_group_middle,
	glass0_right,
	glass1_right,
	glass2_right,
	glass3_right,
	glass0_left,
	glass1_left,
	glass2_left,
	glass3_left,
	display_interior_front_wagon,
	display_interior_back,
	display_exterior_1,
	display_interior_1,
	display_exterior_2,
	display_interior_2,
	bogie2,
	stalk,
	double_door_R1,
	double_door_R2,
	double_door_R3,
	double_door_L1,
	double_door_L2,
	double_door_L3,
	connector_front,
	connector_back,
}

local components_back = {
	camera1,
	camera2,
	lightcone_front,
	glowline_white,
	glowline_red,
	console,
	part_back,
	seat_group_front,
	speedo,
	glass0_front,
	glass1_right,
	glass2_right,
	glass3_right,
	glass1_left,
	glass2_left,
	glass3_left,
	display_exterior_front,
	display_interior_front,
	display_interior_back,
	display_exterior_1,
	display_interior_1,
	display_exterior_2,
	display_interior_2,
	bogie1,
	stalk,
	double_door_R1,
	double_door_R2,
	double_door_R3,
	double_door_L1,
	double_door_L2,
	double_door_L3,
	door_cabin_middle_front,
	door_cabin_left_front,
	door_cabin_right_front,
	connector_back,
}

local components_bogie = {
	slider1,
	slider2,
	wheels,
}

local components = {}

components["components_front"] = components_front
components["components_middle"] = components_middle
components["components_back"] = components_back
components["components_bogie"] = components_bogie

return components


