-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_sky.lua
local State = Aeris.Weather.State

local SKY_RADIUS = 100
local SUN_SIZE = 9
local SUN_GLOW_SIZE = 60
local TINT_RADIUS = 50
local NIGHT_ALPHA = 235
local STORM_ALPHA = 210
local DUSK_ALPHA = 90
local FOG_ALPHA = 245

local NIGHT_TINT = Color(8, 12, 30)
local STORM_TINT = Color(55, 60, 70)
local DUSK_TINT = Color(255, 110, 50)

local SUN_CORE = Color(255, 246, 225)
local SUN_GLOW = Color(255, 190, 120)

local GLOW_MATERIAL = CreateMaterial("AerisWeatherGlow", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_glow_04",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1
})

local CIRCLE_MATERIAL = Material("aeris/weather/circle.png", "smooth")

local drawColor = Color(255, 255, 255)
local tintColor = Color(0, 0, 0, 0)

local function DrawTint()
	local night = 1 - State.daylight
	local dark = State.dark
	local dusk = State.dusk
	local alpha = math.max(night * NIGHT_ALPHA, dark * STORM_ALPHA, dusk * DUSK_ALPHA)
	if alpha < 1 then return end

	local weight = night + dark + dusk

	tintColor.r = (NIGHT_TINT.r * night + STORM_TINT.r * dark + DUSK_TINT.r * dusk) / weight
	tintColor.g = (NIGHT_TINT.g * night + STORM_TINT.g * dark + DUSK_TINT.g * dusk) / weight
	tintColor.b = (NIGHT_TINT.b * night + STORM_TINT.b * dark + DUSK_TINT.b * dusk) / weight
	tintColor.a = alpha
	State.skyTints[#State.skyTints + 1] = tintColor:Copy()

	render.SetColorMaterial()
	render.CullMode(MATERIAL_CULLMODE_CW)
	render.DrawSphere(vector_origin, TINT_RADIUS, 8, 8, tintColor)
	render.CullMode(MATERIAL_CULLMODE_CCW)
end

local function DrawFogVeil()
	if State.fog < 0.01 then return end

	local horizon = State.horizon
	tintColor:SetUnpacked(horizon.r, horizon.g, horizon.b, State.fog * FOG_ALPHA)
	State.skyTints[#State.skyTints + 1] = tintColor:Copy()

	render.SetColorMaterial()
	render.CullMode(MATERIAL_CULLMODE_CW)
	render.DrawSphere(vector_origin, TINT_RADIUS, 8, 8, tintColor)
	render.CullMode(MATERIAL_CULLMODE_CCW)
end

local function DrawSun(sunDir)
	local visibility = math.Clamp(sunDir.z * 10 + 0.5, 0, 1) * (1 - State.dark * 0.9)
	if visibility < 0.01 then return end

	local pos = sunDir * SKY_RADIUS * 0.9
	local glow = 160 * visibility * (0.5 + State.dusk * 0.5)

	render.SetMaterial(GLOW_MATERIAL)
	drawColor:SetUnpacked(SUN_GLOW.r * glow / 255, SUN_GLOW.g * glow / 255, SUN_GLOW.b * glow / 255, 255)
	render.DrawQuadEasy(pos, -sunDir, SUN_GLOW_SIZE, SUN_GLOW_SIZE, drawColor, 0)

	render.SetMaterial(CIRCLE_MATERIAL)
	drawColor:SetUnpacked(SUN_CORE.r, SUN_CORE.g, SUN_CORE.b, 255 * visibility)
	render.DrawQuadEasy(pos, -sunDir, SUN_SIZE, SUN_SIZE, drawColor, 0)
end

hook.Add("PostDraw2DSkyBox", "Aeris.Weather.Sky", function()
	if not State.eye then return end

	local view = render.GetViewSetup(true)
	State.skyTints = {}

	render.OverrideDepthEnable(true, false)
	cam.Start3D(vector_origin, view.angles, view.fov, 0, 0, ScrW(), ScrH(), 1, SKY_RADIUS * 2)
		DrawTint()
		Aeris.Weather.DrawNightSky()
		DrawSun(Aeris.Weather.GetSunDirection())
		DrawFogVeil()
	cam.End3D()
	render.OverrideDepthEnable(false)
	if Aeris.Biomes and Aeris.Biomes.DrawSky then Aeris.Biomes.DrawSky() end
	if AerisArenes and AerisArenes.DrawFar then AerisArenes.DrawFar() end
	if AerisArenes and AerisArenes.DrawClouds then AerisArenes.DrawClouds() end
end)

