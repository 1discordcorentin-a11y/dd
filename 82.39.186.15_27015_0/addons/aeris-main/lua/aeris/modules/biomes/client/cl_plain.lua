-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_plain.lua
local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config.Butterflies

local SPECIES_COUNT = 4
local DAY_KEEP, NIGHT_KEEP = 800, 1100
local MOVES_PER_REFRESH = 4
local DAY_MIN_PULL, DAY_MAX_PULL, NIGHT_MIN_PULL = 0.12, 0.65, 0.25
local GROUND_REACH = 1500
local GOLDEN_ANGLE = 2.39996
local WANDER, HEIGHT = 70, 34
local NIGHT_LIMIT = 0.55
local GLOW = Biomes.Glow

local ROAM = 110
local MIN_HEIGHT, MAX_HEIGHT = 16, 74
local FLOWER_CHANCE, FLOWER_PULL, FLOWER_REACH = 0.6, 450, 170
local FLOWER_HEIGHT = 30
local PERCH_SPACE = 6
local CLEAR_PATH = 0.95
local PATH_MARGIN = 0.8
local FLAT_GROUND = 0.8
local ARRIVAL, LANDING_ARRIVAL, CALM_DISTANCE = 22, 1.5, 50
local LANDING_SPEED = 0.2
local ZIGZAG, ZIGZAG_RATE = 1.1, 3.4
local TURN_RATE, BANK, MAX_BANK = 6, 0.1, 0.55
local CLIMB_RATE, MAX_CLIMB = 1.8, 34
local FLIGHT_PITCH = 0.28
local BEAT_RATE = 46
local GLIDE_LIMIT = 0.75
local FLAP_BLEND, CALM_BLEND, ROLL_BLEND, LIGHT_BLEND = 7, 3, 5, 2
local BOB, SWAY = 0.22, 5
local FOOT_HEIGHT = 0.1
local MIN_LIGHT = 0.6
local MAX_STEP = 0.1

local sin, cos, atan2, sqrt, pi = math.sin, math.cos, math.atan2, math.sqrt, math.pi
local min, max, Clamp, Approach, Rand = math.min, math.max, math.Clamp, math.Approach, math.Rand

local scene = {}
local insects = {}
local perches = {}
local presence, lastStep = 0, 0
local spot = Vector()
local color = Color(255, 255, 255)
local traceStart, traceEnd, traceResult = Vector(), Vector(), {}
local traceQuery = {
	start = traceStart,
	endpos = traceEnd,
	mask = bit.bor(MASK_SOLID_BRUSHONLY, MASK_WATER),
	output = traceResult,
}

for index = 1, CONFIG.Count do
	insects[index] = {
		home = Vector(),
		pos = Vector(),
		goal = Vector(),
		isPlaced = false,
		isLanding = false,
		restEnd = 0,
		born = 0,
		grown = 0,
		phase = index * GOLDEN_ANGLE,
		species = index % SPECIES_COUNT + 1,
		size = Rand(CONFIG.MinSize, CONFIG.MaxSize),
		light = 1,
		goalLight = 1,
		yaw = 0,
		pitch = 0,
		roll = 0,
		bob = 0,
		beat = index,
		flap = 1,
		calm = 0,
	}
end

local function readPerches()
	local props = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CONFIG.Perches)
	for _, prop in ipairs(props or {}) do
		for _, top in ipairs(prop.model) do
			perches[#perches + 1] = LocalToWorld(top, angle_zero, prop.pos, prop.ang)
		end
	end
end

local function isTaken(perch)
	for _, insect in ipairs(insects) do
		if insect.goal:DistToSqr(perch) < PERCH_SPACE * PERCH_SPACE then return true end
	end

	return false
end

local function findPerch(pos, reach)
	local found, count = nil, 0
	for _, perch in ipairs(perches) do
		if perch:DistToSqr(pos) < reach * reach and isTaken(perch) == false then
			count = count + 1
			if math.random(count) == 1 then found = perch end
		end
	end

	return found
end

local function traceDown(x, y, z)
	traceStart:SetUnpacked(x, y, z)
	traceEnd:SetUnpacked(x, y, z - GROUND_REACH)
	util.TraceLine(traceQuery)

	return traceResult.Hit and traceResult.StartSolid == false
end

local function pathTo(insect, x, y, z)
	traceStart:Set(insect.pos)
	traceEnd:SetUnpacked(x, y, z)
	util.TraceLine(traceQuery)

	return traceResult.StartSolid and 1 or traceResult.Fraction
end

local function setGoal(insect, x, y, z)
	insect.goal:SetUnpacked(x, y, z)
	local light = render.ComputeLighting(insect.goal, vector_up)
	insect.goalLight = Clamp((light.x + light.y + light.z) / 3, MIN_LIGHT, 1)
end

local function pickGoal(insect)
	local home, pos = insect.home, insect.pos
	insect.isLanding = Rand(0, 1) < CONFIG.RestChance
	local perch = insect.isLanding and findPerch(home, FLOWER_REACH)
	if perch and pathTo(insect, perch.x, perch.y, perch.z) > CLEAR_PATH then
		return setGoal(insect, perch.x, perch.y, perch.z + insect.size * FOOT_HEIGHT)
	end

	local angle, distance = Rand(0, pi * 2), sqrt(Rand(0, 1)) * ROAM
	local x, y = home.x + cos(angle) * distance, home.y + sin(angle) * distance
	local z = home.z + Rand(MIN_HEIGHT, MAX_HEIGHT)
	local part = pathTo(insect, x, y, z)
	if part < 1 then
		part = part * PATH_MARGIN
		x, y, z = Lerp(part, pos.x, x), Lerp(part, pos.y, y), Lerp(part, pos.z, z)
	end
	if traceDown(x, y, z) == false then
		insect.isLanding = false

		return setGoal(insect, x, y, z)
	end

	local ground = traceResult.HitPos.z
	local isFlat = traceResult.HitNormal.z > FLAT_GROUND and traceResult.MatType ~= MAT_SLOSH
	insect.isLanding = insect.isLanding and isFlat
	setGoal(insect, x, y, insect.isLanding and ground + insect.size * FOOT_HEIGHT or max(z, ground + MIN_HEIGHT))
end

local function settle(insect)
	local column = Biomes.PickColumn()
	if not column then return end

	local eye, isNight = Aeris.Weather.State.eye, Biomes.Night > NIGHT_LIMIT
	local pull = isNight and Rand(NIGHT_MIN_PULL, 1) or Rand(DAY_MIN_PULL, DAY_MAX_PULL)
	local isGround = traceDown(Lerp(pull, eye.x, column.x), Lerp(pull, eye.y, column.y), column.z)
	insect.isPlaced = isGround and traceResult.MatType ~= MAT_SLOSH
	if not insect.isPlaced then return end

	local home = insect.home
	home:Set(traceResult.HitPos)
	local perch = isNight == false and Rand(0, 1) < FLOWER_CHANCE and findPerch(home, FLOWER_PULL)
	if perch then home:SetUnpacked(perch.x, perch.y, perch.z - FLOWER_HEIGHT) end

	insect.born, insect.restEnd = CurTime(), 0
	insect.pos:SetUnpacked(home.x, home.y, home.z + HEIGHT)
	insect.yaw = Rand(-pi, pi)
	pickGoal(insect)
	insect.light = insect.goalLight
end

function scene.Refresh(eye)
	local moves, keep = 0, Biomes.Night > NIGHT_LIMIT and NIGHT_KEEP or DAY_KEEP
	for _, insect in ipairs(insects) do
		local isNear = insect.isPlaced and insect.home:DistToSqr(eye) < keep * keep
		if isNear == false and moves < MOVES_PER_REFRESH then
			moves = moves + 1
			settle(insect)
		end
	end
end

local function arrive(insect, now)
	if insect.isLanding then
		insect.pos:Set(insect.goal)
		insect.restEnd = now + Rand(CONFIG.MinRest, CONFIG.MaxRest)
		insect.isLanding = false
	else
		pickGoal(insect)
	end
end

local function fly(insect, now, step)
	local pos, goal, phase = insect.pos, insect.goal, insect.phase
	local dx, dy, dz = goal.x - pos.x, goal.y - pos.y, goal.z - pos.z
	local gap = sqrt(dx * dx + dy * dy + dz * dz)
	if gap < (insect.isLanding and LANDING_ARRIVAL or ARRIVAL) then return arrive(insect, now) end

	local freedom = insect.isLanding and min(gap / CALM_DISTANCE, 1) or 1
	local swerve = sin(now * ZIGZAG_RATE + phase) + 0.5 * sin(now * ZIGZAG_RATE * 2.3 + phase * 3)
	local wanted = atan2(dy, dx) + swerve * ZIGZAG * freedom
	local turn = (wanted - insect.yaw + pi) % (pi * 2) - pi
	local rate = Clamp(turn * TURN_RATE, -TURN_RATE, TURN_RATE)
	insect.yaw = insect.yaw + rate * step
	insect.roll = Lerp(min(step * ROLL_BLEND, 1), insect.roll, Clamp(rate * BANK, -MAX_BANK, MAX_BANK))

	local speed = CONFIG.Speed * Lerp(freedom, LANDING_SPEED, 1) * step
	pos:SetUnpacked(
		pos.x + cos(insect.yaw) * speed,
		pos.y + sin(insect.yaw) * speed,
		pos.z + Clamp(dz * CLIMB_RATE, -MAX_CLIMB, MAX_CLIMB) * step
	)

	local isGliding = freedom == 1 and sin(now * 0.9 + phase * 7) + 0.6 * sin(now * 2.1 + phase) > GLIDE_LIMIT
	insect.flap = Approach(insect.flap, isGliding and 0 or 1, step * FLAP_BLEND)
	insect.bob = freedom * SWAY * sin(now * 2.3 + phase * 2) - BOB * insect.size * insect.flap * sin(insect.beat)
end

local function update(insect, now, step)
	local isResting = now < insect.restEnd
	insect.grown = min(now - insect.born, 1) * Biomes.Fade * presence
	insect.light = Lerp(min(step * LIGHT_BLEND, 1), insect.light, insect.goalLight)
	insect.calm = Approach(insect.calm, isResting and 1 or 0, step * CALM_BLEND)
	insect.pitch = FLIGHT_PITCH * (1 - insect.calm)
	insect.beat = insect.beat + BEAT_RATE * (0.9 + 0.2 * sin(insect.phase)) * step
	if isResting == false then return fly(insect, now, step) end

	insect.roll = insect.roll * (1 - insect.calm)
	insect.bob = insect.bob * (1 - insect.calm)
end

local function drawButterflies(eye)
	local now = CurTime()
	local step = Clamp(now - lastStep, 0, MAX_STEP)
	lastStep = now
	presence = Approach(presence, Biomes.IsBusy and 0 or 1, step)
	if presence == 0 then return end

	for _, insect in ipairs(insects) do
		if insect.isPlaced and step > 0 then update(insect, now, step) end
	end
	Biomes.DrawButterflies(insects, eye, CONFIG.ViewDistance, Biomes.Shade)
end

local function setPoint(insect, time)
	local phase, home = insect.phase, insect.home
	spot:SetUnpacked(
		home.x + WANDER * (sin(time * 0.43 + phase) + 0.45 * sin(time * 1.31 + phase * 3)),
		home.y + WANDER * (cos(time * 0.37 + phase * 2) + 0.45 * sin(time * 1.13 + phase)),
		home.z + HEIGHT + 16 * sin(time * 0.71 + phase) + 7 * sin(time * 3.7 + phase * 2)
	)
end

local function drawFireflies()
	local now = CurTime()
	render.SetMaterial(GLOW)
	for _, insect in ipairs(insects) do
		local pulse = math.max(sin(now * 1.7 + insect.phase * 4), 0) * Biomes.Night * Biomes.Fade
		if insect.isPlaced and pulse > 0 then
			setPoint(insect, now * 0.7)
			color:SetUnpacked(190 * pulse, 255 * pulse, 80 * pulse, 255)
			render.DrawSprite(spot, 26, 26, color)
		end
	end
end

function scene.Draw(eye)
	if Biomes.Night > NIGHT_LIMIT then return drawFireflies() end

	drawButterflies(eye)
end

Biomes.Scenes.plaine = scene
if Biomes.Map then hook.Add("InitPostEntity", "aeris/biomes/read-flowers", readPerches) end

