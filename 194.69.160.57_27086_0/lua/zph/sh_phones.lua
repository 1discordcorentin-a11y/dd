-- oink.industries
-- lua source: lua/zph/sh_phones.lua
-- Моделі телефонів: геометрія екранів, кольори, ціни за замовчуванням. Косметика: на можливості не впливає.
-- Екран дивиться в -X моделі, Y - уліво, Z - вгору. Числа екранів і об'єктивів порахував build_models.py.
ZPH.Phones = {
	pro13 = {
		id = "pro13", name = "iPhone 13 Pro", tag = "Included", free = true, price = 0,
		mdl = "models/sketchfab/3duae/iphone/skf_3duae_iphone_13_pro_2021.mdl",
		screen = { w = 3.474, h = 7.382, x = -0.1348, y = -0.0034, z = -0.246, slot = 7 },
		offSkin = 1,
		colors = { { id = "graphite", name = "Graphite", skin = 0, dot = Color(84, 84, 88) } },
		rear = Vector(0.3, -0.85, 2.5), front = Vector(-0.2, -0.35, 3.35), gripY = 0,
		about = { "The phone everyone starts with.", "Free, always yours." },
	},
	pro18 = {
		id = "pro18", name = "iPhone 18 Pro Max", tag = "New", price = 120000,
		mdl = "models/zph/iphone18pm.mdl",
		screen = { w = 3.8633, h = 8.3840, x = -0.2286, y = 0, z = 0, mat = "screen" },
		colors = {
			{ id = "black", name = "Black", skin = 0, dot = Color(44, 44, 46) },
			{ id = "silver", name = "Silver", skin = 1, dot = Color(214, 214, 217) },
			{ id = "glacier", name = "Glacier", skin = 2, dot = Color(164, 194, 224) },
			{ id = "burgundy", name = "Burgundy", skin = 3, dot = Color(112, 28, 44) },
		},
		rear = Vector(0.3905, -1.3059, 3.5654), front = Vector(-0.2064, -0.2509, 3.9071), gripY = 0,
		about = { "6.9-inch display with Dynamic Island.", "Pro camera system on the back.", "Cosmetic: the apps stay the same." },
	},
	duo = {
		id = "duo", name = "iPhone Duo", tag = "Foldable", price = 240000,
		mdl = "models/zph/iphoneduo.mdl", fold = true,
		-- закритий: зовнішній екран на правій половині; відкритий: великий внутрішній екран посередині
		closed = { w = 4.1111, h = 5.9440, x = -0.4285, y = -2.1768, z = 0, mat = "screen_outer" },
		open = { w = 8.3883, h = 5.8673, x = -0.1294, y = 0, z = 0, mat = "screen_inner" },
		colors = {
			{ id = "nightsky", name = "Night Sky", skin = 0, dot = Color(30, 42, 66) },
			{ id = "starwhite", name = "Star White", skin = 1, dot = Color(232, 229, 220) },
		},
		rear = Vector(0.33, -3.1, 2.3), front = Vector(-0.2, -2.2, 2.6), gripY = 2.18,
		about = { "Opens like a book to a tablet-size screen.", "Every app adapts to the wide display.", "Press G or tap the Unfold button." },
	},
}
ZPH.PhoneOrder = { "pro18", "duo", "pro13" }

function ZPH.PhoneDef(id)
	return ZPH.Phones[id] or ZPH.Phones.pro13
end

function ZPH.PhoneColor(def, colorId)
	for _, c in ipairs(def.colors) do
		if c.id == colorId then return c end
	end
	return def.colors[1]
end

-- Екран телефона для гравця з урахуванням стану складання
function ZPH.PhoneScreen(def, open)
	if def.fold then return open and def.open or def.closed end
	return def.screen
end

-- ===== Шарнір Duo =====
-- Як у справжнього телефона: рука підходить, магніт трохи тримає половинку, далі вона розгортається
-- і сідає на місце з легким пружинням. Закриваючись, половинку наприкінці притягує магніт.
ZPH.FoldTime = 1.3
local FOLD_REACH, FOLD_LAND = 0.16, 0.82
local FOLD_BREAK, FOLD_BOUNCE = 0.015, 0.02

-- t - частка часу (0-1), результат - наскільки шарнір пройшов шлях (0-1)
function ZPH.FoldEase(t, opening)
	t = math.Clamp(t, 0, 1)
	if t < FOLD_REACH then
		local u = t / FOLD_REACH
		return FOLD_BREAK * u * u
	end
	if t < FOLD_LAND then
		local u = (t - FOLD_REACH) / (FOLD_LAND - FOLD_REACH)
		local e = opening and u * u * (3 - 2 * u) or u ^ 2.2
		return FOLD_BREAK + (1 - FOLD_BREAK) * e
	end
	local u = (t - FOLD_LAND) / (1 - FOLD_LAND)
	return 1 - FOLD_BOUNCE * math.sin(math.pi * u) * (1 - u)
end

