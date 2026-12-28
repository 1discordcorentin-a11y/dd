-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/client/cl_draw.lua
Aeris.Inventory = Aeris.Inventory or {}

local Draw = {}
Aeris.Inventory.Draw = Draw

local FONT_OFFSET = 5
local DASH_CACHE_MAX = 512
local ARC_STEPS = 6
local DASH_MIN_STEP = 0.001
local MAT_GRADIENT = Material("vgui/gradient-d")
local DEFAULT_MODEL_ICON = "aeris/accessory/settings.png"

Draw.Colors = {
	navy = Color(11, 34, 82),
	navyText = Color(14, 40, 80),
	accent = Color(36, 103, 249),
	accentText = Color(22, 119, 242),
	accentRing = Color(36, 103, 249, 255 * 0.18),
	accentSoft = Color(36, 103, 249, 255 * 0.1),
	muted = Color(74, 101, 133),
	ink = Color(24, 40, 59),
	soft = Color(231, 242, 253),
	track = Color(228, 238, 253),
	lightBlue = Color(92, 177, 253),
	placeholder = Color(115, 115, 115),
	disabled = Color(168, 184, 204),
	keyBorder = Color(223, 223, 223),
	white70 = Color(255, 255, 255, 255 * 0.7),
	white45 = Color(255, 255, 255, 255 * 0.45),
	white25 = Color(255, 255, 255, 255 * 0.25),
	white20 = Color(255, 255, 255, 255 * 0.2),
	dashEmpty = Color(11, 34, 82, 255 * 0.12),
	dashCard = Color(11, 34, 82, 255 * 0.18),
	pokeball = Color(11, 34, 82, 255 * 0.3),
	cardBorder = Color(0, 0, 0, 255 * 0.1),
	shadowPanel = Color(11, 34, 82, 255 * 0.18),
	shadowGround = Color(11, 34, 82, 255 * 0.18),
	shadowDrag = Color(11, 34, 82, 255 * 0.35),
	shadowDark = Color(0, 0, 0, 255 * 0.25),
	green = Color(47, 191, 113),
	orange = Color(242, 165, 22),
	red = Color(229, 72, 77),
	titleBarTop = Color(0, 192, 232),
	titleBarBottom = Color(28, 123, 236),
	sceneTop = Color(91, 187, 246),
	sceneBottom = Color(25, 128, 244)
}

Draw.Rarities = {
	{name = "Commun", color = Color(138, 155, 176)},
	{name = "Peu commun", color = Color(47, 174, 106)},
	{name = "Rare", color = Color(28, 123, 236)},
	{name = "Épique", color = Color(139, 79, 224)},
	{name = "Légendaire", color = Color(242, 165, 22)}
}

local MATERIAL_PATHS = {
	all = "aeris/inventory_v2/all.png",
	bag = "aeris/inventory_v2/bag.png",
	pokeball = "aeris/inventory_v2/pokeball.png",
	search = "aeris/inventory_v2/search.png",
	shadow = "aeris/inventory_v2/shadow.png",
	star = "aeris/inventory_v2/star.png"
}

function Draw.Material(sName)
	return Argon:Material(MATERIAL_PATHS[sName])
end

function Draw.Font(iFigmaSize, sWeight)
	return Aeris:Font(iFigmaSize + FONT_OFFSET, sWeight or "Bold")
end

function Draw.GetRarity(iRarity)
	local iIndex = math.Clamp(math.floor(tonumber(iRarity) or 1), 1, #Draw.Rarities)

	return Draw.Rarities[iIndex], iIndex
end

function Draw.EaseOut(t)
	return 1 - (1 - t) ^ 3
end

function Draw.EaseOutBack(t)
	local c1 = 1.70158
	local c3 = c1 + 1

	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

function Draw.Progress(flStart, flDuration)
	return math.Clamp((RealTime() - flStart) / flDuration, 0, 1)
end

function Draw.Approach(flCurrent, flTarget, flSpeed)
	return Lerp(math.min(FrameTime() * flSpeed, 1), flCurrent, flTarget)
end

function Draw.VerticalGradient(RNDX, iRadius, x, y, w, h, cTop, cBottom, iFlags)
	RNDX.Draw(iRadius, x, y, w, h, cTop, iFlags)
	RNDX.DrawMaterial(iRadius, x, y, w, h, cBottom, MAT_GRADIENT, iFlags)
end

function Draw.Shadow(RNDX, iRadius, x, y, w, h, cColor, iOffsetY, iBlur)
	local old = DisableClipping(true)
	RNDX.DrawShadows(iRadius, x, y + iOffsetY, w, h, cColor, iBlur / 2, iBlur)
	DisableClipping(old)
end

local function BuildRoundedPath(x, y, w, h, r)
	local tPoints = {}
	local tCorners = {
		{x + w - r, y + r, -math.pi / 2},
		{x + w - r, y + h - r, 0},
		{x + r, y + h - r, math.pi / 2},
		{x + r, y + r, math.pi}
	}

	for _, tCorner in ipairs(tCorners) do
		for i = 0, ARC_STEPS do
			local flAngle = tCorner[3] + i / ARC_STEPS * math.pi / 2
			tPoints[#tPoints + 1] = {tCorner[1] + math.cos(flAngle) * r, tCorner[2] + math.sin(flAngle) * r}
		end
	end

	tPoints[#tPoints + 1] = tPoints[1]

	return tPoints
end

local function AddDash(tShape, ax, ay, bx, by, nx, ny)
	if math.abs(nx) < DASH_MIN_STEP or math.abs(ny) < DASH_MIN_STEP then
		local flHalfW, flHalfH = math.abs(nx), math.abs(ny)
		local iLeft, iTop = math.Round(math.min(ax, bx) - flHalfW), math.Round(math.min(ay, by) - flHalfH)
		local iRight, iBottom = math.Round(math.max(ax, bx) + flHalfW), math.Round(math.max(ay, by) + flHalfH)
		tShape.rects[#tShape.rects + 1] = {iLeft, iTop, iRight - iLeft, iBottom - iTop}

		return
	end

	local tPolys = tShape.polys
	tPolys[#tPolys + 1] = {
		{x = ax - nx, y = ay - ny},
		{x = bx - nx, y = by - ny},
		{x = bx + nx, y = by + ny},
		{x = ax + nx, y = ay + ny}
	}
end

local function BuildDashShape(x, y, w, h, r, iThick, iDash, iGap)
	local flHalf = iThick / 2
	local tPath = BuildRoundedPath(x + flHalf, y + flHalf, w - iThick, h - iThick, math.max(r - flHalf, 0))
	local tShape = {rects = {}, polys = {}}
	local flPeriod = iDash + iGap
	local flDist = 0

	for i = 1, #tPath - 1 do
		local p1, p2 = tPath[i], tPath[i + 1]
		local dx, dy = p2[1] - p1[1], p2[2] - p1[2]
		local flLen = math.sqrt(dx * dx + dy * dy)
		if flLen < 0.001 then continue end

		local ux, uy = dx / flLen, dy / flLen
		local nx, ny = -uy * flHalf, ux * flHalf
		local flT = 0

		while flT < flLen do
			local flPhase = (flDist + flT) % flPeriod
			local bOn = flPhase < iDash
			local flStep = math.max(math.min(bOn and iDash - flPhase or flPeriod - flPhase, flLen - flT), DASH_MIN_STEP)

			if bOn then
				local ax, ay = p1[1] + ux * flT, p1[2] + uy * flT
				AddDash(tShape, ax, ay, ax + ux * flStep, ay + uy * flStep, nx, ny)
			end

			flT = flT + flStep
		end

		flDist = flDist + flLen
	end

	return tShape
end

local tDashCache = {}
local iDashCacheSize = 0

function Draw.Dashed(x, y, w, h, r, iThick, cColor, iDash, iGap)
	iDash = iDash or iThick * 3
	iGap = iGap or iThick * 2

	local sKey = string.format("%d:%d:%d:%d:%d:%d:%d:%d", x, y, w, h, r, iThick, iDash, iGap)
	local tShape = tDashCache[sKey]

	if not tShape then
		if iDashCacheSize > DASH_CACHE_MAX then
			tDashCache, iDashCacheSize = {}, 0
		end

		tShape = BuildDashShape(x, y, w, h, r, iThick, iDash, iGap)
		tDashCache[sKey] = tShape
		iDashCacheSize = iDashCacheSize + 1
	end

	draw.NoTexture()
	surface.SetDrawColor(cColor)
	for _, tRect in ipairs(tShape.rects) do
		surface.DrawRect(tRect[1], tRect[2], tRect[3], tRect[4])
	end
	for _, tPoly in ipairs(tShape.polys) do
		surface.DrawPoly(tPoly)
	end
end

function Draw.Pill(RNDX, sText, sFont, x, y, iPadX, iPadY, cBg, cText, iAlignX)
	local iTextW, iTextH = Argon:GetTextWidth(sText, sFont), draw.GetFontHeight(sFont)
	local w, h = iTextW + iPadX * 2, iTextH + iPadY * 2

	if iAlignX == TEXT_ALIGN_RIGHT then
		x = x - w
	elseif iAlignX == TEXT_ALIGN_CENTER then
		x = x - w / 2
	end

	RNDX.Draw(math.min(RY(11), h / 2), x, y, w, h, cBg)
	draw.SimpleText(sText, sFont, x + iPadX, y + h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return w, h
end

function Draw.KeyCap(RNDX, sText, x, yCenter)
	local sFont = Draw.Font(12, "Bold")
	local iTextW, iTextH = Argon:GetTextWidth(sText, sFont), draw.GetFontHeight(sFont)
	local iBorder, iBottom = RY(2), RY(4)
	local w = iTextW + RY(7) * 2 + iBorder * 2
	local h = iTextH + RY(5) + RY(6) + iBorder + iBottom
	local y = yCenter - h / 2

	RNDX.Draw(RY(7), x, y, w, h, Draw.Colors.keyBorder)
	RNDX.Draw(RY(5), x + iBorder, y + iBorder, w - iBorder * 2, h - iBorder - iBottom, color_white)
	draw.SimpleText(sText, sFont, x + w / 2, y + iBorder + (h - iBorder - iBottom) / 2, Draw.Colors.navy, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w
end

function Draw.HeaderCenter()
	return RY(22)
end

function Draw.SectionHeader(RNDX, x, y, sTitle, sSubtitle)
	Draw.VerticalGradient(RNDX, RY(4), x, y, RY(8), RY(44), Draw.Colors.titleBarTop, Draw.Colors.titleBarBottom)
	draw.SimpleText(sTitle, Draw.Font(30), x + RY(20), y - RY(4), Draw.Colors.navy)
	draw.SimpleText(sSubtitle, Draw.Font(15), x + RY(20), y + RY(29), Draw.Colors.accentText)
end

function Draw.ShouldUseModel(tItemData)
	if not tItemData then return false end
	if not isstring(tItemData.model) or tItemData.model == "" then return false end

	local sIcon = tItemData.icon

	return not sIcon or sIcon == "" or sIcon == DEFAULT_MODEL_ICON
end

function Draw.ItemIcon(RNDX, tItemData, x, y, iSize, cColor)
	if not tItemData or not tItemData.icon then return end

	RNDX.DrawMaterial(0, x, y, iSize, iSize, cColor or color_white, Argon:Material(tItemData.icon))
end

function Draw.ItemIconRotated(tItemData, x, y, iSize, flAngle)
	if not tItemData or not tItemData.icon then return end

	surface.SetDrawColor(color_white)
	surface.SetMaterial(Argon:Material(tItemData.icon))
	surface.DrawTexturedRectRotated(x, y, iSize, iSize, flAngle)
end

function Draw.SetupModel(vModel, sModel)
	if not IsValid(vModel) or not sModel then return end

	vModel:SetModel(sModel)
	if not IsValid(vModel.Entity) then return end

	local vMin, vMax = vModel.Entity:GetRenderBounds()
	local vCenter = (vMin + vMax) * 0.5
	local flSize = math.max(
		math.abs(vMin.x) + math.abs(vMax.x),
		math.abs(vMin.y) + math.abs(vMax.y),
		math.abs(vMin.z) + math.abs(vMax.z),
		4
	)
	local vPiece, flPiece = Aeris.ZA.Corps.GetPieceBounds(sModel)
	vCenter, flSize = vPiece or vCenter, flPiece or flSize

	local flDist = flSize * 0.9
	vModel:SetFOV(42)
	vModel:SetLookAt(vCenter)
	vModel:SetCamPos(vCenter + Vector(flDist, flDist, flDist * 0.35))
	vModel:SetAmbientLight(Color(220, 220, 230))
	vModel:SetDirectionalLight(BOX_TOP, color_white)
	vModel:SetDirectionalLight(BOX_FRONT, Color(200, 200, 210))
	vModel.LayoutEntity = function(_, eEntity)
		eEntity:SetAngles(Angle(0, 25 + RealTime() * 20, 0))
	end
end

function Draw.CreateModelPanel(vParent, iSize)
	local vModel = vParent:Add("DModelPanel")
	vModel:SetSize(iSize, iSize)
	vModel:SetMouseInputEnabled(false)
	vModel:SetPaintBackground(false)
	vModel:SetPaintedManually(true)

	return vModel
end

