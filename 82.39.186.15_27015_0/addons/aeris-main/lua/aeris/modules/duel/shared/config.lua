-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/shared/config.lua
Aeris.Duel.Config = Aeris.Duel.Config or {}

local CFG = Aeris.Duel.Config

CFG.Terrains = {
	{id = "plaine", name = "Terrain de la Plaine", pos = Vector(-7760, 1830, -7928)},
	{id = "neiges", name = "Terrain des Neiges", pos = Vector(-5888, 5376, -7749)},
	{id = "roche", name = "Terrain de la Roche", pos = Vector(5248, -1536, -7843)},
	{id = "volcan", name = "Terrain du Volcan", pos = Vector(-3800, 9450, -2487)},
	{id = "desert", name = "Terrain du Désert", pos = Vector(8688, 2150, -2590), ang = Angle(0, 90, 0)},
	{id = "ocean", name = "Terrain de l'Océan", pos = Vector(-8960, -300, -2972)},
}

CFG.MapTerrains = {
	rp_aeris_v1 = CFG.Terrains,
	rp_aeris_v2 = AerisArenes.ForMap(CFG.Terrains, "Terrains"),
	rp_aeris_test = CFG.Terrains,
}

CFG.HalfSize = Vector(704, 352, 0)
CFG.Height = 600
CFG.Depth = 60
CFG.ExitMargin = 90
CFG.StartOffset = 420

CFG.AnswerTime = 20
CFG.ChallengeDelay = 8
CFG.RefusalDelay = 60
CFG.RematchDelay = 10

CFG.Countdown = 5
CFG.TimeLimit = 180
CFG.ExitTime = 8
CFG.ResultTime = 5

CFG.WatchDistance = 1800

CFG.Ranking = {
	Size = 5,
	SaveInterval = 60,
	BoardOffset = Vector(0, 642, 0),
}

CFG.Commands = {
	["!duel"] = "menu",
	["/duel"] = "menu",
	["!forfait"] = "forfeit",
	["/forfait"] = "forfeit",
}

