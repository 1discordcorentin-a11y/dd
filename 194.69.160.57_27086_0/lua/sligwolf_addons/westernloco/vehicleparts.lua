-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/vehicleparts.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling

local advBallSocketVector = Vector(0, 140, 52)

-------------------------------------------------------------------
-- Gen 1 and 2 ----------------------------------------------------
-------------------------------------------------------------------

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
	attachment = "cp2",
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
	attachment = "bp2",
	model = CONSTANTS.mdlConnectorButton,
	connectorDirection = "Back",
	type = "connectorButton",
}

local cameraFront = {
	name = "Camera_Front",
	attachment = "c4",
	model = CONSTANTS.mdlCube1,
	type = "camera",
}

local cameraBack = {
	name = "Camera_Back",
	attachment = "c2",
	model = CONSTANTS.mdlCube1,
	type = "camera",
}

local chimneySmoke = {
	name = "Smoke_Chimney",
	attachment = "s1",
	color = Color(75, 75, 75, 200),
	velocity = 20,
	startSize = 30,
	endSize = 70,
	startAlpha = 20,
	endAlpha = 5,
	type = "smoke",
}

local steamA = {
	name = "Smoke_Steam01",
	attachment = "s2",
	color = Color(210, 210, 210, 200),
	velocity = 20,
	startSize = 20,
	endSize = 40,
	type = "smoke",
}

local steamB = {
	name = "Smoke_Steam02",
	attachment = "s3",
	color = Color(210, 210, 210, 200),
	velocity = 20,
	startSize = 20,
	endSize = 40,
	type = "smoke",
}

local whistleSteam = {
	name = "Smoke_Whistle",
	attachment = "s4",
	color = CONSTANTS.colorFrontLight,
	spawnTime = 0.01,
	velocity = 300,
	startSize = 20,
	endSize = 1,
	startAlpha = 150,
	lifeTime = 0.2,
	dieTime = 0.3,
	type = "smoke",
}

local lightCone = {
	name = "Light_Front",
	attachment = "l1",
	type = "light",
}

local glowWhite = {
	name = "Glow_Front01",
	attachment = "gw1",
	color = CONSTANTS.colorFrontLight,
	size = 90,
	enlarge = 40,
	type = "glow",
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

local slider3 = {
	name = "Slider03",
	attachment = "sl3",
	model = CONSTANTS.mdlSlider,
	blocked = false,
	type = "slider",
	constraints = {
		Weld = {},
	},
}

-------------------------------------------------------------------
-- Gen 1 ----------------------------------------------------------
-------------------------------------------------------------------

local wagonWheels = {
	name = "AnimatedWheel",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl13/wagon/shared/gauge_phx/wheels_phx.mdl",
	size = 14,
	restrate = 25,
	type = "animatedWheel",
}

local wl13DoorMdl = "models/sligwolf/westernloco/wl13/wagon/shared/class_regular/passenger_door.mdl"

local wl13Door1 = {
	name = "Door01",
	attachment = "d1",
	model = wl13DoorMdl,
	type = "door",
	constraints = {
		Weld = {},
	},
}

local wl13Door2 = {
	name = "Door02",
	attachment = "d2",
	model = wl13DoorMdl,
	type = "door",
	constraints = {
		Weld = {},
	},
}

-------------------------------------------------------------------
-- Gen 2 ----------------------------------------------------------
-------------------------------------------------------------------

local bogieMdl = "models/sligwolf/westernloco/wl26/wagon/shared/gauge_phx/wl26_wagon_bogie_phx_main.mdl"
local doorMdl = "models/sligwolf/westernloco/wl26/wagon/shared/class_regular/passenger_door.mdl"
local slidingDoorMdl = "models/sligwolf/westernloco/wl26/wagon/shared/class_regular/luggage_sliding_door.mdl"
local slidingDoorOpenPhy = "models/sligwolf/westernloco/wl26/wagon/shared/class_regular/luggage_sliding_door_open_phy.mdl"

local doorSound = SLIGWOLF_ADDON:GetSoundScriptName("door")

local bogieWheels = {
	name = "AnimatedWheel",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl26/wagon/shared/gauge_phx/bogie_wheels_phx.mdl",
	shadow = true,
	size = 14,
	restrate = 25,
	type = "animatedWheel",
}

local wheelHolder = {
	name = "Decor_Holder",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl26/wagon/shared/gauge_phx/bogie_wheelholder_phx.mdl",
	collision = COLLISION_GROUP_WORLD,
	boneMerge = true,
	type = "decor",
}

local bogieFront = {
	name = "Bogie01",
	attachment = "b1",
	selfAttachment = "self",
	model = bogieMdl,
	blocked = false,
	shadow = true,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1,
		slider2,
		connectorFront,
		conButtonFront,
		bogieWheels,
		wheelHolder,
	},
}

local bogieBack = {
	name = "Bogie02",
	attachment = "b2",
	selfAttachment = "self",
	model = bogieMdl,
	blocked = false,
	shadow = true,
	type = "bogie",
	constraints = {
		Axis = {
			lpos1 = CONSTANTS.vecUp,
		},
	},
	children = {
		slider1,
		slider2,
		connectorBack,
		conButtonBack,
		bogieWheels,
		wheelHolder,
	},
}

local door1 = {
	name = "Door01",
	attachment = "d1",
	model = doorMdl,
	type = "door",
	constraints = {
		Weld = {},
	},
	bodygroups = {
		{
			name = "doorleft",
			meshId = 1,
		},
	},
}

local door2 = {
	name = "Door02",
	attachment = "d2",
	model = doorMdl,
	type = "door",
	constraints = {
		Weld = {},
	},
	bodygroups = {
		{
			name = "doorleft",
			meshId = 1,
		},
	},
}

local door3 = {
	name = "Door_Inside",
	attachment = "d3",
	model = doorMdl,
	type = "door",
	bodygroups = {
		{
			name = "window",
			meshId = 2,
		},
	},
	constraints = {
		Weld = {},
	},
}

local door4 = {
	name = "Door04",
	attachment = "d4",
	model = slidingDoorMdl,
	openPhysModel = slidingDoorOpenPhy,
	autoClose = false,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	bodygroups = {
		{
			name = "doorback",
			meshId = 1,
		},
	},
	constraints = {
		Weld = {},
	},
}

local door5 = {
	name = "Door05",
	attachment = "d5",
	model = slidingDoorMdl,
	openPhysModel = slidingDoorOpenPhy,
	autoClose = false,
	soundOpen = doorSound,
	soundClose = doorSound,
	type = "door",
	bodygroups = {
		{
			name = "doorfront",
			meshId = 1,
		},
	},
	constraints = {
		Weld = {},
	},
}

local baseFrame = {
	name = "Decor_Base",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl26/wagon/shared/class_regular/base_frame.mdl",
	collision = COLLISION_GROUP_WORLD,
	shadow = true,
	type = "decor",
}

local roof = {
	name = "Decor_Roof",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl26/wagon/shared/class_regular/roof.mdl",
	collision = COLLISION_GROUP_WORLD,
	shadow = true,
	type = "decor",
}

local trainBogieWheels = {
	name = "AnimatedWheel",
	attachment = "self",
	selfAttachment = "self",
	model = "models/sligwolf/westernloco/wl26/train/gauge_phx/bogie_wheels_phx.mdl",
	shadow = true,
	size = 14,
	restrate = 25,
	type = "animatedWheel",
}

local components_wl26_train = {
	cameraFront,
	cameraBack,
	lightCone,
	glowWhite,
	chimneySmoke,
	steamA,
	steamB,
	whistleSteam,
	{
		name = "Animatable_WhistleModel",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/whistle.mdl",
		shadow = true,
		type = "animatable",
	},
	{
		name = "Animatable_Bell",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/bell.mdl",
		shadow = true,
		type = "animatable",
	},
	{
		name = "Speedometer",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/speedo.mdl",
		type = "speedometer",
	},
	{
		name = "Decor_Part",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/golden_detail.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Cabin",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/cabin.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_CowCatcher",
		attachment = "cowcather_closed",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/cow_catcher.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_CowCatcher",
		attachment = "cowcather_open",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/cow_catcher2.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Lamp",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/lamp.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_CabinPipes",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/cabin_pipes.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_CabinValves",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/cabin_valves.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_DecoPipes",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/deco_pipes.mdl",
		shadow = true,
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_CounterCaps",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/counter_cylinder_cap_phx.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Handrails",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/handrails.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Animatable_Brake",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/brakes_phx.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "animatable",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/seat.mdl",
		type = "seatGroup",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/class_regular/glass.mdl",
		type = "decor",
	},
	slider1,
	slider2,
	{
		name = "AnimatedWheel_Big",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wheels_phx.mdl",
		shadow = true,
		size = 27,
		restrate = 25,
		type = "animatedWheel",
		children = {
			{
				name = "Decor_Cylinders",
				attachment = "self",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/train/gauge_phx/cylinders_phx.mdl",
				shadow = true,
				collision = COLLISION_GROUP_WORLD,
				boneMerge = true,
				type = "decor",
			},
		},
	},
	{
		name = "Bogie_Front",
		attachment = "bogie_pos",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_bogie_phx_main.mdl",
		shadow = true,
		blocked = false,
		type = "bogie",
		constraints = {
			Axis = {
				lpos1 = CONSTANTS.vecUp,
			},
		},
		children = {
			trainBogieWheels,
			slider1,
			slider2,
		},
	},
	{
		name = "Bogie_Front",
		attachment = "bogie_pos_2",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_bogie_wfc_phx_main.mdl",
		shadow = true,
		blocked = false,
		type = "bogie",
		constraints = {
			Axis = {
				lpos1 = CONSTANTS.vecUp,
			},
		},
		children = {
			trainBogieWheels,
			slider1,
			slider2,
			connectorFront,
			conButtonFront,
		},
	},
	{
		name = "Prop_Tender",
		attachment = "tender_pos",
		selfAttachment = "loco_pos",
		model = "models/sligwolf/westernloco/wl26/wagon/tender/class_regular/body.mdl",
		blocked = false,
		shadow = true,
		isBody = true,
		type = "prop",
		constraints = {
			AdvBallsocket = {
				lpos1 = advBallSocketVector,
				lpos2 = advBallSocketVector,
				xmin = -30,
				ymin = -10,
				zmin = -30,
				xmax = 30,
				ymax = 10,
				zmax = 30,
				nocollide = 1,
			},
		},
		children = {
			{
				name = "Decor_Part",
				attachment = "self",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/wagon/tender/class_regular/stripes.mdl",
				collision = COLLISION_GROUP_WORLD,
				type = "decor",
			},
			{
				name = "Decor_Bogies",
				attachment = "self",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/wagon/tender/gauge_phx/bogie_phx.mdl",
				shadow = true,
				collision = COLLISION_GROUP_WORLD,
				type = "decor",
			},
			{
				name = "Decor_WheelHolder",
				attachment = "self",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/wagon/tender/gauge_phx/wheelholder_phx.mdl",
				collision = COLLISION_GROUP_WORLD,
				type = "decor",
			},
			{
				name = "AnimatedWheel_Front",
				attachment = "b1",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/wagon/tender/gauge_phx/wheels_phx.mdl",
				shadow = true,
				size = 14,
				restrate = 25,
				type = "animatedWheel",
			},
			{
				name = "AnimatedWheel_Back",
				attachment = "b2",
				selfAttachment = "self",
				model = "models/sligwolf/westernloco/wl26/wagon/tender/gauge_phx/wheels_phx.mdl",
				shadow = true,
				size = 14,
				restrate = 25,
				type = "animatedWheel",
			},
			slider1,
			slider2,
			connectorBack,
			conButtonBack,
		},
	},
}

local components_wl26_train_bogie = {
	trainBogieWheels,
	slider1,
	slider2,
}

local components_wl26_train_bogie_wc = {
	trainBogieWheels,
	slider1,
	slider2,
	connectorFront,
	conButtonFront,
}

local components_wl26_passenger = {
	{
		name = "Decor_Inside",
		attachment = "pass",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/passenger/class_regular/inside.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "pass",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/passenger/class_regular/seats.mdl",
		type = "seatGroup",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/passenger/class_regular/glass.mdl",
		type = "decor",
	},
	baseFrame,
	roof,
	bogieFront,
	bogieBack,
	door1,
	door2,
}

local components_wl26_combined = {
	{
		name = "Decor_Inside",
		attachment = "combine",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/combined/class_regular/inside.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "combine",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/combined/class_regular/seats.mdl",
		type = "seatGroup",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/combined/class_regular/glass.mdl",
		type = "decor",
	},
	baseFrame,
	roof,
	bogieFront,
	bogieBack,
	door1,
	door2,
	door3,
	door4,
	door5,
}

local components_wl26_luggage = {
	{
		name = "Decor_Inside",
		attachment = "luggage",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/luggage/class_regular/inside.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Door01",
		attachment = "d1",
		model = doorMdl,
		type = "door",
		bodygroups = {
			{
				name = "doorleft",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door02",
		attachment = "d2",
		model = doorMdl,
		type = "door",
		bodygroups = {
			{
				name = "doorleft",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door03",
		attachment = "d4",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorback",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 4,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door04",
		attachment = "d5",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorfront",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door05",
		attachment = "d7",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorfront",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door06",
		attachment = "d8",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorback",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 4,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/luggage/class_regular/glass.mdl",
		type = "decor",
	},
	baseFrame,
	roof,
	bogieFront,
	bogieBack,
}

local components_wl26_caboose = {
	{
		name = "Decor_Roof",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/roof.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Inside",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/inside.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Base",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/base.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/seats.mdl",
		type = "seatGroup",
	},
	{
		name = "Decor_Glass",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "Door01",
		attachment = "d1",
		model = doorMdl,
		type = "door",
		bodygroups = {
			{
				name = "doorleft",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door02",
		attachment = "d2",
		model = doorMdl,
		type = "door",
		bodygroups = {
			{
				name = "doorleft",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door03",
		attachment = "d4",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorback",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 4,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	{
		name = "Door04",
		attachment = "d5",
		model = slidingDoorMdl,
		openPhysModel = slidingDoorOpenPhy,
		autoClose = false,
		soundOpen = doorSound,
		soundClose = doorSound,
		type = "door",
		bodygroups = {
			{
				name = "doorfront",
				meshId = 1,
			},
			{
				name = "window",
				meshId = 3,
			},
		},
		constraints = {
			Weld = {},
		},
	},
	bogieFront,
	bogieBack,
}

local components_wagon_bogie = {
	slider1,
	slider2,
	connectorFront,
	conButtonFront,
	bogieWheels,
	wheelHolder,
}
-------------------------------------------------------------------
-- Gen 1 ----------------------------------------------------------
-------------------------------------------------------------------

local components_wl13_train = {
	cameraFront,
	cameraBack,
	lightCone,
	glowWhite,
	chimneySmoke,
	steamA,
	steamB,
	whistleSteam,
	{
		name = "Animatable_Bell",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/train/class_regular/bell.mdl",
		type = "animatable",
	},
	{
		name = "Speedometer",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/train/class_regular/speedo.mdl",
		type = "speedometer",
	},
	{
		name = "Decor_Part",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/train/class_regular/part.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/train/class_regular/seat.mdl",
		type = "seatGroup",
	},
	{
		name = "AnimatedWheel_Big",
		attachment = "self",
		selfAttachment = "self_wheel",
		model = "models/sligwolf/westernloco/wl13/train/gauge_phx/wheels_big_phx.mdl",
		size = 27,
		restrate = 25,
		type = "animatedWheel",
	},
	{
		name = "AnimatedWheel_Small",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/train/gauge_phx/wheels_small_phx.mdl",
		size = 11,
		restrate = 25,
		type = "animatedWheel",
	},
	slider1,
	slider2,
	slider3,
	connectorFront,
	conButtonFront,
	connectorBack,
	conButtonBack,
}

local components_wl13_tender = {
	{
		name = "Decor_TenderPart",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/wagon/tender/class_regular/part.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "AnimatedWheel",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/wagon/tender/gauge_phx/wheels_phx.mdl",
		size = 11,
		restrate = 25,
		type = "animatedWheel",
	},
	slider1,
	slider2,
	connectorFront,
	conButtonFront,
	connectorBack,
	conButtonBack,
}

local components_wl13_passenger = {
	{
		name = "Decor_Part",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/part.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass01",
		attachment = "glass1",
		selfAttachment = "glass",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass02",
		attachment = "glass2",
		selfAttachment = "glass",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "SeatGroup",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/seats.mdl",
		type = "seatGroup",
	},
	wl13Door1,
	wl13Door2,
	slider1,
	slider2,
	wagonWheels,
	connectorFront,
	conButtonFront,
	connectorBack,
	conButtonBack,
}

local components_wl13_escort = {
	{
		name = "Decor_Part",
		attachment = "self",
		selfAttachment = "self",
		model = "models/sligwolf/westernloco/wl13/wagon/braker/class_regular/part.mdl",
		collision = COLLISION_GROUP_WORLD,
		type = "decor",
	},
	{
		name = "Decor_Glass01",
		attachment = "glass1",
		selfAttachment = "glass",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass02",
		attachment = "glass2",
		selfAttachment = "glass",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/class_regular/glass.mdl",
		type = "decor",
	},
	{
		name = "Decor_Glass03",
		attachment = "glass3",
		selfAttachment = "glass",
		model = "models/sligwolf/westernloco/wl13/wagon/braker/class_regular/glass.mdl",
		type = "decor",
	},
	wl13Door1,
	wl13Door2,
	slider1,
	slider2,
	wagonWheels,
	connectorFront,
	conButtonFront,
	connectorBack,
	conButtonBack,
}

local components_wl13_wagon = {
	slider1,
	slider2,
	wagonWheels,
	connectorFront,
	conButtonFront,
	connectorBack,
	conButtonBack,
}

local components = {}

components["components_wl26_train"] = components_wl26_train
components["components_wl26_train_bogie"] = components_wl26_train_bogie
components["components_wl26_train_bogie_wc"] = components_wl26_train_bogie_wc
components["components_wl26_combined"] = components_wl26_combined
components["components_wl26_passenger"] = components_wl26_passenger
components["components_wl26_luggage"] = components_wl26_luggage
components["components_wl26_caboose"] = components_wl26_caboose
components["components_wl26_wagon_bogie"] = components_wagon_bogie
components["components_wl13_train"] = components_wl13_train
components["components_wl13_tender"] = components_wl13_tender
components["components_wl13_passenger"] = components_wl13_passenger
components["components_wl13_escort"] = components_wl13_escort
components["components_wl13_wagon"] = components_wl13_wagon

return components


