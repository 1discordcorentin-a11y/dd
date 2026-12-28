-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_wake.lua
local Waves = Aeris.Waves
local CONFIG = Waves.Config

local SIZE, TEXELS = Waves.WakeSize, Waves.WakeTexels
local SCALE = TEXELS / SIZE
local LIFE, SPLASH_LIFE = 3.2, 2.4
local FOAM_LIFE = 1.5
local SPACING, MAX_GAP = 14, 400
local STEP = 0.03
local MIN_SPEED, FULL_SPEED = 45, 320
local RANGE_SQR = 2600 * 2600
local START_RADIUS, GROWTH = 26, 62
local SPLASH_GROWTH = 170
local SPLASH_SPEED = 180
local MAX_POINTS = 900
local BODY_REACH = 140

local points = {}
local lastWater, lastSpot = {}, {}
local nextStep = 0
local color = Color(0, 0, 0)

local function addPoint(pos, strength, isSplash, born)
	if #points >= MAX_POINTS then table.remove(points, 1) end

	points[#points + 1] = {
		x = pos.x, y = pos.y, born = born or CurTime(), strength = strength,
		life = isSplash and SPLASH_LIFE or LIFE, growth = isSplash and SPLASH_GROWTH or GROWTH,
	}
end

local function addTrail(ply, pos, speed)
	local spot = lastSpot[ply]
	if not spot or spot.pos:DistToSqr(pos) > MAX_GAP * MAX_GAP then
		lastSpot[ply] = {pos = pos, time = CurTime()}

		return
	end

	local count = math.floor(spot.pos:Distance2D(pos) / SPACING)
	if count == 0 then return end

	local strength = math.min(speed / FULL_SPEED, 1) * 0.35 + 0.15
	for i = 1, count do
		addPoint(LerpVector(i / count, spot.pos, pos), strength, false, Lerp(i / count, spot.time, CurTime()))
	end
	spot.pos, spot.time = pos, CurTime()
end

local function trackPlayer(ply, level)
	local pos = ply:GetPos()
	local isWet = (ply:WaterLevel() > 0 or Aeris.Surf:IsAfloat(ply)) and math.abs(level - pos.z) < BODY_REACH
	local velocity = ply:GetVelocity()
	if isWet and lastWater[ply] == false and velocity.z < -SPLASH_SPEED then
		addPoint(pos, 1, true)
		addPoint(pos, 1, false)
	end
	lastWater[ply] = isWet
	if isWet == false then return end

	local speed = velocity:Length2D()
	if speed > MIN_SPEED then addTrail(ply, pos, speed) end
end

local function track(field)
	if CurTime() < nextStep then return end

	nextStep = CurTime() + STEP
	local eye, count = EyePos(), 0
	for _, ply in player.Iterator() do
		if ply:IsDormant() or ply:Alive() == false or ply:GetPos():DistToSqr(eye) > RANGE_SQR then continue end

		trackPlayer(ply, field.level)
		count = count + 1
		if count >= CONFIG.WakeSwimmers then break end
	end
end

local function drawPoint(point, now)
	local age = now - point.born
	local fade = 1 - age / point.life
	if fade <= 0 then return false end

	local radius = (START_RADIUS + age * point.growth) * SCALE
	local x, y = (point.x - Waves.WakeX) * SCALE + TEXELS * 0.5, (point.y - Waves.WakeY) * SCALE + TEXELS * 0.5
	color.r = 210 * fade * fade * point.strength
	color.g = 235 * math.max(1 - age / FOAM_LIFE, 0) * point.strength
	surface.SetDrawColor(color)
	surface.DrawTexturedRect(x - radius, y - radius, radius * 2, radius * 2)

	return true
end

local wasEmpty = false
hook.Add("PreRender", "aeris/waves/draw-wakes", function()
	if Waves.IsRunning ~= true then return end

	track(Waves.Field)
	local eye = EyePos()
	Waves.WakeX = math.Round(eye.x * SCALE) / SCALE
	Waves.WakeY = math.Round(eye.y * SCALE) / SCALE
	local isEmpty = #points == 0
	if isEmpty and wasEmpty then return end

	wasEmpty = isEmpty
	local now = CurTime()
	render.PushRenderTarget(Waves.RenderTargets.wake)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
	surface.SetMaterial(Waves.Stamp)
	for i = #points, 1, -1 do
		if drawPoint(points[i], now) == false then table.remove(points, i) end
	end
	cam.End2D()
	render.PopRenderTarget()
end)

hook.Add("EntityRemoved", "aeris/waves/forget-swimmer", function(ent) lastWater[ent], lastSpot[ent] = nil, nil end)

function Waves.GetWakeCount()
	return #points
end

