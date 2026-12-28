-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_ville.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = Aeris.Weather.Config.City
local GLASS_MATERIAL = Material("aeris/weather/ville_lumieres")

local MIN_AREA = 1e-9
local WHOLE_SHARE, HALF_SHARE = 0.985, 0.55
local FRAME_CORE = 0.62
local FRAME_LIFT = 2
local PANE_PULL = 0.998
local POOL_PULL = 0.997
local WALL_SLOPE = 0.5
local WALL_RAYS, WALL_START, WALL_FACING = 8, 12, 0.8
local UPLIGHT_GAP, UPLIGHT_FOOT = 24, 40
local STREET_DEPTH = 120
local KEY_STEP = 12
local FLOOR_STEP, BAY_STEP = 125, 210
local BLOCK_TRIANGLES, SOLID_VERTICES = 1300, 2400
local HOURS = 24
local NOON = 12
local VIEW_MARGIN = 0.1
local CORNERS = {1, 2, 3, 1, 3, 4}
local CORNER_SIZE = 5
local AXES = {"center", "normal", "acrossU", "acrossV"}

local POOL_MATERIAL = CreateMaterial("AerisWeatherCityPool", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1
})

local floor, min, max, abs, sin = math.floor, math.min, math.max, math.abs, math.sin
local shapes, cells
local sectors, sectorList, changing, waiting = {}, {}, {}, {}
local worker, planter
local nextRefresh, refreshed = 0, 0
local palette = {}

for _, entry in ipairs(CONFIG.Tints) do
	for _ = 1, entry[2] do palette[#palette + 1] = entry[1] end
end

local function hash(x, y, z)
	return sin(x * 12.9898 + y * 78.233 + z * 37.719) * 43758.5453 % 1
end

local function readShapes()
	local glass = Aeris.Weather.Config.CityGlass
	shapes, cells = {}, glass.Cells
	for _, shape in ipairs(glass.Shapes) do
		for _, path in ipairs(shape.materials) do shapes[path] = shape.zones end
	end
end

local function clip(points, ax, ay, bx, by, side)
	local kept = {}
	local count = #points
	for index = 1, count do
		local from, to = points[index], points[index % count + 1]
		local fromSide = ((bx - ax) * (from[2] - ay) - (by - ay) * (from[1] - ax)) * side
		local toSide = ((bx - ax) * (to[2] - ay) - (by - ay) * (to[1] - ax)) * side
		if fromSide >= 0 then kept[#kept + 1] = from end
		if fromSide * toSide < 0 then
			local part = fromSide / (fromSide - toSide)
			kept[#kept + 1] = {Lerp(part, from[1], to[1]), Lerp(part, from[2], to[2])}
		end
	end

	return kept
end

local function getArea(points)
	local area = 0
	for index = 1, #points do
		local a, b = points[index], points[index % #points + 1]
		area = area + a[1] * b[2] - b[1] * a[2]
	end

	return abs(area) / 2
end

local function getFrame(a, b, c)
	local bu, bv, cu, cv = b.u - a.u, b.v - a.v, c.u - a.u, c.v - a.v
	local area = bu * cv - cu * bv
	if abs(area) < MIN_AREA then return end

	local ab, ac = b.pos - a.pos, c.pos - a.pos
	local normal = ac:Cross(ab)
	normal:Normalize()

	return {
		a = a, b = b, c = c,
		side = area > 0 and 1 or -1,
		alongU = (ab * cv - ac * bv) / area,
		alongV = (ac * bu - ab * cu) / area,
		normal = normal
	}
end

local function toPoint(frame, u, v)
	return frame.a.pos + frame.alongU * (u - frame.a.u) + frame.alongV * (v - frame.a.v)
end

local function getKey(pos)
	return floor(pos.x / KEY_STEP + 0.5) .. ":" .. floor(pos.y / KEY_STEP + 0.5) .. ":" .. floor(pos.z / KEY_STEP + 0.5)
end

local function addPiece(found, frame, zone, u, v)
	local a, b, c = frame.a, frame.b, frame.c
	local left, top, right, bottom = u + zone[1], v + zone[2], u + zone[3], v + zone[4]
	local points = {{left, top}, {right, top}, {right, bottom}, {left, bottom}}
	points = clip(points, a.u, a.v, b.u, b.v, frame.side)
	points = clip(points, b.u, b.v, c.u, c.v, frame.side)
	points = clip(points, c.u, c.v, a.u, a.v, frame.side)
	if #points < 3 then return end

	local center = toPoint(frame, (left + right) / 2, (top + bottom) / 2)
	local key = getKey(center)
	local window = found[key]
	if not window then
		window = {
			zone = zone,
			center = center,
			normal = frame.normal,
			acrossU = frame.alongU * (right - left),
			acrossV = frame.alongV * (bottom - top),
			filled = 0,
			points = {}
		}
		found[key] = window
	end

	window.filled = window.filled + getArea(points) / ((right - left) * (bottom - top))
	for index = 3, #points do
		for _, point in ipairs({points[1], points[index - 1], points[index]}) do
			local pos = toPoint(frame, point[1], point[2])
			local list = window.points
			list[#list + 1] = {pos, (point[1] - left) / (right - left), (point[2] - top) / (bottom - top)}
		end
	end
end

local function addTiles(found, frame, zone)
	local a, b, c = frame.a, frame.b, frame.c
	local minU, maxU = min(a.u, b.u, c.u), max(a.u, b.u, c.u)
	local minV, maxV = min(a.v, b.v, c.v), max(a.v, b.v, c.v)
	for u = floor(minU - zone[3]) + 1, math.ceil(maxU - zone[1]) - 1 do
		for v = floor(minV - zone[4]) + 1, math.ceil(maxV - zone[2]) - 1 do
			addPiece(found, frame, zone, u, v)
		end
	end
end

local function readTiled(windows, triangles, zone)
	local found = {}
	for index = 1, #triangles, 3 do
		local frame = getFrame(triangles[index], triangles[index + 1], triangles[index + 2])
		if frame then addTiles(found, frame, zone) end
	end
	for _, window in pairs(found) do
		if window.filled > WHOLE_SHARE then
			local halfU, halfV, center = window.acrossU / 2, window.acrossV / 2, window.center
			window.points = {
				{center - halfU - halfV, 0, 0}, {center + halfU - halfV, 1, 0}, {center + halfU + halfV, 1, 1},
				{center - halfU - halfV, 0, 0}, {center + halfU + halfV, 1, 1}, {center - halfU + halfV, 0, 1}
			}
		end
		windows[#windows + 1] = window
	end
end

local function readSolidPart(windows, triangles, zone, first, last)
	local mins, maxs = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	local points, normal = {}, Vector()
	for index = first, last do
		local pos = triangles[index].pos
		points[#points + 1] = {pos, 0.5, 0.5}
		mins:SetUnpacked(min(mins.x, pos.x), min(mins.y, pos.y), min(mins.z, pos.z))
		maxs:SetUnpacked(max(maxs.x, pos.x), max(maxs.y, pos.y), max(maxs.z, pos.z))
		if index % 3 == 0 then
			normal:Add((pos - triangles[index - 2].pos):Cross(triangles[index - 1].pos - triangles[index - 2].pos))
		end
	end
	normal.z = 0
	normal:Normalize()
	local size, right = maxs - mins, Vector(-normal.y, normal.x, 0)
	windows[#windows + 1] = {
		zone = zone,
		center = (mins + maxs) / 2,
		normal = normal,
		acrossU = right * (abs(size.x * right.x) + abs(size.y * right.y)),
		acrossV = Vector(0, 0, -size.z),
		points = points,
		filled = 1
	}
end

local function addCross(points, center, size, tall)
	for _, side in ipairs({Vector(size, 0, 0), Vector(0, size, 0)}) do
		local up = vector_up * (tall or size)
		points[#points + 1] = {center - side + up, 0, 0}
		points[#points + 1] = {center + side + up, 1, 0}
		points[#points + 1] = {center + side - up, 1, 1}
		points[#points + 1] = {center - side + up, 0, 0}
		points[#points + 1] = {center + side - up, 1, 1}
		points[#points + 1] = {center - side - up, 0, 1}
	end
end

local function makeGlow(points)
	local bulbs = CONFIG.Bulbs

	return {
		zone = {
			kind = "always",
			gain = bulbs.Strength,
			color = bulbs.Color,
			cells = {Aeris.Weather.Config.CityGlass.Halo}
		},
		center = points[1][1],
		normal = vector_up,
		acrossU = vector_origin,
		acrossV = vector_origin,
		filled = 0,
		points = points
	}
end

local function readBulbs(path, materials)
	local wanted, points, known = {}, {}, {}
	for _, material in ipairs(materials) do wanted[material] = true end
	for _, part in ipairs(util.GetModelMeshes(path) or {}) do
		for index = 1, wanted[string.lower(part.material)] and #part.triangles or 0, 3 do
			local top = part.triangles[index].pos
			for step = 1, 2 do
				local pos = part.triangles[index + step].pos
				if pos.z > top.z then top = pos end
			end
			local key = getKey(top)
			if not known[key] then addCross(points, top, CONFIG.Bulbs.Size) end
			known[key] = true
		end
	end

	return {makeGlow(points)}
end

local function makeRing()
	local ring, points = CONFIG.Ring, {}
	for index = 1, ring.Count do
		local yaw = index / ring.Count * 360
		local outward = Angle(0, yaw, 0):Forward()
		if abs(math.AngleDifference(yaw, ring.GapYaw)) > ring.Gap then
			addCross(points, outward * ring.Radius + vector_up * ring.Height, ring.Size)
		end
	end

	return {makeGlow(points)}
end

local function readSolid(windows, triangles, zone)
	for first = 1, #triangles, SOLID_VERTICES do
		readSolidPart(windows, triangles, zone, first, min(first + SOLID_VERTICES - 1, #triangles))
	end
end

local function readModel(path)
	local windows, bulbs = {}, CONFIG.Bulbs.Models[path]
	for _, part in ipairs(util.GetModelMeshes(path) or {}) do
		for _, zone in ipairs(shapes[string.lower(part.material)] or {}) do
			local read = zone[1] and readTiled or readSolid
			read(windows, part.triangles, zone)
			coroutine.yield()
		end
	end
	if not bulbs then return windows end

	for _, window in ipairs(windows) do window.filled = 0 end

	return table.Add(windows, readBulbs(path, bulbs))
end

local function isBelow(pos)
	return pos.z < CITY.GroundZ - STREET_DEPTH
end

local function getSector(pos)
	local isCourt = isBelow(pos)
	local size = isCourt and CONFIG.CourtSize or CONFIG.SectorSize
	local x, y = floor(pos.x / size), floor(pos.y / size)
	local key = x .. ":" .. y .. (isCourt and ":cour" or "")
	local sector = sectors[key]
	if not sector then
		sector = {
			blocks = {}, open = {}, lamps = {}, uplights = {}, hasNewPools = true,
			mins = Vector(math.huge, math.huge, math.huge), maxs = Vector(-math.huge, -math.huge, -math.huge)
		}
		sectors[key] = sector
		sectorList[#sectorList + 1] = sector
	end

	return sector
end

local function getBlock(sector, isFixed, count)
	local block = sector.open[isFixed]
	if block and block.count + count <= BLOCK_TRIANGLES then return block end

	block = {windows = {}, count = 0, hour = -HOURS, sector = sector, pools = {}, isFixed = isFixed}
	sector.open[isFixed] = block
	sector.blocks[#sector.blocks + 1] = block
	local list = isFixed and waiting or changing
	list[#list + 1] = block

	return block
end

local function grow(sector, pos)
	local mins, maxs = sector.mins, sector.maxs
	mins:SetUnpacked(min(mins.x, pos.x), min(mins.y, pos.y), min(mins.z, pos.z))
	maxs:SetUnpacked(max(maxs.x, pos.x), max(maxs.y, pos.y), max(maxs.z, pos.z))
	sector.center = (mins + maxs) / 2
	sector.radius = maxs:Distance(mins) / 2
end

local function getPlace(pos, ang)
	local forward, right, up = ang:Forward(), ang:Right(), ang:Up()

	return {
		pos.x, pos.y, pos.z, forward.x, forward.y, forward.z,
		-right.x, -right.y, -right.z, up.x, up.y, up.z
	}
end

local function flatten(window)
	local corners = {}
	for _, point in ipairs(window.points) do
		local x, y, z = point[1]:Unpack()
		for _, value in ipairs({x, y, z, point[2], point[3]}) do corners[#corners + 1] = value end
	end
	window.corners, window.triangles, window.points = corners, #window.points / 3, nil
	window.width, window.height = window.acrossU:Length(), window.acrossV:Length()
	for _, name in ipairs(AXES) do window[name] = {window[name]:Unpack()} end
end

local function rotate(place, source, result)
	local x, y, z = source[1], source[2], source[3]
	result:SetUnpacked(
		place[4] * x + place[7] * y + place[10] * z,
		place[5] * x + place[8] * y + place[11] * z,
		place[6] * x + place[9] * y + place[12] * z
	)

	return result
end

local function toWorld(place, source, result)
	rotate(place, source, result)
	local x, y, z = result:Unpack()
	result:SetUnpacked(x + place[1], y + place[2], z + place[3])

	return result
end

local function place(prop, model)
	local sector, spot = getSector(prop.pos), getPlace(prop.pos, prop.ang)
	local home = hash(prop.pos.x, prop.pos.y, 1)
	for _, window in ipairs(model) do
		if window.points then flatten(window) end
		local middle = window.center
		local center = LocalToWorld(Vector(middle[1], middle[2], middle[3]), angle_zero, prop.pos, prop.ang)
		local own, bay = hash(center.x, center.y, center.z), floor(middle[1] / BAY_STEP) * 7
			+ floor(middle[2] / BAY_STEP)
		local flat = hash(home, bay, floor(middle[3] / FLOOR_STEP))
		local isGrouped = hash(own, 3, 5) < CONFIG.Neighbours
		local added = {
			model = window,
			place = spot,
			own = own,
			draw = isGrouped and flat or own,
			taste = isGrouped and hash(flat, 9, 2) or hash(own, 9, 2),
			crowd = 0.65 + 0.7 * home
		}
		local count = window.triangles + 2
		local block = getBlock(sector, window.zone.kind == "always", count)
		block.windows[#block.windows + 1] = added
		block.count = block.count + count
		grow(sector, center)
	end
end

local function findWalls(light, source)
	local walls, config = {}, CONFIG.Wall
	for step = 1, WALL_RAYS do
		local direction = Angle(0, step * 360 / WALL_RAYS, 0):Forward()
		local tr = util.TraceLine({
			start = light + direction * WALL_START,
			endpos = light + direction * config.Reach,
			mask = MASK_SOLID
		})
		local isWall = tr.Hit and tr.StartSolid == false and abs(tr.HitNormal.z) < WALL_SLOPE
		if isWall and tr.HitNormal:Dot(direction) < -WALL_FACING then
			local side = Vector(-tr.HitNormal.y, tr.HitNormal.x, 0) * config.Size
			local strength = (1 - tr.Fraction) * config.Strength * source.strength
			local center = tr.HitPos + tr.HitNormal * FRAME_LIFT
			walls[#walls + 1] = {center, side, vector_up * config.Size, CONFIG.LampColor, strength}
		end
	end

	return walls
end

local function addUplight(sector, from, target)
	local config = CONFIG.Uplights
	local tr = util.TraceLine({start = from, endpos = target, mask = MASK_SOLID})
	if tr.Hit == false or tr.StartSolid or abs(tr.HitNormal.z) > WALL_SLOPE then return end

	local center = tr.HitPos + tr.HitNormal * FRAME_LIFT
	local side = Vector(-tr.HitNormal.y, tr.HitNormal.x, 0) * config.Width
	sector.uplights[#sector.uplights + 1] = {center, side, vector_up * config.Height, config.Color, config.Strength}
end

local function placeUplights(prop)
	local mins, maxs = prop.model.mins, prop.model.maxs
	local sector, spacing = getSector(prop.pos), CONFIG.Uplights.Spacing
	for side = 0, 3 do
		local isFront = side % 2 == 0
		local low, high = isFront and mins.y or mins.x, isFront and maxs.y or maxs.x
		local count = floor((high - low) / spacing)
		for step = 1, count do
			local along = Lerp((step - 0.5) / count, low, high)
			local face = side < 2 and 1 or -1
			local edge = isFront and (face > 0 and maxs.x or mins.x) or (face > 0 and maxs.y or mins.y)
			local from = isFront and Vector(edge + UPLIGHT_GAP * face, along, UPLIGHT_FOOT)
				or Vector(along, edge + UPLIGHT_GAP * face, UPLIGHT_FOOT)
			local target = isFront and Vector((mins.x + maxs.x) / 2, along, UPLIGHT_FOOT)
				or Vector(along, (mins.y + maxs.y) / 2, UPLIGHT_FOOT)
			addUplight(sector, LocalToWorld(from, angle_zero, prop.pos, prop.ang),
				LocalToWorld(target, angle_zero, prop.pos, prop.ang))
		end
	end
	grow(sector, prop.pos)
	coroutine.yield()
end

local function placeRing()
	local ring, sector = CONFIG.Ring, getSector(CITY.Holes[#CITY.Holes].pos)
	local pos = CITY.Holes[#CITY.Holes].pos
	place({pos = pos, ang = angle_zero}, makeRing())
	for index = 1, ring.Washes do
		local yaw = index / ring.Washes * 360
		local outward = Angle(0, yaw, 0):Forward()
		if abs(math.AngleDifference(yaw, ring.GapYaw)) > ring.Gap then
			local side = Vector(-outward.y, outward.x, 0) * ring.WashWidth
			sector.uplights[#sector.uplights + 1] = {
				pos + outward * ring.Radius + vector_up * ring.Height, side,
				vector_up * ring.WashHeight, CONFIG.Bulbs.Color, ring.WashStrength
			}
			grow(sector, pos + outward * ring.Radius)
		end
	end
end

local function placeLamp(prop, lamp)
	local sector = getSector(prop.pos)
	local lights, feet = {}, {}
	for index, offset in ipairs(lamp.lights) do
		lights[index] = LocalToWorld(offset, angle_zero, prop.pos, prop.ang)
	end
	for index, offset in ipairs(lamp.isWide and lamp.lights or {vector_origin}) do
		feet[index] = LocalToWorld(offset, angle_zero, prop.pos, prop.ang)
		feet[index].z = prop.pos.z + CONFIG.Pool.Lift
	end
	sector.lamps[#sector.lamps + 1] = {
		pos = prop.pos, lamp = lamp, lights = lights, feet = feet, walls = findWalls(lights[1], lamp)
	}
	grow(sector, lights[1])
end

local function getShare(points, hour)
	for index = 2, #points do
		local from, to = points[index - 1], points[index]
		if hour <= to[1] then return Lerp(max((hour - from[1]) / (to[1] - from[1]), 0), from[2], to[2]) end
	end

	return points[#points][2]
end

local vertex, corner, spot = Vector(), Vector(), {}
local frameCenter, frameNormal, frameU, frameV = Vector(), Vector(), Vector(), Vector()

local function addVertex(pos, u, v, r, g, b)
	mesh.Position(pos)
	mesh.TexCoord(0, u, v)
	mesh.Color(r, g, b, 255)
	mesh.AdvanceVertex()
end

local function addQuad(center, halfU, halfV, cell, r, g, b)
	for _, side in ipairs(CORNERS) do
		local isRight, isLow = side == 2 or side == 3, side >= 3
		vertex:Set(center)
		if isRight then vertex:Add(halfU) else vertex:Sub(halfU) end
		if isLow then vertex:Add(halfV) else vertex:Sub(halfV) end
		addVertex(vertex, isRight and cell[3] or cell[1], isLow and cell[4] or cell[2], r, g, b)
	end
end

local function getLit(block, hour)
	local lit, count, night = {}, 0, Aeris.Weather.GetDay()
	if hour >= HOURS then night = night - 1 end
	for _, window in ipairs(block.windows) do
		local kind = CONFIG.Kinds[window.model.zone.kind]
		local share = getShare(kind.share, hour)
		if share < 1 then
			local isHome = window.model.zone.kind == "home"
			local chance = (window.draw + night * 0.618) % 1 + sin(hour * 2.1 + window.own * 40) * CONFIG.Wander
			share = (isHome and share * window.crowd or share) - max(chance, 0.001)
		end
		if share > 0 then
			lit[#lit + 1] = window
			count = count + window.model.triangles
		end
	end

	return lit, count
end

local function getColor(window, kind)
	local zone = window.model.zone
	local tint = zone.color or kind.tint or palette[floor(window.taste * #palette) + 1]
	local gain = kind.gain * zone.gain * (zone.kind == "home" and 0.62 + 0.38 * window.own or 1)

	return tint, gain
end

local function hasFrame(window)
	if window.model.filled < HALF_SHARE then return false end

	local width, height = window.model.width, window.model.height
	local size = CONFIG.Frame

	return min(width, height) > size.MinSize and max(width, height) < size.MaxSize
end

local function addWindow(window, frameCell)
	local kind = CONFIG.Kinds[window.model.zone.kind]
	local tint, gain = getColor(window, kind)
	local zone = window.model.zone
	local variant = zone.cells and zone.cells[floor(window.own * 97 % 1 * #zone.cells) + 1]
	local cell = cells[variant or Aeris.Weather.Config.CityGlass.Solid]
	local r, g, b = min(tint.r * gain, 255), min(tint.g * gain, 255), min(tint.b * gain, 255)
	local corners = window.model.corners
	for index = 1, #corners, CORNER_SIZE do
		spot[1], spot[2], spot[3] = corners[index], corners[index + 1], corners[index + 2]
		toWorld(window.place, spot, corner)
		local u, v = Lerp(corners[index + 3], cell[1], cell[3]), Lerp(corners[index + 4], cell[2], cell[4])
		addVertex(corner, u, v, r, g, b)
	end
	if not window.hasFrame then return end

	local glow = kind.frame * (zone.color and gain or 1)
	toWorld(window.place, window.model.center, frameCenter)
	rotate(window.place, window.model.normal, frameNormal)
	rotate(window.place, window.model.acrossU, frameU)
	rotate(window.place, window.model.acrossV, frameV)
	frameNormal:Mul(FRAME_LIFT)
	frameCenter:Add(frameNormal)
	frameU:Mul(0.5 / FRAME_CORE)
	frameV:Mul(0.5 / FRAME_CORE)
	addQuad(frameCenter, frameU, frameV, frameCell, tint.r * glow, tint.g * glow, tint.b * glow)
end

local function buildGlass(lit, count)
	for _, window in ipairs(lit) do
		window.hasFrame = hasFrame(window)
		count = count + (window.hasFrame and 2 or 0)
	end
	if count == 0 then return end

	local built = Mesh()
	local frameCell = cells[Aeris.Weather.Config.CityGlass.Frame]
	mesh.Begin(built, MATERIAL_TRIANGLES, count)
	for _, window in ipairs(lit) do addWindow(window, frameCell) end
	mesh.End()

	return built
end

local function getPool(window)
	local pool, config = CONFIG.Kinds[window.model.zone.kind].pool, CONFIG.Pool
	if not pool or window.model.filled < HALF_SHARE then return end

	local normal = rotate(window.place, window.model.normal, Vector())
	if abs(normal.z) > WALL_SLOPE then return end

	local center = toWorld(window.place, window.model.center, Vector())
	local bottom = center.z - window.model.height / 2 - CITY.GroundZ
	local width = window.model.width
	if bottom > config.MaxHeight or bottom < -config.MaxHeight or width < config.MinWidth then return end

	normal:Mul(config.Reach)
	center:Add(normal * 0.4)
	center.z = CITY.GroundZ + config.Lift
	local side = Vector(-normal.y, normal.x, 0) * ((width / 2 + config.Side) / config.Reach)
	local zone = window.model.zone

	return {center, side, normal, zone.color or CONFIG.LampColor, pool * min(zone.gain * 2, 1)}
end

local function addLampPools(pools, lamp)
	local range = lamp.lamp.range
	for _, offset in ipairs(lamp.feet) do
		pools[#pools + 1] = {offset, Vector(range, 0, 0), Vector(0, range, 0), CONFIG.LampColor, lamp.lamp.strength}
	end
	table.Add(pools, lamp.walls)
end

local function buildPools(sector)
	local pools = table.Copy(sector.uplights)
	for _, lamp in ipairs(sector.lamps) do addLampPools(pools, lamp) end
	for _, block in ipairs(sector.blocks) do table.Add(pools, block.pools) end
	if sector.pools then sector.pools:Destroy() end
	sector.pools = nil
	if #pools == 0 then return end

	local built, cell = Mesh(), cells[Aeris.Weather.Config.CityGlass.Halo]
	mesh.Begin(built, MATERIAL_TRIANGLES, #pools * 2)
	for _, pool in ipairs(pools) do
		local color, strength = pool[4], min(pool[5], 1)
		addQuad(pool[1], pool[2], pool[3], cell, color.r * strength, color.g * strength, color.b * strength)
	end
	mesh.End()
	sector.pools = built
end

local function getSignature(lit)
	local signature = #lit
	for index, window in ipairs(lit) do signature = signature + window.own * index end

	return signature
end

local function rebuild(block, hour)
	block.hour = hour
	local lit, count = getLit(block, hour)
	local signature = getSignature(lit)
	if signature == block.signature then return end

	block.signature = signature
	if block.glass then block.glass:Destroy() end
	block.glass = buildGlass(lit, count)

	local before = #block.pools
	block.pools = {}
	for _, window in ipairs(lit) do block.pools[#block.pools + 1] = getPool(window) end
	if #block.pools ~= before then block.sector.hasNewPools = true end
	if block.isFixed then block.windows = nil end
end

local function refreshPools()
	for _, sector in ipairs(sectorList) do
		if sector.hasNewPools then
			sector.hasNewPools = false
			buildPools(sector)

			return true
		end
	end
end

local function findStale(hour, eye)
	local nearest, shortest
	for _, block in ipairs(changing) do
		if abs(block.hour - hour) > CONFIG.StaleHours then
			local distance = block.sector.center:DistToSqr(eye)
			if not shortest or distance < shortest then nearest, shortest = block, distance end
		end
	end

	return nearest
end

local function refresh(hour, eye)
	if waiting[1] then return rebuild(table.remove(waiting, 1), hour) or true end
	if refreshPools() then return true end

	local stale = findStale(hour, eye)
	if stale then return rebuild(stale, hour) or true end
	if #changing == 0 or RealTime() < nextRefresh then return false end

	nextRefresh = RealTime() + CONFIG.RefreshDelay
	refreshed = refreshed % #changing + 1
	rebuild(changing[refreshed], hour)

	return false
end

local function getBounds(path)
	local model = ClientsideModel(path)
	local mins, maxs = model:GetModelBounds()
	model:Remove()

	return mins, maxs
end

local function readMap()
	readShapes()
	local wanted, models, trees, lamps = {}, {}, {}, {}
	for path, lamp in pairs(CONFIG.Lamps) do wanted[path] = {path = path, lamp = lamp} end
	for _, path in ipairs(Aeris.Weather.Config.CityGlass.Models) do
		wanted[path] = wanted[path] or {path = path}
	end
	for path in pairs(CONFIG.Bulbs.Models) do wanted[path] = {path = path} end
	for path in pairs(CONFIG.Trees.Models) do wanted[path] = {isTree = true, path = path} end
	for _, path in ipairs(CONFIG.Uplights.Models) do
		wanted[path] = wanted[path] or {path = path}
		wanted[path].mins, wanted[path].maxs = getBounds(path)
	end

	local props, eye = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", wanted) or {}, EyePos()
	table.sort(props, function(a, b) return a.pos:DistToSqr(eye) < b.pos:DistToSqr(eye) end)
	for _, prop in ipairs(props) do
		local path = prop.model.path
		local isInside = prop.pos.z > CITY.MinZ and prop.pos.z < CITY.MaxZ
		if isInside and prop.model.isTree then
			trees[#trees + 1] = prop
		elseif isInside then
			models[path] = models[path] or readModel(path)
			place(prop, models[path])
			if prop.model.lamp then placeLamp(prop, prop.model.lamp) end
			if prop.model.mins then placeUplights(prop) end
			coroutine.yield()
		end
	end
	placeRing()
	for _, sector in ipairs(sectorList) do table.Add(lamps, sector.lamps) end
	planter = coroutine.create(function() Aeris.Weather.PlantCityTrees(trees, lamps) end)
end

local function resume(thread, limit)
	while SysTime() < limit do
		local isFine, message = coroutine.resume(thread)
		if not isFine then ErrorNoHalt("[Aeris Weather] " .. message .. "\n") end
		if coroutine.status(thread) == "dead" then return end
	end

	return thread
end

local function isInCity(pos)
	return pos.z > CITY.MinZ and pos.z < CITY.MaxZ
end

hook.Add("Think", "aeris/weather/build-city-lights", function()
	local limit = SysTime() + CONFIG.BuildBudget
	if worker then
		worker = resume(worker, limit)

		return
	end
	if not isInCity(EyePos()) or Aeris.Weather.GetNight() <= 0 then return end

	local hour = Aeris.Weather.GetHour()
	hour = hour < NOON and hour + HOURS or hour
	repeat
		local hasMore = refresh(hour, EyePos())
	until hasMore == false or SysTime() > limit
	if planter then planter = resume(planter, limit) end
end)

local function isInCourt(pos)
	return isBelow(pos) and pos:Distance2D(CITY.Holes[#CITY.Holes].pos) > CONFIG.Ring.Radius
end

local function isVisible(sector, view, forward, spread)
	local toCenter = sector.center - view.origin
	local distance = toCenter:Length()
	local isCourt = isBelow(sector.center)
	if isCourt ~= isInCourt(view.origin) or isCourt and distance > CONFIG.CourtReach then return false end

	return distance < sector.radius or toCenter:Dot(forward) > distance * spread - sector.radius
end

local function drawPools(visible)
	for _, sector in ipairs(visible) do
		if sector.pools then sector.pools:Draw() end
	end
end

local function drawGlass(visible)
	for _, sector in ipairs(visible) do
		for _, block in ipairs(sector.blocks) do
			if block.glass then block.glass:Draw() end
		end
	end
end

local amount = Vector()

local function setStrength(material, strength)
	amount:SetUnpacked(strength, strength, strength)
	material:SetVector("$color2", amount)
end

function Aeris.Weather.DrawCity(view, night, forward)
	if not isInCity(view.origin) then return end

	local visible = {}
	local halfView = math.rad(view.fov / 2)
	local spread = math.cos(math.min(math.atan(math.tan(halfView) * 1.15) + VIEW_MARGIN, 1.5))
	for _, sector in ipairs(sectorList) do
		if sector.center and isVisible(sector, view, forward, spread) then visible[#visible + 1] = sector end
	end

	local shown = min(night * CONFIG.DuskBoost, 1)
	local strength = shown * CONFIG.Strength
	setStrength(GLASS_MATERIAL, strength)
	setStrength(POOL_MATERIAL, shown * CONFIG.Pool.Glow)
	POOL_MATERIAL:SetTexture("$basetexture", GLASS_MATERIAL:GetTexture("$basetexture"))

	local function isInView(group) return isVisible(group, view, forward, spread) end

	Aeris.Weather.DrawCityFloods(shown, isInView)
	Aeris.Weather.SkipInteriors()
	Aeris.Weather.PushPull(view.origin, POOL_PULL)
	render.SetMaterial(POOL_MATERIAL)
	drawPools(visible)
	setStrength(POOL_MATERIAL, shown * CONFIG.Pool.Light)
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
	drawPools(visible)
	render.OverrideBlend(false)
	render.SetStencilEnable(false)
	cam.PopModelMatrix()

	Aeris.Weather.PushPull(view.origin, PANE_PULL)
	Aeris.Weather.DrawCityTrees(shown, isInView)
	render.SetMaterial(GLASS_MATERIAL)
	drawGlass(visible)
	cam.PopModelMatrix()

	Aeris.Weather.DrawCityLamps(visible, view, shown, isInCourt(view.origin))
end

function Aeris.Weather.PrepareCity()
	sectors, sectorList, changing, waiting = {}, {}, {}, {}
	worker, planter = coroutine.create(readMap), nil
end

hook.Add("InitPostEntity", "aeris/weather/read-city-lights", Aeris.Weather.PrepareCity)
if IsValid(LocalPlayer()) then timer.Simple(0, Aeris.Weather.PrepareCity) end

