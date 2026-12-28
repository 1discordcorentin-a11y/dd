-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/travel/shared/config.lua
Aeris.Travel.Config = {
	Carrier = "models/aeris/swsh/corvaillus.mdl",
	Styles = {
		sky = {
			cover = 0.45,
			duration = 3.6,
			closeEnd = 0.4,
			openStart = 0.5,
			openEnd = 1,
			exitStart = 2.7,
			exitEnd = 3.1
		},
		fade = {
			cover = 0.25,
			duration = 0.6,
			blackIn = 0.2,
			revealStart = 0.35,
			revealEnd = 0.6
		}
	},
	Poses = {
		up = {roll = 0, pitch = -20, yaw = 25, rollSway = 7, yawSway = 8, swaySpeed = 2.2, spin = 360},
		down = {roll = 25, pitch = -65, yaw = 20, rollSway = 12, yawSway = 10, swaySpeed = 2.6, spin = -360},
		carryUp = {roll = 0, pitch = -18, yaw = 0, rollSway = 10, yawSway = 20, swaySpeed = 1.9, spin = 0},
		carryDown = {roll = 0, pitch = -18, yaw = 0, rollSway = 14, yawSway = 20, swaySpeed = 2.1, spin = 0}
	}
}

