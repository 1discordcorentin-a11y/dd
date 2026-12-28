-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_aurora.lua
local Biomes = Aeris.Biomes

local CURTAINS = {
	{
		yaw = 25, distance = 2.6, reach = 7, height = 1.8, columns = 130, seed = 3.1, power = 1,
		bends = {{0.8, 0.42, 0.1}, {0.5, 1.75, -0.18}, {0.09, 4.3, 0.34}},
		density = 0.17, drift = 0.0045, shimmer = 1.35, shimmerDrift = -0.0315,
		low = {190, 255, 205}, high = {235, 205, 255},
	},
	{
		yaw = 205, distance = 2.4, reach = 7, height = 1.7, columns = 130, seed = 8.7, power = 1,
		bends = {{0.7, 0.5, -0.09}, {0.52, 1.6, 0.16}, {0.08, 4.7, -0.38}},
		density = 0.19, drift = -0.0052, shimmer = 1.6, shimmerDrift = 0.027,
		low = {165, 255, 225}, high = {255, 190, 245},
	},
	{
		yaw = 95, distance = 4.1, reach = 7, height = 2.1, columns = 70, seed = 5.3, power = 0.8,
		bends = {{0.9, 0.38, 0.07}, {0.55, 1.3, -0.13}, {0.08, 3.7, 0.24}},
		density = 0.14, drift = 0.0035, shimmer = 1.2, shimmerDrift = 0.024,
		low = {130, 235, 255}, high = {190, 170, 255},
	},
	{
		yaw = 285, distance = 4.3, reach = 7.5, height = 2.2, columns = 70, seed = 1.9, power = 0.8,
		bends = {{1, 0.35, -0.06}, {0.6, 1.2, 0.12}, {0.09, 3.3, -0.22}},
		density = 0.13, drift = -0.0038, shimmer = 1.4, shimmerDrift = -0.021,
		low = {150, 255, 190}, high = {255, 150, 220},
	},
	{
		yaw = 340, distance = 5.2, reach = 8, height = 2.3, columns = 60, seed = 6.4, power = 0.7,
		bends = {{1.1, 0.33, 0.056}, {0.6, 1.1, -0.1}, {0.1, 3.1, 0.2}},
		density = 0.12, drift = 0.003, shimmer = 1.3, shimmerDrift = 0.018,
		low = {150, 255, 235}, high = {215, 170, 255},
	},
}
local SCALE = 9
local LEAN_X, LEAN_Y = 0.16, 0.1
local FOLD_SHIFT = 0.8
local SHEET_WIDTH = 0.4
local LOWEST_SIN, CLEAR_SIN = 0.08, 0.2
local RIM_WIDTH, RIM_LIGHT = 0.3, 0.08
local END_FADE = 0.35
local MIN_LIGHT = 0.12
local GLOW_RED, GLOW_GREEN, GLOW_BLUE = 45, 250, 190

local AURORA = CreateMaterial("aeris_biomes_aurore", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$detail"] = "color/white",
	["$detailscale"] = 1,
	["$detailblendmode"] = 0,
	["$color"] = "[5 5 5]",
	["$vertexcolor"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1,
})

local rays, shimmer

local sin, cos, sqrt, abs = math.sin, math.cos, math.sqrt, math.abs
local min, max, rad = math.min, math.max, math.rad
local meshPosition, meshTexCoord, meshColor = mesh.Position, mesh.TexCoord, mesh.Color
local meshAdvance = mesh.AdvanceVertex

local xs, ys, facings, lights = {}, {}, {}, {}
local detailMatrix, detailShift, detailScale = Matrix(), Vector(), Vector(1, 1, 1)
local bottom, top = Vector(), Vector()

local function getTexture(name)
	return Material("aeris/biomes/" .. name .. ".png", "noclamp smooth mips"):GetTexture("$basetexture")
end

local function smoothstep(low, high, value)
	local part = min(max((value - low) / (high - low), 0), 1)

	return part * part * (3 - 2 * part)
end

local function bendCurtain(curtain, now)
	local seed, columns = curtain.seed, curtain.columns
	local first, second, third = curtain.bends[1], curtain.bends[2], curtain.bends[3]
	local turnX, turnY = cos(rad(curtain.yaw)), sin(rad(curtain.yaw))

	for column = -1, columns + 1 do
		local along = (column / columns * 2 - 1) * curtain.reach
		local gust = 0.55 + 0.45 * sin(along * 0.6 - now * 0.08 + seed * 5)
		local wave1 = along * first[2] + now * first[3] + seed
		local wave2 = along * second[2] + now * second[3] + seed * 2 + 0.8 * sin(along * 0.31 + seed)
		local wave3 = along * third[2] + now * third[3] + seed * 3
		local side = along + second[1] * gust * FOLD_SHIFT * cos(wave2)
		local depth = curtain.distance + first[1] * sin(wave1) + second[1] * gust * sin(wave2)
			+ third[1] * gust * sin(wave3)
		xs[column] = depth * turnX - side * turnY
		ys[column] = depth * turnY + side * turnX
	end
end

local function faceCurtain(columns)
	for column = 0, columns do
		local x, y = xs[column], ys[column]
		local alongX, alongY = xs[column + 1] - xs[column - 1], ys[column + 1] - ys[column - 1]
		local length = sqrt((x * x + y * y) * (alongX * alongX + alongY * alongY))
		facings[column] = (x * alongY - y * alongX) / (length + 0.0001)
	end
	facings[-1], facings[columns + 1] = facings[0], facings[columns]
end

local function getRim(column)
	local before, here, after = facings[column - 1], facings[column], facings[column + 1]
	if before * after <= 0 then return RIM_LIGHT end

	return RIM_LIGHT + (1 - RIM_LIGHT) * smoothstep(0, RIM_WIDTH, min(abs(before), abs(here), abs(after)))
end

local function lightCurtain(curtain, now)
	local seed, columns = curtain.seed, curtain.columns

	for column = 0, columns do
		local x, y, facing = xs[column], ys[column], facings[column]
		local part = column / columns * 2 - 1
		local along = part * curtain.reach
		local patches = 0.5 + 0.3 * sin(along * 0.9 - now * 0.18 + seed * 4)
			+ 0.2 * sin(along * 2.3 + now * 0.27 + seed) + 0.16 * sin(along * 5.1 - now * 0.6 + seed * 7)
		local ends = smoothstep(0, END_FADE, 1 - part * part)
		local haze = smoothstep(LOWEST_SIN, CLEAR_SIN, 1 / sqrt(x * x + y * y + 1))
		local edge = (SHEET_WIDTH + 0.3) / sqrt(facing * facing + SHEET_WIDTH * SHEET_WIDTH)
		lights[column] = max(patches, MIN_LIGHT) * ends * haze * edge * getRim(column)
	end
end

local function drawCurtain(curtain, power, now)
	local columns, height = curtain.columns, curtain.height * SCALE
	local low, high = curtain.low, curtain.high
	local density, shift = curtain.reach * 2 / columns * curtain.density, now * curtain.drift % 1
	local lowRed, lowGreen, lowBlue = low[1] * power, low[2] * power, low[3] * power
	local highRed, highGreen, highBlue = high[1] * power, high[2] * power, high[3] * power

	detailShift.x = (now * curtain.shimmerDrift - shift * curtain.shimmer) % 1
	detailScale.x = curtain.shimmer
	detailMatrix:Identity()
	detailMatrix:SetTranslation(detailShift)
	detailMatrix:SetScale(detailScale)
	AURORA:SetMatrix("$detailtexturetransform", detailMatrix)
	render.SetMaterial(AURORA)

	mesh.Begin(MATERIAL_TRIANGLE_STRIP, columns * 2)
	for column = 0, columns do
		local x, y = xs[column] * SCALE, ys[column] * SCALE
		local light, u = lights[column], column * density + shift
		bottom:SetUnpacked(x, y, SCALE)
		meshPosition(bottom)
		meshTexCoord(0, u, 1)
		meshColor(min(lowRed * light, 255), min(lowGreen * light, 255), min(lowBlue * light, 255), 255)
		meshAdvance()
		top:SetUnpacked(x + LEAN_X * height, y + LEAN_Y * height, SCALE + height)
		meshPosition(top)
		meshTexCoord(0, u, 0)
		meshColor(min(highRed * light, 255), min(highGreen * light, 255), min(highBlue * light, 255), 255)
		meshAdvance()
	end
	mesh.End()
end

function Biomes.GetAuroraPulse(seed)
	local now = CurTime()

	return 0.7 + 0.2 * sin(now * 0.071 + seed) + 0.1 * sin(now * 0.19 + seed * 3)
end

function Biomes.DrawAurora(power)
	rays, shimmer = rays or getTexture("aurore_rideau"), shimmer or getTexture("aurore_rayons")
	if rays:IsError() or shimmer:IsError() then return end

	local now = CurTime()
	local view = render.GetViewSetup(true)

	AURORA:SetTexture("$basetexture", rays)
	AURORA:SetTexture("$detail", shimmer)
	render.OverrideDepthEnable(true, false)
	cam.Start3D(vector_origin, view.angles, view.fov, 0, 0, ScrW(), ScrH(), 1, 200)
		for _, curtain in ipairs(CURTAINS) do
			bendCurtain(curtain, now)
			faceCurtain(curtain.columns)
			lightCurtain(curtain, now)
			drawCurtain(curtain, power * curtain.power * Biomes.GetAuroraPulse(curtain.seed), now)
		end
	cam.End3D()
	render.OverrideDepthEnable(false, false)
end

function Biomes.DrawAuroraGlow(power)
	power = power * Biomes.GetAuroraPulse(CURTAINS[1].seed) * Aeris.Weather.State.outdoor
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
	cam.Start2D()
		surface.SetDrawColor(GLOW_RED * power, GLOW_GREEN * power, GLOW_BLUE * power)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	render.OverrideBlend(false)
end

