-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_ville_vol.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config.City.Pigeons

local STEP = 0.3
local START_STEPS, START_SPEED, START_PITCH = 5, 150, 62
local CLIMB_LIMIT = 40
local LEVEL_RATE, CRUISE_PITCH = 12, 5
local BANK_FACTOR, MAX_BANK = 1.8, 42
local START_MARGIN, MARGIN, BODY, GROUND_GAP = 8, 26, 10, 18
local ROOF_GAP = 95
local RISE = 50
local AIR_WIDTH = 170
local STEEP = 89
local HIGH_ROOF = 1.5
local CHECK_LIMIT = 220
local MIN_ARC = 150
local LEAVE_STEPS = 13
local LOOPS, EXITS = {1, 1.5}, {0, 120, -120, 180}
local NEARBY = 1800
local EYE_HEIGHT, EYE_REACH = 120, 330

local GENTLE, SPIRAL, CHIMNEY = {9, -9}, {70, -70, 110, -110}, {0}
local AWAY = {0, 25, -25, 50, -50, 75, -75, 100, -100}
local TOWARD = {130, -130, 155, -155, 180}

local candidates, tours = {}, {}
local nearby = {}
local checks = 0
local trace = {}
local place, forward = Vector(), Vector()
local query = {
	mask = MASK_SOLID,
	collisiongroup = COLLISION_GROUP_DEBRIS,
	mins = Vector(),
	maxs = Vector(),
	output = trace
}

local function addCandidates(headings, turns, pitch, width)
	for _, heading in ipairs(headings) do
		for _, turn in ipairs(turns) do
			candidates[#candidates + 1] = {heading = heading, turn = turn, pitch = pitch, width = width}
		end
	end
end

addCandidates(AWAY, GENTLE, 42, 140)
addCandidates(AWAY, GENTLE, 46, 60)
addCandidates(AWAY, SPIRAL, 48, 60)
addCandidates(TOWARD, GENTLE, 46, 60)
addCandidates({0, 90, -90, 180}, CHIMNEY, STEEP + 0.5, 40)

for _, exit in ipairs(EXITS) do
	for _, scale in ipairs(LOOPS) do
		tours[#tours + 1] = {exit = exit, scale = scale, side = 1}
		tours[#tours + 1] = {exit = exit, scale = scale, side = -1}
	end
end

Biomes.CityObstacles = Biomes.CityObstacles or {}

function Biomes.AddObstacle(pos, yaw, box)
	Biomes.CityObstacles[#Biomes.CityObstacles + 1] = {
		x = pos.x,
		y = pos.y,
		low = pos.z + box[1].z,
		high = pos.z + box[2].z,
		cos = math.cos(math.rad(yaw)),
		sin = math.sin(math.rad(yaw)),
		mins = box[1],
		maxs = box[2]
	}
end

local function isBlocked(x, y, low, high, reach)
	for _, box in ipairs(nearby) do
		if box.high > low and box.low < high then
			local gapX, gapY = x - box.x, y - box.y
			local front, side = gapX * box.cos + gapY * box.sin, gapY * box.cos - gapX * box.sin
			local isInside = front > box.mins.x - reach and front < box.maxs.x + reach
				and side > box.mins.y - reach and side < box.maxs.y + reach
			if isInside then return true end
		end
	end

	return false
end

local function isFree(from, to, reach, bottom)
	query.start, query.endpos = from, to
	query.mins:SetUnpacked(-reach, -reach, bottom)
	query.maxs:SetUnpacked(reach, reach, RISE + BODY)
	util.TraceHull(query)
	checks = checks + 1
	if trace.Hit then return false end

	local low, high = math.min(from.z, to.z) - BODY, math.max(from.z, to.z) + RISE + BODY

	return isBlocked(to.x, to.y, low, high, reach) == false
		and isBlocked((from.x + to.x) / 2, (from.y + to.y) / 2, low, high, reach) == false
end

local function findNearby(pos)
	nearby = {}
	for _, box in ipairs(Biomes.CityObstacles) do
		local gapX, gapY = box.x - pos.x, box.y - pos.y
		if gapX * gapX + gapY * gapY < NEARBY * NEARBY then nearby[#nearby + 1] = box end
	end
end

function Biomes.HasOpenSky(pos)
	findNearby(pos)

	return isFree(pos, pos + vector_up * CONFIG.RoofHeight * HIGH_ROOF, CONFIG.Spread + START_MARGIN * 2, GROUND_GAP)
end

local function append(route, pitch, speed, width)
	local points = route.points
	local count = #points
	local to = points[count] + Angle(-pitch, route.yaw, 0):Forward() * speed * STEP
	points[count + 1], route.widths[count + 1] = to, width
	route.banks[count + 1] = math.Clamp(-route.turn * BANK_FACTOR, -MAX_BANK, MAX_BANK)
	route.pitch = pitch
end

local function extend(route, pitch, speed, width)
	append(route, pitch, speed, width)
	local points, widths = route.points, route.widths
	local count = #points - 1
	local from, to = points[count], points[count + 1]
	local bottom = count == 1 and GROUND_GAP or -math.Clamp((from.z - CITY.GroundZ) / 2, BODY, ROOF_GAP)
	local margin = Lerp(math.min((count - 1) / START_STEPS, 1), START_MARGIN, MARGIN)

	return isFree(from, to, math.max(width, widths[count]) + margin, bottom)
end

local function climb(pos, away, candidate)
	local route = {
		points = {pos},
		widths = {CONFIG.Spread},
		banks = {0},
		yaw = away + candidate.heading,
		turn = candidate.turn * STEP
	}
	local roof = CITY.GroundZ + CONFIG.RoofHeight * (candidate.pitch > STEEP and HIGH_ROOF or 1)
	for index = 1, CLIMB_LIMIT do
		local part = math.min(index / START_STEPS, 1)
		route.yaw = route.yaw + route.turn * part
		local isClear = extend(route, Lerp(part, math.max(START_PITCH, candidate.pitch), candidate.pitch),
			Lerp(part, START_SPEED, CONFIG.FlightSpeed), Lerp(part, CONFIG.Spread, candidate.width))
		if isClear == false then return end
		if route.points[index + 1].z > roof then return route end
	end
end

local function cut(route, state)
	for index = #route.points, state.count + 1, -1 do
		route.points[index], route.widths[index], route.banks[index] = nil, nil, nil
	end
	route.yaw, route.pitch = state.yaw, state.pitch
end

local function circle(route, away, side, radius)
	local arc = (side * (away - route.yaw)) % 360
	if arc < MIN_ARC then arc = arc + 360 end

	local steps = math.ceil(arc / math.deg(CONFIG.FlightSpeed * STEP / radius))
	route.turn = side * arc / steps
	for _ = 1, steps do
		route.yaw = route.yaw + route.turn
		local pitch = math.Approach(route.pitch, CRUISE_PITCH, LEVEL_RATE)
		if extend(route, pitch, CONFIG.FlightSpeed, AIR_WIDTH) == false then return false end
	end
	route.turn = 0
	local from = route.points[#route.points]
	for _ = 1, LEAVE_STEPS do append(route, CRUISE_PITCH, CONFIG.FlightSpeed, AIR_WIDTH) end

	return isFree(from, route.points[#route.points], AIR_WIDTH + MARGIN, -ROOF_GAP)
end

local function tour(route, away)
	local state = {count = #route.points, yaw = route.yaw, pitch = route.pitch}
	local first = (away - route.yaw) % 360 > 180 and 1 or -1
	for _, option in ipairs(tours) do
		if circle(route, away + option.exit, first * option.side, CONFIG.LoopRadius * option.scale) then return true end

		cut(route, state)
	end

	return false
end

local function finish(route, climbed)
	local points = route.points
	local half = (points[2] - points[1]) / 2
	local start = points[1]
	points[1] = start + half
	table.insert(points, 1, start - half)
	table.insert(route.widths, 1, route.widths[1])
	table.insert(route.banks, 1, 0)
	route.climb = (climbed - 1) * STEP
	route.duration = (#points - 2) * STEP

	return route
end

local function isOpen(pos, yaw)
	local from = pos + vector_up * EYE_HEIGHT

	return isFree(from, from + Angle(0, yaw, 0):Forward() * EYE_REACH, MARGIN, -BODY)
end

function Biomes.PlanFlight(pos, eye)
	findNearby(pos)
	local away = (pos - eye):Angle().y
	local views = {}
	checks = 0
	for _, candidate in ipairs(candidates) do
		local heading = candidate.heading
		if views[heading] == nil then views[heading] = isOpen(pos, away + heading) end
		local canLeave = candidate.pitch > STEEP or views[heading] and checks < CHECK_LIMIT
		local route = canLeave and climb(pos, away, candidate)
		local climbed = route and #route.points
		if route and tour(route, away) then return finish(route, climbed) end
	end
end

function Biomes.FollowFlight(route, elapsed, unit)
	local points, widths, banks = route.points, route.widths, route.banks
	local moment = math.Clamp(elapsed / STEP, 0, #points - 2.001)
	local index = math.floor(moment) + 1
	local part = moment - index + 1
	local before, middle, after = points[index], points[index + 1], points[index + 2]
	local first, last = (1 - part) ^ 2 / 2, part ^ 2 / 2
	local center = 1 - first - last
	local width, growth = widths[index], widths[index + 1] - widths[index]
	local spread = width + growth * part
	place:SetUnpacked(
		before.x * first + middle.x * center + after.x * last + unit.x * spread,
		before.y * first + middle.y * center + after.y * last + unit.y * spread,
		before.z * first + middle.z * center + after.z * last + unit.z * RISE * math.min(moment / START_STEPS, 1)
	)
	local back = 1 - part
	forward:SetUnpacked(
		(middle.x - before.x) * back + (after.x - middle.x) * part + unit.x * growth,
		(middle.y - before.y) * back + (after.y - middle.y) * part + unit.y * growth,
		(middle.z - before.z) * back + (after.z - middle.z) * part
	)
	local angles = forward:Angle()
	angles.r = Lerp(part, banks[index], banks[index + 1])

	return place, angles
end

