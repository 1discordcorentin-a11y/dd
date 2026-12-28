-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_moon.lua
local CONFIG = Aeris.Weather.Config
local MOON, STARS, SHOOTING = CONFIG.Moon, CONFIG.Stars, CONFIG.ShootingStars
local State = Aeris.Weather.State

local DISTANCE = 90
local GROUPS = 8
local LOWEST_SIN, CLEAR_SIN = 0.03, 0.22
local BIG_STAR_POWER = 5
local BAND_WIDTH = 0.16
local BAND_NORMAL = Vector(0.35, -0.6, 0.72):GetNormalized()
local HAZE_COUNT = 70
local HAZE_SIZE = {16, 30}
local HAZE_COLOR = Color(15, 17, 36)
local STAR_COLORS = {Color(255, 255, 255), Color(190, 215, 255), Color(255, 236, 200), Color(215, 200, 255)}
local LIGHT_RISE = 4
local MIN_POWER = 0.01

local function MakeMaterial(name)
	return CreateMaterial("AerisWeather" .. name, "UnlitGeneric", {
		["$basetexture"] = "particle/particle_glow_04",
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$additive"] = 1,
		["$nocull"] = 1,
		["$nofog"] = 1
	})
end

local function MakeImage(name, file)
	local image = Material("aeris/weather/" .. file .. ".png", "smooth mips")

	return {material = MakeMaterial(name), texture = image:GetTexture("$basetexture")}
end

local function UseImage(image)
	image.material:SetTexture("$basetexture", image.texture)
	render.SetMaterial(image.material)
end

local MOON_MATERIAL = Material("aeris/weather/lune.png", "smooth mips")
local HALO = MakeImage("MoonHalo", "lune_halo")
local STAR = MakeImage("Star", "etoile")
local TRAIL = MakeImage("ShootingStar", "etoile_filante")
local HAZE_MATERIAL = MakeMaterial("MilkyWay")

local function Random(name, index, low, high)
	return util.SharedRandom("aeris/weather/" .. name, low, high, index)
end

local function PickDirection(name, index, isBand)
	local yaw = Random(name .. "yaw", index, 0, math.pi * 2)
	if isBand == false then
		local height = Random(name .. "height", index, 0, 1)
		local flat = math.sqrt(1 - height * height)

		return Vector(math.cos(yaw) * flat, math.sin(yaw) * flat, height)
	end

	local side = BAND_NORMAL:Cross(vector_up):GetNormalized()
	local top = side:Cross(BAND_NORMAL)
	local spread = Random(name .. "a", index, -1, 1) + Random(name .. "b", index, -1, 1)

	return (side * math.cos(yaw) + top * math.sin(yaw) + BAND_NORMAL * spread * BAND_WIDTH):GetNormalized()
end

local function AddQuad(dir, size, color, power)
	local right = dir:Cross(vector_up):GetNormalized() * size / 2
	local up = right:Cross(dir)
	local center = dir * DISTANCE
	for corner = 0, 3 do
		local u = (corner == 1 or corner == 2) and 1 or 0
		local v = corner >= 2 and 1 or 0
		mesh.Position(center + right * (u * 2 - 1) + up * (1 - v * 2))
		mesh.TexCoord(0, u, v)
		mesh.Color(color.r * power, color.g * power, color.b * power, 255)
		mesh.AdvanceVertex()
	end
end

local function GetHorizonFade(dir)
	return math.Clamp((dir.z - LOWEST_SIN) / (CLEAR_SIN - LOWEST_SIN), 0, 1)
end

local function BuildStars(group)
	local built = Mesh()
	local count = math.floor(STARS.Count / GROUPS)
	mesh.Begin(built, MATERIAL_QUADS, count)
	for number = 1, count do
		local index = number * GROUPS + group
		local dir = PickDirection("star", index, Random("band", index, 0, 1) < STARS.MilkyWay)
		local bright = Random("bright", index, 0, 1) ^ BIG_STAR_POWER
		local color = STAR_COLORS[math.ceil(Random("color", index, 0.01, #STAR_COLORS))]
		local size, power = Lerp(bright, STARS.Size[1], STARS.Size[2]), Lerp(bright, STARS.Faintest, 1)
		AddQuad(dir, size, color, power * GetHorizonFade(dir))
	end
	mesh.End()

	return built
end

local function BuildHaze()
	local built = Mesh()
	mesh.Begin(built, MATERIAL_QUADS, HAZE_COUNT)
	for index = 1, HAZE_COUNT do
		local dir = PickDirection("haze", index, true)
		AddQuad(dir, Random("hazesize", index, HAZE_SIZE[1], HAZE_SIZE[2]), HAZE_COLOR, GetHorizonFade(dir))
	end
	mesh.End()

	return built
end

local starMeshes, hazeMesh
local tint = Vector()

local function DrawMesh(built, material, power)
	tint:SetUnpacked(power, power, power)
	material:SetVector("$color", tint)
	built:Draw()
end

local function DrawStars(power)
	if not starMeshes then
		starMeshes, hazeMesh = {}, BuildHaze()
		for group = 1, GROUPS do
			starMeshes[group] = BuildStars(group)
		end
	end

	render.SetMaterial(HAZE_MATERIAL)
	DrawMesh(hazeMesh, HAZE_MATERIAL, power)
	UseImage(STAR)
	for group, built in ipairs(starMeshes) do
		local wave = math.sin(CurTime() * STARS.TwinkleSpeed * (0.7 + group / GROUPS) + group * 2.4)
		DrawMesh(built, STAR.material, power * STARS.Strength * (1 - STARS.Twinkle * (0.5 + 0.5 * wave)))
	end
end

local drawColor = Color(255, 255, 255)

local function DrawMoon(power)
	local dir = Aeris.Weather.GetMoonDirection()
	power = power * math.Clamp(dir.z * 10 + 0.5, 0, 1)
	if power < MIN_POWER then return end

	local pos = dir * DISTANCE
	local halo, low, high = MOON.HaloColor, MOON.LowColor, MOON.HighColor
	local glow = power * MOON.HaloStrength
	drawColor:SetUnpacked(halo.r * glow, halo.g * glow, halo.b * glow, 255)
	UseImage(HALO)
	render.DrawQuadEasy(pos, -dir, MOON.Halo, MOON.Halo, drawColor, 0)

	local height = math.Clamp(dir.z * 3, 0, 1)
	drawColor:SetUnpacked(Lerp(height, low.r, high.r), Lerp(height, low.g, high.g), Lerp(height, low.b, high.b),
		255 * power)
	render.SetMaterial(MOON_MATERIAL)
	render.DrawQuadEasy(pos, -dir, MOON.Size, MOON.Size, drawColor, 180)
end

local function DrawShootingStar(power)
	local elapsed = Aeris.Weather.GetElapsed()
	local slot = math.floor(elapsed / SHOOTING.Every)
	local start = slot * SHOOTING.Every + Random("start", slot, 0, SHOOTING.Every - SHOOTING.Duration)
	local age = (elapsed - start) / SHOOTING.Duration
	if age < 0 or age > 1 then return end

	local from = Angle(-Random("height", slot, SHOOTING.Height[1], SHOOTING.Height[2]), Random("yaw", slot, 0, 360), 0)
	local slope = math.rad(Random("slope", slot, 10, 45))
	local sign = Random("side", slot, -1, 1) < 0 and -1 or 1
	local travel = from:Right() * math.cos(slope) * sign - from:Up() * math.sin(slope)
	local center = from:Forward() * DISTANCE
	local reach = age * SHOOTING.Travel
	local head = center + travel * reach
	local tail = center + travel * math.max(reach - SHOOTING.Tail, 0)
	local side = from:Forward():Cross(travel) * SHOOTING.Width / 2
	local light = 255 * power * math.sin(math.pi * age ^ 0.7)

	drawColor:SetUnpacked(light, light, light, 255)
	UseImage(TRAIL)
	render.DrawQuad(tail + side, head + side, head - side, tail - side, drawColor)
end

function Aeris.Weather.GetClearNight()
	local clouds = STARS.HiddenByClouds
	local clear = 1 - math.Clamp((State.clouds - clouds[1]) / (clouds[2] - clouds[1]), 0, 1)

	return clear * (1 - State.daylight)
end

function Aeris.Weather.DrawNightSky()
	local clear = Aeris.Weather.GetClearNight()
	if clear < MIN_POWER then return end

	DrawStars(clear * clear)
	DrawShootingStar(clear)
	DrawMoon(math.sqrt(clear))
end

function Aeris.Weather.GetMoonlight()
	local height = math.Clamp(Aeris.Weather.GetMoonDirection().z * LIGHT_RISE, 0, 1)

	return height * Aeris.Weather.GetClearNight() * Aeris.Weather.GetNight()
end

