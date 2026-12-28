-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/client/cl_dice.lua
local CORNER = 0.3
local CORNER_ANGLES = {45, 30, 15, 0}
local FACE_UNITS = 100
local FACE_LIFT = 1.004
local PIP_SIZE = 21
local PIP_SPREAD = 27
local PIP_BEVEL = 2
local NUMBER_WIDTH, NUMBER_HEIGHT = 78, 104
local NUMBER_FONT = 72
local LIGHT_OFFSET = Vector(3, -2.4, 5)
local LIGHT_POWER = 1.3
local GLOSS_POWER = 26
local GLOSS_STRENGTH = 150
local FRONT_PIPS = 6

local FACES = {
	{normal = Vector(1, 0, 0), right = Vector(0, 1, 0)},
	{normal = Vector(-1, 0, 0), right = Vector(0, -1, 0), pips = 1},
	{normal = Vector(0, 1, 0), right = Vector(-1, 0, 0), pips = 3},
	{normal = Vector(0, -1, 0), right = Vector(1, 0, 0), pips = 4},
	{normal = Vector(0, 0, 1), right = Vector(0, 1, 0), pips = 5},
	{normal = Vector(0, 0, -1), right = Vector(0, 1, 0), pips = 2},
}

local PIPS = {
	{{0, 0}},
	{{-1, -1}, {1, 1}},
	{{-1, -1}, {0, 0}, {1, 1}},
	{{-1, -1}, {1, -1}, {-1, 1}, {1, 1}},
	{{-1, -1}, {1, -1}, {0, 0}, {-1, 1}, {1, 1}},
	{{-1, -1}, {1, -1}, {-1, 0}, {1, 0}, {-1, 1}, {1, 1}},
}

local MATERIAL = CreateMaterial("aeris_chatbox_dice", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$nocull"] = 1,
})

local max, min, sqrt = math.max, math.min, math.sqrt
local meshPosition, meshColor, meshAdvance = mesh.Position, mesh.Color, mesh.AdvanceVertex
local vertices, quads

local function getSteps()
	local steps = {}
	for _, angle in ipairs(CORNER_ANGLES) do
		steps[#steps + 1] = -(1 - CORNER + CORNER * math.tan(math.rad(angle)))
	end
	for i = #CORNER_ANGLES, 1, -1 do steps[#steps + 1] = -steps[i] end

	return steps
end

local function addVertex(face, x, y)
	local flat = 1 - CORNER
	local pos = face.normal + face.right * x + face.normal:Cross(face.right) * y
	local inner = Vector(
		math.Clamp(pos.x, -flat, flat),
		math.Clamp(pos.y, -flat, flat),
		math.Clamp(pos.z, -flat, flat)
	)
	local normal = (pos - inner):GetNormalized()
	local rounded = inner + normal * CORNER
	vertices[#vertices + 1] = {
		pos = rounded, normal = normal,
		x = rounded.x, y = rounded.y, z = rounded.z,
		nx = normal.x, ny = normal.y, nz = normal.z,
		r = 0, g = 0, b = 0,
	}

	return #vertices
end

local function addFace(face, steps)
	local count = #steps
	local first = #vertices
	for _, x in ipairs(steps) do
		for _, y in ipairs(steps) do addVertex(face, x, y) end
	end
	for column = 0, count - 2 do
		for row = 1, count - 1 do
			local a = first + column * count + row
			local quad = {vertices[a], vertices[a + 1], vertices[a + count + 1], vertices[a + count]}
			quad.normal = (quad[1].normal + quad[3].normal):GetNormalized()
			quad.limit = quad.normal:Dot((quad[1].pos + quad[3].pos) / 2)
			quads[#quads + 1] = quad
		end
	end
end

local function buildShape()
	vertices, quads = {}, {}
	local steps = getSteps()
	for _, face in ipairs(FACES) do addFace(face, steps) end
end

local function toLocal(axes, offset)
	return Vector(offset:Dot(axes.x), offset:Dot(axes.y), offset:Dot(axes.z))
end

local function getDirection(target, vertex)
	local x, y, z = target.x - vertex.x, target.y - vertex.y, target.z - vertex.z
	local length = sqrt(x * x + y * y + z * z)

	return x / length, y / length, z / length
end

local function shade(style, light, eye)
	local dark, base, strength = style.dark, style.base, GLOSS_STRENGTH * style.gloss
	for _, vertex in ipairs(vertices) do
		local nx, ny, nz = vertex.nx, vertex.ny, vertex.nz
		local lx, ly, lz = getDirection(light, vertex)
		local ex, ey, ez = getDirection(eye, vertex)
		local hx, hy, hz = lx + ex, ly + ey, lz + ez
		local facing = (nx * hx + ny * hy + nz * hz) / sqrt(hx * hx + hy * hy + hz * hz)
		local gloss = max(facing, 0) ^ GLOSS_POWER * strength
		local lit = ((nx * lx + ny * ly + nz * lz) * 0.5 + 0.5) ^ LIGHT_POWER
		vertex.r = min(dark.r + (base.r - dark.r) * lit + gloss, 255)
		vertex.g = min(dark.g + (base.g - dark.g) * lit + gloss, 255)
		vertex.b = min(dark.b + (base.b - dark.b) * lit + gloss, 255)
	end
end

local function drawBody(eye)
	local visible = {}
	for _, quad in ipairs(quads) do
		if quad.normal:Dot(eye) > quad.limit then visible[#visible + 1] = quad end
	end

	render.SetMaterial(MATERIAL)
	mesh.Begin(MATERIAL_QUADS, #visible)
	for _, quad in ipairs(visible) do
		for i = 1, 4 do
			local vertex = quad[i]
			meshPosition(vertex.pos)
			meshColor(vertex.r, vertex.g, vertex.b, 255)
			meshAdvance()
		end
	end
	mesh.End()
end

local function drawPips(count, style)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	for _, pip in ipairs(PIPS[count]) do
		local x, y = pip[1] * PIP_SPREAD, pip[2] * PIP_SPREAD
		RNDX.DrawCircle(x, y + PIP_BEVEL, PIP_SIZE, style.bevel)
		RNDX.DrawCircle(x, y, PIP_SIZE, style.ink)
	end
end

local function drawNumber(text, style, pos, angle, unit)
	local font = Aeris.HUD.Font(NUMBER_FONT, "ExtraBold")
	surface.SetFont(font)
	local width, height = surface.GetTextSize(text)
	local fit = min(NUMBER_WIDTH / width, NUMBER_HEIGHT / height)

	cam.Start3D2D(pos, angle, unit * fit)
		draw.SimpleText(text, font, 0, PIP_BEVEL / fit, style.bevel, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, font, 0, 0, style.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function toWorld(axes, offset)
	return axes.x * offset.x + axes.y * offset.y + axes.z * offset.z
end

local function drawFace(face, die, axes, eye)
	if face.normal:Dot(eye - face.normal) <= 0 then return end

	local normal = toWorld(axes, face.normal)
	local pos = die.pos + normal * (die.size / 2 * FACE_LIFT)
	local angle = toWorld(axes, face.right):AngleEx(normal)
	local unit = die.size / FACE_UNITS
	if not face.pips and die.text then return drawNumber(die.text, die.style, pos, angle, unit) end

	cam.Start3D2D(pos, angle, unit)
		drawPips(face.pips or FRONT_PIPS, die.style)
	cam.End3D2D()
end

function Aeris.Chatbox:DrawDie(die, eyePos, view)
	if not vertices then buildShape() end

	local angle = die.angle
	local axes = {x = angle:Forward(), y = -angle:Right(), z = angle:Up()}
	local half = die.size / 2
	local eye = toLocal(axes, eyePos - die.pos) / half
	local light = toLocal(axes, toWorld(view, LIGHT_OFFSET))
	shade(die.style, light, eye)

	local matrix = Matrix()
	matrix:SetTranslation(die.pos)
	matrix:SetAngles(angle)
	matrix:Scale(Vector(half, half, half))
	cam.PushModelMatrix(matrix)
	drawBody(eye)
	cam.PopModelMatrix()

	for _, face in ipairs(FACES) do drawFace(face, die, axes, eye) end
end

