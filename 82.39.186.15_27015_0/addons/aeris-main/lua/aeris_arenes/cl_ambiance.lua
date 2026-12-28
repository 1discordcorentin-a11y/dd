-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_ambiance.lua
local FLOORS = {AerisArenes.BIOMES, AerisArenes.BIOMES_UPPER}
local LETTERS = {G = "glace", R = "roche", P = "plaine", V = "volcan", D = "desert", O = "ocean", C = "ville"}
if AerisArenes.CITY then FLOORS[AerisArenes.CITY.Floor] = AerisArenes.CITY.Grid end
local FADE_SPEED = 0.35
local EVENT_DISTANCE = 900
local LOWEST_OUTDOOR_Z = -8800

local SOUNDS = {
	glace = {path = "sound/ambient/levels/canals/windmill_wind_loop1.wav", volume = 0.3},
	roche = {path = "sound/ambient/levels/canals/tunnel_wind_loop1.wav", volume = 0.22},
	plaine = {path = "sound/ambient/levels/forest/treewind2.wav", volume = 0.35},
	grotte = {path = "sound/ambient/levels/caves/cave_howl_loop1.wav", volume = 0.35},
	eau = {path = "sound/ambient/water/lake_water.wav", volume = 0.6},
	volcan = {path = "sound/ambient/atmosphere/city_rumble_loop1.wav", volume = 0.45},
	desert = {path = "sound/ambient/ambience/wind_light02_loop.wav", volume = 0.35},
	ocean = {path = "sound/ambient/levels/forest/treewind1.wav", volume = 0.2},
	ville = {path = "sound/ambient/levels/forest/treewind1.wav", volume = 0.2},
	lave = {path = "sound/ambient/fire/fire_big_loop1.wav", volume = 0.6},
}

local EVENTS = {
	glace = {pattern = "ambient/wind/wind_moan%d.wav", variants = {1, 2, 4}, min = 10, max = 26, volume = 0.35},
	roche = {pattern = "ambient/levels/coast/coastbird%d.wav", variants = {1, 3, 4, 6}, min = 14, max = 32, volume = 0.3},
	plaine = {
		pattern = "ambient/levels/forest/dist_birds%d.wav",
		variants = {1, 2, 3, 4, 5, 6},
		min = 4,
		max = 11,
		volume = 0.5,
	},
	volcan = {
		pattern = "ambient/levels/caves/rumble%d.wav",
		variants = {1, 2, 3},
		min = 12,
		max = 30,
		volume = 0.4,
		other = {pattern = "ambient/materials/rock%d.wav", variants = {1, 2, 3, 4, 5}, volume = 0.3},
	},
	desert = {pattern = "ambient/wind/wind_moan%d.wav", variants = {1, 2, 4}, min = 16, max = 38, volume = 0.25},
	ocean = {
		pattern = "ambient/levels/coast/seagulls_ambient%d.wav",
		variants = {1, 2, 3, 4, 5},
		min = 9,
		max = 24,
		volume = 0.45,
	},
	ville = {
		pattern = "ambient/creatures/pigeon_idle%d.wav",
		variants = {1, 2, 3, 4},
		min = 8,
		max = 22,
		volume = 0.35,
		other = {pattern = "ambient/levels/forest/dist_birds%d.wav", variants = {1, 2, 3, 4, 5, 6}, volume = 0.3},
	},
	grotte = {pattern = "ambient/water/distant_drip%d.wav", variants = {1, 2, 3, 4}, min = 2, max = 7, volume = 0.5},
}

local FOG_START, FOG_END = 0, 6900
local CITY_FOG_START, CITY_FOG_END = 2600, 15000
local FOG = {
	glace = {148, 166, 190, 0.8},
	roche = {224, 178, 138, 0.74},
	plaine = {150, 190, 242, 0.8},
	volcan = {96, 66, 60, 0.82},
	desert = {236, 202, 150, 0.72},
	ocean = {158, 214, 244, 0.74},
	ville = {186, 214, 240, 0.35},
}

local CAVE_FOG = {12, 14, 20, 0.6}
local CAVE_FOG_END = 3200
local LAVA_FOG = {58, 26, 18, 0.5}
local LAVA_FOG_END = 6800

local weights, targets = {}, {}
for name in pairs(SOUNDS) do
	weights[name], targets[name] = 0, 0
end
weights.plaine, targets.plaine = 1, 1
AerisArenes.BiomeWeights = weights
local floor = FLOORS[1]
local channels = {}
local place = "plaine"
local shore = 0
local outdoors = true
local room

local function biomeAt(pos)
	local column = math.Clamp(math.floor((pos.x - floor.origin) / floor.cell) + 1, 1, floor.size)
	local row = math.Clamp(math.floor((pos.y - floor.origin) / floor.cell) + 1, 1, floor.size)

	return LETTERS[floor.rows[row]:sub(column, column)]
end

local function inCave(pos)
	for _, point in ipairs(floor.caves) do
		local dx, dy, dz = pos.x - point[1], pos.y - point[2], pos.z - point[3]
		if dx * dx + dy * dy < point[4] * point[4] and dz > -150 and dz < point[5] then return true end
	end

	return false
end

local WATER_FADE, LAVA_FADE = 900, 2400

local function poolVolume(pos, pools, fade)
	local best = 0
	for _, lake in ipairs(pools) do
		local distance = math.Distance(pos.x, pos.y, lake[1], lake[2]) - lake[3]
		best = math.max(best, 1 - math.max(distance, 0) / fade)
	end

	return best
end

local function refreshTargets()
	local pos = EyePos()
	local number = AerisArenes.FloorAt(pos)
	room = AerisArenes.ROOMS[AerisArenes.ZoneAt(pos)]
	outdoors = pos.z > LOWEST_OUTDOOR_Z and room == nil and FLOORS[number] ~= nil
	AerisArenes.OutdoorFloor = outdoors and number or nil
	floor = FLOORS[number] or floor
	for name in pairs(targets) do
		targets[name] = 0
	end

	if not outdoors then
		place = room and room.place
		shore = 0
		for name, weight in pairs(room and room.sounds or {}) do
			targets[name] = weight
		end
		AerisArenes.CurrentBiome = number == 3 and AerisArenes.ThirdFloorBiome(pos) or nil

		return
	end

	local biome = biomeAt(pos)
	local cave = inCave(pos)
	place = cave and "grotte" or biome
	AerisArenes.CurrentBiome = place
	targets[biome] = 1
	targets.grotte = cave and 1 or 0
	targets.eau = cave and 0 or poolVolume(pos, floor.water, WATER_FADE)
	shore = not cave and biome == "ocean" and AerisArenes.ShoreVolume(pos) or 0
	targets.eau = math.max(targets.eau, shore)
	targets.lave = floor.lava and not cave and poolVolume(pos, floor.lava, LAVA_FADE) or 0
end

local function loadChannel(name)
	if channels[name] ~= nil then return end

	channels[name] = false
	sound.PlayFile(SOUNDS[name].path, "noplay noblock", function(channel)
		if not IsValid(channel) then return end

		channel:EnableLooping(true)
		channel:SetVolume(0)
		channels[name] = channel
	end)
end

local volumeConVar = GetConVar("volume")

local function updateChannel(name, weight)
	if name ~= "grotte" and name ~= "eau" then weight = weight * (1 - weights.grotte * 0.9) end
	if weight > 0.01 then loadChannel(name) end

	local channel = channels[name]
	if not IsValid(channel) then return end

	local playing = channel:GetState() == GMOD_CHANNEL_PLAYING
	if weight <= 0.01 then
		if playing then channel:Pause() end

		return
	end

	if not playing then channel:Play() end
	local master = system.HasFocus() and volumeConVar:GetFloat() or 0
	channel:SetVolume(weight * SOUNDS[name].volume * master * Aeris.Ambiance.MapVolume())
end

local nextEvent = 0

local function playEvent()
	local event = EVENTS[place]
	if not event or CurTime() < nextEvent then return end

	nextEvent = CurTime() + math.Rand(event.min, event.max)
	local offset = Angle(0, math.Rand(0, 360), 0):Forward() * EVENT_DISTANCE
	offset.z = math.Rand(80, 400)
	if event.other and math.random(2) == 1 then event = event.other end
	local path = event.pattern:format(event.variants[math.random(#event.variants)])
	local volume = event.volume * Aeris.Ambiance.MapVolume()
	sound.Play(path, EyePos() + offset, 85, math.random(94, 106), volume)
end

local nextRefresh = 0

local function update()
	if CurTime() >= nextRefresh then
		nextRefresh = CurTime() + 0.25
		refreshTargets()
	end

	local step = FrameTime() * FADE_SPEED
	for name, target in pairs(targets) do
		weights[name] = math.Approach(weights[name], target, step)
		updateChannel(name, weights[name])
	end

	playEvent()
	AerisArenes.PlayWaves(EyePos(), shore)
end

local DOME_RADIUS = 400
local DOME_LOW, DOME_HIGH = -10, 90
local DOME_COLUMNS, DOME_ROWS = 32, 10
local SKIES = {
	{name = "glace", material = Material("aeris/arenes/ciel/glace")},
	{name = "roche", material = Material("aeris/arenes/ciel/roche")},
	{name = "volcan", material = Material("aeris/arenes/ciel/volcan")},
	{name = "desert", material = Material("aeris/arenes/ciel/desert")},
	{name = "ocean", material = Material("aeris/arenes/ciel/ocean")},
}

local function domeVertex(column, row)
	local yaw = math.rad(column / DOME_COLUMNS * 360)
	local pitch = math.rad(Lerp(row / DOME_ROWS, DOME_HIGH, DOME_LOW))
	local flat = math.cos(pitch) * DOME_RADIUS

	return {
		pos = Vector(math.cos(yaw) * flat, math.sin(yaw) * flat, math.sin(pitch) * DOME_RADIUS),
		u = column / DOME_COLUMNS,
		v = row / DOME_ROWS,
	}
end

local function buildDome()
	local vertices = {}
	for row = 0, DOME_ROWS - 1 do
		for column = 0, DOME_COLUMNS - 1 do
			local a, b = domeVertex(column, row), domeVertex(column + 1, row)
			local c, d = domeVertex(column + 1, row + 1), domeVertex(column, row + 1)
			for _, vertex in ipairs({a, b, c, a, c, d}) do
				vertices[#vertices + 1] = vertex
			end
		end
	end

	local dome = Mesh()
	dome:BuildFromTriangles(vertices)

	return dome
end

local dome

local function drawSky()
	if not outdoors then return end

	local visible = false
	for _, sky in ipairs(SKIES) do
		visible = visible or weights[sky.name] > 0
	end
	if not visible then return end

	dome = dome or buildDome()
	cam.Start3D(vector_origin, EyeAngles())
		render.OverrideDepthEnable(true, false)
		for _, sky in ipairs(SKIES) do
			local weight = weights[sky.name]
			if weight > 0 then
				sky.material:SetFloat("$alpha", weight)
				render.SetMaterial(sky.material)
				dome:Draw()
			end
		end
		render.OverrideDepthEnable(false, false)
	cam.End3D()
end

local function drawRoomFog(fog)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(FOG_START)
	render.FogEnd(fog.finish)
	render.FogColor(fog.color.r, fog.color.g, fog.color.b)
	render.FogMaxDensity(fog.density)

	return true
end

local function drawFog()
	AerisArenes.OutdoorFog = nil
	if room and room.fog then return drawRoomFog(room.fog) end
	if not outdoors then return end

	local total = 0
	for name in pairs(FOG) do
		total = total + weights[name]
	end
	if total <= 0 then return end

	local red, green, blue, density = 0, 0, 0, 0
	for name, fog in pairs(FOG) do
		local share = weights[name] / total
		red, green = red + fog[1] * share, green + fog[2] * share
		blue, density = blue + fog[3] * share, density + fog[4] * share
	end

	local city = weights.ville / total
	local clear = Lerp(city, FOG_END, CITY_FOG_END)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(Lerp(city, FOG_START, CITY_FOG_START) * (1 - Aeris.Weather.State.fog))
	AerisArenes.OutdoorFog = {Aeris.Weather.BlendFog(clear, density, red, green, blue, 1)}
	local cave = weights.grotte
	local lava = weights.volcan
	local dark = {}
	for index = 1, 4 do
		dark[index] = Lerp(lava, CAVE_FOG[index], LAVA_FOG[index])
	end
	local finish = Lerp(cave, clear, Lerp(lava, CAVE_FOG_END, LAVA_FOG_END))
	red, green, blue = Lerp(cave, red, dark[1]), Lerp(cave, green, dark[2]), Lerp(cave, blue, dark[3])
	density = Lerp(cave, density, dark[4])
	finish, density, red, green, blue = Aeris.Weather.BlendFog(finish, density, red, green, blue, 1 - cave)
	if AerisArenes.BlendCloudFog then
		finish, density, red, green, blue = AerisArenes.BlendCloudFog(finish, density, red, green, blue)
	end
	render.FogEnd(finish)
	render.FogColor(red, green, blue)
	render.FogMaxDensity(density)

	return true
end

if game.GetMap() == AerisArenes.MAP then
	hook.Add("Think", "aeris/arenes/ambiance", update)
	hook.Add("PostDraw2DSkyBox", "aeris/arenes/ambiance-ciel", drawSky)
	AerisArenes.DrawFog = drawFog
end

