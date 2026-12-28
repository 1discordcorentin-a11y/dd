-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_shapes.lua
local Casino = Aeris.Casino
local CFG = Casino.Config
local Shapes = {}
Casino.Shapes = Shapes

local SEGMENTS = 20
local CHIP_HEIGHT = 0.42
local LIGHT_DELAY = 1
local LIGHT_GAIN = 1.5
local LIGHT_MIN = 0.45
local SUN = Vector(0.5, 0.6, 0.62)
local MAX_STACK = 12

local MAT_COLOR = Material("color")

local circle = {}
for i = 0, SEGMENTS do
	local angle = math.rad(i * 360 / SEGMENTS)
	circle[i] = Vector(math.cos(angle), math.sin(angle), 0)
end

function Shapes.GetLight(station)
	if (station.nextLight or 0) < RealTime() then
		station.nextLight = RealTime() + LIGHT_DELAY
		local light = render.GetLightColor(station.center + vector_up * 30) * LIGHT_GAIN
		station.light = math.Clamp(math.max(light.x, light.y, light.z), LIGHT_MIN, 1)
	end

	return station.light
end

function Shapes.StartPlane(station, origin, right, normal, scale)
	local pos, ang = LocalToWorld(origin, right:AngleEx(normal), station.pos, station.ang)
	cam.Start3D2D(pos, ang, scale)
end

local function addVertex(pos, r, g, b)
	mesh.Position(pos)
	mesh.Color(r, g, b, 255)
	mesh.AdvanceVertex()
end

local function shade(color, isWhite, amount)
	local r, g, b = color.r, color.g, color.b
	if isWhite then r, g, b = 240, 240, 236 end

	return r * amount, g * amount, b * amount
end

local function drawDisc(center, radius, r, g, b)
	mesh.Begin(MATERIAL_TRIANGLES, SEGMENTS)
	for i = 0, SEGMENTS - 1 do
		addVertex(center, r, g, b)
		addVertex(center + circle[i + 1] * radius, r, g, b)
		addVertex(center + circle[i] * radius, r, g, b)
	end
	mesh.End()
end

local function drawRim(pos, radius, height, color, light)
	local top = Vector(0, 0, height)
	mesh.Begin(MATERIAL_QUADS, SEGMENTS)
	for i = 0, SEGMENTS - 1 do
		local from, to = circle[i] * radius, circle[i + 1] * radius
		local r, g, b = shade(color, i % 4 == 0, light * (0.62 + 0.3 * math.max(circle[i]:Dot(SUN), 0)))
		addVertex(pos + from, r, g, b)
		addVertex(pos + from + top, r, g, b)
		addVertex(pos + to + top, r, g, b)
		addVertex(pos + to, r, g, b)
	end
	mesh.End()
end

local function drawChip(pos, radius, color, light)
	drawRim(pos, radius, CHIP_HEIGHT * 0.94, color, light)
	local top = pos + Vector(0, 0, CHIP_HEIGHT * 0.94)
	drawDisc(top, radius, shade(color, false, light))
	drawDisc(top + Vector(0, 0, 0.02), radius * 0.72, shade(color, true, light))
	drawDisc(top + Vector(0, 0, 0.04), radius * 0.6, shade(color, false, light * 0.94))
end

function Shapes.DrawStack(pos, amount, radius, light)
	render.SetMaterial(MAT_COLOR)
	local count = 0
	for i = #CFG.Chips, 1, -1 do
		local chip = CFG.Chips[i]
		while amount >= chip.value and count < MAX_STACK do
			drawChip(pos + Vector(0, 0, count * CHIP_HEIGHT), radius, chip.color, light)
			amount = amount - chip.value
			count = count + 1
		end
	end
end

