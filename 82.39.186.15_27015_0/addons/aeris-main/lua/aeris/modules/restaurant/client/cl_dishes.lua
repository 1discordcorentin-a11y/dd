-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/client/cl_dishes.lua
local Shape = Aeris.Restaurant.Mesh

local PORCELAIN = Color(250, 247, 240)
local GOLD = Color(222, 184, 96)
local CRUST = Color(216, 154, 78)
local CRUMB = Color(250, 222, 164)
local LEAF, LEAF_LIGHT = Color(74, 158, 58), Color(142, 204, 84)
local TOMATO = Color(222, 52, 42)
local CREAM = Color(255, 246, 226)
local BERRY = Color(226, 48, 92)
local CHOCOLATE = Color(92, 50, 32)

local PLATE = {
	{profile = {{0, 0}, {2.6, 0}, {4.5, 0.75}, {4.6, 0.85}, {4.5, 0.92}, {3.2, 0.38}, {0, 0.34}}, color = PORCELAIN,
		sides = 32, gloss = 1},
	{profile = {{4.46, 0.92}, {4.36, 0.93}, {4.16, 0.85}}, color = GOLD, sides = 32}
}
local BOWL = {
	{profile = {{0, 0}, {1.8, 0}, {1.9, 0.3}, {3.4, 1.2}, {4, 2.5}, {3.8, 2.55}, {3.2, 1.35}, {1.6, 0.6}, {0, 0.5}},
		color = PORCELAIN, sides = 32, gloss = 1},
	{profile = {{3.96, 2.34}, {4.04, 2.54}, {3.78, 2.59}}, color = GOLD, sides = 32}
}
local PLATTER = {
	{profile = {{0, 0}, {5, 0}, {6.3, 0.5}, {6.35, 0.62}, {6.2, 0.62}, {5.2, 0.4}, {0, 0.4}}, color = PORCELAIN,
		sides = 36, gloss = 1},
	{profile = {{6.24, 0.63}, {6.1, 0.66}, {5.9, 0.62}}, color = GOLD, sides = 36}
}

local function polar(degrees, radius, height)
	local turn = math.rad(degrees)

	return Vector(math.cos(turn) * radius, math.sin(turn) * radius, height)
end

local function getBowlRadius(height)
	return height < 1.35 and math.Remap(height, 0.5, 1.35, 1.4, 3.2) or math.Remap(height, 1.35, 2.55, 3.2, 3.8)
end

local function pour(count, color, edge)
	local food = {}
	for i = 1, count do
		local height = Lerp(i / count, 0.65, 2.15)
		local radius = getBowlRadius(height)
		food[i] = {{
			profile = {{radius, height, edge}, {radius * 0.8, height + 0.03, color}, {0, height + 0.03, color}},
			color = color,
			sides = 32,
			gloss = 0.35
		}}
	end

	return food
end

local function add(group, ...)
	for _, part in ipairs({...}) do group[#group + 1] = part end
end

local BUILD = {}

function BUILD.soupe_oran()
	local food = pour(5, Color(82, 140, 236), Color(46, 88, 196))
	local top = food[#food]
	for i = 1, 3 do
		add(top, Shape.Ring(CREAM, 0.55 * i + 0.2, 0.09, Vector(0.2 * i, 0, 2.19)))
	end
	for i, degrees in ipairs({20, 95, 170, 230, 310}) do
		add(top, Shape.Stick(CRUST, 0.6, 0.45, polar(degrees, 2.5 + i % 2 * 0.3, 2.1), Angle(12, degrees * 2, 8)))
	end
	add(top, Shape.Ball(LEAF, 0.5, Vector(0, 0, 2.3), Vector(1.5, 0.7, 0.25), Angle(-14, 30, 0)))
	add(top, Shape.Ball(LEAF_LIGHT, 0.45, Vector(0.4, 0.5, 2.35), Vector(1.4, 0.7, 0.25), Angle(-18, 110, 0)))

	return BOWL, food
end

function BUILD.salade_plaine()
	local food = {}
	for i = 1, 5 do
		local group = {}
		for j = 1, 9 do
			local degrees = j * 40 + i * 23
			local radius = math.max(0.4, 2.5 - i * 0.32) * (j % 3 == 0 and 0.45 or 1)
			local color = (i + j) % 3 == 0 and LEAF_LIGHT or LEAF
			local ang = Angle(-22 - j % 4 * 9, degrees, j % 5 * 9 - 18)
			add(group, Shape.Ball(color, 1, polar(degrees, radius, 0.95 + i * 0.4), Vector(1.35, 0.8, 0.13), ang))
		end
		local degrees = i * 137
		add(group, Shape.Ball(TOMATO, 0.52, polar(degrees, 1.9, 1.35 + i * 0.4), nil, nil, 1))
		if i > 2 then
			local pos = polar(degrees + 75, 1.7, 1.45 + i * 0.4)
			add(group, Shape.Ball(PORCELAIN, 0.75, pos, Vector(1.25, 1, 0.45), Angle(18, degrees, 0), 0.5))
			add(group, Shape.Ball(Color(250, 184, 40), 0.42, pos + Vector(0, 0, 0.2), Vector(1, 1, 0.6)))
		end
		food[i] = group
	end

	return BOWL, food
end

function BUILD.burger_chef()
	local layers = {
		{profile = {{0, 0.36}, {2, 0.36}, {2.25, 0.7}, {2.2, 1.1}, {0, 1.1}}, color = CRUST, inside = CRUMB},
		{profile = {{0, 1.1}, {2.5, 1.05}, {2.65, 1.25}, {2.4, 1.38}, {0, 1.35}}, color = LEAF_LIGHT},
		{profile = {{0, 1.35}, {2.25, 1.35}, {2.38, 1.7}, {2.25, 2.05}, {0, 2.05}}, color = Color(108, 58, 34)},
		{profile = {{0, 2.05}, {2.45, 1.98}, {2.5, 2.12}, {2.3, 2.2}, {0, 2.2}}, color = Color(255, 190, 44)},
		{profile = {{0, 2.2}, {2.2, 2.2}, {2.25, 2.42}, {2.15, 2.5}, {0, 2.5}}, color = TOMATO, gloss = 0.5},
		{profile = {{0, 2.5}, {2.25, 2.5}, {2.38, 2.85}, {2.15, 3.5}, {1.5, 4.05}, {0.7, 4.3}, {0, 4.35}},
			color = CRUST, inside = CRUMB, gloss = 0.5}
	}
	local center = Vector(-0.9, 0.5, 0)
	local food = {}
	for i = 1, 5 do
		local group = Shape.Slice(layers, i, 5)
		for _, part in ipairs(group) do part.pos = center end
		for j = 1, 4 do
			local degrees = (i - 1) * 72 + j * 17
			local seed = center + polar(degrees, 0.5 + j % 3 * 0.5, 4.32 - (j % 3) ^ 2 * 0.09)
			add(group, Shape.Ball(CREAM, 0.14, seed, Vector(1.5, 1, 0.7), Angle(0, degrees * 3, 0)))
		end
		for j = 1, 3 do
			local row = (i - 1) * 3 + j
			local pos = Vector(1.6 + row % 3 * 0.55, -2.9 + row * 0.24, 0.55 + math.floor(row / 5) * 0.35)
			add(group, Shape.Stick(Color(250, 204, 92), 0.55, 2.6, pos, Angle(78 + row % 4 * 4, 40 + row * 37 % 60, 0)))
		end
		food[i] = group
	end

	return PLATE, food
end

function BUILD.spaghetti_tamato()
	local food = {}
	for i = 1, 5 do
		local group = {}
		local spread = 2.7 - i * 0.36
		for j = 1, 9 do
			local ang = Angle(j * 47 % 24 - 12, j * 71, j * 31 % 20 - 10)
			local color = j % 2 == 0 and Color(250, 214, 122) or Color(240, 194, 96)
			local pos = polar(j * 83 + i * 40, 0.6, 0.35 + i * 0.36)
			add(group, Shape.Ring(color, spread * (0.55 + j % 3 * 0.22), 0.15, pos, ang))
		end
		food[i] = group
	end
	local sauce = Color(196, 38, 28)
	add(food[4], Shape.Ball(sauce, 1.5, Vector(0, 0, 1.9), Vector(1.1, 1, 0.35), nil, 0.8))
	add(food[5], Shape.Ball(sauce, 1.35, Vector(0, 0, 2.3), Vector(1.1, 1, 0.45), nil, 0.8))
	for i = 1, 4 do
		local pos = polar(i * 90 + 20, 0.85, 2.75)
		add(food[i < 3 and 4 or 5], Shape.Ball(Color(122, 66, 40), 0.55, pos, nil, nil, 0.4))
	end
	add(food[5], Shape.Ball(LEAF, 0.6, Vector(0, 0, 3.05), Vector(1.4, 0.8, 0.25), Angle(-15, 40, 0)))
	add(food[5], Shape.Ball(LEAF_LIGHT, 0.5, Vector(0.3, -0.4, 3.1), Vector(1.3, 0.8, 0.25), Angle(-20, 160, 0)))

	return PLATE, food
end

function BUILD.curry_hauteciel()
	local dome = {}
	for i = 0, 6 do
		local turn = math.pi / 2 * i / 6
		dome[#dome + 1] = {math.cos(turn) * 1.9, 0.4 + math.sin(turn) * 1.75}
	end
	table.insert(dome, 1, {0, 0.4})
	local rice = {{profile = dome, color = Color(255, 252, 240), inside = Color(255, 252, 240)}}
	local center = Vector(-1.4, 0, 0)
	local food = {}
	for i = 1, 5 do
		local group = Shape.Slice(rice, i, 5)
		group[1].pos = center
		for j = 1, 9 do
			local degrees = (i - 1) * 72 + j * 31 % 72
			local rise = math.rad(j * 29 % 75 + 8)
			local pos = center + polar(degrees, math.cos(rise) * 1.9, 0.4 + math.sin(rise) * 1.76)
			add(group, Shape.Ball(CREAM, 0.13, pos, Vector(2, 0.9, 0.9), Angle(j * 40, degrees * 3, 0)))
		end
		food[i] = group
	end
	for i = 1, 5 do
		local size = 1.95 + i * 0.12
		local pos = Vector(1.35 - i * 0.04, 0, 0.4 + i * 0.07)
		add(food[i], Shape.Ball(Color(176, 96, 26), size, pos, Vector(1, 1.25, 0.16), nil, 0.9))
	end
	local bits = {Color(240, 128, 36), Color(244, 206, 96), TOMATO, Color(110, 62, 34), LEAF_LIGHT}
	for i = 1, 10 do
		local pos = Vector(1.3, 0, 0) + polar(i * 137, 0.5 + i % 4 * 0.45, 0.95)
		add(food[(i - 1) % 5 + 1], Shape.Ball(bits[i % #bits + 1], 0.42, pos, Vector(1.2, 1, 0.8), Angle(0, i * 50, 0), 0.4))
	end

	return PLATE, food
end

function BUILD.tarte_framby()
	local layers = {
		{profile = {{0, 0.36}, {2.5, 0.36}, {3, 1.35}, {2.75, 1.4}, {2.6, 1.1}, {0, 1.1}}, color = CRUST, inside = CRUMB},
		{profile = {{0, 1.1}, {2.6, 1.1}, {2.62, 1.25}, {0, 1.32}}, color = CREAM}
	}
	local food = {}
	for i = 1, 5 do
		local group = Shape.Slice(layers, i, 5)
		for ring, radius in ipairs({2.15, 1.25}) do
			local count = ring == 1 and 3 or 2
			for j = 1, count do
				local pos = polar((i - 1) * 72 + (j - 0.5) * 72 / count, radius, 1.5)
				add(group, Shape.Ball(BERRY, 0.44, pos, Vector(1, 1, 1.1), nil, 0.9))
				add(group, Shape.Ball(Color(248, 120, 150), 0.18, pos + Vector(0.08, 0.06, 0.36)))
			end
		end
		food[i] = group
	end
	add(food[1], Shape.Ball(CREAM, 0.7, Vector(0, 0, 1.6), Vector(1, 1, 0.8)))
	add(food[1], Shape.Ball(LEAF, 0.4, Vector(0.2, 0, 2.2), Vector(1.6, 0.8, 0.3), Angle(-25, 20, 0)))

	return PLATE, food
end

function BUILD.pizza_iles()
	local layers = {
		{profile = {{0, 0.42}, {5.2, 0.42}, {5.6, 0.7}, {5.5, 1.05}, {5.1, 1.1}, {4.8, 0.85}, {0, 0.72}}, color = CRUST,
			inside = CRUMB},
		{profile = {{0, 0.74}, {4.85, 0.86}, {4.75, 0.92}, {0, 0.82}}, color = TOMATO},
		{profile = {{0, 0.82}, {4.55, 0.9}, {4.4, 1}, {0, 0.95}}, color = Color(255, 220, 122), gloss = 0.4}
	}
	local food = {}
	for i = 1, 10 do
		local group = Shape.Slice(layers, i, 10, 0.12)
		local start = (i - 1) * 36
		add(group, Shape.Ball(Color(206, 58, 40), 0.62, polar(start + 12, 3.7, 1.02), Vector(1, 1, 0.18), nil, 0.6))
		add(group, Shape.Ball(Color(255, 214, 40), 0.55, polar(start + 25, 2.7, 1.05), Vector(1.3, 0.8, 0.35), nil, 0.5))
		add(group, Shape.Ball(Color(240, 150, 160), 0.5, polar(start + 24, 4.1, 1.02), Vector(1.2, 0.9, 0.25)))
		add(group, Shape.Ball(LEAF, 0.42, polar(start + 17, 1.8, 1.06), Vector(1.5, 0.7, 0.22), Angle(0, start * 2, 0)))
		food[i] = group
	end

	return PLATTER, food
end

function BUILD.piece_montee()
	local food = {}
	local rows = {{8, 3.6, 1.3}, {6, 2.75, 2.9}, {4, 1.75, 4.4}, {2, 0.8, 5.8}}
	for level, row in ipairs(rows) do
		for i = 1, row[1], 2 do
			local group = {}
			for j = i, i + 1 do
				local pos = polar(360 / row[1] * j + level * 24, row[2], row[3])
				add(group, Shape.Ball(Color(230, 172, 92), 1.15, pos, Vector(1, 1, 0.82)))
				add(group, Shape.Ball(CHOCOLATE, 0.95, pos + Vector(0, 0, 0.32), Vector(1, 1, 0.72), nil, 1))
				add(group, Shape.Ball(CREAM, 0.3, pos + Vector(0, 0, 1.02), Vector(1, 1, 0.8)))
			end
			food[#food + 1] = group
		end
	end
	local top = food[#food]
	add(top, Shape.Ball(Color(230, 172, 92), 1.05, Vector(0, 0, 7), Vector(1, 1, 0.85)))
	add(top, Shape.Ball(CREAM, 0.8, Vector(0, 0, 7.7), Vector(1, 1, 0.7)))
	add(top, Shape.Ball(BERRY, 0.5, Vector(0, 0, 8.4), nil, nil, 1))

	return PLATTER, food
end

Aeris.Restaurant.BuildDish = BUILD

