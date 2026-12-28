-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_field.lua
local Waves = Aeris.Waves

local CELL = 64
local MARGIN = 4
local LAND_LIFT = 2500
local LOW_LIFT = 60
local UNDER_STRUCTURE = 160
local STRUCTURE_HEIGHT = 200
local MAX_DEPTH = 520
local DECK_HEIGHT = 200
local PROP_TEXTURE = "**studio**"
local WATER_PROBE = 2
local PILLAR_SHIFT = 24
local LAND_DEPTH = -200
local TRACE_BUDGET = 0.003
local STEP, DIAGONAL = 1, math.sqrt(2)
local FAR = 1e6
local EDGE_FADE = 1800
local CALM_NEAR, CALM_FAR, CALM_MIN = 60, 1700, 0.1

local abs, clamp, floor = math.abs, math.Clamp, math.floor
local min, max, sqrt = math.min, math.max, math.sqrt

local function findSurfaces(level)
	local materials, minX, minY, maxX, maxY = {}, FAR, FAR, -FAR, -FAR
	for _, surface in ipairs(game.GetWorld():GetBrushSurfaces()) do
		if surface:IsWater() == false then continue end

		local vertices = surface:GetVertices()
		if abs(vertices[1].z - level) > 1 then continue end

		materials[surface:GetMaterial():GetName()] = true
		for _, vertex in ipairs(vertices) do
			minX, minY = min(minX, vertex.x), min(minY, vertex.y)
			maxX, maxY = max(maxX, vertex.x), max(maxY, vertex.y)
		end
	end

	return materials, minX, minY, maxX, maxY
end

local function measureUnderDeck(x, y, level, data, trace)
	data.start:SetUnpacked(x, y, level - WATER_PROBE)
	if bit.band(util.PointContents(data.start), CONTENTS_WATER) == 0 then return end

	data.start.z = level
	data.endpos:SetUnpacked(x, y, level + DECK_HEIGHT)
	util.TraceLine(data)
	if trace.StartSolid or trace.Hit == false then return end

	local isBrush = trace.HitTexture ~= PROP_TEXTURE
	data.start.z = trace.HitPos.z - 1
	data.endpos.z = level - MAX_DEPTH
	util.TraceLine(data)
	if trace.Hit and trace.HitPos.z < level then return level - trace.HitPos.z, isBrush end
end

local function measureDepth(x, y, level, data, trace, isStructure)
	if isStructure then
		data.start:SetUnpacked(x, y, level - UNDER_STRUCTURE)
		data.endpos:SetUnpacked(x, y, level - MAX_DEPTH)
		data.mask = MASK_SOLID
		util.TraceLine(data)
		if trace.StartSolid == false then return level - trace.HitPos.z end
	end

	data.start:SetUnpacked(x, y, level + LAND_LIFT)
	data.endpos:SetUnpacked(x, y, level - MAX_DEPTH)
	data.mask = MASK_SOLID_BRUSHONLY
	util.TraceLine(data)
	if trace.StartSolid then return LAND_DEPTH end

	local depth = level - trace.HitPos.z
	if depth <= 0 then
		if trace.DispFlags ~= 0 then return max(depth, LAND_DEPTH) end

		local under, isDeck = measureUnderDeck(x, y, level, data, trace)
		if not under then under, isDeck = measureUnderDeck(x + PILLAR_SHIFT, y, level, data, trace) end

		return under or max(depth, LAND_DEPTH), isDeck
	end

	data.start.z = level + LOW_LIFT
	data.mask = MASK_PLAYERSOLID
	util.TraceLine(data)
	if trace.StartSolid then
		data.mask = MASK_SOLID
		util.TraceLine(data)
	end
	if trace.StartSolid then return -LOW_LIFT end

	return level - trace.HitPos.z
end

local function sweep(distance, width, height)
	local function relax(index, other, cost)
		if distance[other] + cost < distance[index] then distance[index] = distance[other] + cost end
	end

	for y = 1, height - 2 do
		for x = 1, width - 2 do
			local index = y * width + x
			relax(index, index - 1, STEP)
			relax(index, index - width, STEP)
			relax(index, index - width - 1, DIAGONAL)
			relax(index, index - width + 1, DIAGONAL)
		end
		if y % 40 == 0 then coroutine.yield() end
	end
	for y = height - 2, 1, -1 do
		for x = width - 2, 1, -1 do
			local index = y * width + x
			relax(index, index + 1, STEP)
			relax(index, index + width, STEP)
			relax(index, index + width + 1, DIAGONAL)
			relax(index, index + width - 1, DIAGONAL)
		end
		if y % 40 == 0 then coroutine.yield() end
	end
end

local function signedDistance(field)
	local width, height, depth = field.width, field.height, field.depth
	local toLand, toSea = {}, {}
	for index = 0, width * height - 1 do
		local isLand = depth[index] <= 0
		toLand[index] = isLand and 0 or FAR
		toSea[index] = isLand and FAR or 0
	end
	sweep(toLand, width, height)
	sweep(toSea, width, height)

	local distance = {}
	for index = 0, width * height - 1 do
		distance[index] = clamp((min(toLand[index], 400) - min(toSea[index], 40)) * CELL, -1000, 9000)
	end

	return distance
end

local function smooth(values, width, height, passes)
	for _ = 1, passes do
		local out = {}
		for index = 0, width * height - 1 do out[index] = values[index] end
		for y = 1, height - 2 do
			for x = 1, width - 2 do
				local i = y * width + x
				out[i] = (values[i] * 4 + (values[i - 1] + values[i + 1] + values[i - width] + values[i + width]) * 2
					+ values[i - width - 1] + values[i - width + 1] + values[i + width - 1] + values[i + width + 1]) / 16
			end
			if y % 60 == 0 then coroutine.yield() end
		end
		values = out
	end

	return values
end

local function forCellsAround(field, pos, reach, callback)
	local centerX, centerY = floor((pos.x - field.x) / CELL + 0.5), floor((pos.y - field.y) / CELL + 0.5)
	local cells = math.ceil(reach / CELL)
	for y = max(centerY - cells, 0), min(centerY + cells, field.height - 1) do
		for x = max(centerX - cells, 0), min(centerX + cells, field.width - 1) do
			callback(y * field.width + x, sqrt((x - centerX) ^ 2 + (y - centerY) ^ 2) * CELL)
		end
	end
end

local function calmAround(field, prop)
	forCellsAround(field, prop.pos, prop.model + Waves.Config.CalmReach, function(index, distance)
		local fraction = clamp((distance - prop.model) / Waves.Config.CalmReach, 0, 1)
		local calm = Lerp(fraction * fraction * (3 - 2 * fraction), Waves.Config.CalmMinimum, 1)
		field.calm[index] = min(field.calm[index], calm)
	end)
end

local function addFloater(field, prop)
	local radius = prop.model.HullRadius
	field.floaters[#field.floaters + 1] = {config = prop.model, pos = prop.pos, ang = prop.ang}
	if not radius then return end

	forCellsAround(field, prop.pos, radius, function(index, distance)
		if distance <= radius then field.hulls[index] = true end
	end)
end

local function findStructures(field)
	field.calm, field.hulls, field.floaters = {}, {}, {}
	for index = 0, field.width * field.height - 1 do field.calm[index] = 1 end

	local path = "maps/" .. game.GetMap() .. ".bsp"
	local models = table.Merge(table.Copy(Waves.Config.CalmModels), Waves.Config.Floaters)
	for _, prop in ipairs(Aeris.Seats.ReadStaticProps(path, models) or {}) do
		if istable(prop.model) then
			addFloater(field, prop)
		elseif abs(prop.pos.z - field.level) < STRUCTURE_HEIGHT then
			calmAround(field, prop)
		end
		coroutine.yield()
	end
end

local function buildField(level)
	local materials, minX, minY, maxX, maxY = findSurfaces(level)
	if next(materials) == nil then return end

	Waves.Materials = materials
	local field = {
		level = level, cell = CELL,
		x = minX, y = minY, maxX = maxX, maxY = maxY,
		width = floor((maxX - minX) / CELL) + 1, height = floor((maxY - minY) / CELL) + 1,
		depth = {},
	}
	findStructures(field)
	local decks = {}
	local trace = {}
	local data = {start = Vector(), endpos = Vector(), output = trace, filter = function(ent) return ent:IsWorld() end}
	local limit = SysTime() + TRACE_BUDGET
	local function pause()
		if SysTime() <= limit then return end

		coroutine.yield()
		limit = SysTime() + TRACE_BUDGET
	end
	for y = 0, field.height - 1 do
		for x = 0, field.width - 1 do
			local index = y * field.width + x
			local isStructure = field.hulls[index] or field.calm[index] <= Waves.Config.CalmMinimum
			local worldX, worldY = minX + x * CELL, minY + y * CELL
			local depth, isDeck = measureDepth(worldX, worldY, level, data, trace, isStructure)
			field.depth[index] = depth
			if isDeck then decks[#decks + 1] = {model = CELL, pos = Vector(worldX, worldY, level)} end
			pause()
		end
	end

	for _, deck in ipairs(decks) do
		calmAround(field, deck)
		pause()
	end

	field.distance = smooth(signedDistance(field), field.width, field.height, MARGIN)

	return field
end

local function sampler(field, values)
	local width, height, originX, originY = field.width, field.height, field.x, field.y

	return function(x, y)
		local gx, gy = clamp((x - originX) / CELL, 0, width - 1.001), clamp((y - originY) / CELL, 0, height - 1.001)
		local ix, iy = floor(gx), floor(gy)
		local fx, fy = gx - ix, gy - iy
		local i = iy * width + ix
		local low = values[i] + (values[i + 1] - values[i]) * fx
		local high = values[i + width] + (values[i + width + 1] - values[i + width]) * fx

		return low + (high - low) * fy
	end
end

function Waves.GetOpenness(field, x, y, distance)
	local fraction = clamp((distance - CALM_NEAR) / (CALM_FAR - CALM_NEAR), 0, 1)
	local border = clamp(min(x - field.x, y - field.y, field.maxX - x, field.maxY - y) / EDGE_FADE, 0, 1)

	local open = CALM_MIN + (1 - CALM_MIN) * fraction * fraction * (3 - 2 * fraction)

	return open * border * border * (3 - 2 * border) * field.CalmAt(x, y)
end

local function start()
	local level = Waves.Config.SeaLevels[game.GetMap()]
	if not level or Waves.Field then return end

	local started, busy = SysTime(), 0
	local worker = coroutine.create(function()
		local field = buildField(level)
		if not field then return end

		field.DepthAt, field.DistanceAt = sampler(field, field.depth), sampler(field, field.distance)
		field.CalmAt = sampler(field, field.calm)
		function field.DirectionAt(x, y)
			local dx = field.DistanceAt(x + CELL, y) - field.DistanceAt(x - CELL, y)
			local dy = field.DistanceAt(x, y + CELL) - field.DistanceAt(x, y - CELL)
			local length = max(sqrt(dx * dx + dy * dy), CELL * 0.5)

			return dx / length, dy / length
		end
		Waves.Field = field
		Waves.BakeTime, Waves.BakeWork = SysTime() - started, busy
	end)
	hook.Add("Think", "aeris/waves/bake-field", function()
		local before = SysTime()
		local isFine, message = coroutine.resume(worker)
		busy = busy + SysTime() - before
		if isFine == false then ErrorNoHalt("[Aeris:Waves] " .. message .. "\n") end
		if coroutine.status(worker) == "dead" then hook.Remove("Think", "aeris/waves/bake-field") end
	end)
end

hook.Add("InitPostEntity", "aeris/waves/start-bake", start)
if IsValid(LocalPlayer()) then start() end

