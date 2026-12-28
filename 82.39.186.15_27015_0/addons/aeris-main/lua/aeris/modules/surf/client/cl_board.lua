-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/client/cl_board.lua
local Surf = Aeris.Surf

local HALF_LENGTH, HALF_WIDTH, HALF_THICKNESS = 47, 11.5, 1.5
local LENGTH_STEPS, RING_STEPS = 44, 14
local NOSE_LIFT, TAIL_LIFT = 7, 2.4
local RAIL_POWER = 0.8
local UV_CENTER, UV_HALF = 0.25, 0.24
local DELTA = 0.002
local FIN_STEPS, FIN_ROWS = 6, 6
local FIN_UV = 0.01
local FINS = {
	{x = -36, y = 0, depth = 7, chord = 7},
	{x = -29, y = 6, depth = 5.5, chord = 6},
	{x = -29, y = -6, depth = 5.5, chord = 6},
}
local LIGHT_WHITENESS = 0.6
local LIGHT_SIDES = {
	[BOX_FRONT] = Vector(1, 0, 0),
	[BOX_BACK] = Vector(-1, 0, 0),
	[BOX_RIGHT] = Vector(0, 1, 0),
	[BOX_LEFT] = Vector(0, -1, 0),
	[BOX_TOP] = Vector(0, 0, 1),
	[BOX_BOTTOM] = Vector(0, 0, -1),
}

local abs, sin, cos, max, pi = math.abs, math.sin, math.cos, math.max, math.pi

local function getHalfWidth(s)
	if s > 0 then return HALF_WIDTH * max(1 - s ^ 2.3, 0) ^ 0.62 end

	return HALF_WIDTH * max(1 - abs(s) ^ 4.5, 0) ^ 0.5
end

local function getRocker(s)
	return NOSE_LIFT * max((s - 0.3) / 0.7, 0) ^ 2 + TAIL_LIFT * max((-s - 0.55) / 0.45, 0) ^ 2
end

local function signedPower(value)
	return value < 0 and -abs(value) ^ RAIL_POWER or value ^ RAIL_POWER
end

local function getPoint(along, turn)
	local s = sin(along * pi * 0.5)
	local thickness = HALF_THICKNESS * max(1 - abs(s) ^ 4, 0) ^ 0.5
	local y = getHalfWidth(s) * signedPower(cos(turn))

	return Vector(s * HALF_LENGTH, y, getRocker(s) + thickness * signedPower(sin(turn)) - HALF_THICKNESS), s
end

local function getNormal(along, turn)
	along = math.Clamp(along, DELTA * 2 - 1, 1 - DELTA * 2)
	local lengthwise = getPoint(along + DELTA, turn) - getPoint(along - DELTA, turn)
	local around = getPoint(along, turn + DELTA) - getPoint(along, turn - DELTA)

	return lengthwise:Cross(around):GetNormalized()
end

local function addTriangle(vertices, a, b, c)
	local facing = (b.pos - a.pos):Cross(c.pos - a.pos):Dot(a.normal + b.normal + c.normal)
	if facing < 0 then b, c = c, b end

	vertices[#vertices + 1] = a
	vertices[#vertices + 1] = b
	vertices[#vertices + 1] = c
end

local function addGrid(vertices, columns, rows, getVertex)
	local grid = {}
	for column = 0, columns do
		grid[column] = {}
		for row = 0, rows do grid[column][row] = getVertex(column / columns, row / rows) end
	end
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			local a, b = grid[column][row], grid[column + 1][row]
			local c, d = grid[column + 1][row + 1], grid[column][row + 1]
			addTriangle(vertices, a, b, c)
			addTriangle(vertices, a, c, d)
		end
	end
end

local function addHull(vertices, side)
	addGrid(vertices, LENGTH_STEPS, RING_STEPS, function(column, row)
		local along, turn = column * 2 - 1, side * row * pi
		local pos, s = getPoint(along, turn)

		return {
			pos = pos,
			normal = getNormal(along, turn),
			u = UV_CENTER + pos.y / HALF_WIDTH * UV_HALF + (side < 0 and 0.5 or 0),
			v = 0.5 - s * 0.5,
		}
	end)
end

local function addFin(vertices, fin, side)
	addGrid(vertices, FIN_STEPS, FIN_ROWS, function(column, row)
		local chord = fin.chord * (1 - row * 0.92) ^ 0.7
		local x = fin.x + chord * (0.5 - column) - fin.depth * 0.7 * row ^ 1.4
		local bulge = sin(pi * column) * 0.4 * (1 - row * 0.7)
		local drop = -HALF_THICKNESS * 1.7 - fin.depth * row

		return {
			pos = Vector(x, fin.y + side * bulge, drop + getRocker(fin.x / HALF_LENGTH)),
			normal = Vector((0.5 - column) * 0.5, side, 0):GetNormalized(),
			u = FIN_UV,
			v = FIN_UV,
		}
	end)
end

local shape
local function getShape()
	if IsValid(shape) then return shape end

	local vertices = {}
	addHull(vertices, 1)
	addHull(vertices, -1)
	for _, fin in ipairs(FINS) do
		addFin(vertices, fin, 1)
		addFin(vertices, fin, -1)
	end
	shape = Mesh()
	shape:BuildFromTriangles(vertices)

	return shape
end

local materials = {}
local function getMaterial(board)
	if not materials[board.class] then
		materials[board.class] = Material(board.path, "vertexlitgeneric smooth mips")
	end

	return materials[board.class]
end

function Surf:SampleLight(pos)
	local light = {}
	for side, normal in pairs(LIGHT_SIDES) do
		local color = render.ComputeLighting(pos, normal)
		local grey = (color.x + color.y + color.z) / 3
		light[side] = LerpVector(LIGHT_WHITENESS, color, Vector(grey, grey, grey))
	end

	return light
end

function Surf:ApplyLight(light)
	render.SetLocalModelLights()
	for side, color in pairs(light) do render.SetModelLighting(side, color.x, color.y, color.z) end
end

function Surf:DrawBoard(board, matrix)
	cam.PushModelMatrix(matrix, true)
	render.SetMaterial(getMaterial(board))
	getShape():Draw()
	cam.PopModelMatrix()
end

