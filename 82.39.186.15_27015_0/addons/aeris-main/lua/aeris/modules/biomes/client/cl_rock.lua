-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_rock.lua
local Biomes = Aeris.Biomes
local MAP = Biomes.Map

local BATS = 42
local FLIGHT_PERIOD, FLIGHT_TIME = 60, 30
local BAT_DELAY = 0.13
local BAT_SIZE = 12
local BAT_NIGHT = 0.4
local BAT_DISTANCE = 6000
local FALL_PERIOD, FALL_PHASE = 110, 37
local FALL_DISTANCE = 3600
local FALL_WAVES, FALL_DELAY = 6, 0.16
local SQUEAKS = "ambient/creatures/rats%d.wav"
local ROCKS = "ambient/materials/rock%d.wav"
local BOULDERS = "physics/concrete/boulder_impact_hard%d.wav"
local CHIPS = {"effects/fleck_cement1", "effects/fleck_cement2"}
local DUSTS = {"particle/smokesprites_0003", "particle/smokesprites_0006", "particle/smokesprites_0009"}
local GOLDEN_ANGLE = 2.39996
local GRAVITY = 600
local BOUNCE = 0.35

local Spawn, Push = Biomes.Spawn, Biomes.Push
local Rand, sin, cos = math.Rand, math.sin, math.cos

local scene = {}
local flocks, falls = {}, {}
local body, left, right, tail = Vector(), Vector(), Vector(), Vector()

for index, cave in ipairs(MAP and MAP.Caves or {}) do
	flocks[index] = {cave = cave, offset = index * FLIGHT_PERIOD / 3, turn = index % 2 == 0 and 1 or -1, start = 0}
end

local function dropRocks(cliff)
	local pos, dir = cliff.pos, cliff.dir
	for _ = 1, 7 do
		local across = Rand(-90, 90)
		local x, y = pos.x + dir.x * 110 + dir.y * across, pos.y + dir.y * 110 + dir.x * across
		local particle = Spawn(CHIPS[math.random(#CHIPS)], x, y, pos.z + 10, 5, 255, 255, Rand(12, 34), 12)
		if particle then
			local tone = Rand(150, 205) * Biomes.Shade
			Push(particle, dir.x * Rand(70, 190), dir.y * Rand(70, 190), Rand(-60, 60), GRAVITY)
			particle:SetRoll(Rand(0, 360))
			particle:SetRollDelta(Rand(-9, 9))
			particle:SetCollide(true)
			particle:SetBounce(BOUNCE)
			particle:SetColor(tone, tone * 0.72, tone * 0.5)
		end
	end
	for _ = 1, 3 do
		local across = Rand(-90, 90)
		local particle = Spawn(DUSTS[math.random(#DUSTS)], pos.x + dir.x * 120 + dir.y * across,
			pos.y + dir.y * 120 + dir.x * across, pos.z - Rand(0, 60), Rand(3, 5), 190, 0, Rand(50, 80), Rand(190, 290))
		if particle then
			local tone = 205 * Biomes.Shade
			Push(particle, dir.x * Rand(30, 90), dir.y * Rand(30, 90), Rand(-260, -90))
			particle:SetAirResistance(35)
			particle:SetRoll(Rand(0, 360))
			particle:SetColor(tone, tone * 0.76, tone * 0.56)
		end
	end
end

local function startFall(cliff)
	Biomes.PlaySound(ROCKS:format(math.random(5)), cliff.pos, 100, math.random(75, 95), 0.8)
	timer.Create("aeris/biomes/rockfall", FALL_DELAY, FALL_WAVES, function()
		if scene.IsActive then dropRocks(cliff) end
	end)
	timer.Simple(1.5, function()
		Biomes.PlaySound(BOULDERS:format(math.random(4)), cliff.pos, 95, math.random(80, 100), 0.7)
	end)
end

function scene.Refresh(eye)
	scene.IsActive = true
	for index, cliff in ipairs(MAP.Cliffs) do
		local turn = math.floor((CurTime() + index * FALL_PHASE) / FALL_PERIOD)
		local isNew = falls[index] and falls[index] ~= turn
		falls[index] = turn
		if isNew and Biomes.IsBusy == false and cliff.pos:DistToSqr(eye) < FALL_DISTANCE * FALL_DISTANCE then
			startFall(cliff)
		end
	end
end

function scene.Stop()
	scene.IsActive = false
end

function scene.Update(eye)
	for _, flock in ipairs(flocks) do
		local time = (CurTime() + flock.offset) % FLIGHT_PERIOD
		local isOut = Biomes.Night > BAT_NIGHT and time < FLIGHT_TIME + BATS * BAT_DELAY
		flock.isVisible = isOut and flock.cave.pos:DistToSqr(eye) < BAT_DISTANCE * BAT_DISTANCE
		if flock.isVisible and time < 1 and CurTime() - flock.start > FLIGHT_TIME then
			flock.start = CurTime()
			Biomes.PlaySound(SQUEAKS:format(math.random(4)), flock.cave.pos, 90, math.random(140, 160), 0.6)
		end
	end
end

local function getBatPoint(flock, index, part)
	local cave = flock.cave
	local seed = index * GOLDEN_ANGLE
	local spiral = math.max(part - 0.12, 0)
	local radius = 60 * sin(seed) + spiral * (420 + 420 * cos(seed * 3))
	local yaw = seed * 0.35 + spiral * 13 * flock.turn
	local out = 1100 * math.min(part * 2.2, 1) + 900 * part

	return cave.pos.x + cave.dir.x * out + cos(yaw) * radius,
		cave.pos.y + cave.dir.y * out + sin(yaw) * radius,
		cave.pos.z + 1500 * part * part + 420 * part + 40 * sin(seed * 5 + part * 40)
end

local function addWing(tip, red, green, blue)
	mesh.Position(body)
	mesh.Color(red, green, blue, 255)
	mesh.AdvanceVertex()
	mesh.Position(tip)
	mesh.Color(red, green, blue, 255)
	mesh.AdvanceVertex()
	mesh.Position(tail)
	mesh.Color(red, green, blue, 255)
	mesh.AdvanceVertex()
end

local function addBat(flock, index, time)
	local part = math.Clamp((time - index * BAT_DELAY) / FLIGHT_TIME, 0, 1)
	local x, y, z = getBatPoint(flock, index, part)
	local nextX, nextY = getBatPoint(flock, index, part + 0.004)
	local dx, dy = nextX - x, nextY - y
	local length = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
	local size = BAT_SIZE * math.min(part * 30, (1 - part) * 8, 1)
	dx, dy = dx / length * size, dy / length * size
	local flap = sin(time * 21 + index * 1.7) * size * 0.8
	body:SetUnpacked(x + dx * 0.5, y + dy * 0.5, z)
	tail:SetUnpacked(x - dx * 0.45, y - dy * 0.45, z)
	left:SetUnpacked(x - dy * 1.5, y + dx * 1.5, z + flap)
	right:SetUnpacked(x + dy * 1.5, y - dx * 1.5, z + flap)
	addWing(left, 16, 12, 20)
	addWing(right, 24, 18, 30)
end

function scene.Draw()
	for _, flock in ipairs(flocks) do
		if flock.isVisible then
			local time = (CurTime() + flock.offset) % FLIGHT_PERIOD
			render.SetMaterial(Biomes.Paint)
			mesh.Begin(MATERIAL_TRIANGLES, BATS * 2)
			for index = 1, BATS do addBat(flock, index, time) end
			mesh.End()
		end
	end
end

Biomes.Scenes.roche = scene

