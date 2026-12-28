-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_tidal_wave/cl_init.lua
include("shared.lua")

local Shape = include("cl_shape.lua")
local Screen = include("cl_screen.lua")

local RISE_TIME = 0.85
local CUT_TIME, CUT_LENGTH = 0.6, 90
local SETTLE_TIME = 2.6
local TRAIL_TIME, TRAIL_FADE_IN = 1.8, 0.2
local TRAIL_COLUMNS, TRAIL_LIFT, TRAIL_REPEAT = 4, 5, 130
local POOL_SIZE, POOL_CELLS, POOL_REPEAT = 340, 8, 150
local MIN_ALPHA = 2
local POOL_START = {grow = 0.55, hold = 0.45, fade = 1, small = 40, large = 270}
local POOL_END = {grow = 1.1, hold = 0.6, fade = 2, small = 120, large = 330}
local POOL_END_AT, SPLASH_FROM, SPLASH_TO, SPLASH_SOUND_AT = 0.4, 0.22, 0.75, 0.3
local VIEW_DISTANCE, SPRAY_DISTANCE = 6000, 2800
local BOIL_RATE, LIP_RATE, TOE_RATE, SPLASH_RATE = 260, 200, 190, 420
local LIP_PART = 0.55
local WATER_FLOW, FOAM_FLOW, FROTH_FLOW = 0.9, 0.7, 0.35
local FROTH_SCALE, FROTH_LEVELS = 0.55, ENT.FrothLevels
local MIN_LIGHT, LIGHT_GAMMA, LIGHT_NEUTRAL = 0.3, 0.45, 0.75
local NIGHT_LIGHT = 0.42
local CRASH_SOUND, CRASH_LEVEL = "ambient/water/wave%d.wav", 85
local FOLDER = "aeris/attacks/tidal_wave/"
local HAZE = {"particle/smokesprites_0003", "particle/smokesprites_0006", "particle/smokesprites_0009"}
local HAZE_CHANCE = 0.22
local GROUND_MASK = bit.bor(MASK_NPCWORLDSTATIC, CONTENTS_WATER)

local Rand, Clamp, sin = math.Rand, math.Clamp, math.sin

local waves = {}
local emitter, clump, drop
local waveMatrix, flowMatrix, flowShift, tint = Matrix(), Matrix(), Vector(), Vector()

local function createLayer(sName, tExtra)
	return CreateMaterial("aeris_tidal_wave_" .. sName, "UnlitGeneric", table.Merge({
		["$basetexture"] = "color/white",
		["$nocull"] = 1,
	}, tExtra))
end

local BLENDED = {["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1}
local WATER, FOAM = createLayer("eau", BLENDED), createLayer("ecume", BLENDED)
local FROTH = {}
for i = 1, FROTH_LEVELS do
	FROTH[i] = createLayer("mousse_" .. i .. "_fondue", {["$translucent"] = 1})
end

local function loadImage(sName)
	return Material(FOLDER .. sName .. ".png", "noclamp smooth mips")
end

local function loadTextures()
	WATER:SetTexture("$basetexture", loadImage("eau"):GetTexture("$basetexture"))
	FOAM:SetTexture("$basetexture", loadImage("ecume"):GetTexture("$basetexture"))
	for i, oMaterial in ipairs(FROTH) do
		oMaterial:SetTexture("$basetexture", loadImage("mousse_" .. i):GetTexture("$basetexture"))
	end
	clump, drop = loadImage("embrun"), loadImage("goutte")
end

hook.Add("Aeris:Precache:Done", "aeris/tidal-wave/load-images", loadTextures)

Shape.Prepare(ENT.HalfWidth, ENT.Height)

local function smoothstep(low, high, value)
	local part = Clamp((value - low) / (high - low), 0, 1)

	return part * part * (3 - 2 * part)
end

local function easeOut(part)
	return 1 - (1 - Clamp(part, 0, 1)) ^ 3
end

local function spring(part)
	return smoothstep(0, 0.6, part) + 0.13 * sin(math.pi * Clamp((part - 0.42) / 0.58, 0, 1)) ^ 2
end

local function findGround(spot)
	local surface = util.TraceLine({
		start = spot + Vector(0, 0, 60), endpos = spot - Vector(0, 0, 90), mask = GROUND_MASK,
	})
	local isFound = surface.Hit and surface.StartSolid == false

	return {
		pos = (isFound and surface.HitPos or spot) + Vector(0, 0, TRAIL_LIFT),
		isFound = isFound,
		isSea = bit.band(surface.Contents or 0, CONTENTS_WATER) ~= 0,
	}
end

local function buildTrail(self, wave)
	local rows = {}
	for index, point in ipairs(wave.path) do
		rows[index] = {}
		for column = 0, TRAIL_COLUMNS do
			local side = (column / TRAIL_COLUMNS * 2 - 1) * self.HalfWidth * 0.86
			rows[index][column] = findGround(point + wave.right * side)
		end
	end

	return rows
end

local function buildPool(wave, center, start, timing)
	local pool = {start = start, timing = timing, spots = {}}
	for ix = 0, POOL_CELLS do
		pool.spots[ix] = {}
		for iy = 0, POOL_CELLS do
			local x, y = (ix / POOL_CELLS * 2 - 1) * POOL_SIZE, (iy / POOL_CELLS * 2 - 1) * POOL_SIZE
			local spot, angle = findGround(center + wave.forward * x + wave.right * y), math.atan2(y, x)
			local edge = 1 + 0.12 * sin(angle * 5 + start) + 0.07 * sin(angle * 9)
			spot.reach = spot.isFound and math.sqrt(x * x + y * y) / edge or math.huge
			spot.u, spot.v = x / POOL_REPEAT, y / POOL_REPEAT
			pool.spots[ix][iy] = spot
		end
	end
	wave.pools[#wave.pools + 1] = pool
end

function ENT:CreateWave()
	local facing = Angle(0, self:GetFacingYaw(), 0)
	local wave = {
		class = scripted_ents.GetStored("ent_aeris_tidal_wave").t,
		length = self:GetLength(),
		start = self:GetStartTime(),
		forward = facing:Forward(),
		right = facing:Right(),
		passed = {},
		pools = {},
		due = {},
	}
	wave.path = self:BuildPath(self:GetStartPos(), wave.forward, wave.length)
	wave.trail = buildTrail(self, wave)
	local brakeStart, brakeTime = self:GetBrake(wave.length)
	wave.brakeStart, wave.finish = wave.start + brakeStart, wave.start + brakeStart + brakeTime
	buildPool(wave, wave.path[1], wave.start, POOL_START)
	waves[#waves + 1] = wave

	return wave
end

function ENT:Initialize()
	self:SetNoDraw(true)
	loadTextures()
	self.wave = self:CreateWave()
	if self:GetOwner() == LocalPlayer() then Screen.Cast() end
end

function ENT:OnRemove(bFullUpdate)
	local wave, now = self.wave, CurTime()
	if bFullUpdate or not wave or now >= wave.brakeStart then return end

	wave.cutTravel = self:GetTravel(now - wave.start, wave.length)
	wave.brakeStart, wave.finish = now, now + CUT_TIME
end

local function getTravel(wave, now)
	if not wave.cutTravel then return wave.class.GetTravel(wave.class, now - wave.start, wave.length) end

	local part = Clamp((now - wave.brakeStart) / CUT_TIME, 0, 1)
	local reach = math.min(CUT_LENGTH, wave.length - wave.cutTravel)

	return wave.cutTravel + reach * (1 - (1 - part) ^ 3), part
end

local function getState(wave, now)
	local travel, braking = getTravel(wave, now)
	local rise = Clamp((now - wave.start) / RISE_TIME, 0, 1)
	local progress = travel / math.max(wave.length, 1)
	local breath = 1 + 0.03 * sin(now * 5 + wave.start)

	return {
		travel = travel,
		braking = braking,
		rise = rise,
		curl = Clamp(0.18 * rise ^ 2 + 0.55 * smoothstep(0, 0.9, progress) + 0.6 * smoothstep(0, 0.5, braking), 0, 1),
		tall = math.max(spring(rise) * breath * (1 - 0.96 * smoothstep(0.12, 0.9, braking)), 0.01),
		wide = Lerp(easeOut(rise), 0.3, 1) * (1 + 0.14 * smoothstep(0.3, 1, braking)),
		long = Lerp(easeOut(rise), 0.55, 1) + 0.6 * smoothstep(0.25, 1, braking),
		froth = math.max(0.62 * (1 - smoothstep(0.1, 0.9, rise)),
			smoothstep(0.1, 0.55, braking) * (1 - smoothstep(0.62, 1, braking))),
		alpha = smoothstep(0, 0.1, rise) * (1 - smoothstep(0.55, 0.72, braking)),
	}
end

local function getPlace(wave, state)
	local class = wave.class
	local place = class.GetPathPoint(class, wave.path, state.travel)
	local ahead = class.GetPathPoint(class, wave.path, math.min(state.travel + 60, wave.length))
	local behind = class.GetPathPoint(class, wave.path, math.max(state.travel - 60, 0))
	local gap = (ahead - behind):Dot(wave.forward)
	place.z = place.z + Aeris.Waves.GetPlane(place.x, place.y, place.z)

	return place, gap > 1 and Clamp((ahead.z - behind.z) / gap, -0.9, 0.9) or 0
end

local function setMatrix(wave, state, place, slope)
	local forward, right = wave.forward, wave.right
	waveMatrix:SetUnpacked(
		forward.x * state.long, right.x * state.wide, 0, place.x,
		forward.y * state.long, right.y * state.wide, 0, place.y,
		slope * state.long, 0, state.tall, place.z,
		0, 0, 0, 1
	)
end

local function setFlow(material, shiftU, shiftV, scale)
	flowShift:SetUnpacked(shiftU % 1, shiftV % 1, 0)
	flowMatrix:Identity()
	flowMatrix:SetScale(Vector(scale or 1, scale or 1, 1))
	flowMatrix:SetTranslation(flowShift)
	material:SetMatrix("$basetexturetransform", flowMatrix)
end

local function setLight(place)
	local light = render.GetLightColor(place + Vector(0, 0, 90))
	local power = Clamp(math.max(light.x, light.y, light.z) ^ LIGHT_GAMMA, MIN_LIGHT, 1)
	tint:SetUnpacked(Clamp(light.x ^ LIGHT_GAMMA, MIN_LIGHT, 1), Clamp(light.y ^ LIGHT_GAMMA, MIN_LIGHT, 1),
		Clamp(light.z ^ LIGHT_GAMMA, MIN_LIGHT, 1))
	tint:Set(LerpVector(LIGHT_NEUTRAL, tint, Vector(power, power, power)))
	tint:Mul(Lerp(Aeris.Weather.GetNight(), 1, NIGHT_LIGHT))
	WATER:SetVector("$color", tint)
	FOAM:SetVector("$color", tint)
end

local lifted = Vector()

local function addGroundVertex(spot, u, v, alpha)
	local pos = spot.pos
	if spot.isSea then
		lifted:Set(pos)
		lifted.z = pos.z + Aeris.Waves.GetPlane(pos.x, pos.y, pos.z - TRAIL_LIFT)
		pos = lifted
	end
	mesh.Position(pos)
	mesh.TexCoord(0, u, v)
	mesh.Color(255, 255, 255, alpha)
	mesh.AdvanceVertex()
end

local function getRowAlpha(wave, index, now)
	local passed = wave.passed[index]
	if not passed then return 0 end

	local age = now - passed
	local ends = math.min((index - 1) / 3, 1) * math.min((#wave.trail - index) / 3, 1)

	return 215 * ends * smoothstep(0, TRAIL_FADE_IN, age) * (1 - smoothstep(0.2, TRAIL_TIME, age))
end

local rowAlpha = {}

local function drawTrail(wave, now)
	local class, rows = wave.class, wave.trail
	local first, last
	for index = 1, #rows do
		rowAlpha[index] = getRowAlpha(wave, index, now)
		if rowAlpha[index] > MIN_ALPHA then first, last = first or index, index end
	end
	if not first then return end

	first, last = math.max(first - 1, 1), math.min(last, #rows - 1)
	local stepU, stepV = class.HalfWidth / 2 / TRAIL_REPEAT, class.PathStep / TRAIL_REPEAT
	local function add(index, column)
		local isEdge = column == 0 or column == TRAIL_COLUMNS
		addGroundVertex(rows[index][column], column * stepU, index * stepV, isEdge and 0 or rowAlpha[index])
	end

	mesh.Begin(MATERIAL_QUADS, (last - first + 1) * TRAIL_COLUMNS)
	for index = first, last do
		for column = 0, TRAIL_COLUMNS - 1 do
			add(index, column)
			add(index + 1, column)
			add(index + 1, column + 1)
			add(index, column + 1)
		end
	end
	mesh.End()
end

local function drawPool(pool, now)
	local timing, age, spots = pool.timing, now - pool.start, pool.spots
	local strength = 235 * (1 - smoothstep(timing.hold, timing.hold + timing.fade, age))
	if strength < MIN_ALPHA then return end

	local radius = Lerp(easeOut(age / timing.grow), timing.small, timing.large)
	local zoom = 1 - 0.18 * easeOut(age / (timing.hold + timing.fade))
	for ix = 0, POOL_CELLS do
		for iy = 0, POOL_CELLS do
			local spot = spots[ix][iy]
			spot.alpha = spot.reach < radius and strength * (1 - smoothstep(0.5, 1, spot.reach / radius)) or 0
		end
	end

	local function add(spot)
		addGroundVertex(spot, spot.u * zoom, spot.v * zoom, spot.alpha)
	end

	local quads = 0
	for ix = 0, POOL_CELLS - 1 do
		local near, far = spots[ix], spots[ix + 1]
		for iy = 0, POOL_CELLS - 1 do
			local a, b, c, d = near[iy], far[iy], far[iy + 1], near[iy + 1]
			a.isShown = a.alpha + b.alpha + c.alpha + d.alpha > MIN_ALPHA
			if a.isShown then quads = quads + 1 end
		end
	end
	if quads == 0 then return end

	mesh.Begin(MATERIAL_QUADS, quads)
	for ix = 0, POOL_CELLS - 1 do
		local near, far = spots[ix], spots[ix + 1]
		for iy = 0, POOL_CELLS - 1 do
			if near[iy].isShown then
				add(near[iy])
				add(far[iy])
				add(far[iy + 1])
				add(near[iy + 1])
			end
		end
	end
	mesh.End()
end

local function drawFroth(layer, amount, now)
	local level = amount * FROTH_LEVELS
	for i = math.max(math.floor(level), 1), math.min(math.ceil(level), FROTH_LEVELS) do
		local froth = FROTH[i]
		froth:SetFloat("$alpha", Clamp(level - i + 1, 0, 1))
		froth:SetVector("$color", tint)
		setFlow(froth, now * 0.06, now * FROTH_FLOW, FROTH_SCALE)
		render.SetMaterial(froth)
		layer:Draw()
	end
end

local function drawBody(wave, state, place, slope, now)
	local frame = math.Round(state.curl * (Shape.Frames - 1)) + 1
	Shape.Build(frame, wave.class.HalfWidth, wave.class.Height)
	setMatrix(wave, state, place, slope)
	cam.PushModelMatrix(waveMatrix)
		WATER:SetFloat("$alpha", state.alpha)
		setFlow(WATER, now * 0.05, now * WATER_FLOW)
		render.OverrideDepthEnable(true, true)
		render.SetMaterial(WATER)
		Shape.Water[frame]:Draw()
		render.OverrideDepthEnable(false, false)
		FOAM:SetFloat("$alpha", state.alpha)
		setFlow(FOAM, -now * 0.04, now * FOAM_FLOW)
		render.SetMaterial(FOAM)
		Shape.Foam[frame]:Draw()
		drawFroth(Shape.Foam[frame], state.froth, now)
	cam.PopModelMatrix()
end

local function drawWave(wave, now)
	local state = getState(wave, now)
	local place, slope = getPlace(wave, state)
	setLight(place)

	FOAM:SetFloat("$alpha", 1)
	setFlow(FOAM, 0, 0)
	render.SetMaterial(FOAM)
	drawTrail(wave, now)
	for _, pool in ipairs(wave.pools) do
		drawPool(pool, now)
	end
	if state.braking < 1 then drawBody(wave, state, place, slope, now) end
end

local function addParticle(image, position, velocity, life, size, endSize, alpha, endAlpha, gravity)
	local particle = emitter:Add(image, position)
	if not particle then return end

	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(endAlpha)
	particle:SetStartSize(size)
	particle:SetEndSize(endSize)
	particle:SetRoll(Rand(0, 360))
	particle:SetGravity(Vector(0, 0, gravity))
	particle:SetColor(255 * tint.x, 255 * tint.y, 255 * tint.z)

	return particle
end

local function addMist(position, velocity, size, life)
	local lifted = position + Vector(0, 0, size * 0.6)
	local foam = addParticle(clump, lifted, velocity, life, size, size * 0.2, 255, 255, -240)
	if foam then
		foam:SetRollDelta(Rand(-2, 2))
		foam:SetAirResistance(60)
	end
	if math.random() > HAZE_CHANCE then return end

	local haze = addParticle(HAZE[math.random(#HAZE)], lifted, velocity * 0.7, life * 1.5, size, size * 3, 90, 0, -60)
	if haze then haze:SetAirResistance(90) end
end

local function addDrop(position, velocity)
	addParticle(drop, position, velocity, Rand(0.5, 1), Rand(3, 9), 0, 255, 255, -640)
end

local function countDue(wave, key, rate)
	local due = (wave.due[key] or 0) + rate * FrameTime()
	wave.due[key] = due % 1

	return math.floor(due)
end

local function boil(wave, state)
	local power = 1 - smoothstep(0.45, 1, state.rise)
	for _ = 1, countDue(wave, "boil", BOIL_RATE * power) do
		local side = Rand(-1, 1) * state.wide
		local spot = waveMatrix * Vector(Rand(-90, 70), side * wave.class.HalfWidth / state.wide, 4)
		local lift = Vector(0, 0, Rand(140, 380) * (1 - 0.5 * math.abs(side)))
		addDrop(spot, lift + wave.right * side * 90 + wave.forward * Rand(-40, 120))
		if math.random() < 0.6 then addMist(spot, lift * 0.45 + wave.right * side * 60, Rand(9, 24), Rand(0.45, 0.8)) end
	end
end

local function spray(wave, state)
	local class, forward = wave.class, wave.forward
	local power = smoothstep(0.35, 0.9, state.rise) * (1 - smoothstep(0.1, 0.5, state.braking))
	for _ = 1, countDue(wave, "lip", LIP_RATE * power) do
		local lip = waveMatrix * Shape.GetPoint(Rand(-0.9, 0.9), LIP_PART, state.curl, class.HalfWidth, class.Height)
		addDrop(lip, forward * Rand(380, 760) + wave.right * Rand(-60, 60) + Vector(0, 0, Rand(20, 190)))
		if math.random() < 0.45 then addMist(lip, forward * Rand(250, 420), Rand(9, 20), Rand(0.4, 0.7)) end
	end
	for _ = 1, countDue(wave, "toe", TOE_RATE * power) do
		local toe = waveMatrix * Vector(Rand(20, 75), Rand(-0.9, 0.9) * class.HalfWidth, 6)
		addMist(toe, forward * Rand(300, 520) + Vector(0, 0, Rand(20, 90)), Rand(10, 24), Rand(0.35, 0.6))
	end
end

local function splash(wave, state)
	local power = sin(math.pi * Clamp(math.Remap(state.braking, SPLASH_FROM, SPLASH_TO, 0, 1), 0, 1))
	for _ = 1, countDue(wave, "splash", SPLASH_RATE * power) do
		local side = Rand(-1, 1)
		local spot = waveMatrix * Vector(Rand(20, 120), side * wave.class.HalfWidth, 4)
		local push = wave.forward * Rand(120, 460) + wave.right * side * 130
		addDrop(spot, push + Vector(0, 0, Rand(160, 460) * (1 - 0.4 * side ^ 2)))
		if math.random() < 0.5 then
			addMist(spot, push * 0.8 + Vector(0, 0, Rand(40, 190)), Rand(10, 30), Rand(0.6, 1.1))
		end
	end
end

local function updateMarks(wave, state, place, now)
	for index = #wave.passed + 1, math.min(math.floor(state.travel / wave.class.PathStep) + 1, #wave.trail) do
		wave.passed[index] = now
	end
	if state.braking >= POOL_END_AT and not wave.hasSettled then
		wave.hasSettled = true
		buildPool(wave, wave.class.GetPathPoint(wave.class, wave.path, state.travel), now, POOL_END)
	end
	if state.braking >= SPLASH_SOUND_AT and not wave.hasCrashed then
		wave.hasCrashed = true
		sound.Play(CRASH_SOUND:format(math.random(6)), place, CRASH_LEVEL, math.random(90, 105))
	end
end

local function updateWave(wave, now, isNear)
	local state = getState(wave, now)
	local place, slope = getPlace(wave, state)
	updateMarks(wave, state, place, now)
	if not isNear or state.braking >= 1 then return end

	setMatrix(wave, state, place, slope)
	boil(wave, state)
	spray(wave, state)
	splash(wave, state)
end

hook.Add("Think", "aeris/tidal-wave/update", function()
	if #waves == 0 then
		if emitter then
			emitter:Finish()
			emitter = nil
		end

		return
	end
	if FrameTime() <= 0 then return end

	local now, eye = CurTime(), EyePos()
	emitter = emitter or ParticleEmitter(eye)
	for index = #waves, 1, -1 do
		local wave = waves[index]
		if now > wave.finish + SETTLE_TIME then
			table.remove(waves, index)
		else
			updateWave(wave, now, wave.path[1]:DistToSqr(eye) < SPRAY_DISTANCE ^ 2)
		end
	end
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/tidal-wave/draw", function(bDepth, bSkybox, bSkybox3D)
	if #waves == 0 or bDepth or bSkybox or bSkybox3D then return end

	local now, eye = CurTime(), EyePos()
	table.sort(waves, function(first, second)
		return first.path[1]:DistToSqr(eye) > second.path[1]:DistToSqr(eye)
	end)
	for _, wave in ipairs(waves) do
		if wave.path[1]:DistToSqr(eye) < VIEW_DISTANCE ^ 2 then drawWave(wave, now) end
	end
end)

