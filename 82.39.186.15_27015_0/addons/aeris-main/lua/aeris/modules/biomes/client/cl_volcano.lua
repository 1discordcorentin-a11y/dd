-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_volcano.lua
local Biomes = Aeris.Biomes
local MAP = Biomes.Map

local EMBER_RATE = 14
local ASH_RATE = 5
local GLOW_DISTANCE = 6000
local VENT_DISTANCE = 2600
local BUBBLE_DISTANCE = 1900
local HAZE_DISTANCE = 1700
local BUBBLE_MIN, BUBBLE_MAX = 0.5, 1.6
local JET_PERIOD, JET_TIME = 9, 5

local GLOW = Biomes.Glow
local HAZE = Material("sprites/heatwave")
local FLAKE = "effects/fleck_ash2"
local STEAM = {"particle/smokesprites_0002", "particle/smokesprites_0005", "particle/smokesprites_0008"}
local BUBBLES = "ambient/levels/canals/toxic_slime_gurgle%d.wav"

local Spawn, Push, Count = Biomes.Spawn, Biomes.Push, Biomes.Count
local Rand = math.Rand

local scene = {}
local craters, vents = {}, {}
local nearest, nearestDistance
local nextBubble = 0
local spot = Vector()
local color = Color(255, 255, 255)

function scene.Refresh(eye)
	table.Empty(craters)
	table.Empty(vents)
	nearest, nearestDistance = nil, math.huge
	for _, crater in ipairs(MAP.Craters) do
		local distance = crater.pos:Distance(eye)
		if distance < GLOW_DISTANCE then craters[#craters + 1] = crater end
		if distance < nearestDistance then nearest, nearestDistance = crater, distance end
	end
	for _, vent in ipairs(MAP.Vents) do
		if vent:DistToSqr(eye) < VENT_DISTANCE * VENT_DISTANCE then vents[#vents + 1] = vent end
	end
end

local function updateEmbers()
	for _ = 1, Count(EMBER_RATE) do
		local column = Biomes.PickColumn()
		if not column then return end

		local particle = Spawn(GLOW, column.x, column.y, column.z - Rand(250, 520), Rand(2, 4), 255, 0, Rand(2.5, 5), 1)
		if particle then
			Push(particle, Biomes.WindX * 45 + Rand(-35, 35), Biomes.WindY * 45 + Rand(-35, 35), Rand(25, 95))
			particle:SetColor(255, Rand(90, 150), 30)
		end
	end
	for _ = 1, Count(ASH_RATE) do
		local column = Biomes.PickColumn()
		if not column then return end

		local particle = Spawn(FLAKE, column.x, column.y, column.z - Rand(100, 400), 5, 190, 0, Rand(1, 2), 1)
		if particle then
			local tone = 120 * Biomes.Shade
			Push(particle, Biomes.WindX * 35 + Rand(-15, 15), Biomes.WindY * 35 + Rand(-15, 15), Rand(-45, -20))
			particle:SetRollDelta(Rand(-2, 2))
			particle:SetColor(tone, tone, tone)
		end
	end
end

local function updateVents()
	for index, vent in ipairs(vents) do
		local isJetting = (CurTime() + index * 3.1) % JET_PERIOD < JET_TIME
		for _ = 1, Count(isJetting and 9 or 1.5) do
			local particle = Spawn(STEAM[math.random(#STEAM)], vent.x + Rand(-25, 25), vent.y + Rand(-25, 25), vent.z,
				Rand(1.6, 2.6), 85, 0, Rand(10, 18), Rand(70, 120))
			if particle then
				local tone = 215 * Biomes.Shade
				Push(particle, Biomes.WindX * 30, Biomes.WindY * 30, isJetting and Rand(230, 330) or 80)
				particle:SetAirResistance(50)
				particle:SetRoll(Rand(0, 360))
				particle:SetColor(tone, tone * 0.94, tone * 0.8)
			end
		end
	end
end

local function updateBubbles()
	if not nearest or nearestDistance > BUBBLE_DISTANCE or CurTime() < nextBubble then return end

	nextBubble = CurTime() + Rand(BUBBLE_MIN, BUBBLE_MAX)
	local yaw, distance = Rand(0, math.pi * 2), math.sqrt(math.random()) * nearest.radius * 0.75
	local x, y = nearest.pos.x + math.cos(yaw) * distance, nearest.pos.y + math.sin(yaw) * distance
	for _ = 1, 8 do
		local particle = Spawn(GLOW, x, y, nearest.pos.z + 4, Rand(0.6, 1.1), 255, 90, Rand(9, 18), 4)
		if particle then
			Push(particle, Rand(-70, 70), Rand(-70, 70), Rand(150, 340), 600)
			particle:SetStartLength(Rand(14, 30))
			particle:SetColor(255, 125, 35)
		end
	end
	spot:SetUnpacked(x, y, nearest.pos.z)
	Biomes.PlaySound(BUBBLES:format(math.random(2, 8)), spot, 75, math.random(60, 85), 0.5)
end

function scene.Update(eye)
	if Biomes.IsBusy == false then updateEmbers() end
	updateVents()
	updateBubbles()
	Biomes.UpdateEruption(eye)
end

local function drawGlows()
	local power = Biomes.Night * Biomes.Fade
	if power <= 0 then return end

	render.SetMaterial(GLOW)
	for index, crater in ipairs(craters) do
		local pulse = power * (0.42 + 0.08 * math.sin(CurTime() * 1.3 + index * 2))
		local size = crater.radius * 6
		spot:SetUnpacked(crater.pos.x, crater.pos.y, crater.pos.z + crater.rim * 0.6)
		color:SetUnpacked(255 * pulse, 85 * pulse, 22 * pulse, 255)
		render.DrawSprite(spot, size, size, color)
	end
end

local function drawHaze()
	if not nearest or nearestDistance > HAZE_DISTANCE then return end

	local size = nearest.radius * 2
	spot:SetUnpacked(nearest.pos.x, nearest.pos.y, nearest.pos.z + nearest.rim + size * 0.3)
	render.UpdateRefractTexture()
	render.SetMaterial(HAZE)
	render.DrawSprite(spot, size, size, color_white)
end

function scene.Draw(eye)
	drawGlows()
	drawHaze()
	Biomes.DrawEruption(eye)
end

scene.Stop = Biomes.StopEruption
Biomes.Scenes.volcan = scene

