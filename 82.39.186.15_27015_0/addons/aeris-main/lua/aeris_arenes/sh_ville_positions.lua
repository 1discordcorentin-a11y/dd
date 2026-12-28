-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_ville_positions.lua
local city = AerisArenes.CITY
if not city then return end

city.Removed = {
	{pos = Vector(0, 0, -7892), radius = 900, height = 1100},
	{pos = Vector(-700, -1700, -7890), radius = 400, height = 300},
	{pos = Vector(700, -900, -2747), radius = 400, height = 300},
	{pos = Vector(0, 0, 6400), radius = 960, height = 1100},
	{pos = Vector(304, 944, -7878), radius = 40, height = 40},
	{pos = Vector(913, 896, -7845), radius = 40, height = 40}
}
city.Holes = {
	{pos = Vector(0, 0, -7892), radius = 840, top = -7952, bottom = -8910},
	{pos = Vector(0, 0, 6400), radius = 900, top = 6340, bottom = 1940}
}
city.Buildings = {
	{name = "pokecentre_ville", pos = Vector(1479.71, 1559.8, 6400), yaw = 226.51, safe = {Vector(-450, -550, -16), Vector(450, 550, 480)}, inside = {{Vector(-402, -489, 2), Vector(356, 489, 470)}}},
	{name = "vetements", pos = Vector(3139.27, 2558.81, 6400), yaw = 219.18, safe = {Vector(-350, -390, -10), Vector(350, 390, 248)}, inside = {{Vector(-314, -368, 2), Vector(274, 368, 236)}}},
	{name = "magasin_velos", pos = Vector(1296.82, 3720.47, 6400), yaw = 250.78, safe = {Vector(-196, -238, 0), Vector(240, 238, 192)}, inside = {{Vector(-182, -224, 8), Vector(138, 224, 192)}}},
	{name = "boutique_ville", pos = Vector(2079.52, -292.58, 6400), yaw = 171.99, safe = {Vector(-400, -450, -16), Vector(400, 450, 430)}, inside = {
		{Vector(-350, -384, 2), Vector(200, 384, 420)},
		{Vector(200, -280, 2), Vector(304, 384, 420)},
		{Vector(-85, -85, 2), Vector(-16, 85, 420), Vector(260, -340, 0), 315}
	}},
	{name = "poke_police", pos = Vector(323.85, -2026.28, 6400), yaw = 99.08, safe = {Vector(-352, -551, -20), Vector(352, 551, 631)}},
	{name = "coiffeur", pos = Vector(-1212.26, -3864.31, 6400), yaw = 72.58, safe = {Vector(-350, -390, -10), Vector(350, 390, 216)}, inside = {{Vector(-314, -368, 2), Vector(274, 368, 204)}}},
	{name = "academie", pos = Vector(0, -4065, 6400), yaw = 90, safe = {Vector(-365, -668, -20), Vector(365, 668, 658)}},
	{name = "tatoueur", pos = Vector(1212.26, -3864.31, 6400), yaw = 107.42, safe = {Vector(-350, -390, -10), Vector(350, 390, 216)}, inside = {{Vector(-314, -368, 2), Vector(274, 368, 204)}}},
	{name = "casino", pos = Vector(-2130.37, -692.2, 6400), yaw = 18, safe = {Vector(-514, -600, 0), Vector(540, 600, 510)}, inside = {
		{Vector(-500, -586, 40), Vector(286, 586, 360)},
		{Vector(-180, -180, 360), Vector(180, 180, 504), Vector(-110, 0, 0), 0},
		{Vector(0, -49, 40), Vector(220, 49, 360), Vector(190, 0, 0), -50.16},
		{Vector(0, -49, 40), Vector(220, 49, 360), Vector(190, 0, 0), -25.08},
		{Vector(0, -49, 40), Vector(220, 49, 360), Vector(190, 0, 0), 0},
		{Vector(0, -49, 40), Vector(220, 49, 360), Vector(190, 0, 0), 25.08},
		{Vector(0, -49, 40), Vector(220, 49, 360), Vector(190, 0, 0), 50.16}
	}},
	{name = "cafe_bistrot", pos = Vector(-1261.26, 3864.38, 6400), yaw = 288.08, safe = {Vector(-360, -310, 0), Vector(365, 310, 172)}, inside = {{Vector(-346, -296, 8), Vector(66, 296, 172)}}},
	{name = "restaurant_gastronomique", pos = Vector(-3214.66, 2422.1, 6400), yaw = 323, safe = {Vector(-320, -370, 0), Vector(325, 370, 200)}, inside = {{Vector(-306, -356, 16), Vector(236, 356, 200)}}},
	{name = "arene_rouge", pos = Vector(4810.44, -1563.01, 6400), yaw = 162},
	{name = "arene_bleue", pos = Vector(-4810.44, -1563.01, 6400), yaw = 18}
}
city.Npcs = {
	{class = "ent_aeris_npc_healer", pos = Vector(1569.2, 1654.1, 6403), yaw = 226.51},
	{class = "ent_aeris_healer_machine", pos = Vector(1674.5, 1765.1, 6403), yaw = 226.51},
	{class = "ent_aeris_npc_clothes", pos = Vector(3246.2, 2646, 6404), yaw = 219.18},
	{class = "ent_aeris_npc_velo", pos = Vector(1337, 3835.7, 6408), yaw = 250.78},
	{class = "ent_aeris_vendor", pos = Vector(2105.1, 33, 6403), yaw = 261.99},
	{class = "ent_aeris_npc_hairdresser", pos = Vector(-1380.6, -3933.1, 6404), yaw = 72.58},
	{class = "ent_aeris_npc_tattoo", pos = Vector(1160.6, -4067.1, 6404), yaw = 107.42},
	{class = "ent_aeris_npc_cafe", pos = Vector(-1344.9, 4152.7, 6410), yaw = 288.08},
	{class = "ent_aeris_npc_restaurant", pos = Vector(-3159.6, 2274.2, 6418), yaw = 323},
	{class = "ent_aeris_restaurant_waiter", pos = Vector(-3362.4, 2533.4, 6418), yaw = 323}
}
city.Computers = {
	{pos = Vector(1422.7, 2139, 6403), ang = Angle(0, 316.51, 0)},
	{pos = Vector(1480.8, 2084, 6403), ang = Angle(0, 316.51, 0)},
	{pos = Vector(1560.6, 2008.3, 6403), ang = Angle(0, 316.51, 0)},
	{pos = Vector(1615, 1956.7, 6403), ang = Angle(0, 316.51, 0)}
}
city.Centers = {
	Vector(1223.7, 1289.9, 6402)
}
city.Blips = {
	{icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(1479.71, 1559.8, 6400)},
	{icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(2079.52, -292.58, 6400)},
	{icon = "aeris/hud/types/icons_arena/neutral.png", size = 20, pos = Vector(4810.44, -1563.01, 6400)},
	{icon = "aeris/hud/types/icons_arena/neutral.png", size = 20, pos = Vector(-4810.44, -1563.01, 6400)}
}
city.Lamps = {
	{pos = Vector(1066.2, 1413.1, 6405)},
	{pos = Vector(1355, 1139.2, 6405)},
	{pos = Vector(1719.5, 1051.2, 6405)},
	{pos = Vector(959.2, 1772.4, 6405)},
	{pos = Vector(876.2, 1593.4, 6405)},
	{pos = Vector(1545.1, 958.9, 6405)},
	{pos = Vector(1747.6, -218.6, 6397)},
	{pos = Vector(1723.3, -390.9, 6397)},
	{pos = Vector(1746.3, -227.5, 6587)},
	{pos = Vector(1724.6, -382, 6587)}
}
city.Terrains = {
	{id = "arene_rouge", name = "Arène Rouge", pos = Vector(4810.44, -1563.01, 6403), ang = Angle(0, 162, 0), half = Vector(928, 456, 0), board = Vector(-1190, 0, 55), boardYaw = 90, boardMounted = true, start = 600},
	{id = "arene_bleue", name = "Arène Bleue", pos = Vector(-4810.44, -1563.01, 6403), ang = Angle(0, 18, 0), half = Vector(928, 456, 0), board = Vector(-1190, 0, 55), boardYaw = 90, boardMounted = true, start = 600}
}
city.Moved = {
	{data = "police", from = Vector(-6870, -1970, -8023.56), fromYaw = 270, shift = 41.18, radius = 1008.66, pos = Vector(323.85, -2026.28, 6400), yaw = 99.08},
	{data = "academy", from = Vector(-8342, -4393, -8022), fromYaw = 90, shift = 32.89, radius = 1106.19, pos = Vector(0, -4065, 6400), yaw = 90}
}
city.Seats = {
	["models/aeris/ville/arene/arene_banc.mdl"] = {back = -22, front = 0, height = 0.4, places = {-738.9, -704.7, -670.5, -636.3, -602.1, -567.9, -533.7, -499.5, -465.3, -431.1, -328.7, -294, -259.3, -224.7, -190, -155.3, -120.7, -86, -51.3, 51.3, 86, 120.7, 155.3, 190, 224.7, 259.3, 294, 328.7, 431.1, 465.3, 499.5, 533.7, 567.9, 602.1, 636.3, 670.5, 704.7, 738.9}},
	["models/aeris/ville/banc.mdl"] = {back = -12, front = 16.5, height = 19, places = {-26, 0, 26}},
	["models/aeris/ville/terrasse.mdl"] = {back = -35, front = -19, height = 18, yaws = {0, 180}, places = {-48, 48}},
	["models/aeris/ville/lieux/bistrot_banquette.mdl"] = {back = -6, front = 12, height = 19, places = {-58, -20, 20, 58}},
	["models/aeris/ville/lieux/bistrot_chaise.mdl"] = {back = -7.5, front = 9, height = 19, places = {0}},
	["models/aeris/ville/lieux/bistrot_tabouret.mdl"] = {back = -8.6, front = 8.6, height = 28, places = {0}},
	["models/aeris/ville/lieux/casino_chaise.mdl"] = {back = -6.6, front = 9, height = 19, places = {0}},
	["models/aeris/ville/lieux/casino_tabouret_bar.mdl"] = {back = -8.6, front = 8.6, height = 28, places = {0}},
	["models/aeris/ville/lieux/casino_tabouret_machine.mdl"] = {back = -7, front = 9, height = 21, places = {0}},
	["models/aeris/ville/lieux/gastro_chaise.mdl"] = {back = -6.6, front = 9, height = 19, places = {0}}
}

