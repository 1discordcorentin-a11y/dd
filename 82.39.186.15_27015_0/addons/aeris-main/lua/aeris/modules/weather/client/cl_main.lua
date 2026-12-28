-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_main.lua
local cfg = Aeris.Weather.Config

local COLUMN_COUNT = 24
local COLUMN_RADIUS = 900
local COLUMN_MIN_DISTANCE = 120
local COLUMN_REFRESH = 0.5
local SKY_TRACE = 4000
local SPAWN_HEIGHT = 450
local INDOOR_VOLUME = 0.3
local OUTDOOR_BLEND = 2
local WIND_TURN_RATE = 0.004
local LIGHTMAP_DELAY = 0.5
local NIGHT_VOLUME = 0.35
local FOG_END = 900
local FOG_DENSITY = 0.97

local DAY_ZENITH = Color(60, 120, 210)
local DAY_HORIZON = Color(175, 208, 236)
local DUSK_ZENITH = Color(70, 70, 135)
local DUSK_HORIZON = Color(250, 140, 70)
local NIGHT_ZENITH = Color(3, 5, 14)
local NIGHT_HORIZON = Color(16, 22, 42)
local OVERCAST_ZENITH = Color(85, 90, 100)
local OVERCAST_HORIZON = Color(125, 130, 140)

local State = {
	rain = 0,
	snow = 0,
	fog = 0,
	dark = 0,
	clouds = 0,
	wind = 0,
	outdoor = 1,
	daylight = 1,
	dusk = 0,
	columns = {},
	windVector = Vector(),
	zenith = Color(0, 0, 0),
	horizon = Color(0, 0, 0)
}

Aeris.Weather.State = State

local BLENDED = {"rain", "snow", "fog", "dark", "clouds", "wind"}

local nextColumns = 0
local outdoorTarget = 1
local loops = {}

local function IsSky(tr)
	return tr.HitSky or not tr.Hit
end

local function TraceUp(pos)
	return util.TraceLine({
		start = pos,
		endpos = pos + Vector(0, 0, SKY_TRACE),
		mask = MASK_SOLID_BRUSHONLY
	})
end

local function RefreshColumns(eye)
	local columns = {}

	for _ = 1, COLUMN_COUNT do
		local angle = math.Rand(0, math.pi * 2)
		local distance = math.Rand(COLUMN_MIN_DISTANCE, COLUMN_RADIUS)
		local x = eye.x + math.cos(angle) * distance
		local y = eye.y + math.sin(angle) * distance
		local tr = TraceUp(Vector(x, y, eye.z))
		if not IsSky(tr) then continue end

		columns[#columns + 1] = Vector(x, y, math.min(tr.HitPos.z - 10, eye.z + SPAWN_HEIGHT))
	end

	State.columns = columns
	outdoorTarget = IsSky(TraceUp(eye)) and 1 or 0
end

local function MixColor(out, a, b, t)
	out.r = Lerp(t, a.r, b.r)
	out.g = Lerp(t, a.g, b.g)
	out.b = Lerp(t, a.b, b.b)
end

local function UpdateSkyColors()
	local daylight, dusk = State.daylight, State.dusk
	local overcast = math.min(State.clouds * State.dark * 1.4, 1)
	local zenith, horizon = State.zenith, State.horizon

	MixColor(zenith, NIGHT_ZENITH, DAY_ZENITH, daylight)
	MixColor(horizon, NIGHT_HORIZON, DAY_HORIZON, daylight)
	MixColor(zenith, zenith, DUSK_ZENITH, dusk * 0.6)
	MixColor(horizon, horizon, DUSK_HORIZON, dusk * 0.8)

	local shade = 0.2 + 0.8 * daylight
	zenith.r = Lerp(overcast, zenith.r, OVERCAST_ZENITH.r * shade)
	zenith.g = Lerp(overcast, zenith.g, OVERCAST_ZENITH.g * shade)
	zenith.b = Lerp(overcast, zenith.b, OVERCAST_ZENITH.b * shade)
	horizon.r = Lerp(overcast, horizon.r, OVERCAST_HORIZON.r * shade)
	horizon.g = Lerp(overcast, horizon.g, OVERCAST_HORIZON.g * shade)
	horizon.b = Lerp(overcast, horizon.b, OVERCAST_HORIZON.b * shade)
end

local function UpdateWind()
	local yaw = Aeris.Weather.GetElapsed() * WIND_TURN_RATE * 360
	local dir = Angle(0, yaw, 0):Forward()

	State.windVector = dir * State.wind
end

local function UpdateLoop(path, volume)
	local loop = loops[path]

	if not loop then
		loop = CreateSound(LocalPlayer(), path)
		loops[path] = loop
	end

	volume = volume * cfg.Sounds.Volume * Aeris.Ambiance.WeatherVolume()

	if volume <= 0.01 then
		if loop:IsPlaying() then loop:Stop() end

		return
	end

	if not loop:IsPlaying() then loop:PlayEx(volume, 100) end
	loop:ChangeVolume(volume)
end

function Aeris.Weather.RestartSounds()
	for _, loop in pairs(loops) do
		loop:Stop()
	end
end

local function UpdateSounds()
	local volume = Lerp(State.outdoor, INDOOR_VOLUME, 1)
	local night = 1 - State.daylight
	local calm = 1 - math.max(State.rain, State.snow)

	UpdateLoop(cfg.Sounds.Rain, State.rain * volume)
	UpdateLoop(cfg.Sounds.Wind, math.min(State.wind * 0.5 + State.snow * 0.3, 1) * volume)
	UpdateLoop(cfg.Sounds.Night, night * calm * NIGHT_VOLUME * volume)
end

hook.Add("Think", "Aeris.Weather.Update", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local eye = ply:EyePos()
	local biome = Aeris.Weather.GetBiome(eye)
	local target = cfg.Types[Aeris.Weather.Get(biome)] or cfg.Types.clair
	local step = FrameTime() / cfg.TransitionTime

	for _, key in ipairs(BLENDED) do
		State[key] = math.Approach(State[key], target[key] or 0, step)
	end

	State.biome = biome
	State.eye = eye
	State.daylight = Aeris.Weather.GetDaylight()
	State.dusk = 1 - math.abs(State.daylight * 2 - 1)
	State.outdoor = math.Approach(State.outdoor, outdoorTarget, FrameTime() * OUTDOOR_BLEND)

	if CurTime() >= nextColumns then
		nextColumns = CurTime() + COLUMN_REFRESH
		RefreshColumns(eye)
	end

	UpdateWind()
	UpdateSkyColors()
	UpdateSounds()
end)

hook.Add("RenderScreenspaceEffects", "Aeris.Weather.Grade", function()
	local night = 1 - State.daylight
	local dusk = State.dusk
	local dark = State.dark
	if night == 0 and dusk == 0 and dark == 0 then return end
	if State.biome == "ville" then
		night, dark = night * cfg.City.Grade, dark * cfg.City.Grade
	end

	local worldDim = cfg.Lighting.Enabled and 0.03 or 0.1

	DrawColorModify({
		["$pp_colour_addr"] = 0.03 * dusk,
		["$pp_colour_addg"] = 0.01 * dusk,
		["$pp_colour_addb"] = 0.02 * night,
		["$pp_colour_brightness"] = -worldDim * night - 0.04 * dark,
		["$pp_colour_contrast"] = 1 - 0.15 * night - 0.1 * dark,
		["$pp_colour_colour"] = 1 - 0.35 * night - 0.3 * dark,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0
	})
end)

function Aeris.Weather.BlendFog(finish, density, red, green, blue, share)
	local amount = State.fog * share
	local color = State.horizon
	local shade = 1 - (1 - State.daylight) * (1 - cfg.Night.FogLight) * share
	red, green, blue = red * shade, green * shade, blue * shade

	return Lerp(amount, finish, FOG_END), Lerp(amount, density, FOG_DENSITY),
		Lerp(amount, red, color.r), Lerp(amount, green, color.g), Lerp(amount, blue, color.b)
end

local function ApplyFog(scale)
	local amount = State.fog
	if amount < 0.01 then return end

	local color = State.horizon

	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(Lerp(amount, 3000, 0) * scale)
	render.FogEnd(Lerp(amount, 14000, FOG_END) * scale)
	render.FogMaxDensity(Lerp(amount, 0.3, FOG_DENSITY))
	render.FogColor(color.r, color.g, color.b)

	return true
end

hook.Add("SetupWorldFog", "Aeris.Weather.Fog", function()
	if AerisArenes and AerisArenes.DrawFog and AerisArenes.DrawFog() then return true end

	return ApplyFog(1)
end)

hook.Add("SetupSkyboxFog", "Aeris.Weather.Fog", function(scale)
	return ApplyFog(scale)
end)

local function RedownloadLightmaps()
	timer.Create("Aeris.Weather.Lightmaps", LIGHTMAP_DELAY, 1, function()
		render.RedownloadAllLightmaps(true)
	end)
end

local lastLightLevel

timer.Create("Aeris.Weather.LightWatch", 1, 0, function()
	local level = GetGlobalInt("Aeris.Weather:LightLevel", 0)
	if level == 0 or level == lastLightLevel then return end

	lastLightLevel = level
	RedownloadLightmaps()
end)

net.Receive("Aeris.Weather:Thunder", function()
	local biome = net.ReadString()
	if State.biome ~= biome then return end

	local volume = Lerp(State.outdoor, 0.5, 1) * cfg.Sounds.Volume * Aeris.Ambiance.WeatherVolume()
	if volume <= 0 then return end

	timer.Simple(math.Rand(0.4, 2.5), function()
		sound.Play(table.Random(cfg.Sounds.Thunder), LocalPlayer():EyePos(), 0, math.random(90, 105), volume)
	end)
end)

