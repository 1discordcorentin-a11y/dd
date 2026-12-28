-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_ville.lua
if not AerisArenes.CITY then return end

local CITY = AerisArenes.CITY
local Biomes = Aeris.Biomes
local CONFIG = Biomes.Config.City

local SMOKES = {"particle/smokesprites_0003", "particle/smokesprites_0006", "particle/smokesprites_0009"}
local DROP = "particle/particle_glow_04"
local WATER = Material("aeris/biomes/ville_jet")
local WATER_COLUMNS, WATER_ROWS = 28, 5
local WATER_ALPHA = 190
local WATER_TILE = 120
local FALL, SWIRL = 34, 26
local LEAF_LOW = 60
local SMOKE_ALPHA = 110
local FLAG_RATE, FLAG_WAVE, FLAG_DEPTH = 5.2, 0.95, 15
local POLE_WIDTH = 5
local STRIKES = 3
local CLOSE_ENOUGH = 0.02

local Spawn, Push, Count = Biomes.Spawn, Biomes.Push, Biomes.Count
local Rand, sin, cos, pi = math.Rand, math.sin, math.cos, math.pi

local scene = {}
local chimneys, fountains, flags, loops = {}, {}, {}, {}
local smoking, flowing = {}, {}
local lastHour
local point, shadeColor = Vector(), Color(255, 255, 255)
local POLE = Color(70, 74, 82)

local function updateLeaves(eye)
	local leaves = CONFIG.Leaves
	for _ = 1, Count(leaves.Rate) do
		local column = Biomes.PickColumn()
		if not column then return end

		local kind = leaves.Kinds[math.random(#leaves.Kinds)]
		local height = Rand(eye.z + LEAF_LOW, column.z)
		local leaf = Spawn(kind.material, column.x, column.y, height, leaves.Life, 255, 0, kind.size, kind.size)
		if leaf then
			local shade, color = Biomes.Shade, kind.color
			Push(leaf, Biomes.WindX * 40 + Rand(-SWIRL, SWIRL), Biomes.WindY * 40 + Rand(-SWIRL, SWIRL), -FALL)
			leaf:SetColor(color.r * shade, color.g * shade, color.b * shade)
			leaf:SetAngles(AngleRand())
			leaf:SetAngleVelocity(AngleRand() * 1.4)
			leaf:SetCollide(true)
			leaf:SetCollideCallback(function(fallen)
				fallen:SetVelocity(vector_origin)
				fallen:SetAngleVelocity(angle_zero)
				fallen:SetAngles(Angle(-90, Rand(0, 360), 0))
			end)
		end
	end
end

local function updateSmoke()
	local smoke = CONFIG.Smoke
	for _, chimney in ipairs(smoking) do
		for _ = 1, Count(smoke.Rate) do
			local puff = Spawn(SMOKES[math.random(#SMOKES)], chimney.x, chimney.y, chimney.z + 6, Rand(0.8, 1.2) * smoke.Life,
				SMOKE_ALPHA, 0, Rand(7, 11), Rand(52, 80))
			if puff then
				local shade = 226 * Biomes.Shade
				Push(puff, Biomes.WindX * 14 + Rand(-4, 4), Biomes.WindY * 14 + Rand(-4, 4), Rand(42, 58))
				puff:SetRoll(Rand(0, 6))
				puff:SetRollDelta(Rand(-0.2, 0.2))
				puff:SetColor(shade, shade, shade)
			end
		end
	end
end

local function updateFountain(fountain)
	local pos, mist, jet = fountain.pos, fountain.config.mist, fountain.config.jet
	local shade = Biomes.Shade
	for _ = 1, Count(mist.rate) do
		local angle = Rand(0, pi * 2)
		local spray = Spawn(SMOKES[math.random(#SMOKES)], pos.x + cos(angle) * mist.radius,
			pos.y + sin(angle) * mist.radius, pos.z + mist.height, 0.9, 40, 0, 6, 17)
		if spray then
			Push(spray, cos(angle) * 14, sin(angle) * 14, 16)
			spray:SetColor(226 * shade, 240 * shade, 255 * shade)
		end
	end
	for _ = 1, jet and Count(jet.rate) or 0 do
		local angle, side = Rand(0, pi * 2), Rand(16, 30)
		local drop = Spawn(DROP, pos.x, pos.y, pos.z + jet.height, 1.15, 210, 90, 2.4, 1.6)
		if drop then
			Push(drop, cos(angle) * side, sin(angle) * side, jet.speed, 260)
			drop:SetStartLength(5)
			drop:SetEndLength(16)
			drop:SetColor(206 * shade, 232 * shade, 255 * shade)
		end
	end
end

function scene.Update(eye)
	if Biomes.IsBusy then return end

	updateLeaves(eye)
	updateSmoke()
	for _, fountain in ipairs(flowing) do updateFountain(fountain) end
	Biomes.UpdateCityBirds(eye)
end

local function addCurtain(pos, curtain)
	local around = math.max(math.Round(curtain.radius * pi * 2 / WATER_TILE), 1)
	for column = 0, WATER_COLUMNS - 1 do
		for row = 0, WATER_ROWS - 1 do
			for corner = 0, 3 do
				local isRight, isLow = corner == 1 or corner == 2, corner >= 2
				local part = (row + (isLow and 1 or 0)) / WATER_ROWS
				local turn = (column + (isRight and 1 or 0)) / WATER_COLUMNS
				local radius = curtain.radius + curtain.reach * math.sqrt(part)
				point:SetUnpacked(cos(turn * pi * 2) * radius, sin(turn * pi * 2) * radius,
					Lerp(part, curtain.top, curtain.bottom))
				point:Add(pos)
				mesh.Position(point)
				mesh.TexCoord(0, turn * around * 2, part * (curtain.top - curtain.bottom) / WATER_TILE)
				mesh.Color(255, 255, 255, WATER_ALPHA * math.min(part * 6, 1) * (1 - part * 0.35))
				mesh.AdvanceVertex()
			end
		end
	end
end

local function getWater(fountain)
	local curtains = fountain.config.curtains
	if fountain.water or #curtains == 0 then return fountain.water end

	fountain.water = Mesh()
	mesh.Begin(fountain.water, MATERIAL_QUADS, #curtains * WATER_COLUMNS * WATER_ROWS)
	for _, curtain in ipairs(curtains) do addCurtain(fountain.pos, curtain) end
	mesh.End()

	return fountain.water
end

local function drawFountains()
	local shade = Biomes.Shade
	WATER:SetVector("$color2", Vector(0.86 * shade, 0.95 * shade, shade))
	render.SetMaterial(WATER)
	for _, fountain in ipairs(flowing) do
		local water = getWater(fountain)
		if water then water:Draw() end
	end
end

local function drawFlag(flag, time)
	local config, color, shade = CONFIG.Flags, flag.color, Biomes.Shade
	local top = flag.pos + vector_up * config.Pole
	shadeColor:SetUnpacked(POLE.r * shade, POLE.g * shade, POLE.b * shade, 255)
	render.SetMaterial(Biomes.Paint)
	render.DrawBeam(flag.pos, top, POLE_WIDTH, 0, 1, shadeColor)

	local windX, windY = Biomes.WindX, Biomes.WindY
	mesh.Begin(MATERIAL_TRIANGLE_STRIP, config.Columns * 2)
	for column = 0, config.Columns do
		local part = column / config.Columns
		local wave = sin(time * FLAG_RATE + flag.phase - column * FLAG_WAVE)
		local swing, light = wave * FLAG_DEPTH * part, 0.82 + 0.18 * cos(time * FLAG_RATE + flag.phase - column * FLAG_WAVE)
		local bright = light * shade
		for side = 0, 1 do
			point:SetUnpacked(top.x + windX * part * config.Width - windY * swing,
				top.y + windY * part * config.Width + windX * swing, top.z - side * config.Height - part * part * 14)
			mesh.Position(point)
			mesh.Color(color.r * bright, color.g * bright, color.b * bright, 255)
			mesh.AdvanceVertex()
		end
	end
	mesh.End()
end

function scene.Draw(eye)
	drawFountains()
	local forward, time, reach = EyeVector(), CurTime(), CONFIG.Flags.Distance
	for _, flag in ipairs(flags) do
		point:Set(flag.pos)
		point:Sub(eye)
		if point:Dot(forward) > 0 and point:LengthSqr() < reach * reach then drawFlag(flag, time) end
	end
end

local function pickNear(places, eye, reach, max)
	local near = {}
	for _, place in ipairs(places) do
		local pos = place.pos or place
		if pos:DistToSqr(eye) < reach * reach then near[#near + 1] = place end
	end
	table.sort(near, function(a, b) return (a.pos or a):DistToSqr(eye) < (b.pos or b):DistToSqr(eye) end)
	for index = #near, max + 1, -1 do near[index] = nil end

	return near
end

local function openLoop(loop)
	loop.isOpen = true
	sound.PlayFile(loop.path, "3d noplay noblock", function(channel)
		if IsValid(channel) == false then return end
		if loop.isOpen == false then return channel:Stop() end

		channel:SetPos(loop.pos)
		channel:Set3DFadeDistance(loop.near, loop.far)
		channel:EnableLooping(true)
		channel:SetVolume(0)
		channel:Play()
		loop.channel = channel
	end)
end

local function closeLoop(loop)
	loop.isOpen = false
	if IsValid(loop.channel) then loop.channel:Stop() end
	loop.channel = nil
end

local function updateLoops(eye)
	local volume = system.HasFocus() and Aeris.Ambiance.MapVolume() * Biomes.Fade or 0
	for _, loop in ipairs(loops) do
		local reach = 1 - math.Clamp((loop.pos:Distance(eye) - loop.near) / (loop.far - loop.near), 0, 1)
		local wanted = loop.volume * reach * reach * volume
		if wanted > CLOSE_ENOUGH * loop.volume and not loop.isOpen then openLoop(loop) end
		if reach == 0 and loop.isOpen then closeLoop(loop) end
		if IsValid(loop.channel) then loop.channel:SetVolume(wanted) end
	end
end

local function ringBell()
	local hour = math.floor(Aeris.Weather.GetHour())
	if lastHour and hour ~= lastHour then
		local bell = CONFIG.Bell
		for strike = 0, STRIKES - 1 do
			timer.Simple(strike * bell.gap, function()
				Biomes.PlaySound(bell.sounds[strike % #bell.sounds + 1], bell.pos, 105, 82, bell.volume)
			end)
		end
	end
	lastHour = hour
end

function scene.Refresh(eye)
	smoking = pickNear(chimneys, eye, CONFIG.Smoke.Distance, CONFIG.Smoke.Max)
	flowing = pickNear(fountains, eye, CONFIG.FountainDistance, #fountains)
	updateLoops(eye)
	ringBell()
end

function scene.Stop()
	for _, loop in ipairs(loops) do closeLoop(loop) end
	Biomes.RemoveCityBirds()
end

local function addLoop(pos, config)
	loops[#loops + 1] = {pos = pos, path = config.path, volume = config.volume, near = config.near, far = config.far}
end

local function readProp(prop)
	local model = prop.model
	for _, top in ipairs(model.chimneys or {}) do
		chimneys[#chimneys + 1] = LocalToWorld(top, angle_zero, prop.pos, prop.ang)
	end
	if model.fountain then
		fountains[#fountains + 1] = {pos = prop.pos, config = model.fountain}
		addLoop(prop.pos + vector_up * 60,
			{path = CONFIG.FountainSound, volume = model.fountain.volume, near = 90, far = 1100})
	end
	if model.box then Biomes.AddObstacle(prop.pos, prop.ang.y, model.box) end
	if model.flag then
		flags[#flags + 1] = {
			pos = prop.pos + model.flag,
			phase = #flags,
			color = CONFIG.Flags.Colors[#flags % #CONFIG.Flags.Colors + 1]
		}
	end
end

function Biomes.ReadCity()
	scene.Stop()
	Biomes.CityObstacles = {}
	chimneys, fountains, flags, loops = {}, {}, {}, {}
	local wanted = {}
	for path, tops in pairs(Biomes.Config.CityChimneys) do wanted[path] = {chimneys = tops} end
	for path, config in pairs(CONFIG.Fountains) do wanted[path] = {fountain = config} end
	for path, top in pairs(CONFIG.Flags.Towers) do wanted[path] = {flag = top} end
	for path, box in pairs(CONFIG.Obstacles) do
		wanted[path] = wanted[path] or {}
		wanted[path].box = box
	end
	for _, prop in ipairs(Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", wanted) or {}) do
		if prop.pos.z > CITY.MinZ and prop.pos.z < CITY.MaxZ then readProp(prop) end
	end
	for _, building in ipairs(CITY.Buildings or {}) do
		for _, loop in ipairs(CONFIG.Loops) do
			if loop.building == building.name then
				addLoop(LocalToWorld(loop.offset, angle_zero, building.pos, Angle(0, building.yaw, 0)), loop)
			end
		end
	end
end

Biomes.Scenes.ville = scene
hook.Add("InitPostEntity", "aeris/biomes/read-city", Biomes.ReadCity)
if IsValid(LocalPlayer()) then timer.Simple(0, Biomes.ReadCity) end

