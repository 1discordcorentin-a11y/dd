-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/client/cl_effects.lua
local Surf = Aeris.Surf

local MIST = "particle/particle_smokegrenade"
local DROP = "effects/splash2"
local COLOR = Color(240, 248, 255)
local GRAVITY = Vector(0, 0, -520)
local MAX_DISTANCE_SQR = 3500 * 3500
local TICK = 0.03
local TRAIL_SPEED, FULL_SPEED = 90, 480
local CARVE_LEAN = 7
local FULL_LEAN = 26
local TAIL, RAIL = -40, 11
local LANDING_DROPS = 26
local GLIDE_SOUND = "vehicles/airboat/pontoon_fast_water_loop1.wav"
local LANDING_SOUNDS = {"ambient/water/water_splash1.wav", "ambient/water/water_splash2.wav"}
local GLIDE_VOLUME, LANDING_VOLUME = 0.32, 0.5
local SOUND_LEVEL = 68

local emitter

local function add(material, pos, velocity, size, alpha, life)
	if IsValid(emitter) == false then emitter = ParticleEmitter(pos) end

	emitter:SetPos(pos)
	local particle = emitter:Add(material, pos)
	if not particle then return end

	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(0)
	particle:SetStartSize(size * 0.35)
	particle:SetEndSize(size)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-1, 1))
	particle:SetColor(COLOR.r, COLOR.g, COLOR.b)

	return particle
end

local function addMist(pos, velocity, size, alpha)
	local mist = add(MIST, pos, velocity, size, alpha, math.Rand(0.28, 0.5))
	if mist then mist:SetAirResistance(90) end
end

local function addDrop(pos, velocity, size)
	local drop = add(DROP, pos, velocity, size, 230, math.Rand(0.4, 0.75))
	if drop then drop:SetGravity(GRAVITY) end
end

local function sprayTail(state, strength)
	local offset = Vector(TAIL + math.Rand(-10, 6), math.Rand(-8, 8), -2)
	local pos = LocalToWorld(offset, angle_zero, state.pos, state.angles)
	local back = -state.forward * math.Rand(20, 60) * strength
	local size = math.Rand(12, 24) * strength
	addMist(pos, back + state.right * math.Rand(-55, 55) + vector_up * math.Rand(5, 35) * strength, size, 45 * strength)
	if strength > 0.45 then
		addDrop(pos, back + state.right * math.Rand(-60, 60) + vector_up * math.Rand(60, 130) * strength, 5)
	end
end

local function sprayRail(state, strength)
	local side = state.lean > 0 and 1 or -1
	for _ = 1, 3 do
		local offset = Vector(math.Rand(TAIL, 0), side * RAIL, 0)
		local pos = LocalToWorld(offset, angle_zero, state.pos, state.angles)
		local out = -state.right * side * math.Rand(90, 190) * strength + state.forward * state.speed * 0.35
		addDrop(pos, out + vector_up * math.Rand(90, 210) * strength, math.Rand(5, 11))
		addMist(pos, out * 0.7 + vector_up * math.Rand(40, 110) * strength, math.Rand(18, 34), 80 * strength)
	end
end

local function splash(state)
	for i = 1, LANDING_DROPS do
		local turn = i / LANDING_DROPS * math.pi * 2
		local out = state.forward * math.cos(turn) + state.right * math.sin(turn)
		local pos = state.pos + state.forward * math.cos(turn) * 34 + state.right * math.sin(turn) * RAIL
		local velocity = out * math.Rand(50, 120) + state.forward * state.speed * 0.4
		addDrop(pos, velocity + vector_up * math.Rand(90, 190), math.Rand(6, 11))
		if i % 2 == 0 then addMist(pos, velocity + vector_up * 40, 30, 130) end
	end
	local path = LANDING_SOUNDS[math.random(#LANDING_SOUNDS)]
	sound.Play(path, state.pos, SOUND_LEVEL, math.random(100, 120), LANDING_VOLUME)
end

local function updateSound(ply, state)
	if not state.sound then
		state.sound = CreateSound(ply, GLIDE_SOUND)
		state.sound:SetSoundLevel(SOUND_LEVEL)
		state.sound:PlayEx(0, 100)
	end

	local strength = state.isAfloat and math.Clamp(state.speed / FULL_SPEED, 0, 1) or 0
	state.sound:ChangeVolume(strength * GLIDE_VOLUME, 0.1)
	state.sound:ChangePitch(85 + strength * 45, 0.1)
end

function Surf:PlayEffects(ply, state)
	if CurTime() < state.nextEffect then return end

	state.nextEffect = CurTime() + TICK
	updateSound(ply, state)
	if state.pos:DistToSqr(EyePos()) > MAX_DISTANCE_SQR then return end

	if state.isAfloat and state.wasAfloat == false then splash(state) end
	state.wasAfloat = state.isAfloat
	if state.isAfloat == false or state.speed < TRAIL_SPEED then return end

	sprayTail(state, math.Clamp(state.speed / FULL_SPEED, 0.2, 1))
	local lean = math.abs(state.lean)
	if lean > CARVE_LEAN then sprayRail(state, math.Clamp(lean / FULL_LEAN, 0.3, 1)) end
end

function Surf:StopEffects(state)
	if state.sound then state.sound:Stop() end
end

