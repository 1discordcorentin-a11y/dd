-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/portage/shared/config.lua
Aeris.Portage.Config = {
	MaxTall = 0.8,
	MaxWeight = 20,
	Species = {
		feuforeve = false,
		smogo = false,
	},

	HoldHeight = 32,
	TakeTime = 0.45,
	MaxTime = 180,
	SpeedMultiplier = 0.8,
	RetakeDelay = 8,
	EscapeDelay = 45,
	CheckInterval = 0.1,
	TeleportDistance = 300,

	Drop = {
		Distance = 48,
		Step = 18,
		MaxDrop = 60,
	},

	Throw = {
		Animation = "za_ball_throw",
		Delay = 0.22,
		Speed = 460,
		MinPitch = -45,
		MaxPitch = -20,
		SafeTime = 6,
	},

	Struggle = {
		Presses = 12,
		MinPressDelay = 0.07,
		HoldTime = 0.8,
		Decay = 0.25,
		Hop = Vector(160, 0, 200),
	},
}

