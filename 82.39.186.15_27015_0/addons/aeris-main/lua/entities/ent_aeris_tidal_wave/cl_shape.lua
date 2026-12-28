-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_tidal_wave/cl_shape.lua
local FRAMES = 24
local COLUMNS, ROWS = 26, 30
local FOAM_LIFT = 2.5
local WATER_REPEAT_U, WATER_REPEAT_V = 3, 2
local FOAM_REPEAT_U, FOAM_REPEAT_V = 4, 3
local BUILD_DELAY = 0.05

local DEEP, BODY, BRIGHT, FOAM = Vector(10, 62, 128), Vector(24, 128, 206), Vector(112, 226, 236), Vector(236, 252, 255)
local COLOR_STOPS = {
	{0, DEEP},
	{0.12, BODY},
	{0.26, BRIGHT},
	{0.37, FOAM},
	{0.54, FOAM},
	{0.6, BRIGHT},
	{0.76, BODY},
	{0.95, DEEP},
	{1, DEEP},
}

local PROFILE = {
	{Vector(-190, -0.18), Vector(-190, -0.18)},
	{Vector(-112, 0.2), Vector(-112, 0.18)},
	{Vector(-48, 0.68), Vector(-46, 0.62)},
	{Vector(-6, 0.97), Vector(2, 0.95)},
	{Vector(14, 1), Vector(52, 1)},
	{Vector(26, 0.94), Vector(104, 0.72)},
	{Vector(22, 0.82), Vector(74, 0.7)},
	{Vector(20, 0.52), Vector(14, 0.52)},
	{Vector(34, 0.16), Vector(24, 0.14)},
	{Vector(92, -0.18), Vector(92, -0.18)},
}

local sin, abs, Clamp = math.sin, math.abs, math.Clamp
local Shape = {Frames = FRAMES, Water = {}, Foam = {}}

local function getProfilePoint(nPart, nCurl)
	local nPosition = nPart * (#PROFILE - 1)
	local iIndex = math.min(math.floor(nPosition), #PROFILE - 2)
	local tPoints = {}
	for i = 1, 4 do
		local tKeys = PROFILE[Clamp(iIndex + i - 1, 1, #PROFILE)]
		tPoints[i] = LerpVector(nCurl, tKeys[1], tKeys[2])
	end

	local t = nPosition - iIndex
	local a, b, c, d = tPoints[1], tPoints[2], tPoints[3], tPoints[4]

	return (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t ^ 2 + (b * 3 - a - c * 3 + d) * t ^ 3) * 0.5
end

function Shape.GetPoint(nSide, nPart, nCurl, nHalfWidth, nHeight)
	local nEdge = abs(nSide)
	local nRipple = sin(nSide * 9 + 1) * 0.5 + sin(nSide * 17 + nCurl * 3) * 0.5
	local vProfile = getProfilePoint(nPart, Clamp(nCurl * (1.06 - 0.65 * nEdge ^ 2) + nRipple * 0.07, 0, 1))
	local nTaper = (1 - nEdge ^ 4.5) ^ 0.8
	local nTall = nTaper * (1 + nRipple * 0.065)

	return Vector(vProfile.x * (0.35 + 0.65 * nTaper) - 70 * nSide ^ 2, nSide * nHalfWidth, vProfile.y * nHeight * nTall)
end

local function getColor(nPart)
	for i = 2, #COLOR_STOPS do
		local tLow, tHigh = COLOR_STOPS[i - 1], COLOR_STOPS[i]
		if nPart <= tHigh[1] then return LerpVector((nPart - tLow[1]) / (tHigh[1] - tLow[1]), tLow[2], tHigh[2]) end
	end

	return DEEP
end

local function getFoamAlpha(nSide, nPart)
	local nLip = math.exp(-((nPart - 0.5) / 0.085) ^ 2)
	local nToe = math.exp(-((nPart - 0.99) / 0.04) ^ 2)
	local nCrest = 0.9 * math.exp(-((nPart - 0.38) / 0.055) ^ 2)
	local nBack = 0.4 * math.exp(-((nPart - 0.05) / 0.055) ^ 2)
	local nFace = 0.05 * math.exp(-((nPart - 0.72) / 0.12) ^ 2)

	return Clamp(nLip + nToe * 0.75 + nCrest + nBack + nFace + 0.03 + abs(nSide) ^ 6 * 0.5, 0, 1)
end

local function buildGrid(nCurl, nHalfWidth, nHeight)
	local tGrid = {}
	for iColumn = 0, COLUMNS do
		tGrid[iColumn] = {}
		for iRow = 0, ROWS do
			tGrid[iColumn][iRow] = Shape.GetPoint(iColumn / COLUMNS * 2 - 1, iRow / ROWS, nCurl, nHalfWidth, nHeight)
		end
	end

	return tGrid
end

local function getNormal(tGrid, iColumn, iRow)
	local vSide = tGrid[math.min(iColumn + 1, COLUMNS)][iRow] - tGrid[math.max(iColumn - 1, 0)][iRow]
	local vAlong = tGrid[iColumn][math.min(iRow + 1, ROWS)] - tGrid[iColumn][math.max(iRow - 1, 0)]

	return vAlong:Cross(vSide):GetNormalized()
end

local function addWater(tGrid, iColumn, iRow)
	local nPart = iRow / ROWS
	local vColor, vNormal = getColor(nPart), getNormal(tGrid, iColumn, iRow)
	local nShade = Clamp(0.84 + 0.2 * vNormal.z + 0.06 * vNormal.y, 0.6, 1)
	mesh.Position(tGrid[iColumn][iRow])
	mesh.TexCoord(0, iColumn / COLUMNS * WATER_REPEAT_U, nPart * WATER_REPEAT_V)
	mesh.Color(vColor.x * nShade, vColor.y * nShade, vColor.z * nShade, 255)
	mesh.AdvanceVertex()
end

local function addFoam(tGrid, iColumn, iRow)
	local nPart = iRow / ROWS
	mesh.Position(tGrid[iColumn][iRow] + getNormal(tGrid, iColumn, iRow) * FOAM_LIFT)
	mesh.TexCoord(0, iColumn / COLUMNS * FOAM_REPEAT_U, nPart * FOAM_REPEAT_V)
	mesh.Color(255, 255, 255, 255 * getFoamAlpha(iColumn / COLUMNS * 2 - 1, nPart))
	mesh.AdvanceVertex()
end

local function buildMesh(tGrid, fnAdd)
	local oMesh = Mesh()
	mesh.Begin(oMesh, MATERIAL_QUADS, COLUMNS * ROWS)
	for iColumn = 0, COLUMNS - 1 do
		for iRow = 0, ROWS - 1 do
			fnAdd(tGrid, iColumn, iRow)
			fnAdd(tGrid, iColumn, iRow + 1)
			fnAdd(tGrid, iColumn + 1, iRow + 1)
			fnAdd(tGrid, iColumn + 1, iRow)
		end
	end
	mesh.End()

	return oMesh
end

function Shape.Build(iFrame, nHalfWidth, nHeight)
	if Shape.Foam[iFrame] then return end

	local tGrid = buildGrid((iFrame - 1) / (FRAMES - 1), nHalfWidth, nHeight)
	Shape.Water[iFrame] = buildMesh(tGrid, addWater)
	Shape.Foam[iFrame] = buildMesh(tGrid, addFoam)
end

function Shape.Prepare(nHalfWidth, nHeight)
	local iFrame = 0
	timer.Create("aeris/tidal-wave/build", BUILD_DELAY, FRAMES, function()
		iFrame = iFrame + 1
		Shape.Build(iFrame, nHalfWidth, nHeight)
	end)
end

return Shape

