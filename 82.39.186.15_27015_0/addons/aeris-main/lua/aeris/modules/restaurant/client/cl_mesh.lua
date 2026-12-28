-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/client/cl_mesh.lua
Aeris.Restaurant.Mesh = Aeris.Restaurant.Mesh or {}

local Shape = Aeris.Restaurant.Mesh

local SIDES = 20
local SMOOTH = 0.6
local LIGHT = Vector(0.45, 0.35, 0.82):GetNormalized()
local HALF = (LIGHT + Vector(0, 0, 1)):GetNormalized()
local AMBIENT, DIFFUSE, SKY = 0.5, 0.36, 0.2
local SHINE_POWER, SHINE = 24, 110
local ORIGIN = Vector(0, 0, 0)
local ONE = Vector(1, 1, 1)
local FLAT = Angle(0, 0, 0)

local function shade(color, normal, gloss)
	local light = AMBIENT + DIFFUSE * math.max(normal:Dot(LIGHT), 0) + SKY * normal.z
	local shine = SHINE * (gloss or 0) * math.max(normal:Dot(HALF), 0) ^ SHINE_POWER

	return Color(
		math.min(color.r * light + shine, 255),
		math.min(color.g * light + shine, 255),
		math.min(color.b * light + shine, 255)
	)
end

local function getSegmentNormal(from, to)
	return Vector(to[2] - from[2], 0, from[1] - to[1]):GetNormalized()
end

local function smooth(normal, neighbour)
	if not neighbour or normal:Dot(neighbour) < SMOOTH then return normal end

	return (normal + neighbour):GetNormalized()
end

local function addVertex(vertices, part, x, z, turn, normal, color)
	local cos, sin = math.cos(turn), math.sin(turn)
	local scale, ang = part.scale or ONE, part.ang or FLAT
	local pos = Vector(x * cos * scale.x, x * sin * scale.y, z * scale.z)
	local facing = Vector(
		(normal.x * cos - normal.y * sin) / scale.x,
		(normal.x * sin + normal.y * cos) / scale.y,
		normal.z / scale.z
	)
	pos:Rotate(ang)
	facing:Rotate(ang)
	facing:Normalize()
	vertices[#vertices + 1] = {
		pos = pos + (part.pos or ORIGIN),
		normal = facing,
		color = shade(color or part.color, facing, part.gloss)
	}
end

local function addBand(vertices, part, from, to, normals, turnFrom, turnTo)
	local corners = {
		{from, normals[1], turnFrom}, {to, normals[2], turnFrom}, {to, normals[2], turnTo},
		{from, normals[1], turnFrom}, {to, normals[2], turnTo}, {from, normals[1], turnTo}
	}
	for _, corner in ipairs(corners) do
		local point = corner[1]
		addVertex(vertices, part, point[1], point[2], corner[3], corner[2], point[3])
	end
end

local function addCap(vertices, part, turn, facing)
	local normal = Vector(0, facing, 0)
	for i = 2, #part.profile - 1 do
		for _, point in ipairs({part.profile[1], part.profile[i], part.profile[i + 1]}) do
			addVertex(vertices, part, point[1], point[2], turn, normal, part.inside or point[3])
		end
	end
end

local function addPart(vertices, part)
	local profile, sides = part.profile, part.sides or SIDES
	local from, to = math.rad(part.from or 0), math.rad(part.to or 360)
	local normals = {}
	for i = 1, #profile - 1 do normals[i] = getSegmentNormal(profile[i], profile[i + 1]) end

	for i, normal in ipairs(normals) do
		local pair = {smooth(normal, normals[i - 1]), smooth(normal, normals[i + 1])}
		for side = 1, sides do
			local turnFrom, turnTo = Lerp((side - 1) / sides, from, to), Lerp(side / sides, from, to)
			addBand(vertices, part, profile[i], profile[i + 1], pair, turnFrom, turnTo)
		end
	end
	if not part.to then return end

	addCap(vertices, part, from, -1)
	addCap(vertices, part, to, 1)
end

function Shape.Build(parts)
	local vertices = {}
	for _, part in ipairs(parts) do addPart(vertices, part) end

	local mesh = Mesh()
	mesh:BuildFromTriangles(vertices)

	return mesh
end

function Shape.Ball(color, radius, pos, scale, ang, gloss)
	local profile, steps = {}, 7
	for i = 0, steps do
		local turn = math.pi * i / steps - math.pi / 2
		profile[#profile + 1] = {math.cos(turn) * radius, math.sin(turn) * radius}
	end

	return {profile = profile, sides = 10, color = color, pos = pos, scale = scale, ang = ang, gloss = gloss}
end

function Shape.Ring(color, radius, thickness, pos, ang, gloss)
	local profile, steps = {}, 8
	for i = 0, steps do
		local turn = math.pi * 2 * i / steps
		profile[#profile + 1] = {radius + math.cos(turn) * thickness, math.sin(turn) * thickness}
	end

	return {profile = profile, color = color, pos = pos, ang = ang, gloss = gloss}
end

function Shape.Stick(color, width, length, pos, ang)
	local half = width / 2
	local profile = {{0, 0}, {half, 0}, {half, length}, {0, length}}

	return {profile = profile, sides = 4, color = color, pos = pos, ang = ang}
end

function Shape.Slice(layers, index, count, gap)
	local size = 360 / count
	local middle = math.rad((index - 0.5) * size)
	local parts = {}
	for i, layer in ipairs(layers) do
		parts[i] = {
			profile = layer.profile,
			color = layer.color,
			inside = layer.inside,
			gloss = layer.gloss,
			sides = math.ceil(SIDES * 1.2 / count),
			from = (index - 1) * size,
			to = index * size,
			pos = Vector(math.cos(middle), math.sin(middle), 0) * (gap or 0)
		}
	end

	return parts
end

