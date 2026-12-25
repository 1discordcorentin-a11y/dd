-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling

local bogieMdl = "models/sligwolf/wagons/w15/shared/gauge_phx/w15_bogie_phx_main.mdl"
local wheelMdl = "models/sligwolf/wagons/w15/shared/gauge_phx/wheels_phx.mdl"

local bogieMdl_v2 = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_with_coupler_phx_main.mdl"
local bogieMdl_v2s = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_with_coupler_v2a_phx_main.mdl"
local wheelMdl_v2 = "models/sligwolf/wagons/w25/shared/gauge_phx/wheels_phx.mdl"
local wheelMdl_v2a = "models/sligwolf/wagons/w25/shared/gauge_phx/wheels_single_phx.mdl"

local doorBoxMdl = "models/sligwolf/wagons/w15/shared/class_regular/box_door.mdl"
local doorBoxMdlOpen = "models/sligwolf/wagons/w15/shared/class_regular/box_door_open_physics.mdl"

local doorBoxMdlV2 = "models/sligwolf/wagons/w25/shared/class_regular/box_door.mdl"
local doorBoxMdlOpenV2 = "models/sligwolf/wagons/w25/shared/class_regular/box_door_open_physics.mdl"
local doorBoxMdlV2s = "models/sligwolf/wagons/w25/shared/class_regular/box_small_door.mdl"
local doorBoxMdlOpenV2s = "models/sligwolf/wagons/w25/shared/class_regular/box_small_door_open_physics.mdl"
local doorCarMdlV2 = "models/sligwolf/wagons/w25/shared/class_regular/car_door.mdl"
local doorPassRightMdl = "models/sligwolf/wagons/w25/shared/class_regular/pass_door_right.mdl"
local doorPassLeftMdl = "models/sligwolf/wagons/w25/shared/class_regular/pass_door_left.mdl"
local doorHopperMdlV2 = "models/sligwolf/wagons/w25/shared/class_regular/hopper_door.mdl"
local doorHopperMdlOpenV2 = "models/sligwolf/wagons/w25/shared/class_regular/hopper_door_open_physics.mdl"
local ladderTankMdl = "models/sligwolf/wagons/w25/shared/class_regular/tank_ladder.mdl"

local doorCarMdl = "models/sligwolf/wagons/w15/shared/class_regular/car_door.mdl"
local doorPassMdl = "models/sligwolf/wagons/w15/shared/class_regular/pass_door.mdl"

local doorSnd = SLIGWOLF_ADDON:GetSoundScriptName("door")

local addon = SLIGWOLF_ADDON

local function funcTurnTubLeft(...)
	addon:TurnTubLeft(...)
end

local function funcTurnTubRight(...)
	addon:TurnTubRight(...)
end

local slider1_train_car = {
	name = "Slider01",
	attachment = "sl1",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local slider2_train_car = {
	name = "Slider02",
	attachment = "sl2",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

local connectorFront = {
	name = "Connector_Front",
	attachment = "cp1",
	connectortype = LIBCoupling.TYPE_TRAIN,
	mass = CONSTANTS.numConMass,
	connectorDirection = "Front",
	type = "connector",
	constraints = {
		Ballsocket = {},
	},
}

local conButtonFront = {
	name = "ConnectorButton_Front",
	attachment = "bp1",
	model = CONSTANTS.mdlConnectorButton,
	connectorDirection = "Front",
	type = "connectorButton",
}

local connectorBack = {
	name = "Connector_Back",
	attachment = "cp1",
	connectortype = LIBCoupling.TYPE_TRAIN,
	mass = CONSTANTS.numConMass,
	connectorDirection = "Back",
	type = "connector",
	constraints = {
		Ballsocket = {},
	},
}

local conButtonBack = {
	name = "ConnectorButton_Back",
	attachment = "bp1",
	model = CONSTANTS.mdlConnectorButton,
	connectorDirection = "Back",
	type = "connectorButton",
}

local carDoorButton1 = {
	name = "Button01",
	attachment = "cb1",
	model = CONSTANTS.mdlControlpanel,
	trigger = {
		"Door_FrontCarCarrier",
	},
	type = "button",
}

local carDoorButton2 = {
	name = "Button02",
	attachment = "cb2",
	model = CONSTANTS.mdlControlpanel,
	trigger = {
		"Door_FrontCarCarrier",
	},
	type = "button",
}

-------------------------------------------------------------------
-- Gen 1 ----------------------------------------------------------
-------------------------------------------------------------------

local bogieV1_1 = 	{
	name = "Bogie01",
	attachment = "b1",
	selfAttachment = "self",
	model = bogieMdl,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1_train_car,
		slider2_train_car,
		connectorFront,
		conButtonFront,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local bogieV1_2 = {
	name = "Bogie02",
	attachment = "b2",
	selfAttachment = "self",
	model = bogieMdl,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1_train_car,
		slider2_train_car,
		connectorBack,
		conButtonBack,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local components_tc15_normal = {
	bogieV1_1,
	bogieV1_2,
}

local pass_door_1 = {
	name = "Door_FrontRight",
	attachment = "d1",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local pass_door_2 = {
	name = "Door_BackRight",
	attachment = "d2",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local pass_door_3 = {
	name = "Door_FrontLeft",
	attachment = "d3",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local pass_door_4 = {
	name = "Door_BackLeft",
	attachment = "d4",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local pass_door_5 = {
	name = "Door_BackMiddle",
	attachment = "d5",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local pass_door_6 = {
	name = "Door_FrontMiddle",
	attachment = "d6",
	selfAttachment = "self",
	model = doorPassMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local components_tc15_passenger_long = {
	pass_door_1,
	pass_door_2,
	pass_door_3,
	pass_door_4,
	pass_door_5,
	pass_door_6,
	bogieV1_1,
	bogieV1_2,
	{
		name = "Decor_Glass",
		attachment = "self_long",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/long_glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_long",
		selfAttachment = "self_long",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/long_seats.mdl",
		type = "seatGroup",
	},
}

local components_tc15_passenger_meduim = {
	pass_door_1,
	pass_door_2,
	pass_door_3,
	pass_door_4,
	pass_door_5,
	pass_door_6,
	bogieV1_1,
	bogieV1_2,
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/short_glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self_short",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/short_seats.mdl",
		type = "seatGroup",
	},
}

local components_tc15_tanker = {
	bogieV1_1,
	bogieV1_2,
	{
		name = "Decor_Ladder",
		attachment = "self_short",
		selfAttachment = "self",
		collision = COLLISION_GROUP_NONE,
		model = "models/sligwolf/wagons/w15/tanker/class_regular/ladder_short.mdl",
		type = "decor",
	},
	{
		name = "Decor_Ladder",
		attachment = "self_long",
		selfAttachment = "self",
		collision = COLLISION_GROUP_NONE,
		model = "models/sligwolf/wagons/w15/tanker/class_regular/ladder_long.mdl",
		type = "decor",
	},
}

local components_tc15_cartransporter = {
	carDoorButton1,
	carDoorButton2,
	{
		name = "Door_FrontCarCarrier",
		attachment = "d1",
		model = doorCarMdl,
		autoClose = false,
		disableUse = true,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		spawnOpen = true,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV1_1,
	bogieV1_2,
}

local components_tc15_boxcar = {
	{
		name = "Door_Right01",
		attachment = "d1",
		selfAttachment = "self",
		model = doorBoxMdl,
		openPhysModel = doorBoxMdlOpen,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_Left01",
		attachment = "d2",
		selfAttachment = "self",
		model = doorBoxMdl,
		openPhysModel = doorBoxMdlOpen,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_Right02",
		attachment = "d3",
		selfAttachment = "self",
		model = doorBoxMdl,
		openPhysModel = doorBoxMdlOpen,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_Left02",
		attachment = "d4",
		selfAttachment = "self",
		model = doorBoxMdl,
		openPhysModel = doorBoxMdlOpen,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV1_1,
	bogieV1_2,
}

local components_tc15_bogie_double = {
	slider1_train_car,
	slider2_train_car,
	connectorBack,
	conButtonBack,
	{
		name = "AnimatedWheel",
		attachment = "self",
		selfAttachment = "self",
		model = wheelMdl,
		size = 14,
		restrate = 25,
		type = "animatedWheel",
	},
}

-------------------------------------------------------------------
-- Gen 2 ----------------------------------------------------------
-------------------------------------------------------------------

local glow1 = {
	name = "Glow_FrontRed01",
	attachment = "gr1",
	color = CONSTANTS.colorRearLight,
	size = 40,
	type = "glow",
}

local glow2 = {
	name = "Glow_FrontRed02",
	attachment = "gr2",
	color = CONSTANTS.colorRearLight,
	size = 40,
	type = "glow",
}

local glow3 = {
	name = "Glow_BackRed01",
	attachment = "gr3",
	color = CONSTANTS.colorRearLight,
	size = 40,
	type = "glow",
}

local glow4 = {
	name = "Glow_BackRed02",
	attachment = "gr4",
	color = CONSTANTS.colorRearLight,
	size = 40,
	type = "glow",
}

local bogieV2_1 = {
	name = "Bogie01",
	attachment = "b1",
	selfAttachment = "self",
	model = bogieMdl_v2,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1_train_car,
		slider2_train_car,
		connectorFront,
		conButtonFront,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl_v2,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local bogieV2_2 = {
	name = "Bogie02",
	attachment = "b2",
	selfAttachment = "self",
	model = bogieMdl_v2,
	blocked = false,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1_train_car,
		slider2_train_car,
		connectorBack,
		conButtonBack,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl_v2,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local bogieV2s_1 = {
	name = "Bogie01",
	attachment = "b1",
	selfAttachment = "self",
	model = bogieMdl_v2s,
	blocked = false,
	mass = 5000,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		{
			name = "Slider01",
			attachment = "sl1",
			model = CONSTANTS.mdlSlider,
			blocked = false,
			mass = 5000,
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
			mass = 5000,
			type = "slider",
			constraints = {
				Weld = {},
			},
		},
		connectorFront,
		conButtonFront,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl_v2a,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local bogieV2s_2 = {
	name = "Bogie02",
	attachment = "b2",
	selfAttachment = "self",
	model = bogieMdl_v2s,
	blocked = false,
	mass = 5000,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		{
			name = "Slider01",
			attachment = "sl1",
			model = CONSTANTS.mdlSlider,
			blocked = false,
			mass = 5000,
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
			mass = 5000,
			type = "slider",
			constraints = {
				Weld = {},
			},
		},
		connectorBack,
		conButtonBack,
		{
			name = "AnimatedWheel",
			attachment = "self",
			selfAttachment = "self",
			model = wheelMdl_v2a,
			size = 14,
			restrate = 25,
			type = "animatedWheel",
		},
	},
}

local doorCar = {
	name = "Door_FrontCarCarrier",
	attachment = "d1",
	model = doorCarMdlV2,
	autoClose = false,
	disableUse = true,
	soundOpen = doorSnd,
	soundClose = doorSnd,
	spawnOpen = true,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass1 = {
	name = "Door_FrontRight",
	attachment = "d1",
	selfAttachment = "self",
	model = doorPassLeftMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass2 = {
	name = "Door_BackRight",
	attachment = "d2",
	selfAttachment = "self",
	model = doorPassRightMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass3 = {
	name = "Door_FrontLeft",
	attachment = "d3",
	selfAttachment = "self",
	model = doorPassRightMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass4 = {
	name = "Door_BackLeft",
	attachment = "d4",
	selfAttachment = "self",
	model = doorPassLeftMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass5 = {
	name = "Door_BackMiddle",
	attachment = "d5",
	selfAttachment = "self",
	model = doorPassRightMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local doorPass6 = {
	name = "Door_FrontMiddle",
	attachment = "d6",
	selfAttachment = "self",
	model = doorPassRightMdl,
	soundOpen = CONSTANTS.sndDoor,
	soundClose = CONSTANTS.sndDoor,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local tipperButton1 = {
	name = "Button_Right_1",
	attachment = "cb1",
	model = CONSTANTS.mdlControlpanel,
	func = funcTurnTubRight,
	type = "button",
}

local tipperButton2 = {
	name = "Button_Left_2",
	attachment = "cb2",
	model = CONSTANTS.mdlControlpanel,
	func = funcTurnTubLeft,
	type = "button",
}

local tipperButton3 = {
	name = "Button_Right_3",
	attachment = "cb3",
	model = CONSTANTS.mdlControlpanel,
	func = funcTurnTubRight,
	type = "button",
}

local tipperButton4 = {
	name = "Button_Left_4",
	attachment = "cb4",
	model = CONSTANTS.mdlControlpanel,
	func = funcTurnTubLeft,
	type = "button",
}

local components_tc25_normal = {
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_normal_short = {
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_passenger_long = {
	doorPass1,
	doorPass2,
	doorPass3,
	doorPass4,
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_long",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/long_detail.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_long",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/long_glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_long",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/long_seats.mdl",
		type = "seatGroup",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_passenger_medium = {
	doorPass1,
	doorPass2,
	doorPass3,
	doorPass4,
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/medium_detail.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/medium_glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/medium_seats.mdl",
		type = "seatGroup",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_passenger_short = {
	doorPass1,
	doorPass2,
	doorPass3,
	doorPass4,
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/small_detail.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/small_glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/small_seats.mdl",
		type = "seatGroup",
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_tanker = {
	{
		name = "Decor_Ladder",
		attachment = "self_short",
		selfAttachment = "self",
		collision = COLLISION_GROUP_NONE,
		model = ladderTankMdl,
		type = "decor",
	},
	{
		name = "Decor_Ladder",
		attachment = "self_long",
		selfAttachment = "self",
		collision = COLLISION_GROUP_NONE,
		model = ladderTankMdl,
		type = "decor",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_tanker_short = {
	{
		name = "Decor_Ladder",
		attachment = "self_short",
		selfAttachment = "self",
		collision = COLLISION_GROUP_NONE,
		model = ladderTankMdl,
		type = "decor",
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_cartransporter = {
	carDoorButton1,
	carDoorButton2,
	doorCar,
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_cartransporter_short = {
	carDoorButton1,
	carDoorButton2,
	doorCar,
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_boxcar = {
	{
		name = "Door_D1",
		attachment = "d1",
		model = doorBoxMdlV2,
		openPhysModel = doorBoxMdlOpenV2,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_D2",
		attachment = "d2",
		model = doorBoxMdlV2,
		openPhysModel = doorBoxMdlOpenV2,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_boxcar_short = {
	{
		name = "Door_D1",
		attachment = "d1",
		model = doorBoxMdlV2s,
		openPhysModel = doorBoxMdlOpenV2s,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_D2",
		attachment = "d2",
		model = doorBoxMdlV2s,
		openPhysModel = doorBoxMdlOpenV2s,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_hopper = {
	{
		name = "Door_D1",
		attachment = "d1",
		model = doorHopperMdlV2,
		openPhysModel = doorHopperMdlOpenV2,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door_D2",
		attachment = "d2",
		model = doorHopperMdlV2,
		openPhysModel = doorHopperMdlOpenV2,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_hopper_short = {
	{
		name = "Door_D1",
		attachment = "d1",
		model = doorHopperMdlV2,
		openPhysModel = doorHopperMdlOpenV2,
		autoClose = false,
		soundOpen = doorSnd,
		soundClose = doorSnd,
		type = "door",
		constraints = {
			Weld = {},
		},
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_tipper_short = {
	{
		name = "Prop_Tub",
		attachment = "tub_pos",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/tub.mdl",
		blocked = false,
		bodygroups = {
			{
				name = "freight",
				meshId = 1,
			},
		},
		type = "prop",
		constraints = {
			Axis = {
				lpos1 = Vector(0, 1, 0),
			},
			Keepupright = {
				angularLimit = 15,
			},
		},
	},
	tipperButton1,
	tipperButton2,
	tipperButton3,
	tipperButton4,
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_tipper_medium = {
	{
		name = "Prop_Tub",
		attachment = "tub_pos",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/medium_tub.mdl",
		blocked = false,
		bodygroups = {
			{
				name = "freight",
				meshId = 1,
			},
		},
		type = "prop",
		constraints = {
			Axis = {
				lpos1 = Vector(0, 1, 0),
			},
			Keepupright = {
				angularLimit = 15,
			},
		},
	},
	tipperButton1,
	tipperButton2,
	tipperButton3,
	tipperButton4,
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_tipper_long = {
	{
		name = "Prop_Tub",
		attachment = "tub_pos",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/long_tub.mdl",
		blocked = false,
		bodygroups = {
			{
				name = "freight",
				meshId = 1,
			},
		},
		type = "prop",
		constraints = {
			Axis = {
				lpos1 = Vector(0, 1, 0),
			},
			Keepupright = {
				angularLimit = 15,
			},
		},
	},
	tipperButton1,
	tipperButton2,
	tipperButton3,
	tipperButton4,
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_small_a = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_detail_a.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_glass_a.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_seats_a.mdl",
		type = "seatGroup",
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_small_b = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_detail_b.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_glass_b.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_seats_b.mdl",
		type = "seatGroup",
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_small_c = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_detail_c.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_glass_c.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/small_seats_c.mdl",
		type = "seatGroup",
	},
	bogieV2s_1,
	bogieV2s_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_medium_a = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_detail_a.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_glass_a.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_seats_a.mdl",
		type = "seatGroup",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_medium_b = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_detail_b.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_glass_b.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_seats_b.mdl",
		type = "seatGroup",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_caboose_medium_c = {
	doorPass5,
	doorPass6,
	{
		name = "Decor_Detail",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_detail_c.mdl",
		shadow = true,
		solid = SOLID_VPHYSICS,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_glass_c.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self_short",
		selfAttachment = "self",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/medium_seats_c.mdl",
		type = "seatGroup",
	},
	bogieV2_1,
	bogieV2_2,
	glow1,
	glow2,
	glow3,
	glow4,
}

local components_tc25_bogie_double = {
	slider1_train_car,
	slider2_train_car,
	connectorBack,
	conButtonBack,
	{
		name = "AnimatedWheel",
		attachment = "self",
		selfAttachment = "self",
		model = wheelMdl_v2,
		size = 14,
		restrate = 25,
		type = "animatedWheel",
	},
}

local components_tc25_bogie_single = {
	slider1_train_car,
	slider2_train_car,
	connectorBack,
	conButtonBack,
	{
		name = "AnimatedWheel",
		attachment = "self",
		selfAttachment = "self",
		model = wheelMdl_v2a,
		size = 14,
		restrate = 25,
		type = "animatedWheel",
	},
}

local components = {}

components["components_tc15_normal"] = components_tc15_normal
components["components_tc15_passenger_meduim"] = components_tc15_passenger_meduim
components["components_tc15_passenger_long"] = components_tc15_passenger_long
components["components_tc15_tanker"] = components_tc15_tanker
components["components_tc15_cartransporter"] = components_tc15_cartransporter
components["components_tc15_boxcar"] = components_tc15_boxcar
components["components_tc15_bogie_double"] = components_tc15_bogie_double

components["components_tc25_normal"] = components_tc25_normal
components["components_tc25_normal_short"] = components_tc25_normal_short
components["components_tc25_passenger_long"] = components_tc25_passenger_long
components["components_tc25_passenger_medium"] = components_tc25_passenger_medium
components["components_tc25_passenger_short"] = components_tc25_passenger_short
components["components_tc25_tanker"] = components_tc25_tanker
components["components_tc25_tanker_short"] = components_tc25_tanker_short
components["components_tc25_cartransporter"] = components_tc25_cartransporter
components["components_tc25_cartransporter_short"] = components_tc25_cartransporter_short
components["components_tc25_boxcar"] = components_tc25_boxcar
components["components_tc25_boxcar_short"] = components_tc25_boxcar_short
components["components_tc25_hopper"] = components_tc25_hopper
components["components_tc25_hopper_short"] = components_tc25_hopper_short
components["components_tc25_tipper_short"] = components_tc25_tipper_short
components["components_tc25_tipper_medium"] = components_tc25_tipper_medium
components["components_tc25_tipper_long"] = components_tc25_tipper_long
components["components_tc25_caboose_small_a"] = components_tc25_caboose_small_a
components["components_tc25_caboose_small_b"] = components_tc25_caboose_small_b
components["components_tc25_caboose_small_c"] = components_tc25_caboose_small_c
components["components_tc25_caboose_medium_a"] = components_tc25_caboose_medium_a
components["components_tc25_caboose_medium_b"] = components_tc25_caboose_medium_b
components["components_tc25_caboose_medium_c"] = components_tc25_caboose_medium_c
components["components_tc25_bogie_double"] = components_tc25_bogie_double
components["components_tc25_bogie_single"] = components_tc25_bogie_single

return components


