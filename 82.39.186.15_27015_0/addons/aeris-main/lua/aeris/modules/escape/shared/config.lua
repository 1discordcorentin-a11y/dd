-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/shared/config.lua
Aeris.Escape = Aeris.Escape or {}

Aeris.Escape.Config = Aeris.Escape.Config or {}

local CFG = Aeris.Escape.Config

CFG.DiscordURL = "discord.gg/aeris-rp"
CFG.DiscordInvite = "https://discord.gg/yrK2jeNfN9"

CFG.Disc = {
	x = 1180,
	y = 500,
	radius = 360,
	orbit = 455,
	ground = 222,
	planetRadius = 620
}

CFG.ActionStep = 15.5
CFG.StatAngles = {-30, -10, 10, 30}

CFG.Anim = {
	fade = 0.15,
	disc = 0.45,
	fan = 0.55,
	fanDelay = 0.05,
	side = 0.4,
	sideDelay = 0.2,
	sideStagger = 0.05,
	focusSpeed = 14,
	satelliteSpeed = 9,
	orbitSpeed = 1.2,
	ballSpeed = 4
}

CFG.Colors = {
	Ink = Color(11, 34, 82),
	Deep = Color(18, 78, 184),
	Brand = Color(28, 123, 236),
	Sky = Color(131, 210, 252),
	SkyTop = Color(22, 88, 210),
	SkyLow = Color(98, 186, 250),
	PlanetLight = Color(150, 224, 255, 150),
	PlanetRim = Color(214, 246, 255),
	Glow = Color(92, 177, 253, 120),
	Halo = Color(255, 255, 255, 190),
	Glass = Color(8, 24, 62, 215),
	GlassLight = Color(255, 255, 255, 30),
	Line = Color(255, 255, 255, 14),
	Orbit = Color(255, 255, 255, 80),
	Ball = Color(255, 255, 255, 38),
	Soft = Color(74, 101, 133),
	Muted = Color(178, 206, 238),
	Track = Color(215, 228, 247),
	Health = Color(94, 196, 78),
	Danger = Color(222, 62, 68),
	Shadow = Color(4, 14, 38, 110)
}

