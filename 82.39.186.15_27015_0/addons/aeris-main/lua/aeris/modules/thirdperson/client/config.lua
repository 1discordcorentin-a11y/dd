-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/thirdperson/client/config.lua
Aeris.ThirdPerson.Config = {
	Distance = {min = 50, max = 190, default = 110},
	FovOffset = {min = -15, max = 15, default = 0},
	MaxFov = 110,
	Motion = {min = 0, max = 100, default = 100}
}

Aeris.ThirdPerson.MotionConfig = {
	Walk = {z = 0.5, side = 0.4, roll = 0.25},
	Run = {z = 1, side = 0.7, roll = 0.5},
	CrouchScale = 0.7,
	StrafeRoll = 1.2,
	Breath = {z = 0.35, period = 4.2},
	Swim = {z = 1.4, roll = 1.4, period = 3.4, idleScale = 0.5},
	Slide = {z = -5, pitch = -1.5, roll = 2.5},
	Fall = {minSpeed = 250, maxSpeed = 950, pitch = 2, roll = 0.8, period = 0.9},
	Landing = {minSpeed = 100, maxSpeed = 700, minStrength = 0.15},
	SideTilt = 0.5,
	MaxDrop = 0.5,

	Gestures = {
		jump = {{at = 0.1, pitch = -1, z = -1}, {at = 0.3, pitch = 0.4}, {at = 0.55}},
		land = {{at = 0.09, pitch = 4, z = -8}, {at = 0.32, pitch = -0.6, z = 0.4}, {at = 0.55}},
		crouch = {{at = 0.14, pitch = 1, roll = 0.6}, {at = 0.4}},
		roll = {
			{at = 0.12, pitch = 6, z = -14},
			{at = 0.32, pitch = 14, z = -26},
			{at = 0.55, pitch = 4, z = -12},
			{at = 0.78, pitch = -1.5, z = -2},
			{at = 1.05}
		},
		crouchRoll = {
			{at = 0.3, pitch = 10, z = -9},
			{at = 0.6, pitch = 2, z = -4},
			{at = 0.9}
		},
		stumble = {
			{at = 0.15, pitch = 3, roll = 2, z = -4},
			{at = 0.38, pitch = 1.5, roll = -1.5, z = -2},
			{at = 0.8}
		},
		kneel = {
			{at = 0.15, pitch = 9, z = -18},
			{at = 0.4, pitch = 6, z = -20},
			{at = 1.5, pitch = 5, z = -20},
			{at = 2.2, pitch = 1, z = -2},
			{at = 2.6}
		},
		throw = {
			{at = 0.24, pitch = -1.5, roll = -1.2, forward = -1},
			{at = 0.44, pitch = 2.2, roll = 1, forward = 1.5},
			{at = 0.9}
		},
		release = {
			{at = 0.12, pitch = -1.2, roll = -0.8, forward = -0.8},
			{at = 0.27, pitch = 2, roll = 0.8, forward = 1.5},
			{at = 0.7}
		},
		recall = {
			{at = 0.16, pitch = -0.8, roll = -0.6, forward = 0.8},
			{at = 0.42, pitch = 0.6, roll = 0.4, forward = -1.4},
			{at = 0.85}
		},
		pickupLow = {{at = 0.35, pitch = 7, z = -8}, {at = 0.6, pitch = 6, z = -7}, {at = 1.1}},
		pickupMiddle = {{at = 0.35, pitch = 4, z = -3}, {at = 0.6, pitch = 3, z = -3}, {at = 1.1}},
		pickupHigh = {{at = 0.35, pitch = -2.5, forward = 1}, {at = 0.6, pitch = -2, forward = 1}, {at = 1.1}}
	},

	SequenceGestures = {
		za_ball_aimthrow = "throw",
		za_ball_throw = "release",
		za_ball_cthrow = "release",
		za_btl_throw = "release",
		za_ball_return = "recall",
		za_btl_return = "recall"
	}
}

