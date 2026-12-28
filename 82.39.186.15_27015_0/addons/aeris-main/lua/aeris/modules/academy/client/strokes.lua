-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/strokes.lua
Aeris.Academy.Strokes = {}

local Strokes = Aeris.Academy.Strokes
local CFG = Aeris.Academy.Config

local MAT_CHALK = Material("aeris/academie/craie")
local MAT_BOARD = Material("aeris/academie/fond")
local MAT_BRUSH = Material("aeris/academie/brosse")
local MAT_DUST = Material("aeris/academie/nuage")

local GRAIN_SIZE = 512
local CHALK_DISC = 10
local BRUSH_DISC = 16
local BRUSH_CORE = 0.82
local BRUSH_ALPHA = 236
local STREAK_ALPHA = 15
local STREAK_LENGTH = 5
local CURVE_STEP = 7
local MAX_CURVE_STEPS = 10
local CURVE_BEND = 5
local SHARP_TURN = 0.5
local STRIDE = 4
local MAX_INDICES = 30000
local QUAD_INDICES = 6
local TRIANGLE_INDICES = 3

local meshBegin, meshEnd = mesh.Begin, mesh.End
local meshPosition, meshColor, meshTexCoord = mesh.Position, mesh.Color, mesh.TexCoord
local meshAdvance = mesh.AdvanceVertex
local sqrt, ceil, sin, cos, abs = math.sqrt, math.ceil, math.sin, math.cos, math.abs
local vPosition = Vector()

local function push(tLine, fX, fY, fTangentX, fTangentY)
	local iCount = #tLine
	tLine[iCount + 1], tLine[iCount + 2], tLine[iCount + 3], tLine[iCount + 4] = fX, fY, fTangentX, fTangentY
end

local function normalize(fX, fY)
	local fLength = sqrt(fX * fX + fY * fY)
	if fLength < 0.001 then return 1, 0, 0 end

	return fX / fLength, fY / fLength, fLength
end

local function pushCurve(tLine, fX0, fY0, fX1, fY1, fX2, fY2)
	local fLength = math.Distance(fX0, fY0, fX1, fY1) + math.Distance(fX1, fY1, fX2, fY2)
	local fBend = fLength - math.Distance(fX0, fY0, fX2, fY2)
	local iSteps = math.Clamp(ceil(math.min(fLength / CURVE_STEP, sqrt(fBend * CURVE_BEND))), 1, MAX_CURVE_STEPS)

	for i = 1, iSteps do
		local t = i / iSteps
		local fA, fB, fC = (1 - t) * (1 - t), 2 * t * (1 - t), t * t
		local fTangentX, fTangentY = normalize(
			(1 - t) * (fX1 - fX0) + t * (fX2 - fX1),
			(1 - t) * (fY1 - fY0) + t * (fY2 - fY1)
		)
		push(tLine, fA * fX0 + fB * fX1 + fC * fX2, fA * fY0 + fB * fY1 + fC * fY2, fTangentX, fTangentY)
	end
end

function Strokes.BuildLine(tPoints, iFrom, bFinal)
	local tLine = {}
	local iCount = #tPoints / 2
	if iCount == 1 then
		push(tLine, tPoints[1], tPoints[2], 1, 0)

		return tLine
	end

	local function point(i) return tPoints[i * 2 - 1], tPoints[i * 2] end

	local fX, fY = point(iFrom)
	local fNextX, fNextY = point(iFrom + 1)
	local fTangentX, fTangentY = normalize(fNextX - fX, fNextY - fY)
	local fMidX, fMidY = (fX + fNextX) / 2, (fY + fNextY) / 2
	if iFrom == 1 then push(tLine, fX, fY, fTangentX, fTangentY) end
	push(tLine, fMidX, fMidY, fTangentX, fTangentY)

	for i = iFrom + 1, iCount - 1 do
		local fX1, fY1 = point(i)
		local fX2, fY2 = point(i + 1)
		local fEndX, fEndY = (fX1 + fX2) / 2, (fY1 + fY2) / 2
		pushCurve(tLine, fMidX, fMidY, fX1, fY1, fEndX, fEndY)
		fMidX, fMidY = fEndX, fEndY
	end

	if bFinal then
		local fLastX, fLastY = point(iCount)
		fTangentX, fTangentY = normalize(fLastX - fMidX, fLastY - fMidY)
		push(tLine, fLastX, fLastY, fTangentX, fTangentY)
	end

	return tLine
end

function Strokes.BuildPolyline(tPoints)
	local tLine = {}
	local iCount = #tPoints

	for i = 1, iCount, 2 do
		local iPrevious, iNext = math.max(i - 2, 1), math.min(i + 2, iCount - 1)
		local fTangentX, fTangentY = normalize(
			tPoints[iNext] - tPoints[iPrevious],
			tPoints[iNext + 1] - tPoints[iPrevious + 1]
		)
		push(tLine, tPoints[i], tPoints[i + 1], fTangentX, fTangentY)
	end

	return tLine
end

local function vertex(fX, fY, fU, fV, cColor, iAlpha)
	vPosition:SetUnpacked(fX, fY, 0)
	meshPosition(vPosition)
	meshColor(cColor.r, cColor.g, cColor.b, iAlpha)
	meshTexCoord(0, fU, fV)
	meshAdvance()
end

local function chalkVertex(fX, fY, cColor, iAlpha)
	vertex(fX, fY, fX / GRAIN_SIZE, fY / GRAIN_SIZE, cColor, iAlpha)
end

local function boardVertex(fX, fY, cColor, iAlpha)
	vertex(fX, fY, fX / CFG.Canvas.width, fY / CFG.Canvas.height, cColor, iAlpha)
end

local function drawBatches(iPrimitive, iIndices, iItems, iPerItem, fnItem)
	local iBatch = math.floor(MAX_INDICES / (iPerItem * iIndices))

	for iStart = 1, iItems, iBatch do
		local iEnd = math.min(iStart + iBatch - 1, iItems)
		meshBegin(iPrimitive, (iEnd - iStart + 1) * iPerItem)
		for i = iStart, iEnd do
			fnItem(i)
		end
		meshEnd()
	end
end

local function getPressure(fX, fY)
	return 218 + 37 * sin(fX * 0.021 + sin(fY * 0.017) * 2)
end

local function findDiscs(tLine, bCapStart, bCapEnd)
	local tDiscs = {}
	local iLast = #tLine - STRIDE + 1
	if bCapStart then tDiscs[1] = 1 end

	for i = 1 + STRIDE, iLast, STRIDE do
		local fDot = tLine[i + 2] * tLine[i - 2] + tLine[i + 3] * tLine[i - 1]
		if fDot < SHARP_TURN then
			tDiscs[#tDiscs + 1] = i - STRIDE
			tDiscs[#tDiscs + 1] = i
		end
	end
	if bCapEnd then tDiscs[#tDiscs + 1] = iLast end

	return tDiscs
end

local function chalkRim(fX, fY, fRadius, cColor, iStep)
	local fAngle = iStep / CHALK_DISC * math.pi * 2
	chalkVertex(fX + cos(fAngle) * fRadius, fY + sin(fAngle) * fRadius, cColor, 0)
end

local function chalkDisc(fX, fY, fRadius, cColor)
	local iPressure = getPressure(fX, fY)
	for i = 0, CHALK_DISC - 2, 2 do
		chalkVertex(fX, fY, cColor, iPressure)
		chalkRim(fX, fY, fRadius, cColor, i)
		chalkRim(fX, fY, fRadius, cColor, i + 1)
		chalkRim(fX, fY, fRadius, cColor, i + 2)
	end
end

local function chalkSegment(tLine, i, fRadius, cColor)
	local fX0, fY0, fX1, fY1 = tLine[i], tLine[i + 1], tLine[i + 4], tLine[i + 5]
	local fNormalX0, fNormalY0 = -tLine[i + 3] * fRadius, tLine[i + 2] * fRadius
	local fNormalX1, fNormalY1 = -tLine[i + 7] * fRadius, tLine[i + 6] * fRadius
	local iPressure0, iPressure1 = getPressure(fX0, fY0), getPressure(fX1, fY1)

	for iSide = -1, 1, 2 do
		chalkVertex(fX0, fY0, cColor, iPressure0)
		chalkVertex(fX1, fY1, cColor, iPressure1)
		chalkVertex(fX1 + fNormalX1 * iSide, fY1 + fNormalY1 * iSide, cColor, 0)
		chalkVertex(fX0 + fNormalX0 * iSide, fY0 + fNormalY0 * iSide, cColor, 0)
	end
end

function Strokes.CountChalk(tLine, tDiscs)
	return (#tLine / STRIDE - 1) * 2 + #tDiscs * CHALK_DISC / 2
end

function Strokes.EmitChalk(tLine, tDiscs, fRadius, cColor)
	for i = 1, #tLine - STRIDE, STRIDE do
		chalkSegment(tLine, i, fRadius, cColor)
	end
	for _, i in ipairs(tDiscs) do
		chalkDisc(tLine[i], tLine[i + 1], fRadius, cColor)
	end
end

function Strokes.DrawChalk(tLine, fRadius, cColor, bCapStart, bCapEnd)
	local tDiscs = findDiscs(tLine, bCapStart, bCapEnd)

	render.SetMaterial(MAT_CHALK)
	drawBatches(MATERIAL_QUADS, QUAD_INDICES, #tLine / STRIDE - 1, 2, function(i)
		chalkSegment(tLine, (i - 1) * STRIDE + 1, fRadius, cColor)
	end)
	drawBatches(MATERIAL_QUADS, QUAD_INDICES, #tDiscs, CHALK_DISC / 2, function(i)
		chalkDisc(tLine[tDiscs[i]], tLine[tDiscs[i] + 1], fRadius, cColor)
	end)
end

local BRUSH_BANDS = {-1, -BRUSH_CORE, BRUSH_CORE, 1}
local BRUSH_BAND_ALPHA = {0, BRUSH_ALPHA, BRUSH_ALPHA, 0}

local function brushSegment(tLine, i, fRadius)
	local fX0, fY0, fX1, fY1 = tLine[i], tLine[i + 1], tLine[i + 4], tLine[i + 5]
	local fNormalX0, fNormalY0 = -tLine[i + 3] * fRadius, tLine[i + 2] * fRadius
	local fNormalX1, fNormalY1 = -tLine[i + 7] * fRadius, tLine[i + 6] * fRadius

	for iBand = 1, 3 do
		local fA, fB = BRUSH_BANDS[iBand], BRUSH_BANDS[iBand + 1]
		local iAlphaA, iAlphaB = BRUSH_BAND_ALPHA[iBand], BRUSH_BAND_ALPHA[iBand + 1]
		boardVertex(fX0 + fNormalX0 * fA, fY0 + fNormalY0 * fA, color_white, iAlphaA)
		boardVertex(fX1 + fNormalX1 * fA, fY1 + fNormalY1 * fA, color_white, iAlphaA)
		boardVertex(fX1 + fNormalX1 * fB, fY1 + fNormalY1 * fB, color_white, iAlphaB)
		boardVertex(fX0 + fNormalX0 * fA, fY0 + fNormalY0 * fA, color_white, iAlphaA)
		boardVertex(fX1 + fNormalX1 * fB, fY1 + fNormalY1 * fB, color_white, iAlphaB)
		boardVertex(fX0 + fNormalX0 * fB, fY0 + fNormalY0 * fB, color_white, iAlphaB)
	end
end

local function brushDisc(fX, fY, fRadius)
	local fCore = fRadius * BRUSH_CORE
	for i = 1, BRUSH_DISC do
		local fA, fB = i / BRUSH_DISC * math.pi * 2, (i + 1) / BRUSH_DISC * math.pi * 2
		local fCosA, fSinA, fCosB, fSinB = cos(fA), sin(fA), cos(fB), sin(fB)
		boardVertex(fX, fY, color_white, BRUSH_ALPHA)
		boardVertex(fX + fCosA * fCore, fY + fSinA * fCore, color_white, BRUSH_ALPHA)
		boardVertex(fX + fCosB * fCore, fY + fSinB * fCore, color_white, BRUSH_ALPHA)
		boardVertex(fX + fCosA * fCore, fY + fSinA * fCore, color_white, BRUSH_ALPHA)
		boardVertex(fX + fCosA * fRadius, fY + fSinA * fRadius, color_white, 0)
		boardVertex(fX + fCosB * fRadius, fY + fSinB * fRadius, color_white, 0)
		boardVertex(fX + fCosA * fCore, fY + fSinA * fCore, color_white, BRUSH_ALPHA)
		boardVertex(fX + fCosB * fRadius, fY + fSinB * fRadius, color_white, 0)
		boardVertex(fX + fCosB * fCore, fY + fSinB * fCore, color_white, BRUSH_ALPHA)
	end
end

local function drawStreaks(tLine, fRadius, fLength, iStreak)
	local fTexture = fRadius * 2 * STREAK_LENGTH
	render.SetMaterial(MAT_BRUSH)
	meshBegin(MATERIAL_TRIANGLES, (#tLine / STRIDE - 1) * 2)

	for i = 1, #tLine - STRIDE, STRIDE do
		local fX0, fY0, fX1, fY1 = tLine[i], tLine[i + 1], tLine[i + 4], tLine[i + 5]
		local fNormalX0, fNormalY0 = -tLine[i + 3] * fRadius, tLine[i + 2] * fRadius
		local fNormalX1, fNormalY1 = -tLine[i + 7] * fRadius, tLine[i + 6] * fRadius
		local fU0 = fLength / fTexture
		local fStep = math.Distance(fX0, fY0, fX1, fY1)
		local fTurn = abs(tLine[i + 2] * tLine[i + 7] - tLine[i + 3] * tLine[i + 6])
		local iAlpha = iStreak / (1 + fRadius * fTurn / math.max(fStep, 1))
		fLength = fLength + fStep
		local fU1 = fLength / fTexture

		vertex(fX0 - fNormalX0, fY0 - fNormalY0, fU0, 0, color_white, iAlpha)
		vertex(fX1 - fNormalX1, fY1 - fNormalY1, fU1, 0, color_white, iAlpha)
		vertex(fX1 + fNormalX1, fY1 + fNormalY1, fU1, 1, color_white, iAlpha)
		vertex(fX0 - fNormalX0, fY0 - fNormalY0, fU0, 0, color_white, iAlpha)
		vertex(fX1 + fNormalX1, fY1 + fNormalY1, fU1, 1, color_white, iAlpha)
		vertex(fX0 + fNormalX0, fY0 + fNormalY0, fU0, 1, color_white, iAlpha)
	end

	meshEnd()

	return fLength
end

function Strokes.DrawBrush(tLine, fRadius, fLength, bCapStart, bCapEnd, iStreak)
	local tDiscs = findDiscs(tLine, bCapStart, bCapEnd)
	local iSegments = #tLine / STRIDE - 1

	render.SetMaterial(MAT_BOARD)
	drawBatches(MATERIAL_TRIANGLES, TRIANGLE_INDICES, iSegments, 6, function(i)
		brushSegment(tLine, (i - 1) * STRIDE + 1, fRadius)
	end)
	drawBatches(MATERIAL_TRIANGLES, TRIANGLE_INDICES, #tDiscs, BRUSH_DISC * 3, function(i)
		brushDisc(tLine[tDiscs[i]], tLine[tDiscs[i] + 1], fRadius)
	end)

	return iSegments > 0 and drawStreaks(tLine, fRadius, fLength, iStreak or STREAK_ALPHA) or fLength
end

function Strokes.LayoutText(iX, iY, sText, iSize)
	local Academy = Aeris.Academy
	local fScale = CFG.TextSizes[iSize]
	local tLines = {}
	local fPenX, fPenY = iX, iY
	local iIndex = 0

	for _, iCode in utf8.codes(sText) do
		local sChar = utf8.char(iCode)
		local fAdvance = sChar == "\n" and 0 or Academy.GetAdvance(sChar) * fScale
		iIndex = iIndex + 1

		if sChar == "\n" or fPenX + fAdvance > CFG.Canvas.width then
			fPenX, fPenY = iX, fPenY + Academy.LINE_HEIGHT * fScale
		end
		if sChar ~= " " and sChar ~= "\n" then
			local fWobble = sin(iIndex * 12.9 + iX * 0.3) * 0.18
			for _, tStroke in ipairs(Academy.GetGlyph(sChar).strokes) do
				local tPoints = {}
				for i = 1, #tStroke, 2 do
					tPoints[i] = fPenX + (tStroke[i] + tStroke[i + 1] * fWobble * 0.12) * fScale
					tPoints[i + 1] = fPenY - (tStroke[i + 1] + fWobble) * fScale
				end
				tLines[#tLines + 1] = Strokes.BuildPolyline(tPoints)
			end
		end
		fPenX = fPenX + fAdvance
	end

	return tLines, fPenX, fPenY
end

function Strokes.GetTextRadius(iSize)
	return CFG.TextSizes[iSize] * 0.7 + 2.6
end

function Strokes.DrawOp(tOp)
	local Academy = Aeris.Academy
	local cColor = CFG.Colors[tOp.color].color

	if tOp.kind == Academy.KIND_TEXT then
		local fRadius = Strokes.GetTextRadius(tOp.size)
		local iX, iY, sText = Academy.Codec.DecodeText(tOp.data)
		for _, tLine in ipairs((Strokes.LayoutText(iX, iY, sText, tOp.size))) do
			Strokes.DrawChalk(tLine, fRadius, cColor, true, true)
		end

		return
	end

	local tPoints = tOp.points or Academy.Codec.GetPoints(tOp)
	if #tPoints == 0 then return end

	local tLine = Strokes.BuildLine(tPoints, 1, true)
	if tOp.kind == Academy.KIND_CHALK then
		Strokes.DrawChalk(tLine, CFG.ChalkSizes[tOp.size] / 2, cColor, true, true)
	else
		tOp.length = Strokes.DrawBrush(tLine, CFG.BrushSizes[tOp.size] / 2, 0, true, true)
	end
end

local function buildMesh(tStrokes, iQuads, fRadius, cColor)
	local meshText = Mesh(MAT_CHALK)
	meshBegin(meshText, MATERIAL_QUADS, iQuads)
	for _, tStroke in ipairs(tStrokes) do
		Strokes.EmitChalk(tStroke.line, tStroke.discs, fRadius, cColor)
	end
	meshEnd()

	return meshText
end

function Strokes.BuildTextMeshes(iX, iY, sText, iSize, cColor)
	local tLines, fEndX, fEndY = Strokes.LayoutText(iX, iY, sText, iSize)
	local fRadius = Strokes.GetTextRadius(iSize)
	local tMeshes, tStrokes, iQuads = {}, {}, 0

	for _, tLine in ipairs(tLines) do
		local tDiscs = findDiscs(tLine, true, true)
		local iCount = Strokes.CountChalk(tLine, tDiscs)
		if (iQuads + iCount) * QUAD_INDICES > MAX_INDICES then
			tMeshes[#tMeshes + 1] = buildMesh(tStrokes, iQuads, fRadius, cColor)
			tStrokes, iQuads = {}, 0
		end
		tStrokes[#tStrokes + 1] = {line = tLine, discs = tDiscs}
		iQuads = iQuads + iCount
	end
	if iQuads > 0 then
		tMeshes[#tMeshes + 1] = buildMesh(tStrokes, iQuads, fRadius, cColor)
	end

	return tMeshes, fEndX, fEndY
end

function Strokes.DrawMeshes(tMeshes)
	render.SetMaterial(MAT_CHALK)
	for _, meshText in ipairs(tMeshes) do
		meshText:Draw()
	end
end

local WIPE_ROWS = 6
local WIPE_PASSES = 2
local WIPE_ALPHA = 3

function Strokes.DrawBackground()
	local tCanvas = CFG.Canvas
	surface.SetDrawColor(color_white)
	surface.SetMaterial(MAT_BOARD)
	surface.DrawTexturedRect(0, 0, tCanvas.width, tCanvas.height)

	for iPass = 1, WIPE_PASSES do
		surface.SetMaterial(MAT_BRUSH)
		surface.SetDrawColor(255, 255, 255, WIPE_ALPHA)
		for iRow = 0, WIPE_ROWS - 1 do
			local fHeight = tCanvas.height / WIPE_ROWS
			local fOffset = (iRow * 0.37 + iPass * 0.21) % 1
			surface.DrawTexturedRectUV(
				0, iRow * fHeight + (iPass - 1) * fHeight / 2, tCanvas.width, fHeight * 1.05,
				fOffset, 0, fOffset + 1.6, 1
			)
		end
	end
end

function Strokes.DrawDust(fX, fY, fSize, iAlpha)
	surface.SetMaterial(MAT_DUST)
	surface.SetDrawColor(255, 255, 255, iAlpha)
	surface.DrawTexturedRectRotated(fX, fY, fSize, fSize, (fX + fY) % 360)
end

