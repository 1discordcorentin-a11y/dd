-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_butterfly.lua
local Biomes = Aeris.Biomes

local SPECIES = {
	{
		scale = 1.05,
		fore = {front = 0.77, back = -0.05, inner = 0.03, outer = 1.00},
		hind = {front = -0.01, back = -0.77, inner = 0.03, outer = 0.80},
	},
	{
		scale = 0.95,
		fore = {front = 0.73, back = -0.05, inner = 0.03, outer = 1.00},
		hind = {front = -0.01, back = -0.73, inner = 0.03, outer = 0.79},
	},
	{
		scale = 1.15,
		fore = {front = 0.86, back = 0.04, inner = 0.03, outer = 1.00},
		hind = {front = 0.08, back = -0.86, inner = 0.03, outer = 0.73},
	},
	{
		scale = 0.75,
		fore = {front = 0.70, back = -0.05, inner = 0.03, outer = 1.00},
		hind = {front = -0.01, back = -0.71, inner = 0.03, outer = 0.85},
	},
}
local SHEET, CELL_WIDTH, CELL_HEIGHT, CELL_MARGIN = 512, 256, 128, 6
local QUADS_PER_BUTTERFLY = 8
local DETAIL_DISTANCE = 260
local FOLD = 0.45
local FLAT_TONE, FACING_TONE = 0.85, 0.15
local GLIDE_ANGLE, FLAP_MIDDLE, FLAP_REACH = 0.3, 0.5, 0.85
local HIND_REACH, HIND_DELAY = 0.75, 0.55
local TIP_LAG = 0.4
local REST_ANGLE, REST_REACH, REST_RATE = 1, 0.5, 1.7

local BODY_SIDES = 8
local BODY_RINGS = {
	{x = -0.62, z = -0.07, radius = 0.004, tone = 0.55},
	{x = -0.54, z = -0.055, radius = 0.036, tone = 0.6},
	{x = -0.36, z = -0.03, radius = 0.052, tone = 0.72},
	{x = -0.18, z = -0.01, radius = 0.05, tone = 0.68},
	{x = -0.08, z = 0, radius = 0.036, tone = 0.6},
	{x = 0.02, z = 0.005, radius = 0.072, tone = 1},
	{x = 0.14, z = 0.01, radius = 0.078, tone = 1},
	{x = 0.24, z = 0.01, radius = 0.045, tone = 0.8},
	{x = 0.29, z = 0.015, radius = 0.062, tone = 0.95},
	{x = 0.36, z = 0.015, radius = 0.056, tone = 0.95},
	{x = 0.4, z = 0.01, radius = 0.006, tone = 0.8},
}
local BODY_COLOR = Color(84, 68, 70)
local FEELER_COLOR = Color(48, 34, 34)
local EYE_COLOR = Color(22, 18, 26)
local FEELER = {
	{Vector(0.36, 0.025, 0.05), 0.009},
	{Vector(0.52, 0.085, 0.15), 0.008},
	{Vector(0.68, 0.17, 0.21), 0.008},
	{Vector(0.74, 0.21, 0.215), 0.02},
	{Vector(0.79, 0.245, 0.21), 0.004},
}
local EYE = {
	{Vector(0.33, 0.02, 0.022), 0.02},
	{Vector(0.335, 0.045, 0.024), 0.036},
	{Vector(0.34, 0.068, 0.026), 0.018},
	{Vector(0.34, 0.072, 0.026), 0.001},
}

local BODY = CreateMaterial("aeris_biomes_papillon_corps", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1,
})
local WINGS = CreateMaterial("aeris_biomes_papillon_ailes", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$alphatest"] = 1,
	["$alphatestreference"] = 0.4,
	["$allowalphatocoverage"] = 1,
	["$nocull"] = 1,
})

local sin, cos, abs = math.sin, math.cos, math.abs
local position, color, texCoord, advance = mesh.Position, mesh.Color, mesh.TexCoord, mesh.AdvanceVertex

local body
local bodyMatrix, bodyAngle, bodyScale, bodyTint = Matrix(), Angle(), Vector(), Vector()
local visible = {}
local corner = Vector()
local px, py, pz, fx, fy, fz, rx, ry, rz, ux, uy, uz = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

local function addTube(vertices, rings, sides, tint)
	local function vertex(ring, side)
		local turn = side / sides * math.pi * 2
		local normal = ring.across * cos(turn) + ring.up * sin(turn)
		local tone = (ring.tone or 1) * (0.72 + 0.28 * normal.z) * 255

		return {
			pos = ring.pos + normal * ring.radius,
			color = Color(tint.r / 255 * tone, tint.g / 255 * tone, tint.b / 255 * tone),
			u = 0,
			v = 0,
		}
	end

	for index = 1, #rings - 1 do
		local back, front = rings[index], rings[index + 1]
		for side = 1, sides do
			local a, b = vertex(back, side), vertex(front, side)
			local c, d = vertex(front, side + 1), vertex(back, side + 1)
			for _, point in ipairs({a, b, c, a, c, d}) do
				vertices[#vertices + 1] = point
			end
		end
	end
end

local function addCurve(vertices, points, side, sides, tint)
	local rings = {}
	for index, point in ipairs(points) do
		local from, to = points[math.max(index - 1, 1)][1], points[math.min(index + 1, #points)][1]
		local direction = Vector(to.x - from.x, (to.y - from.y) * side, to.z - from.z):GetNormalized()
		local across = direction:Cross(vector_up):GetNormalized()
		rings[index] = {
			pos = Vector(point[1].x, point[1].y * side, point[1].z),
			radius = point[2],
			across = across,
			up = across:Cross(direction),
		}
	end
	addTube(vertices, rings, sides, tint)
end

local function buildBody()
	local vertices, rings = {}, {}
	for index, ring in ipairs(BODY_RINGS) do
		rings[index] = {
			pos = Vector(ring.x, 0, ring.z),
			radius = ring.radius,
			tone = ring.tone,
			across = Vector(0, 1, 0),
			up = vector_up,
		}
	end
	addTube(vertices, rings, BODY_SIDES, BODY_COLOR)
	for side = -1, 1, 2 do
		addCurve(vertices, FEELER, side, 3, FEELER_COLOR)
		addCurve(vertices, EYE, side, 6, EYE_COLOR)
	end

	local built = Mesh()
	built:BuildFromTriangles(vertices)

	return built
end

local function prepare()
	body = buildBody()
	local sheet = Material("aeris/biomes/papillons.png", "noclamp smooth mips")
	WINGS:SetTexture("$basetexture", sheet:GetTexture("$basetexture"))
end

local function setFrame(insect)
	local yaw, pitch, roll = insect.yaw, insect.pitch, insect.roll
	local cy, sy, cp, sp, cr, sr = cos(yaw), sin(yaw), cos(pitch), sin(pitch), cos(roll), sin(roll)
	fx, fy, fz = cy * cp, sy * cp, sp
	rx, ry, rz = sy * cr - cy * sp * sr, -cy * cr - sy * sp * sr, cp * sr
	ux, uy, uz = -cy * sp * cr - sy * sr, -sy * sp * cr + cy * sr, cp * cr
	px, py, pz = insect.pos.x, insect.pos.y, insect.pos.z + insect.bob
end

local function addPoint(along, lateral, height, tone, u, v)
	corner:SetUnpacked(
		px + fx * along + rx * lateral + ux * height,
		py + fy * along + ry * lateral + uy * height,
		pz + fz * along + rz * lateral + uz * height
	)
	position(corner)
	texCoord(0, u, v)
	color(tone, tone, tone, 255)
	advance()
end

local function addWing(shape, column, row, side, size, angle, tip, light, isDetailed)
	local front, back = shape.front * size, shape.back * size
	local inner, fold = shape.inner * size, shape.outer * FOLD * size
	local rest = shape.outer * size - fold
	local ca, sa, ct, st = cos(angle), sin(angle), cos(tip), sin(tip)
	local lateral, height = side * fold * ca, fold * sa
	local endLateral, endHeight = lateral + side * rest * ct, height + rest * st
	local near = light * (FLAT_TONE + FACING_TONE * abs(uz * ca - rz * side * sa))
	local far = light * (FLAT_TONE + FACING_TONE * abs(uz * ct - rz * side * st))
	local top = (row * CELL_HEIGHT + CELL_MARGIN) / SHEET
	local bottom = ((row + 1) * CELL_HEIGHT - CELL_MARGIN) / SHEET
	local left = (column * CELL_WIDTH + CELL_MARGIN) / SHEET
	local right = ((column + 1) * CELL_WIDTH - CELL_MARGIN) / SHEET
	local middle = Lerp((fold - inner) / (rest + fold - inner), left, right)

	addPoint(back, side * inner * ca, inner * sa, near, left, bottom)
	addPoint(front, side * inner * ca, inner * sa, near, left, top)
	if isDetailed then
		addPoint(front, lateral, height, near, middle, top)
		addPoint(back, lateral, height, near, middle, bottom)
		addPoint(back, lateral, height, far, middle, bottom)
		addPoint(front, lateral, height, far, middle, top)
	end
	addPoint(front, endLateral, endHeight, far, right, top)
	addPoint(back, endLateral, endHeight, far, right, bottom)
end

local function addWings(insect, now, light)
	setFrame(insect)

	local flap, calm, beat = insect.flap, insect.calm, insect.beat
	local still = REST_ANGLE + REST_REACH * sin(now * REST_RATE + insect.phase)
	local fore = Lerp(calm, Lerp(flap, GLIDE_ANGLE, FLAP_MIDDLE + FLAP_REACH * sin(beat)), still)
	local hind = Lerp(calm, Lerp(flap, GLIDE_ANGLE, FLAP_MIDDLE + HIND_REACH * sin(beat - HIND_DELAY)), still)
	local lag = TIP_LAG * flap * (1 - calm) * cos(beat)
	local shape, row = SPECIES[insect.species], insect.species - 1
	local size = insect.size * insect.grown * shape.scale
	light = light * insect.light * 255
	local isDetailed = insect.isDetailed
	for side = -1, 1, 2 do
		addWing(shape.hind, 1, row, side, size, hind, hind - lag, light, isDetailed)
		addWing(shape.fore, 0, row, side, size, fore, fore - lag, light, isDetailed)
	end
end

local function drawBody(insect)
	local size = insect.size * insect.grown * SPECIES[insect.species].scale
	bodyAngle:SetUnpacked(-math.deg(insect.pitch), math.deg(insect.yaw), -math.deg(insect.roll))
	bodyScale:SetUnpacked(size, size, size)
	corner:SetUnpacked(insect.pos.x, insect.pos.y, insect.pos.z + insect.bob)
	bodyMatrix:Identity()
	bodyMatrix:SetTranslation(corner)
	bodyMatrix:SetAngles(bodyAngle)
	bodyMatrix:SetScale(bodyScale)
	cam.PushModelMatrix(bodyMatrix)
		body:Draw()
	cam.PopModelMatrix()
end

local function findVisible(insects, eye, reach)
	local forward, count = EyeVector(), 0
	for _, insect in ipairs(insects) do
		local dx, dy, dz = insect.pos.x - eye.x, insect.pos.y - eye.y, insect.pos.z - eye.z
		local isAhead = dx * forward.x + dy * forward.y + dz * forward.z > 0
		local distance = dx * dx + dy * dy + dz * dz
		insect.isDetailed = distance < DETAIL_DISTANCE * DETAIL_DISTANCE
		if insect.isPlaced and insect.grown > 0 and isAhead and distance < reach * reach then
			count = count + 1
			visible[count] = insect
		end
	end

	return count
end

function Biomes.DrawButterflies(insects, eye, reach, light)
	local count = findVisible(insects, eye, reach)
	if count == 0 then return end
	if not body then prepare() end

	local now = CurTime()
	render.SetMaterial(WINGS)
	mesh.Begin(MATERIAL_QUADS, count * QUADS_PER_BUTTERFLY)
	for index = 1, count do addWings(visible[index], now, light) end
	mesh.End()

	bodyTint:SetUnpacked(light, light, light)
	BODY:SetVector("$color2", bodyTint)
	render.SetMaterial(BODY)
	for index = 1, count do
		if visible[index].isDetailed then drawBody(visible[index]) end
	end
end

