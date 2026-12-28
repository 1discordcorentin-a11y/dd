-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_eruption.lua
local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config.Eruption
local CRATERS = Biomes.Map and Biomes.Map.Craters or {}

local GRAVITY = 600
local LATE_LIMIT = 1
local SHAKE_DELAY = 0.4
local SHAKE_DISTANCE = 3200
local LIGHT_INDEX = 50900
local LIGHT_DISTANCE = 3500
local TRAIL_DISTANCE = 5000
local ROCK_DISTANCE = 3500
local ASH_DISTANCE = 4500
local ASH_TIME = 10
local COOLING_TIME = 7
local TRAIL_POINTS, TRAIL_STEP = 7, 0.05
local GLOW_CENTER = 0.5
local LANDING_HEIGHT = 1500
local ROCK_MODEL = "models/props_junk/rock001a.mdl"

local GLOW = Biomes.Glow
local FLAME = "effects/fire_cloud1"
local FLAKES = {"effects/fleck_ash1", "effects/fleck_ash2", "effects/fleck_ash3"}
local SMOKES = {
	"particle/smokesprites_0001",
	"particle/smokesprites_0004",
	"particle/smokesprites_0007",
	"particle/smokesprites_0010",
}
local RUMBLES = "ambient/levels/caves/rumble%d.wav"
local BLASTS = {
	"ambient/explosions/explode_1.wav",
	"ambient/explosions/explode_5.wav",
	"ambient/explosions/explode_9.wav",
}
local IMPACTS = "physics/concrete/boulder_impact_hard%d.wav"

local Spawn, Push, Count = Biomes.Spawn, Biomes.Push, Biomes.Count
local Rand, Clamp, sin, cos = math.Rand, math.Clamp, math.sin, math.cos

local current, rock
local nextShake = 0
local point, normal = Vector(), Vector(0, 0, 1)
local color = Color(255, 255, 255)

local function pick(list)
	return list[math.random(#list)]
end

local function isOnTerrain(pos)
	for index in ipairs(Aeris.Duel:GetTerrains()) do
		if Aeris.Duel:IsInTerrain(index, pos, CONFIG.TerrainMargin) then return true end
	end

	return false
end

local function makeBomb(crater, seed, index)
	local function roll(name, low, high)
		return util.SharedRandom("aeris/biomes/bomb-" .. name .. index, low, high, seed)
	end

	local yaw = math.rad(roll("yaw", 0, 360))
	local distance = crater.radius * 1.5 + roll("distance", 150, 750) * math.sqrt(crater.size)
	local x, y = crater.pos.x + cos(yaw) * distance, crater.pos.y + sin(yaw) * distance
	local trace = util.TraceLine({
		start = Vector(x, y, crater.pos.z + LANDING_HEIGHT),
		endpos = Vector(x, y, crater.pos.z - LANDING_HEIGHT * 2),
		mask = MASK_SOLID_BRUSHONLY,
	})
	if trace.StartSolid or trace.HitSky or trace.Hit == false or isOnTerrain(trace.HitPos) then return end

	local height = crater.rim + roll("height", 350, 800) * math.sqrt(crater.size)
	local drop = trace.HitPos.z - crater.pos.z
	if drop > height * 0.7 then return end

	local rise = math.sqrt(2 * GRAVITY * height)
	local flight = (rise + math.sqrt(rise * rise - 2 * GRAVITY * drop)) / GRAVITY

	return {
		launch = CONFIG.Warning + roll("launch", 0, CONFIG.Burst * 0.75),
		flight = flight,
		vx = cos(yaw) * distance / flight,
		vy = sin(yaw) * distance / flight,
		vz = rise,
		size = roll("size", 1.6, 3.4) * math.sqrt(crater.size),
		pos = trace.HitPos + trace.HitNormal * 3,
		normal = trace.HitNormal,
		spin = Angle(yaw * 90, 0, 0),
	}
end

local function boom(crater, level, pitch)
	Biomes.PlaySound(pick(BLASTS), crater.pos, level, pitch, 1)
end

local function rumble(crater)
	Biomes.PlaySound(RUMBLES:format(math.random(3)), crater.pos, 120, math.random(70, 90), 1)
end

local function spawnRing(crater)
	local z = crater.pos.z + crater.rim + 20
	local shade = 70 * Biomes.Shade
	for i = 1, 26 do
		local yaw = math.rad(i / 26 * 360)
		local x, y = cos(yaw), sin(yaw)
		local particle = Spawn(pick(SMOKES), crater.pos.x + x * crater.radius, crater.pos.y + y * crater.radius, z,
			Rand(2, 3), 120, 0, 60 * crater.size, 210 * crater.size)
		if particle then
			Push(particle, x * 420, y * 420, 40)
			particle:SetAirResistance(90)
			particle:SetColor(shade * 1.2, shade, shade * 0.9)
		end
	end
end

local CUES = {
	{time = 0, run = rumble},
	{time = 3, run = rumble},
	{
		time = CONFIG.Warning,
		run = function(crater)
			boom(crater, 140, 70)
			spawnRing(crater)
		end,
	},
	{time = CONFIG.Warning + 1.2, run = rumble},
	{time = CONFIG.Warning + 4, run = function(crater) boom(crater, 130, 85) end},
	{time = CONFIG.Warning + 7, run = rumble},
	{time = CONFIG.Warning + 9, run = function(crater) boom(crater, 125, 95) end},
	{time = CONFIG.Warning + 14, run = rumble},
}

local function getForce(age)
	local time = age - CONFIG.Warning
	if time < 0 or time > CONFIG.Burst then return 0 end

	local fade = Clamp((CONFIG.Burst - time) / 4, 0, 1)

	return fade * (0.7 + 0.3 * math.abs(cos(time * 0.9)))
end

local function getSmoke(age)
	if age < CONFIG.Warning then return 0.35 * age / CONFIG.Warning end

	local calm = CONFIG.Duration - CONFIG.Warning - CONFIG.Burst

	return Clamp((CONFIG.Duration - age) / calm, 0, 1)
end

local function updateSmoke(crater, age)
	local pos, size = crater.pos, crater.size
	local shade = Biomes.Shade
	local force = getForce(age)
	local lift = 190 + 260 * force
	for _ = 1, Count(10 * getSmoke(age)) do
		local spread = crater.radius * 0.45
		local particle = Spawn(pick(SMOKES), pos.x + Rand(-spread, spread), pos.y + Rand(-spread, spread),
			pos.z + crater.rim * 0.6, Rand(6, 9), 215, 0, Rand(60, 95) * size, Rand(230, 330) * size)
		if particle then
			Push(particle, Biomes.WindX * 45 + Rand(-40, 40), Biomes.WindY * 45 + Rand(-40, 40),
				(lift + Rand(0, 120)) * math.sqrt(size))
			particle:SetAirResistance(14)
			particle:SetRoll(Rand(0, 360))
			particle:SetRollDelta(Rand(-0.25, 0.25))
			local tone = Rand(44, 70) * shade
			particle:SetColor(tone + 34 * force, tone * 0.88 + 9 * force, tone * 0.84)
		end
	end
end

local function updateFountain(crater, force)
	local pos, size = crater.pos, crater.size
	local reach = math.sqrt(2 * GRAVITY * (crater.rim + 620 * math.sqrt(size)))
	local rise = reach / GRAVITY
	local spread = crater.radius * 0.25
	for _ = 1, Count(95 * force) do
		local yaw, power = Rand(0, math.pi * 2), Rand(0.55, 1)
		local wide = Rand(20, 210) * math.sqrt(size)
		local particle = Spawn(GLOW, pos.x + Rand(-spread, spread), pos.y + Rand(-spread, spread), pos.z,
			rise * Rand(0.9, 1.5), 255, 120, Rand(9, 24) * size, 5)
		if particle then
			Push(particle, cos(yaw) * wide, sin(yaw) * wide, reach * power, GRAVITY)
			particle:SetStartLength(Rand(26, 60) * size)
			particle:SetEndLength(12)
			particle:SetColor(255, Rand(95, 165), Rand(20, 50))
		end
	end
	for _ = 1, Count(24 * force) do
		local particle = Spawn(FLAME, pos.x + Rand(-spread, spread), pos.y + Rand(-spread, spread), pos.z,
			rise * Rand(0.55, 0.9), 240, 0, Rand(75, 120) * size, Rand(25, 45) * size)
		if particle then
			Push(particle, Rand(-50, 50), Rand(-50, 50), reach * Rand(0.6, 1.05), GRAVITY * 0.6)
			particle:SetRoll(Rand(0, 360))
			particle:SetColor(255, 170, 90)
		end
	end
end

local function updateAsh(age)
	if Biomes.IsBusy or age < CONFIG.Warning + 3 or age > CONFIG.Duration + ASH_TIME * 0.5 then return end

	for _ = 1, Count(16) do
		local column = Biomes.PickColumn()
		if not column then return end

		local particle = Spawn(pick(FLAKES), column.x, column.y, column.z - Rand(0, 330), 5, 210, 0, Rand(1.2, 2.6), 1)
		if particle then
			local tone = Rand(90, 150) * Biomes.Shade
			Push(particle, Biomes.WindX * 40 + Rand(-20, 20), Biomes.WindY * 40 + Rand(-20, 20), Rand(-75, -45))
			particle:SetRoll(Rand(0, 360))
			particle:SetRollDelta(Rand(-2, 2))
			particle:SetColor(tone, tone, tone)
		end
	end
end

local function setBombPoint(crater, bomb, time)
	local pos = crater.pos
	point:SetUnpacked(pos.x + bomb.vx * time, pos.y + bomb.vy * time,
		pos.z + bomb.vz * time - GRAVITY * 0.5 * time * time)
end

local function land(bomb)
	local pos = bomb.pos
	for _ = 1, 6 do
		local particle = Spawn(pick(SMOKES), pos.x, pos.y, pos.z + 10, Rand(1, 1.8), 130, 0, 18 * bomb.size, 50 * bomb.size)
		if particle then
			local tone = 85 * Biomes.Shade
			Push(particle, Rand(-110, 110), Rand(-110, 110), Rand(30, 120))
			particle:SetAirResistance(80)
			particle:SetColor(tone, tone * 0.9, tone * 0.85)
		end
	end
	for _ = 1, 9 do
		local particle = Spawn(GLOW, pos.x, pos.y, pos.z + 6, Rand(0.6, 1.2), 255, 0, 3 * bomb.size, 1)
		if particle then
			Push(particle, Rand(-190, 190), Rand(-190, 190), Rand(140, 330), GRAVITY)
			particle:SetStartLength(8 * bomb.size)
			particle:SetColor(255, 140, 40)
		end
	end
	Biomes.PlaySound(IMPACTS:format(math.random(4)), pos, 95, math.random(70, 90), 0.8)
end

local function updateBombs(crater, age, eye)
	for _, bomb in ipairs(current.bombs) do
		local time = age - bomb.launch
		if time > bomb.flight then
			if not bomb.hasLanded and time - bomb.flight < LATE_LIMIT then land(bomb) end
			bomb.hasLanded = true
		elseif time > 0 and bomb.pos:DistToSqr(eye) < TRAIL_DISTANCE * TRAIL_DISTANCE and Count(12) > 0 then
			setBombPoint(crater, bomb, time)
			local particle = Spawn(pick(SMOKES), point.x, point.y, point.z, 1.6, 120, 0, 7 * bomb.size, 24 * bomb.size)
			if particle then
				local tone = 60 * Biomes.Shade
				particle:SetColor(tone + 15, tone, tone)
			end
		end
	end
end

local function updateShake(crater, age, force, eye)
	if Biomes.IsBusy or Biomes.IsOutdoor ~= true or CurTime() < nextShake then return end

	nextShake = CurTime() + SHAKE_DELAY
	local near = 1 - eye:Distance(crater.pos) / SHAKE_DISTANCE
	local power = math.max(force, age < CONFIG.Warning and 0.5 * age / CONFIG.Warning or 0)
	if near <= 0 or power <= 0 then return end

	util.ScreenShake(eye, 1.6 * near * power, 14, SHAKE_DELAY * 2, 64, true)
end

local function updateLight(crater, force, eye)
	if force <= 0 or eye:DistToSqr(crater.pos) > LIGHT_DISTANCE * LIGHT_DISTANCE then return end

	local light = DynamicLight(LIGHT_INDEX)
	if not light then return end

	light.pos = crater.pos + normal * (crater.rim + 160)
	light.r, light.g, light.b = 255, 110, 35
	light.brightness = 3 * force
	light.size = 900 * math.sqrt(crater.size)
	light.decay = 1000
	light.dietime = CurTime() + 0.3
end

local function prepare()
	current.bombs, current.cue = {}, 1
	local crater = current.crater
	for index = 1, math.Round(math.min(5 + crater.size * 4, CONFIG.MaxBombs)) do
		current.bombs[#current.bombs + 1] = makeBomb(crater, current.seed, index)
	end
end

local function playCues(crater, age)
	local cue = CUES[current.cue]
	while cue and age >= cue.time do
		if age - cue.time < LATE_LIMIT then cue.run(crater) end
		current.cue = current.cue + 1
		cue = CUES[current.cue]
	end
end

function Biomes.UpdateEruption(eye)
	if not current then return end

	local age = CurTime() - current.start
	if age < 0 then return end
	if age > CONFIG.Duration + ASH_TIME then
		current = nil

		return
	end

	local crater = current.crater
	local distSqr = eye:DistToSqr(crater.pos)
	if distSqr > CONFIG.ViewDistance * CONFIG.ViewDistance then return end

	if not current.bombs then prepare() end
	local force = getForce(age)
	playCues(crater, age)
	updateSmoke(crater, age)
	updateFountain(crater, force)
	updateBombs(crater, age, eye)
	updateLight(crater, force, eye)
	updateShake(crater, age, force, eye)
	if distSqr < ASH_DISTANCE * ASH_DISTANCE then updateAsh(age) end
end

local function drawTrail(crater, bomb, time)
	render.SetMaterial(GLOW)
	render.StartBeam(TRAIL_POINTS)
	for i = 0, TRAIL_POINTS - 1 do
		setBombPoint(crater, bomb, math.max(time - i * TRAIL_STEP, 0))
		local part = 1 - i / (TRAIL_POINTS - 1)
		color:SetUnpacked(255 * part, 120 * part, 30 * part, 255)
		render.AddBeam(point, 15 * bomb.size * part, GLOW_CENTER, color)
	end
	render.EndBeam()
end

local function drawRock(bomb, time)
	if not IsValid(rock) then
		rock = ClientsideModel(ROCK_MODEL, RENDERGROUP_OPAQUE)
		if not IsValid(rock) then return end

		rock:SetNoDraw(true)
	end

	bomb.spin.p = time * 260
	rock:SetModelScale(bomb.size)
	rock:SetPos(point)
	rock:SetAngles(bomb.spin)
	rock:SetupBones()
	render.SetColorModulation(2.2, 0.75, 0.35)
	rock:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

local function drawFlying(crater, bomb, time, eye)
	drawTrail(crater, bomb, time)
	setBombPoint(crater, bomb, time)
	if point:DistToSqr(eye) < ROCK_DISTANCE * ROCK_DISTANCE then drawRock(bomb, time) end

	color:SetUnpacked(255, 130, 45, 255)
	render.SetMaterial(GLOW)
	render.DrawSprite(point, 52 * bomb.size, 52 * bomb.size, color)
end

local function drawLanded(bomb, time)
	local heat = 1 - time / COOLING_TIME
	if heat <= 0 then return end

	color:SetUnpacked(255 * heat, 135 * heat ^ 1.5, 40 * heat ^ 2, 255)
	render.SetMaterial(GLOW)
	render.DrawQuadEasy(bomb.pos, bomb.normal, 80 * bomb.size, 80 * bomb.size, color, 0)
end

local function drawBombs(crater, age, eye)
	for _, bomb in ipairs(current.bombs) do
		local time = age - bomb.launch
		if time > bomb.flight then
			drawLanded(bomb, time - bomb.flight)
		elseif time > 0 then
			drawFlying(crater, bomb, time, eye)
		end
	end
end

local function drawGlow(crater, force)
	if force <= 0 then return end

	local power = force * (0.55 + 0.45 * Biomes.Night) * Rand(0.92, 1)
	local size = 1100 * crater.size
	point:SetUnpacked(crater.pos.x, crater.pos.y, crater.pos.z + crater.rim + 90 * crater.size)
	color:SetUnpacked(255 * power, 95 * power, 25 * power, 255)
	render.SetMaterial(GLOW)
	render.DrawSprite(point, size, size, color)
end

function Biomes.DrawEruption(eye)
	if not current or not current.bombs then return end

	local age = CurTime() - current.start
	local crater = current.crater
	if eye:DistToSqr(crater.pos) > CONFIG.ViewDistance * CONFIG.ViewDistance then return end

	drawGlow(crater, getForce(age))
	drawBombs(crater, age, eye)
end

function Biomes.StopEruption()
	if IsValid(rock) then rock:Remove() end
end

net.Receive("Aeris.Biomes:Eruption", function()
	local crater = CRATERS[net.ReadUInt(5)]
	local seed, start = net.ReadUInt(16), net.ReadFloat()
	current = crater and {crater = crater, seed = seed, start = start}
end)

