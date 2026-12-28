-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rocket_crate/cl_parachute.lua
local Parachute = {}

local GORES = 12
local GORE_STEPS = 4
local ROWS = 8
local RADIUS = 150
local HEIGHT = 95
local VENT = 0.06
local BULGE = 0.07
local SCALLOP = 14
local ROPE_WIDTH = 1.2
local ROPE_COLOR = Color(40, 36, 38)
local CLOTH_COLORS = {{204, 28, 48}, {30, 27, 32}}
local LIGHT_DIR = Vector(0.4, 0.25, 0.88)
local matRope = Material("cable/cable2")
local matCloth = CreateMaterial("aeris_rocket_parachute", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1,
	["$model"] = 1,
})

local oMesh

local function getPoint(iColumn, iRow)
	local flGore = iColumn / GORE_STEPS
	local flFold = math.sin(flGore % 1 * math.pi)
	local flAngle = flGore / GORES * math.pi * 2
	local flDown = Lerp(iRow / ROWS, VENT, 1)
	local flWide = math.sin(flDown * math.pi * 0.54) * RADIUS * (1 - BULGE * (1 - flFold) * flDown)
	local flEdge = iRow == ROWS and flFold * SCALLOP or 0

	local flHigh = math.cos(flDown * math.pi * 0.54) * HEIGHT + flEdge

	return Vector(math.cos(flAngle) * flWide, math.sin(flAngle) * flWide, flHigh)
end

local function addTriangle(tVertices, vA, vB, vC, tColor)
	local vNormal = (vB - vA):Cross(vC - vA):GetNormalized()
	if vNormal:Dot(vA) < 0 then vNormal = -vNormal end
	local flShade = 0.42 + 0.58 * math.max(vNormal:Dot(LIGHT_DIR), 0)
	local cShade = Color(tColor[1] * flShade, tColor[2] * flShade, tColor[3] * flShade)
	for _, vPoint in ipairs({vA, vB, vC}) do
		tVertices[#tVertices + 1] = {pos = vPoint, color = cShade, u = 0, v = 0, normal = vNormal}
	end
end

local function build()
	local tVertices = {}
	for iColumn = 0, GORES * GORE_STEPS - 1 do
		local tColor = CLOTH_COLORS[math.floor(iColumn / GORE_STEPS) % 2 + 1]
		for iRow = 0, ROWS - 1 do
			local vA, vB = getPoint(iColumn, iRow), getPoint(iColumn + 1, iRow)
			local vC, vD = getPoint(iColumn + 1, iRow + 1), getPoint(iColumn, iRow + 1)
			addTriangle(tVertices, vA, vB, vC, tColor)
			addTriangle(tVertices, vA, vC, vD, tColor)
		end
	end
	oMesh = Mesh()
	oMesh:BuildFromTriangles(tVertices)
end

local function drawRopes(mPlace, vHook, flAlpha)
	render.SetMaterial(matRope)
	ROPE_COLOR.a = 255 * flAlpha
	for iGore = 0, GORES - 1 do
		render.DrawBeam(mPlace * getPoint(iGore * GORE_STEPS, ROWS), vHook, ROPE_WIDTH, 0, 1, ROPE_COLOR)
	end
end

function Parachute.Draw(vHook, vPos, aTilt, flCollapse)
	if not oMesh then build() end

	local mPlace = Matrix()
	mPlace:Translate(vPos)
	mPlace:Rotate(aTilt)
	mPlace:Scale(Vector(1 + flCollapse * 0.35, 1 + flCollapse * 0.35, math.max(1 - flCollapse, 0.05)))

	drawRopes(mPlace, vHook, 1 - flCollapse)
	matCloth:SetVector("$color2", render.GetLightColor(vPos) * 1.6 + Vector(0.18, 0.18, 0.18))
	render.SetMaterial(matCloth)
	cam.PushModelMatrix(mPlace)
		oMesh:Draw()
	cam.PopModelMatrix()
end

return Parachute

