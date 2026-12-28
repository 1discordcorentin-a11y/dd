-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_mouettes.lua
local MODEL = "models/seagull.mdl"
local FLIGHT_SPEED = 260
local SOAR_PERIOD, SOAR_SHARE = 9, 0.6
local DRAW_DISTANCE_SQR = 7500 * 7500
local SCARE_DISTANCE_SQR = 260 * 260
local ESCAPE_TIME, RETURN_DELAY = 6, 45
local ESCAPE_SPEED = Vector(420, 0, 210)
local CRY_MIN, CRY_MAX = 5, 14
local CRY_VOLUME = 0.6
local CRY = "ambient/creatures/seagull_idle%d.wav"

local FLIGHTS = {
	{pos = Vector(-4800, -13300, -1750), radius = 620},
	{pos = Vector(-4750, -13200, -1250), radius = 480},
	{pos = Vector(-4850, -13250, -900), radius = 360},
	{pos = Vector(-8547, -4742, -1718), radius = 524},
	{pos = Vector(-8079, -3171, -2333), radius = 580},
	{pos = Vector(-8265, -3371, -2324), radius = 396},
	{pos = Vector(-3088, -6070, -2346), radius = 363},
	{pos = Vector(-2998, -5916, -2356), radius = 283},
	{pos = Vector(-12244, -12080, -2392), radius = 320},
	{pos = Vector(-7473, -7125, -2258), radius = 505},
	{pos = Vector(-12177, -8497, -2455), radius = 363},
	{pos = Vector(-8508, -12862, -2322), radius = 401},
	{pos = Vector(-1534, -9380, -2225), radius = 527},
	{pos = Vector(-2521, -11813, -2361), radius = 538},
	{pos = Vector(-12486, -5639, -2306), radius = 476},
	{pos = Vector(-9773, 1877, -2130), radius = 566},
	{pos = Vector(-9717, -9447, -1214), radius = 416},
	{pos = Vector(-9851, -9498, -1156), radius = 286},
	{pos = Vector(-10230, -4300, -2488), radius = 420},
}

local PERCHES = {
	{pos = Vector(-4565, -5072, -2943), yaw = 196},
	{pos = Vector(-5417, -4566, -2943), yaw = 51},
	{pos = Vector(-3668, -7726, -2943), yaw = 194},
	{pos = Vector(-10200, -2253, -2943), yaw = 232},
	{pos = Vector(-10057, -1272, -2943), yaw = 313},
	{pos = Vector(-10057, -330, -2943), yaw = 316},
	{pos = Vector(-9890, 723, -2943), yaw = 160},
	{pos = Vector(-2799, -9689, -2943), yaw = 142},
	{pos = Vector(-7782, -5798, -2943), yaw = 293},
	{pos = Vector(-8536, -7891, -2943), yaw = 190},
	{pos = Vector(-12568, -9389, -2943), yaw = 238},
	{pos = Vector(-10651, -12433, -2943), yaw = 182},
	{pos = Vector(-7620, -12301, -2943), yaw = 164},
	{pos = Vector(-6863, -11708, -2943), yaw = 177},
	{pos = Vector(-12596, -6545, -2943), yaw = 80},
	{pos = Vector(-12604, -3723, -2943), yaw = 276},
	{pos = Vector(-12356, -2769, -2943), yaw = 64},
	{pos = Vector(-11395, -213, -2943), yaw = 168},
	{pos = Vector(-10763, 568, -2943), yaw = 162},
	{pos = Vector(-10205, -4228, -2943), yaw = 307},
}

local birds = {}

local function createBird(data, flying)
	local entity = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
	if not IsValid(entity) then return end

	entity:SetPos(data.pos)
	birds[#birds + 1] = {
		entity = entity,
		data = data,
		flying = flying,
		phase = math.Rand(0, 360),
		direction = math.random(2) == 1 and 1 or -1,
	}
end

local function removeBirds()
	for _, bird in ipairs(birds) do
		if IsValid(bird.entity) then bird.entity:Remove() end
	end
	birds = {}
end

local function createBirds()
	for _, flight in ipairs(FLIGHTS) do
		createBird(flight, true)
	end
	for _, perch in ipairs(PERCHES) do
		createBird(perch, false)
	end
end

local function animate(bird, name)
	if bird.animation ~= name then
		bird.animation = name
		bird.entity:ResetSequence(bird.entity:LookupSequence(name))
		bird.entity:SetCycle(math.Rand(0, 1))
	end
	bird.entity:FrameAdvance(FrameTime())
end

local function updateFlight(bird, time)
	local data = bird.data
	local degrees = math.deg(FLIGHT_SPEED / data.radius) * bird.direction
	local angle = Angle(0, bird.phase + time * degrees, 0)
	local pos = data.pos + angle:Forward() * data.radius
	pos.z = pos.z + math.sin(time * 0.5 + bird.phase) * 50
	bird.entity:SetPos(pos)
	bird.entity:SetAngles(Angle(0, angle.y + 90 * bird.direction, -14 * bird.direction))

	local soaring = (time + bird.phase) % SOAR_PERIOD < SOAR_PERIOD * SOAR_SHARE
	animate(bird, soaring and "Soar" or "Fly")
end

local function updatePerch(bird, time, eye)
	local data = bird.data
	if not bird.escape and data.pos:DistToSqr(eye) < SCARE_DISTANCE_SQR then
		bird.escape = time
		bird.yaw = (data.pos - eye):Angle().y
	end

	local elapsed = bird.escape and time - bird.escape or 0
	if elapsed > RETURN_DELAY and data.pos:DistToSqr(eye) > SCARE_DISTANCE_SQR * 9 then bird.escape = nil end
	if not bird.escape then
		bird.entity:SetNoDraw(false)
		bird.entity:SetPos(data.pos)
		bird.entity:SetAngles(Angle(0, data.yaw, 0))
		animate(bird, "Idle01")

		return
	end

	bird.entity:SetNoDraw(elapsed > ESCAPE_TIME)
	if elapsed > ESCAPE_TIME then return end

	local angle = Angle(0, bird.yaw, 0)
	local pos = data.pos + angle:Forward() * ESCAPE_SPEED.x * elapsed
	pos.z = pos.z + ESCAPE_SPEED.z * elapsed
	bird.entity:SetPos(pos)
	bird.entity:SetAngles(angle)
	animate(bird, "Fly")
end

local nextCry = 0

local function cry(time, eye)
	if time < nextCry then return end

	nextCry = time + math.Rand(CRY_MIN, CRY_MAX)
	local bird = birds[math.random(#birds)]
	if bird.entity:GetPos():DistToSqr(eye) > DRAW_DISTANCE_SQR then return end

	local volume = CRY_VOLUME * Aeris.Ambiance.MapVolume()
	sound.Play(CRY:format(math.random(3)), bird.entity:GetPos(), 80, math.random(94, 108), volume)
end

local function update()
	local active = AerisArenes.BiomeWeights.ocean > 0
	if not active then
		if birds[1] then removeBirds() end

		return
	end

	if not birds[1] then createBirds() end
	if not birds[1] then return end

	local time, eye = CurTime(), EyePos()
	for _, bird in ipairs(birds) do
		if not IsValid(bird.entity) then return removeBirds() end

		local near = bird.data.pos:DistToSqr(eye) < DRAW_DISTANCE_SQR
		bird.entity:SetNoDraw(not near)
		if near and bird.flying then
			updateFlight(bird, time)
		elseif near then
			updatePerch(bird, time, eye)
		end
	end
	cry(time, eye)
end

if game.GetMap() == AerisArenes.MAP then hook.Add("Think", "aeris/arenes/seagulls", update) end

