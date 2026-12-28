-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/waypoint.lua
local UNITS_TO_METERS = 0.01905
local COLOR_PIN = Color(228, 53, 46)
local COLOR_CORE = Color(255, 176, 160)
local COLOR_MOTE = Color(255, 120, 96)
local COLOR_WHITE = Color(255, 255, 255)

local GROUND_STEP = 256
local GROUND_REACH = Vector(0, 0, 32768)
local GROUND_MASK = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER)

local REACH_RADIUS = 160
local REACH_HEIGHT = 1000
local ARRIVAL_SOUND = "common_item_count"
local ARRIVAL_VOLUME = 0.4
local FADE_SPEED = 2.5
local NEAR_START, NEAR_LENGTH = 300, 1500

local BEAM_RADIUS, BEAM_RADIUS_GROWTH = 24, 0.03
local BEAM_HEIGHT, BEAM_HEIGHT_GROWTH = 2200, 0.6
local BEAM_MAX_DISTANCE = 7000
local BEAM_NEAR_ALPHA = 0.25
local BEAM_HIDDEN_ALPHA = 0.5
local BEAM_COLUMNS = {
	{-1, 0, 0},
	{-0.6, 0.25, 0},
	{-0.3, 0.75, 0.1},
	{-0.1, 0.95, 1},
	{0.1, 0.95, 1},
	{0.3, 0.75, 0.1},
	{0.6, 0.25, 0},
	{1, 0, 0},
}
local BEAM_ROWS = {{0, 1}, {0.6, 0.95}, {0.8, 0.6}, {1, 0}}
local PULSE_ROWS = {{0, 0}, {0.35, 0.25}, {0.7, 0.8}, {0.85, 0.7}, {1, 0}}
local PULSE_HEIGHT = 0.22
local PULSE_TIME = 3.2

local DETAIL_DISTANCE = 3500
local RING_ROWS = {{REACH_RADIUS, 235}, {REACH_RADIUS - 9, 235}, {REACH_RADIUS - 10, 120}, {REACH_RADIUS * 0.3, 0}}
local RING_SEGMENTS = 48
local RING_ABOVE, RING_BELOW, RING_LIFT = Vector(0, 0, 70), Vector(0, 0, 200), 3
local MOTE_COUNT = 14
local MOTE_TIME = 3.5
local MOTE_HEIGHT = 420
local MOTE_RADIUS = 70
local MOTE_SIZE = 22
local MOTE_TWIST = 2.4

local PIN_LIFT = Vector(0, 0, 110)
local PIN_SIZE = 34
local PIN_LENGTH = 0.9
local PIN_COS = 0.5 / PIN_LENGTH
local PIN_SIN = math.sqrt(1 - PIN_COS * PIN_COS)
local PIN_BORDER = 4
local PIN_TURN_SPEED = 540
local PIN_DOWN = 90
local PIN_NEAR_SCALE, PIN_NEAR_ALPHA = 0.75, 0.7
local AIM_RADIUS, AIM_ALPHA = 130, 0.6
local EDGE_X, EDGE_Y = 330, 160
local LABEL_HEIGHT = 28

local MATERIAL_BEAM = CreateMaterial("aeris_hud_waypoint", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
	["$nofog"] = 1,
})
local MATERIAL_MOTE = Material("sprites/light_glow02_add")

local tShown
local mBeam, mPulse
local fPinAngle = PIN_DOWN
local tTail = {{}, {}, {}}

function Aeris.HUD.GetWaypointGround(vPos, tFloor)
	for fZ = tFloor.zMax - GROUND_STEP, tFloor.zMin, -GROUND_STEP do
		local vStart = Vector(vPos.x, vPos.y, fZ)
		if bit.band(util.PointContents(vStart), CONTENTS_SOLID) ~= 0 then continue end
		if not util.TraceLine({start = vStart, endpos = vStart + GROUND_REACH, mask = MASK_SOLID_BRUSHONLY}).HitSky then
			continue
		end

		local tGround = util.TraceLine({start = vStart, endpos = vStart - GROUND_REACH, mask = GROUND_MASK})
		if tGround.Hit and not tGround.HitSky and tGround.HitPos.z >= tFloor.zMin then return tGround.HitPos end
	end

	return Vector(vPos.x, vPos.y, math.Clamp(vPos.z, tFloor.zMin, tFloor.zMax - 1))
end

function Aeris.HUD.GetWaypointLabel()
	local vWaypoint = Aeris.HUD.vWaypoint
	local vPlayer = LocalPlayer():GetPos()
	local tFloor = Aeris.HUD.GetMapFloor(vWaypoint.z)
	if not tFloor or tFloor == Aeris.HUD.GetMapFloor(vPlayer.z) then
		return math.Round(vPlayer:Distance2D(vWaypoint) * UNITS_TO_METERS) .. " m", 0
	end

	return tFloor.name, vWaypoint.z > vPlayer.z and 1 or -1
end

local function drawTail(fTipX, fTipY, fDirX, fDirY, fSize)
	local fCenterX, fCenterY = fTipX - fDirX * fSize * PIN_LENGTH, fTipY - fDirY * fSize * PIN_LENGTH
	local fAlong, fAcross = fSize * 0.5 * PIN_COS, fSize * 0.5 * PIN_SIN
	tTail[1].x, tTail[1].y = fTipX, fTipY
	tTail[2].x = fCenterX + fDirX * fAlong - fDirY * fAcross
	tTail[2].y = fCenterY + fDirY * fAlong + fDirX * fAcross
	tTail[3].x = fCenterX + fDirX * fAlong + fDirY * fAcross
	tTail[3].y = fCenterY + fDirY * fAlong - fDirX * fAcross
	surface.DrawPoly(tTail)
end

local function drawFloorArrow(fX, fY, fSize, iFloorSide)
	local fHalf = fSize * 0.5 * iFloorSide
	tTail[1].x, tTail[1].y = fX, fY - fHalf
	tTail[2].x, tTail[2].y = fX + fHalf, fY + fHalf * 0.7
	tTail[3].x, tTail[3].y = fX - fHalf, fY + fHalf * 0.7
	surface.DrawPoly(tTail)
end

function Aeris.HUD.DrawWaypointPin(fTipX, fTipY, fSize, fAngle, iFloorSide)
	local RNDX = Argon.RNDX
	local fRad = math.rad(fAngle)
	local fDirX, fDirY = math.cos(fRad), math.sin(fRad)
	local fX, fY = fTipX - fDirX * fSize * PIN_LENGTH, fTipY - fDirY * fSize * PIN_LENGTH
	local fBorder = RY(PIN_BORDER)
	local fOuter = fSize + fBorder * 2

	RNDX.DrawShadows(fOuter / 2, fX - fOuter / 2, fY - fOuter / 2, fOuter, fOuter, Aeris.HUD.Colors.Shadow, RY(6), RY(14))
	draw.NoTexture()
	surface.SetDrawColor(COLOR_WHITE)
	drawTail(fX + fDirX * fOuter * PIN_LENGTH, fY + fDirY * fOuter * PIN_LENGTH, fDirX, fDirY, fOuter)
	RNDX.DrawCircle(fX, fY, fOuter, COLOR_WHITE)
	draw.NoTexture()
	surface.SetDrawColor(COLOR_PIN)
	drawTail(fTipX, fTipY, fDirX, fDirY, fSize)
	RNDX.DrawCircle(fX, fY, fSize, COLOR_PIN)
	if iFloorSide == 0 then return RNDX.DrawCircle(fX, fY, fSize * 0.4, COLOR_WHITE) end

	draw.NoTexture()
	surface.SetDrawColor(COLOR_WHITE)
	drawFloorArrow(fX, fY, fSize * 0.5, iFloorSide)
end

local function getPinPlace(vPos)
	local vOffset = vPos - EyePos()
	local aEye = EyeAngles()
	local fForward = vOffset:Dot(aEye:Forward())
	local fCenterX, fCenterY = ScrW() / 2, ScrH() / 2
	local fRadiusX, fRadiusY = fCenterX - RY(EDGE_X), fCenterY - RY(EDGE_Y)
	local tScreen = vPos:ToScreen()
	local fX, fY = tScreen.x - fCenterX, tScreen.y - fCenterY
	if fForward <= 0 then fX, fY = vOffset:Dot(aEye:Right()), math.max(-fForward, 1) end

	local fRatio = math.sqrt((fX / fRadiusX) ^ 2 + (fY / fRadiusY) ^ 2)
	if fForward > 0 and fRatio <= 1 then return tScreen.x, tScreen.y, PIN_DOWN end

	fX, fY = fX / fRatio, fY / fRatio

	return fCenterX + fX, fCenterY + fY, math.deg(math.atan2(fY, fX))
end

local function drawLabel(sText, fX, fY)
	local RNDX = Argon.RNDX
	local sFont = Aeris.HUD.Font(13, "Bold")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(22), RY(LABEL_HEIGHT)
	RNDX.DrawShadows(iH / 2, fX - iW / 2, fY - iH / 2, iW, iH, Aeris.HUD.Colors.Shadow, RY(6), RY(16))
	RNDX.Draw(iH / 2, fX - iW / 2, fY - iH / 2, iW, iH, Aeris.HUD.Colors.Panel)
	draw.SimpleText(sText, sFont, fX, fY, Aeris.HUD.Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function isVisible()
	if not tShown or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return false end

	return LocalPlayer():Alive() and not IsValid(Aeris.NPC.vDialog)
end

local function getNearFraction()
	return math.Clamp((LocalPlayer():GetPos():Distance(tShown.pos) - NEAR_START) / NEAR_LENGTH, 0, 1)
end

hook.Add("HUDPaint", "aeris/hud/draw-waypoint", function()
	if not isVisible() or not Aeris.HUD.vWaypoint then return end

	local sLabel, iFloorSide = Aeris.HUD.GetWaypointLabel()
	local vPos = tShown.pos + PIN_LIFT
	if iFloorSide ~= 0 then vPos.z = EyePos().z end

	local fX, fY, fAngle = getPinPlace(vPos)
	fPinAngle = math.ApproachAngle(fPinAngle, fAngle, PIN_TURN_SPEED * RealFrameTime())
	local fNear = getNearFraction()
	local fSize = RY(PIN_SIZE) * Lerp(fNear, PIN_NEAR_SCALE, 1)
	local fAim = math.Clamp(math.Distance(fX, fY, ScrW() / 2, ScrH() / 2) / RY(AIM_RADIUS), AIM_ALPHA, 1)
	local fRad = math.rad(fPinAngle)
	local fHeadX, fHeadY = fX - math.cos(fRad) * fSize * PIN_LENGTH, fY - math.sin(fRad) * fSize * PIN_LENGTH
	local fLabelOffset = fSize / 2 + RY(LABEL_HEIGHT / 2 + 10)
	if math.sin(fRad) < -0.3 then fLabelOffset = -fLabelOffset end

	surface.SetAlphaMultiplier(tShown.fade * Lerp(fNear, fAim * PIN_NEAR_ALPHA, 1))
	Aeris.HUD.DrawWaypointPin(fX, fY, fSize, fPinAngle, iFloorSide)
	drawLabel(sLabel, fHeadX, fHeadY - fLabelOffset)
	surface.SetAlphaMultiplier(1)
end)

local function buildGrid(iRows, iColumns, fnVertex)
	local tVertices = {}
	for iRow = 1, iRows - 1 do
		for iColumn = 1, iColumns - 1 do
			local tA, tB = fnVertex(iRow, iColumn), fnVertex(iRow, iColumn + 1)
			local tC, tD = fnVertex(iRow + 1, iColumn + 1), fnVertex(iRow + 1, iColumn)
			if tA and tB and tC and tD then table.Add(tVertices, {tA, tB, tC, tA, tC, tD}) end
		end
	end
	if #tVertices == 0 then return end

	local mGrid = Mesh()
	mGrid:BuildFromTriangles(tVertices)

	return mGrid
end

local function buildBeam(tRows)
	return buildGrid(#tRows, #BEAM_COLUMNS, function(iRow, iColumn)
		local tRow, tColumn = tRows[iRow], BEAM_COLUMNS[iColumn]
		local cVertex = COLOR_PIN:Lerp(COLOR_CORE, tColumn[3])
		cVertex.a = 255 * tColumn[2] * tRow[2]

		return {pos = Vector(0, tColumn[1], tRow[1]), u = 0, v = 0, color = cVertex}
	end)
end

local function buildRing(vCenter)
	local tPoints = {}
	for iRow, tRow in ipairs(RING_ROWS) do
		tPoints[iRow] = {}
		for iColumn = 1, RING_SEGMENTS + 1 do
			local fAngle = iColumn / RING_SEGMENTS * math.pi * 2
			local vPoint = vCenter + Vector(math.cos(fAngle), math.sin(fAngle), 0) * tRow[1]
			local tTrace = util.TraceLine({
				start = vPoint + RING_ABOVE,
				endpos = vPoint - RING_BELOW,
				mask = GROUND_MASK,
			})
			if not tTrace.Hit or tTrace.StartSolid then continue end

			tPoints[iRow][iColumn] = {
				pos = tTrace.HitPos + tTrace.HitNormal * RING_LIFT,
				u = 0,
				v = 0,
				color = ColorAlpha(COLOR_PIN, tRow[2]),
			}
		end
	end

	return buildGrid(#RING_ROWS, RING_SEGMENTS + 1, function(iRow, iColumn) return tPoints[iRow][iColumn] end)
end

local function drawBeamPart(mPart, vPos, fYaw, fRadius, fHeight, fAlpha)
	local mMatrix = Matrix()
	mMatrix:Translate(vPos)
	mMatrix:Rotate(Angle(0, fYaw, 0))
	mMatrix:Scale(Vector(1, fRadius, fHeight))
	MATERIAL_BEAM:SetFloat("$alpha", fAlpha)
	render.SetMaterial(MATERIAL_BEAM)
	cam.PushModelMatrix(mMatrix)
	mPart:Draw()
	cam.PopModelMatrix()
end

local function drawBeam(vEye, fDistance, fAlpha)
	local vPos = tShown.pos
	local fYaw = (vEye - vPos):Angle().y
	local fRadius = BEAM_RADIUS + fDistance * BEAM_RADIUS_GROWTH
	local fHeight = BEAM_HEIGHT + fDistance * BEAM_HEIGHT_GROWTH
	if fDistance > BEAM_MAX_DISTANCE then
		local fScale = BEAM_MAX_DISTANCE / fDistance
		vPos, fRadius, fHeight = LerpVector(fScale, vEye, vPos), fRadius * fScale, fHeight * fScale
	end

	local fPulse = CurTime() / PULSE_TIME % 1
	local vPulse = vPos + Vector(0, 0, fHeight * fPulse * (1 - PULSE_HEIGHT))
	local fPulseAlpha = fAlpha * math.sin(fPulse * math.pi)

	mBeam = mBeam or buildBeam(BEAM_ROWS)
	mPulse = mPulse or buildBeam(PULSE_ROWS)
	cam.IgnoreZ(true)
	drawBeamPart(mBeam, vPos, fYaw, fRadius, fHeight, fAlpha * BEAM_HIDDEN_ALPHA)
	cam.IgnoreZ(false)
	drawBeamPart(mBeam, vPos, fYaw, fRadius, fHeight, fAlpha)
	drawBeamPart(mPulse, vPulse, fYaw, fRadius * 1.3, fHeight * PULSE_HEIGHT, fPulseAlpha)
end

local function drawRing(fAlpha)
	if not tShown.ringBuilt then
		tShown.ringBuilt = true
		tShown.ring = buildRing(tShown.pos)
	end
	if not tShown.ring then return end

	MATERIAL_BEAM:SetFloat("$alpha", fAlpha * (0.7 + 0.3 * math.sin(CurTime() * 2.5)))
	render.SetMaterial(MATERIAL_BEAM)
	tShown.ring:Draw()
end

local function drawMotes(fAlpha)
	render.SetMaterial(MATERIAL_MOTE)
	for i = 1, MOTE_COUNT do
		local fLife = (CurTime() / MOTE_TIME + i / MOTE_COUNT) % 1
		local fAngle = i * MOTE_TWIST + fLife * MOTE_TWIST
		local fRadius = MOTE_RADIUS * (1 - fLife * 0.6)
		local vOffset = Vector(math.cos(fAngle) * fRadius, math.sin(fAngle) * fRadius, fLife * MOTE_HEIGHT)
		local fSize = MOTE_SIZE * math.sin(fLife * math.pi) * fAlpha
		render.DrawSprite(tShown.pos + vOffset, fSize, fSize, COLOR_MOTE)
	end
end

hook.Add("PostDrawTranslucentRenderables", "aeris/hud/draw-waypoint-beam", function(bDepth, bSkybox)
	if bDepth or bSkybox or not isVisible() then return end
	if Aeris.HUD.GetMapFloor(LocalPlayer():GetPos().z) ~= tShown.floor then return end

	local vEye = EyePos()
	local fDistance = vEye:Distance(tShown.pos)
	drawBeam(vEye, fDistance, tShown.fade * Lerp(getNearFraction(), BEAM_NEAR_ALPHA, 1))
	if fDistance > DETAIL_DISTANCE then return end

	local fDetail = tShown.fade * math.Clamp((DETAIL_DISTANCE - fDistance) / NEAR_LENGTH, 0, 1)
	drawRing(fDetail)
	drawMotes(fDetail)
end)

local function clearShown()
	if tShown and tShown.ring then tShown.ring:Destroy() end
	tShown = nil
end

local function show(vWaypoint)
	clearShown()
	tShown = {pos = Vector(vWaypoint), floor = Aeris.HUD.GetMapFloor(vWaypoint.z), fade = 0}
end

local function checkArrival()
	local vPlayer = LocalPlayer():GetPos()
	local bOutside = vPlayer:Distance2D(tShown.pos) > REACH_RADIUS
		or math.abs(vPlayer.z - tShown.pos.z) > REACH_HEIGHT
	if bOutside then
		tShown.wasOutside = true
	elseif tShown.wasOutside then
		Aeris.HUD.vWaypoint = nil
		Aeris:PlaySound(ARRIVAL_SOUND, ARRIVAL_VOLUME)
	end
end

hook.Add("Think", "aeris/hud/update-waypoint", function()
	local vWaypoint = Aeris.HUD.vWaypoint
	if vWaypoint == Aeris.Tutorial.vTarget then vWaypoint = nil end
	if vWaypoint and (not tShown or tShown.pos ~= vWaypoint) then show(vWaypoint) end
	if not tShown then return end

	tShown.fade = math.Approach(tShown.fade, vWaypoint and 1 or 0, FADE_SPEED * RealFrameTime())
	if vWaypoint then return checkArrival() end
	if tShown.fade == 0 then clearShown() end
end)

