-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_ville_oiseaux.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config.City.Pigeons

local MODEL = "models/pigeon.mdl"
local GROUND_REACH = 900
local FLAT = 12
local FLIGHT_SPEED, FLIGHT_BANK = 300, 16
local WAVE_SPEED, MAX_JITTER = 260, 0.15
local TURN_TIME = 0.35
local CLIMB_FLAP = 1.6
local GLIDE_RATE, GLIDE_SHARE = 1.1, 0.1
local VANISH_TIME = 1.6
local WALK_CHANCE = 0.35
local PLACE_DELAY = 0.5
local MIN_CALM, MAX_CALM = 2, 6
local VIEW_DISTANCE = 6000
local FLAP = "ambient/animal/bird_flapping_%d.wav"
local COO = "ambient/creatures/pigeon_idle%d.wav"
local COO_CHANCE = 0.12

local Rand, sin = math.Rand, math.sin
local flocks, circling = {}, {}
local nextPlace = 0

local function addBird(list, data)
	local model = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
	if IsValid(model) == false then return end

	data.model = model
	data.phase = Rand(0, 360)
	list[#list + 1] = data
end

local function animate(bird, name, rate)
	if bird.animation ~= name then
		bird.animation = name
		bird.model:ResetSequence(bird.model:LookupSequence(name))
		bird.model:SetCycle(Rand(0, 1))
	end
	bird.model:FrameAdvance(FrameTime() * (rate or 1))
end

local function removeFlock(flock)
	for _, bird in ipairs(flock) do SafeRemoveEntity(bird.model) end
end

function Biomes.RemoveCityBirds()
	for _, flock in ipairs(flocks) do removeFlock(flock) end
	removeFlock(circling)
	flocks, circling = {}, {}
end

local function findSpot(eye)
	local column = Biomes.PickColumn()
	if not column or column:Distance2D(eye) < CONFIG.MinDistance then return end

	local tr = util.TraceLine({start = column, endpos = column - vector_up * GROUND_REACH, mask = MASK_SOLID})
	if tr.Hit == false or tr.StartSolid or math.abs(tr.HitPos.z - CITY.GroundZ) > FLAT then return end
	if Biomes.HasOpenSky(tr.HitPos) == false then return end

	return tr.HitPos
end

local function placeFlock(eye)
	local spot = findSpot(eye)
	if not spot then return end

	local flock = {pos = spot}
	for _ = 1, CONFIG.PerFlock do
		local offset = Angle(0, Rand(0, 360), 0):Forward() * Rand(12, CONFIG.Spread)
		addBird(flock, {pos = spot + offset, yaw = Rand(0, 360), change = 0})
	end
	flocks[#flocks + 1] = flock
end

local function peck(bird, center, time, step)
	if time > bird.change then
		bird.change = time + Rand(MIN_CALM, MAX_CALM)
		bird.isWalking = Rand(0, 1) < WALK_CHANCE
		if bird.isWalking then bird.yaw = bird.yaw + Rand(-120, 120) end
	end
	if bird.isWalking then
		local ahead = bird.pos + Angle(0, bird.yaw, 0):Forward() * 9 * step
		bird.isWalking = ahead:Distance2D(center) < CONFIG.Spread
		if bird.isWalking then bird.pos = ahead end
	end
	bird.model:SetPos(bird.pos)
	bird.model:SetAngles(Angle(0, bird.yaw, 0))
	animate(bird, bird.isWalking and "Walk" or "Eat_A")
end

local function escape(bird, route, elapsed)
	local pos, angles = Biomes.FollowFlight(route, elapsed, bird.unit)
	if elapsed < TURN_TIME then angles = LerpAngle(elapsed / TURN_TIME, Angle(0, bird.yaw, 0), angles) end
	bird.model:SetPos(pos)
	bird.model:SetAngles(angles)
	local left = (route.duration - elapsed) / VANISH_TIME
	if left < 1 then bird.model:SetModelScale(math.max(left, 0)) end
	local isGliding = elapsed > route.climb and sin(elapsed * GLIDE_RATE + bird.phase) > GLIDE_SHARE
	animate(bird, isGliding and "Soar" or "Fly01", elapsed < route.climb and CLIMB_FLAP or 1)
end

local function scare(flock, eye, time)
	flock.escape = time
	flock.route = Biomes.PlanFlight(flock.pos, eye)
	local nearest = math.huge
	for _, bird in ipairs(flock) do nearest = math.min(nearest, bird.pos:Distance2D(eye)) end
	for _, bird in ipairs(flock) do
		bird.isWalking, bird.change = false, math.huge
		bird.unit = (bird.pos - flock.pos) / CONFIG.Spread
		bird.unit.z = Rand(0, 1)
		bird.delay = (bird.pos:Distance2D(eye) - nearest) / WAVE_SPEED + Rand(0, MAX_JITTER)
	end
	Biomes.PlaySound(FLAP:format(math.random(3)), flock.pos, 75, 100, 0.5)
end

local function updateEscape(flock, time, step)
	local route = flock.route
	if not route then return false end

	local isFlying = false
	for _, bird in ipairs(flock) do
		local elapsed = time - flock.escape - bird.delay
		if elapsed < 0 then peck(bird, flock.pos, time, step) else escape(bird, route, elapsed) end
		isFlying = isFlying or elapsed < route.duration
	end

	return isFlying
end

local function updateFlock(flock, eye, time, step)
	local distance = flock.pos:Distance(eye)
	if not flock.escape and (distance < CONFIG.ScareDistance or Biomes.Night > CONFIG.NightLimit) then
		scare(flock, eye, time)
	end
	if not flock.escape then
		for _, bird in ipairs(flock) do peck(bird, flock.pos, time, step) end
		if Rand(0, 1) < COO_CHANCE * step then
			Biomes.PlaySound(COO:format(math.random(4)), flock.pos, 65, math.random(95, 108), 0.3)
		end

		return distance < CONFIG.KeepDistance
	end

	return updateEscape(flock, time, step)
end

local function placeCircles()
	for _, circle in ipairs(Biomes.Config.City.Circles) do
		for index = 1, circle.count do
			addBird(circling, {circle = circle, turn = index * 9 + Rand(-3, 3), rise = Rand(-60, 60), gap = Rand(-70, 70)})
		end
	end
end

local function updateCircle(bird, time, eye)
	local circle = bird.circle
	local isNear = circle.pos:DistToSqr(eye) < VIEW_DISTANCE * VIEW_DISTANCE and Biomes.Night < CONFIG.NightLimit
	bird.model:SetNoDraw(isNear == false)
	if isNear == false then return end

	local radius = circle.radius + bird.gap
	local yaw = bird.turn + time * math.deg(FLIGHT_SPEED / circle.radius)
	local pos = circle.pos + Angle(0, yaw, 0):Forward() * radius
	pos.z = pos.z + bird.rise + sin(time * 0.7 + bird.phase) * 30
	bird.model:SetPos(pos)
	bird.model:SetAngles(Angle(0, yaw + 90, -FLIGHT_BANK))
	animate(bird, "Fly01")
end

function Biomes.UpdateCityBirds(eye)
	local time, step = CurTime(), FrameTime()
	if not circling[1] then placeCircles() end
	for _, bird in ipairs(circling) do
		if IsValid(bird.model) == false then return Biomes.RemoveCityBirds() end

		updateCircle(bird, time, eye)
	end
	if #flocks < CONFIG.Flocks and time > nextPlace and Biomes.Night < CONFIG.NightLimit then
		nextPlace = time + PLACE_DELAY
		placeFlock(eye)
	end
	for index = #flocks, 1, -1 do
		if updateFlock(flocks[index], eye, time, step) == false then
			removeFlock(flocks[index])
			table.remove(flocks, index)
		end
	end
end

