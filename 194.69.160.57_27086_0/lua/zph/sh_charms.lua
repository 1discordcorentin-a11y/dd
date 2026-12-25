-- oink.industries
-- lua source: lua/zph/sh_charms.lua
-- Брелоки на телефон: маленька модель на шнурку на верхньому лівому куті телефона, розгойдується від рухів.
-- Повітряні кульки не висять, а злітають угору на своїй ниточці. Моделі лише з гри (HL2 і Garry's Mod),
-- тому брелок бачать усі гравці без завантажень. Вибір безкоштовний, сервер пам'ятає його (PData).
-- size - найбільший розмір моделі на телефоні; ang - поворот, щоб модель стояла "обличчям" до власника.
ZPH.Charms = {
	{ id = "hula", name = "Hula Girl", mdl = "models/props_lab/huladoll.mdl", size = 2.2 },
	{ id = "doll", name = "Companion", mdl = "models/maxofs2d/companion_doll.mdl", size = 2.0 },
	{ id = "heart", name = "Heart", mdl = "models/balloons/balloon_classicheart.mdl", size = 1.9, float = true, col = Color(255, 40, 80) },
	{ id = "star", name = "Star", mdl = "models/balloons/balloon_star.mdl", size = 2.0, float = true, col = Color(255, 205, 40) },
	{ id = "dog", name = "Balloon Dog", mdl = "models/balloons/balloon_dog.mdl", size = 2.3, float = true, col = Color(80, 170, 255) },
	{ id = "gman", name = "G-Man", mdl = "models/maxofs2d/balloon_gman.mdl", size = 2.2, float = true },
	{ id = "burger", name = "Burger", mdl = "models/food/burger.mdl", size = 1.6 },
	{ id = "hotdog", name = "Hot Dog", mdl = "models/food/hotdog.mdl", size = 2.0 },
	{ id = "skull", name = "Skull", mdl = "models/gibs/hgibs.mdl", size = 1.6 },
	{ id = "melon", name = "Watermelon", mdl = "models/props_junk/watermelon01.mdl", size = 1.7 },
	{ id = "cactus", name = "Cactus", mdl = "models/props_lab/cactus.mdl", size = 2.0 },
	{ id = "can", name = "Soda Can", mdl = "models/props_junk/popcan01a.mdl", size = 1.7 },
	{ id = "breen", name = "Dr. Breen", mdl = "models/props_combine/breenbust.mdl", size = 2.1 },
	{ id = "orb", name = "Hoverball", mdl = "models/dav0r/hoverball.mdl", size = 1.4 },
	{ id = "baby", name = "Baby Doll", mdl = "models/props_c17/doll01.mdl", size = 2.2 },
}

ZPH.CharmById = {}
for _, c in ipairs(ZPH.Charms) do ZPH.CharmById[c.id] = c end

-- кольори шнурка
ZPH.CharmCords = {
	{ id = "black", name = "Black", col = Color(30, 30, 34) },
	{ id = "white", name = "White", col = Color(236, 236, 240) },
	{ id = "red", name = "Red", col = Color(230, 50, 60) },
	{ id = "pink", name = "Pink", col = Color(255, 130, 190) },
	{ id = "blue", name = "Blue", col = Color(60, 130, 255) },
	{ id = "gold", name = "Gold", col = Color(235, 190, 80) },
}
ZPH.CharmCordById = {}
for _, c in ipairs(ZPH.CharmCords) do ZPH.CharmCordById[c.id] = c end

