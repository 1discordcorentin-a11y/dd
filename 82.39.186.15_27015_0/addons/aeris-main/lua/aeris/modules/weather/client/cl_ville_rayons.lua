-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_ville_rayons.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local CONFIG = Aeris.Weather.Config.City.Shafts
local State = Aeris.Weather.State
local MATERIAL = Material("aeris/weather/ville_rayons")

local VIEW_REFLECTION, VIEW_REFRACTION = 3, 4
local VARIANTS = 4
local MIN_LIGHT = 0.004
local PHASE_STEP = 1.7

local direction = CONFIG.Angles:Forward()
local shafts, shown = {}, {}

for index, shaft in ipairs(CONFIG.List) do
	local foot = Vector(shaft[1], shaft[2], shaft[3])
	local top = foot - direction * shaft[4]
	shafts[index] = {
		top = top,
		foot = foot,
		center = (top + foot) / 2,
		half = shaft[5] / 2,
		column = index % VARIANTS / VARIANTS,
		phase = index * PHASE_STEP
	}
end

local function ease(value, range)
	local share = math.Clamp((value - range[1]) / (range[2] - range[1]), 0, 1)

	return share * share * (3 - 2 * share)
end

local function getStrength()
	local cover = ease(State.clouds, CONFIG.Clouds)

	return CONFIG.Strength * State.daylight * (1 - cover) * (1 - State.fog)
end

local function getLight(shaft, eye)
	local distance, nearest = util.DistanceToLine(shaft.top, shaft.foot, eye)
	if distance > CONFIG.Far[2] then return 0 end

	local toCenter = shaft.center - eye
	toCenter:Normalize()
	local side = direction:Cross(eye - nearest)
	local slant = direction:Cross(toCenter):Length()
	side:Normalize()
	shaft.side = side * shaft.half

	local breath = 1 - CONFIG.Breath * (0.5 + 0.5 * math.sin(CurTime() * CONFIG.BreathRate + shaft.phase))
	local towardSun = Lerp(0.5 - 0.5 * toCenter:Dot(direction), CONFIG.SunBehind, 1)

	return ease(distance, CONFIG.Near) * (1 - ease(distance, CONFIG.Far)) * ease(slant, CONFIG.Slant)
		* breath * towardSun
end

local function addCorner(pos, u, v, red, green, blue)
	mesh.Position(pos)
	mesh.TexCoord(0, u, v)
	mesh.Color(red, green, blue, 255)
	mesh.AdvanceVertex()
end

local function drawShown(strength)
	local tint = CONFIG.LowColor:Lerp(CONFIG.HighColor, ease(Aeris.Weather.GetSunDirection().z, CONFIG.SunHeight))
	render.SetMaterial(MATERIAL)
	mesh.Begin(MATERIAL_QUADS, #shown)
	for _, shaft in ipairs(shown) do
		local light = strength * shaft.light
		local red, green, blue = tint.r * light, tint.g * light, tint.b * light
		local left, right = shaft.column, shaft.column + 1 / VARIANTS
		addCorner(shaft.top - shaft.side, left, 0, red, green, blue)
		addCorner(shaft.top + shaft.side, right, 0, red, green, blue)
		addCorner(shaft.foot + shaft.side, right, 1, red, green, blue)
		addCorner(shaft.foot - shaft.side, left, 1, red, green, blue)
	end
	mesh.End()
end

hook.Add("PostDrawTranslucentRenderables", "aeris/weather/draw-city-shafts", function(isDepth, _, isSkybox3D)
	if isDepth or isSkybox3D or not State.eye or State.eye.z < CONFIG.LowestZ then return end

	local strength = getStrength()
	if strength < MIN_LIGHT then return end

	local view = render.GetViewSetup()
	if view.viewid == VIEW_REFLECTION or view.viewid == VIEW_REFRACTION then return end

	table.Empty(shown)
	for _, shaft in ipairs(shafts) do
		shaft.light = getLight(shaft, view.origin)
		if shaft.light * strength > MIN_LIGHT then shown[#shown + 1] = shaft end
	end
	if #shown > 0 then drawShown(strength) end
end)

