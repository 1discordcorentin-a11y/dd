-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/titlescreen/shared/config.lua
Aeris.TitleScreen.Config = Aeris.TitleScreen.Config or {}

local CFG = Aeris.TitleScreen.Config

CFG.Version = ""
CFG.ShopURL = "https://aeris-community.fr/"
CFG.SteamCollectionURL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3841036010"

CFG.Materials = {
	background = "aeris/titlescreen_v2/background.png",
	play = "aeris/titlescreen/play.png",
	shop = "aeris/titlescreen/shop.png",
	steam = "aeris/titlescreen/collection.png",
	settings = "aeris/titlescreen/settings.png",
	disconnect = "aeris/titlescreen/disconnect.png"
}

CFG.Planet = {
	x = 960,
	y = 1670,
	radius = 1200,
	orbitRadius = 1280
}

CFG.Pokemons = {
	{model = "models/aeris/swsh/pikachu.mdl", height = 200},
	{model = "models/aeris/swsh/evoli.mdl", height = 160},
	{model = "models/aeris/swsh/lucario.mdl", height = 230},
	{model = "models/aeris/swsh/ronflex.mdl", height = 270},
	{
		model = "models/aeris/swsh/corvaillus.mdl",
		height = 260,
		altitude = 330,
		fly = true,
		sequence = "swim"
	}
}

CFG.Anim = {
	walkSpeed = 0.22,
	flySpeed = 0.3,
	animRate = 1.6,
	spawnMin = 2.5,
	spawnMax = 6,
	firstSpawn = 0.6,
	orbitSpeed = 0.01,
	stars = 70
}

CFG.Colors = {
	sky = Color(131, 210, 252),
	glow = Color(92, 177, 253, 255 * 0.8),
	muted = Color(172, 194, 217),
	brand = Color(28, 123, 236),
	brandHover = Color(45, 140, 255),
	ink = Color(11, 34, 82),
	textSoft = Color(74, 101, 133),
	tile = Color(255, 255, 255, 255 * 0.95),
	shadowFloat = Color(0, 0, 0, 255 * 0.49),
	shadowCard = Color(0, 0, 0, 255 * 0.25),
	orbit = Color(255, 255, 255, 255 * 0.25)
}

