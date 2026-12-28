-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/cl_shapes.lua
local Shapes = {}
Aeris.Quests.Shapes = Shapes

local PALETTE = Material("aeris/quests/palette.png", "vertexlitgeneric")
local COLOR_COUNT = 12
local TUBE_SIDES = 7
local ROUND_SIDES = 20
local WOOD, BARK, STEEL, IRON, WHITE, RED = 1, 2, 3, 4, 5, 6
local GOLD, EMBER, BLUE, CYAN, ORANGE = 7, 8, 9, 11, 12

local cos, sin, pi = math.cos, math.sin, math.pi

local function getVertex(vPos, vNormal, iColor)
	return {pos = vPos, normal = vNormal, u = (iColor - 0.5) / COLOR_COUNT, v = 0.5}
end

local function addTriangle(tVertices, a, b, c)
	local flFacing = (b.pos - a.pos):Cross(c.pos - a.pos):Dot(a.normal + b.normal + c.normal)
	if flFacing < 0 then b, c = c, b end

	tVertices[#tVertices + 1] = a
	tVertices[#tVertices + 1] = b
	tVertices[#tVertices + 1] = c
end

local function addRings(tVertices, tRings, iSides)
	for iRing = 1, #tRings - 1 do
		local tLow, tHigh = tRings[iRing], tRings[iRing + 1]
		for iSide = 1, iSides do
			local iNext = iSide % iSides + 1
			addTriangle(tVertices, tLow[iSide], tHigh[iSide], tHigh[iNext])
			addTriangle(tVertices, tLow[iSide], tHigh[iNext], tLow[iNext])
		end
	end
end

local function getSides(vAxis)
	local vSide = math.abs(vAxis.z) > 0.9 and Vector(1, 0, 0) or Vector(0, 0, 1)
	local vRight = vAxis:Cross(vSide):GetNormalized()

	return vRight, vAxis:Cross(vRight):GetNormalized()
end

local function addTube(tVertices, tPoints, flRadius, iColor, bClosed)
	local tRings = {}
	local iCount = #tPoints
	for iPoint, vPoint in ipairs(tPoints) do
		local vBefore = tPoints[iPoint - 1] or bClosed and tPoints[iCount - 1] or vPoint
		local vAfter = tPoints[iPoint + 1] or bClosed and tPoints[2] or vPoint
		local vRight, vUp = getSides((vAfter - vBefore):GetNormalized())
		tRings[iPoint] = {}
		for iSide = 1, TUBE_SIDES do
			local flAngle = iSide / TUBE_SIDES * pi * 2
			local vOut = vRight * cos(flAngle) + vUp * sin(flAngle)
			tRings[iPoint][iSide] = getVertex(vPoint + vOut * flRadius, vOut, iColor)
		end
	end
	addRings(tVertices, tRings, TUBE_SIDES)
end

local function addLathe(tVertices, vBase, vAxis, tProfile, iColor)
	local vRight, vUp = getSides(vAxis)
	for iRow = 1, #tProfile - 1 do
		local tLow, tHigh = tProfile[iRow], tProfile[iRow + 1]
		local flRise, flGrow = tHigh[1] - tLow[1], tHigh[2] - tLow[2]
		local tRings = {{}, {}}
		for iSide = 1, ROUND_SIDES do
			local flAngle = iSide / ROUND_SIDES * pi * 2
			local vOut = vRight * cos(flAngle) + vUp * sin(flAngle)
			local vNormal = (vOut * flRise - vAxis * flGrow):GetNormalized()
			local iUsed = tHigh[3] or iColor
			tRings[1][iSide] = getVertex(vBase + vAxis * tLow[1] + vOut * tLow[2], vNormal, iUsed)
			tRings[2][iSide] = getVertex(vBase + vAxis * tHigh[1] + vOut * tHigh[2], vNormal, iUsed)
		end
		addRings(tVertices, tRings, ROUND_SIDES)
	end
end

local function getCircle(vCenter, vRight, vUp, flRadius, iSteps)
	local tPoints = {}
	for iStep = 0, iSteps do
		local flAngle = iStep / iSteps * pi * 2
		tPoints[iStep + 1] = vCenter + (vRight * cos(flAngle) + vUp * sin(flAngle)) * flRadius
	end

	return tPoints
end

local X, Y, Z = Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1)

local NET_CENTER, NET_RADIUS, NET_DEPTH = Vector(0, 0, 66), 13, 19
Shapes.NetBag = NET_CENTER - X * NET_DEPTH * 0.55

local function getBagPoint(flAngle, flPart)
	local flRadius = NET_RADIUS * (1 - flPart ^ 2.4)
	local vOut = Y * cos(flAngle) + Z * sin(flAngle)

	return NET_CENTER + vOut * flRadius - X * NET_DEPTH * flPart - Z * 5 * flPart ^ 2
end

local function buildNet(tVertices)
	addLathe(tVertices, vector_origin, Z, {{-20, 0}, {-20, 1.1}, {53, 0.85}, {53, 0}}, WOOD)
	addLathe(tVertices, vector_origin, Z, {{-9, 1.2}, {-9, 1.5}, {9, 1.45}, {9, 1.1}}, BLUE)
	addLathe(tVertices, vector_origin, Z, {{48, 1}, {48, 1.7}, {54, 1.7}, {54, 0}}, GOLD)
	addTube(tVertices, getCircle(NET_CENTER, Y, Z, NET_RADIUS, 28), 0.75, STEEL, true)

	local iThreads, iRows = 16, 7
	for iThread = 1, iThreads do
		local flAngle = iThread / iThreads * pi * 2
		local tPoints = {}
		for iRow = 0, iRows do tPoints[iRow + 1] = getBagPoint(flAngle, iRow / iRows * 0.985) end
		addTube(tVertices, tPoints, 0.16, WHITE)
	end
	for iRow = 1, iRows - 1 do
		local tPoints = {}
		for iStep = 0, iThreads do
			tPoints[iStep + 1] = getBagPoint(iStep / iThreads * pi * 2, iRow / iRows * 0.985)
		end
		addTube(tVertices, tPoints, 0.16, WHITE, true)
	end
end

local COIL_SLANT = 52
local COIL_CENTER = Vector(0, 0, 62)
Shapes.DetectorCoil = COIL_CENTER
Shapes.DetectorLamp = Vector(-3.8, 0, 6)

local function buildDetector(tVertices)
	local vFlat = Angle(COIL_SLANT, 0, 0):Forward()
	addLathe(tVertices, vector_origin, Z, {{-16, 0}, {-16, 0.8}, {61, 0.65}, {61, 0}}, IRON)
	addLathe(tVertices, vector_origin, Z, {{-15, 0.9}, {-15, 1.4}, {-6, 1.4}, {-6, 0.8}}, RED)
	addLathe(tVertices, Vector(0, 0, 1), Z, {{0, 0}, {0, 3.2}, {9, 3.2}, {10, 2.4}, {10, 0}}, GOLD)
	addLathe(tVertices, Vector(-3, 0, 6), -X, {{0, 0}, {0, 1.8}, {0.7, 1.6}, {0.7, 0}}, IRON)
	addTube(tVertices, getCircle(COIL_CENTER, Y, vFlat, 9.5, 28), 1.2, GOLD, true)
	addTube(tVertices, getCircle(COIL_CENTER, Y, vFlat, 5.5, 24), 0.7, IRON, true)
	addTube(tVertices, {COIL_CENTER - Y * 9, COIL_CENTER + Y * 9}, 0.6, IRON)
	addTube(tVertices, {COIL_CENTER - vFlat * 9, COIL_CENTER + vFlat * 9}, 0.6, IRON)

	local tCable = {}
	for iStep = 0, 40 do
		local flAngle = iStep * 0.9
		tCable[iStep + 1] = Vector(cos(flAngle) * 1.1, sin(flAngle) * 1.1, 11 + iStep * 1.18)
	end
	addTube(tVertices, tCable, 0.22, EMBER)
end

Shapes.TorchFire = Vector(0, 0, 27)

local function buildTorch(tVertices)
	addLathe(tVertices, vector_origin, Z, {{-13, 0}, {-13, 0.9}, {17, 1.35}, {17, 0}}, WOOD)
	addLathe(tVertices, vector_origin, Z, {{-4, 1.1}, {-4, 1.5}, {4, 1.6}, {4, 1.2}}, BARK)
	addLathe(tVertices, vector_origin, Z, {{15, 1.3}, {17, 2.6}, {24, 3.3}, {26, 2.6}, {26, 0}}, EMBER)
	for iBand = 0, 2 do
		addTube(tVertices, getCircle(Vector(0, 0, 17.5 + iBand * 3), X, Y, 2.8 + iBand * 0.32, 18), 0.45, ORANGE, true)
	end
	for iBar = 1, 4 do
		local vOut = Angle(0, iBar * 90, 0):Forward()
		local tBar = {vOut * 1.4 + Z * 14, vOut * 3.4 + Z * 18, vOut * 4.3 + Z * 25, vOut * 3.9 + Z * 28}
		addTube(tVertices, tBar, 0.35, IRON)
	end
end

local function buildMallet(tVertices)
	addLathe(tVertices, vector_origin, Z, {{-9, 0}, {-9, 1.1}, {24, 0.9}, {24, 0}}, WOOD)
	addLathe(tVertices, vector_origin, Z, {{-6, 1}, {-6, 1.45}, {4, 1.45}, {4, 1}}, RED)
	addLathe(tVertices, Vector(0, 0, 24) - X * 7.5, X, {
		{0, 0}, {0, 3.4, CYAN}, {2, 3.9, CYAN}, {2, 4.2, GOLD}, {3, 4.2, GOLD}, {3, 3.6, WOOD}, {12, 3.6, WOOD},
		{12, 4.2, GOLD}, {13, 4.2, GOLD}, {13, 3.9, CYAN}, {15, 3.4, CYAN}, {15, 0, CYAN},
	}, WOOD)
end

local BUILDERS = {mer = buildNet, desert = buildDetector, neiges = buildTorch, roche = buildMallet}
local meshes = {}

local function getMesh(sKind)
	if IsValid(meshes[sKind]) then return meshes[sKind] end

	local tVertices = {}
	BUILDERS[sKind](tVertices)
	meshes[sKind] = Mesh()
	meshes[sKind]:BuildFromTriangles(tVertices)

	return meshes[sKind]
end

function Shapes.Draw(sKind, mPlace, vLight)
	Aeris.Surf:ApplyLight(Aeris.Surf:SampleLight(vLight))
	cam.PushModelMatrix(mPlace, true)
	render.SetMaterial(PALETTE)
	getMesh(sKind):Draw()
	cam.PopModelMatrix()
end

