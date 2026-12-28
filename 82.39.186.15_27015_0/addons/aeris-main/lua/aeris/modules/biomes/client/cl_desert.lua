-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_desert.lua
local Biomes = Aeris.Biomes
local MAP = Biomes.Map

local VIEW_DISTANCE, VIEW_FADE = 6000, 1200
local CYCLE, LIFE, FADE = 80, 62, 6
local ORBIT_NARROW, ORBIT_SPEED = 0.8, 60
local BACK_REACH = 380
local GROUND_DELAY, GROUND_REACH = 0.2, 500
local DRIFT_RATE = 9
local FOOT_RATE, FOOT_GAMMA = 18, 0.7
local WHISTLE_DELAY, WHISTLE_DISTANCE = 3.5, 1800

local SMOKES = {"particle/smokesprites_0003", "particle/smokesprites_0006", "particle/smokesprites_0009"}
local DUST = "particle/particle_noisesphere"
local WHISTLES = "ambient/wind/wind_moan%d.wav"
local WHISTLE_VARIANTS = {1, 2, 4}

local Spawn, Push, Count = Biomes.Spawn, Biomes.Push, Biomes.Count
local Rand, sin, cos = math.Rand, math.sin, math.cos

local scene = {}
local whirls = {}
local nextWhistle = 0
local spot = Vector()
local groundStart, groundEnd, groundTrace = Vector(), Vector(), {}
local groundQuery = {start = groundStart, endpos = groundEnd, mask = MASK_SOLID_BRUSHONLY, output = groundTrace}

for index, dune in ipairs(MAP and MAP.Dunes or {}) do
	whirls[index] = {
		center = dune.pos, orbit = dune.orbit, turn = ORBIT_SPEED / dune.orbit * (index % 2 == 0 and 1 or -1),
		x = dune.pos.x, y = dune.pos.y, z = dune.pos.z, ground = dune.pos.z, power = 0, nextGround = 0,
		offset = index * CYCLE * 0.37,
	}
end

local function updateDrift(eye)
	for _ = 1, Count(DRIFT_RATE) do
		local column = Biomes.PickColumn()
		if not column then return end

		local particle = Spawn(SMOKES[math.random(#SMOKES)], column.x, column.y, eye.z - Rand(20, 75), 2.2, 34, 0,
			Rand(18, 34), Rand(50, 80))
		if particle then
			local shade = Biomes.Shade
			Push(particle, Biomes.WindX * 330, Biomes.WindY * 330, Rand(-6, 14))
			particle:SetStartLength(110)
			particle:SetEndLength(260)
			particle:SetColor(232 * shade, 196 * shade, 140 * shade)
		end
	end
end

local function updateGround(whirl)
	if CurTime() < whirl.nextGround then return end

	whirl.nextGround = CurTime() + GROUND_DELAY
	groundStart:SetUnpacked(whirl.x, whirl.y, whirl.center.z + GROUND_REACH)
	groundEnd:SetUnpacked(whirl.x, whirl.y, whirl.center.z - GROUND_REACH)
	util.TraceLine(groundQuery)
	if groundTrace.Hit and groundTrace.StartSolid == false then whirl.ground = groundTrace.HitPos.z end
end

local function whistle(whirl, eye)
	if CurTime() < nextWhistle then return end

	spot:SetUnpacked(whirl.x, whirl.y, whirl.z + 100)
	if spot:DistToSqr(eye) > WHISTLE_DISTANCE * WHISTLE_DISTANCE then return end

	nextWhistle = CurTime() + WHISTLE_DELAY
	local path = WHISTLES:format(WHISTLE_VARIANTS[math.random(#WHISTLE_VARIANTS)])
	Biomes.PlaySound(path, spot, 85, math.random(115, 135), 0.45)
end

local function updateWhirl(whirl, eye)
	local time = (CurTime() + whirl.offset) % CYCLE
	local power = math.Clamp(math.min(time, LIFE - time) / FADE, 0, 1)
	local reach = math.Clamp((VIEW_DISTANCE - whirl.center:Distance(eye)) / VIEW_FADE, 0, 1)
	whirl.power = power * reach * Biomes.Fade
	if whirl.power <= 0 then return end

	local yaw = time * whirl.turn + whirl.offset
	local orbit = whirl.orbit * Lerp(0.5 + 0.5 * sin(time * 0.21), ORBIT_NARROW, 1)
	whirl.x, whirl.y = whirl.center.x + cos(yaw) * orbit, whirl.center.y + sin(yaw) * orbit
	updateGround(whirl)
	whirl.z = Lerp(math.min(FrameTime() * 5, 1), whirl.z, whirl.ground)
	whistle(whirl, eye)
	for _ = 1, Count(FOOT_RATE * whirl.power) do
		local particle = Spawn(DUST, whirl.x, whirl.y, whirl.z + 12, Rand(1, 1.7), 150, 0,
			Rand(24, 38), Rand(75, 120))
		if particle then
			local shade, angle = Biomes.Shade ^ FOOT_GAMMA, Rand(0, math.pi * 2)
			Push(particle, cos(angle) * 110 - sin(angle) * 170, sin(angle) * 110 + cos(angle) * 170, Rand(10, 60))
			particle:SetAirResistance(70)
			particle:SetColor(245 * shade, 204 * shade, 146 * shade)
		end
	end
end

function scene.Update(eye)
	Biomes.BuildTornadoes()
	if Biomes.IsBusy == false then updateDrift(eye) end
	for _, whirl in ipairs(whirls) do
		updateWhirl(whirl, eye)
	end
end

local function isAhead(whirl, eye, forward)
	return (whirl.x - eye.x) * forward.x + (whirl.y - eye.y) * forward.y > -BACK_REACH
end

function scene.Draw(eye)
	if Biomes.IsBusy or Biomes.BeginTornadoes() == false then return end

	local forward = EyeVector()
	for _, whirl in ipairs(whirls) do
		if whirl.power > 0 and isAhead(whirl, eye, forward) then Biomes.DrawTornado(whirl, eye) end
	end
	Biomes.EndTornadoes()
end

Biomes.Scenes.desert = scene

