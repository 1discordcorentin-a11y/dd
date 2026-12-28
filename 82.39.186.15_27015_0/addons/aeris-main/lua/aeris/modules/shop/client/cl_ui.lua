-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_ui.lua

Aeris.Shop.UI = Aeris.Shop.UI or {}

local UI = Aeris.Shop.UI
local Draw = Aeris.Inventory.Draw

local MAT_GRADIENT_DOWN = Material("vgui/gradient-d")
local MAT_GRADIENT_RIGHT = Material("vgui/gradient-r")

local HOVER_SPEED = 12
local PAGE_DURATION = 0.3
local PAGE_SLIDE = 40
local SPARKLE_INNER = 0.26
local NUMBER_SPEED = 6
local RAYS_OPACITY = 0.5

UI.Draw = Draw
UI.RNDX = setmetatable({}, {
	__index = function(_, sKey)
		return Argon.RNDX[sKey]
	end
})
UI.Font = Draw.Font
UI.Rarities = Draw.Rarities

UI.Colors = {
	ink = Color(11, 34, 82),
	brand = Color(28, 123, 236),
	brandStrong = Color(36, 103, 249),
	surface = Color(231, 242, 253),
	textSoft = Color(74, 101, 133),
	muted = Color(124, 146, 173),
	border = Color(214, 228, 245),
	white = Color(255, 255, 255),
	green = Color(47, 174, 106),
	purple = Color(139, 79, 224),
	gold = Color(242, 165, 22),
	red = Color(229, 72, 77),
	shadowCard = Color(0, 0, 0, 255 * 0.25),
	shadowSoft = Color(11, 34, 82, 255 * 0.18),
	overlayTop = Color(9, 28, 74, 255 * 0.92),
	overlayBottom = Color(5, 16, 46, 255 * 0.96),
	overlayLight = Color(11, 34, 82, 255 * 0.3),
	white12 = Color(255, 255, 255, 255 * 0.12),
	white20 = Color(255, 255, 255, 255 * 0.2),
	white55 = Color(255, 255, 255, 255 * 0.55),
	white70 = Color(255, 255, 255, 255 * 0.7)
}

local C = UI.Colors


UI.Themes = {
	blue = {Color(124, 200, 255), Color(28, 86, 214)},
	gold = {Color(255, 214, 110), Color(224, 115, 11)},
	green = {Color(127, 240, 180), Color(19, 135, 75)},
	purple = {Color(196, 162, 255), Color(91, 43, 184)},
	sky = {Color(92, 182, 255), Color(18, 97, 222)}
}


function UI.ContentRect()
	return RY(48), RY(136), ScrW() - RY(96), RY(900)
end

function UI.Mat(sName)
	return Argon:Material("aeris/shop_v2/" .. sName .. ".png")
end


function UI.MatSize(mMat)
	local iW = mMat:GetInt("$realwidth")
	local iH = mMat:GetInt("$realheight")
	if iW and iH and iW > 0 and iH > 0 then return iW, iH end

	return mMat:Width(), mMat:Height()
end

function UI.FormatNumber(iValue)
	return string.Comma(math.floor(iValue or 0)):Replace(",", " ")
end

function UI.Ease(t)
	return 1 - (1 - t) ^ 3
end

UI.EaseOutBack = Draw.EaseOutBack
UI.Approach = Draw.Approach

function UI.Gradient(RNDX, iRadius, x, y, w, h, cTop, cBottom, iFlags)
	Draw.VerticalGradient(RNDX, iRadius, x, y, w, h, cTop, cBottom, iFlags)
end

function UI.HorizontalGradient(RNDX, iRadius, x, y, w, h, cLeft, cRight, iFlags)
	RNDX.Draw(iRadius, x, y, w, h, cLeft, iFlags)
	RNDX.DrawMaterial(iRadius, x, y, w, h, cRight, MAT_GRADIENT_RIGHT, iFlags)
end


function UI.DrawCard(RNDX, x, y, w, h, cColor, iRadius)
	iRadius = iRadius or RY(28)
	Draw.Shadow(RNDX, iRadius, x, y, w, h, C.shadowCard, RY(4), RY(8))
	RNDX.Draw(iRadius, x, y, w, h, cColor or color_white)
end


function UI.DrawRays(cx, cy, iSize, cColor, flAngle)
	surface.SetDrawColor(cColor.r, cColor.g, cColor.b, cColor.a * RAYS_OPACITY)
	surface.SetMaterial(UI.Mat("rays"))
	surface.DrawTexturedRectRotated(cx, cy, iSize, iSize, flAngle or 0)
end

local tSparkleTris = {}
for i = 0, 3 do
	local flTip = i * math.pi / 2
	for _, flSide in ipairs({-1, 1}) do
		local flMid = flTip + flSide * math.pi / 4
		local tTip = {math.cos(flTip), math.sin(flTip)}
		local tMid = {math.cos(flMid) * SPARKLE_INNER, math.sin(flMid) * SPARKLE_INNER}

		
		local flCross = tTip[1] * tMid[2] - tTip[2] * tMid[1]
		tSparkleTris[#tSparkleTris + 1] = flCross > 0 and {{0, 0}, tTip, tMid} or {{0, 0}, tMid, tTip}
	end
end


function UI.DrawSparkle(cx, cy, iSize, cColor, flAngle)
	local flRad = math.rad(flAngle or 0)
	local flCos, flSin = math.cos(flRad), math.sin(flRad)
	local flR = iSize / 2

	draw.NoTexture()
	surface.SetDrawColor(cColor)
	for _, tTri in ipairs(tSparkleTris) do
		local tPoly = {}
		for i = 1, 3 do
			local px, py = tTri[i][1] * flR, tTri[i][2] * flR
			tPoly[#tPoly + 1] = {x = cx + px * flCos - py * flSin, y = cy + px * flSin + py * flCos}
		end
		surface.DrawPoly(tPoly)
	end
end


function UI.DrawPokeball(RNDX, cx, cy, iDiameter, cColor)
	local iThick = math.max(iDiameter * 0.08, 2)
	RNDX.DrawCircleOutlined(cx, cy, iDiameter, cColor, iThick)
	RNDX.Draw(0, cx - iDiameter / 2 + iThick / 2, cy - iThick / 2, iDiameter - iThick, iThick, cColor)
	RNDX.DrawCircle(cx, cy, iDiameter * 0.28 + iThick, cColor)
end


function UI.DrawBanner(RNDX, vPanel, x, y, w, h, tOpts)
	local tTheme = UI.Themes[tOpts.theme or "blue"]
	local iRadius = tOpts.radius or RY(22)
	local flHover = tOpts.hover or 0

	UI.Gradient(RNDX, iRadius, x, y, w, h, tTheme[1], tTheme[2])

	local sx, sy = vPanel:LocalToScreen(x, y)
	render.SetScissorRect(sx, sy, sx + w, sy + h, true)
		local iRays = tOpts.rays or math.max(w, h) * 1.4
		local flRays = 255 * 0.55
		UI.DrawRays(x + (tOpts.raysX or w / 2), y + (tOpts.raysY or h / 2), iRays,
			ColorAlpha(color_white, flRays), RealTime() * 6)

		if tOpts.ballSize then
			UI.DrawPokeball(RNDX, x + tOpts.ballX, y + tOpts.ballY, tOpts.ballSize, C.white12)
		end

		if tOpts.illustration then
			local flScale = 1 + flHover * 0.04
			local flBob = math.sin(RealTime() * 1.6) * RY(4)
			local iW, iH = tOpts.illuW * flScale, tOpts.illuH * flScale
			local ix = x + (tOpts.illuX or (w - tOpts.illuW) / 2) - (iW - tOpts.illuW) / 2
			local iy = y + tOpts.illuY - (iH - tOpts.illuH) / 2 + flBob
			local bNamed = isstring(tOpts.illustration)
			local mIllu = bNamed and UI.Mat("illustrations/" .. tOpts.illustration) or tOpts.illustration
			RNDX.DrawMaterial(0, ix, iy, iW, iH, color_white, mIllu)
		end
	render.SetScissorRect(0, 0, 0, 0, false)
end


function UI.DrawTag(RNDX, sText, x, y, cColor, iAlignX, iSize)
	local sFont = UI.Font(iSize or 13, "Bold")
	local cBg = ColorAlpha(cColor, 255 * 0.12)

	return Draw.Pill(RNDX, sText, sFont, x, y, RY(12), RY(6), cBg, cColor, iAlignX)
end


function UI.DrawPrice(RNDX, iPrice, x, y, sStyle, iAlignX, iTextSize)
	local sFont = UI.Font(iTextSize or 18, "Bold")
	local sText = UI.FormatNumber(iPrice)
	local iIconW, iIconH = RY(22), RY(19)
	local iPadL, iPadR, iGap = RY(12), RY(14), RY(8)
	local iTextW = Argon:GetTextWidth(sText, sFont)
	local w, h = iPadL + iIconW + iGap + iTextW + iPadR, RY(34)

	if iAlignX == TEXT_ALIGN_RIGHT then
		x = x - w
	elseif iAlignX == TEXT_ALIGN_CENTER then
		x = x - w / 2
	end

	if sStyle ~= "transparent" then
		RNDX.Draw(h / 2, x, y, w, h, sStyle == "blanc" and color_white or C.surface)
	end

	RNDX.DrawMaterial(0, x + iPadL, y + h / 2 - iIconH / 2, iIconW, iIconH, color_white, UI.Mat("icons/diamond"))
	draw.SimpleText(sText, sFont, x + iPadL + iIconW + iGap, y + h / 2, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return w, h
end

local BUTTON_STYLES = {
	primary = {bg = C.brandStrong, text = color_white},
	secondary = {bg = color_white, text = C.ink, border = C.border},
	green = {bg = C.green, text = color_white},
	purple = {bg = C.purple, text = color_white},
	ghost = {bg = C.surface, text = C.ink}
}


function UI.CreateButton(vParent, tOpts)
	local RNDX = Argon.RNDX
	local tStyle = BUTTON_STYLES[tOpts.style or "primary"]
	local sFont = UI.Font(tOpts.font or 20, "Bold")
	local iIcon = RY(22)

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton.Hover = 0
	vButton.Press = 0
	vButton.Label = tOpts.text or ""
	vButton.Price = tOpts.price
	vButton.Icon = tOpts.icon

	function vButton:GetContentWidth()
		local iW = Argon:GetTextWidth(self.Label, sFont)
		if self.Icon then iW = iW + iIcon + RY(10) end
		if self.Price then iW = iW + RY(16) + Argon:GetTextWidth(UI.FormatNumber(self.Price),
			UI.Font(18, "Bold")) + RY(50) end

		return iW + RY(48)
	end

	vButton:SetSize(tOpts.w or vButton:GetContentWidth(), tOpts.h or RY(52))
	if tOpts.x then vButton:SetPos(tOpts.x, tOpts.y) end

	vButton.Paint = function(self, w, h)
		if not RNDX then return end

		local bEnabled = self:IsEnabled()
		self.Hover = UI.Approach(self.Hover, (bEnabled and self:IsHovered()) and 1 or 0, HOVER_SPEED)
		self.Press = UI.Approach(self.Press, (bEnabled and self:IsDown()) and 1 or 0, HOVER_SPEED * 2)

		local flAlpha = bEnabled and 255 or 255 * 0.5
		local iLift = math.Round(self.Hover * RY(2) - self.Press * RY(2))
		local iY = RY(2) - iLift
		local iH = h - RY(4)
		local iR = RY(12)

		Draw.Shadow(RNDX, iR, 0, iY, w, iH, ColorAlpha(C.shadowCard, C.shadowCard.a * (1 - self.Press)), RY(3) + iLift, RY(4))
		if tStyle.border then
			RNDX.Draw(iR, 0, iY, w, iH, ColorAlpha(tStyle.border, flAlpha))
			RNDX.Draw(iR - 1, 1, iY + 1, w - 2, iH - 2, ColorAlpha(tStyle.bg, flAlpha))
		else
			RNDX.Draw(iR, 0, iY, w, iH, ColorAlpha(tStyle.bg, flAlpha))
		end

		if self.Hover > 0.01 then
			local cHover = tStyle.border and ColorAlpha(C.brandStrong, 255 * 0.06 * self.Hover)
				or ColorAlpha(color_white, 255 * 0.14 * self.Hover)
			RNDX.Draw(iR, 0, iY, w, iH, cHover)
		end

		local cText = ColorAlpha(tStyle.text, flAlpha)
		local iContentW = Argon:GetTextWidth(self.Label, sFont) + (self.Icon and iIcon + RY(10) or 0)
		local iX = w / 2 - iContentW / 2
		local iMid = iY + iH / 2

		if self.Price then
			iX = RY(20)
		end

		if self.Icon then
			RNDX.DrawMaterial(0, iX, iMid - iIcon / 2, iIcon, iIcon, tOpts.iconColor or cText, self.Icon)
			iX = iX + iIcon + RY(10)
		end

		draw.SimpleText(self.Label, sFont, iX, iMid, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if self.Price then
			local iPriceW = Argon:GetTextWidth(UI.FormatNumber(self.Price), UI.Font(18, "Bold")) + RY(48)
			local iPx = w - RY(12) - iPriceW
			RNDX.Draw(RY(17), iPx, iMid - RY(17), iPriceW, RY(34), ColorAlpha(color_white, 255 * 0.22))
			UI.DrawPrice(RNDX, self.Price, iPx, iMid - RY(17), "transparent")
		end
	end

	vButton.DoClick = function(self)
		if tOpts.onClick then tOpts.onClick(self) end
	end

	return vButton
end


function UI.CreateBackButton(vParent, x, y, fnClick, sLabel)
	local RNDX = Argon.RNDX
	local sFont = UI.Font(16, "Bold")
	sLabel = sLabel or "Boutique"

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(42) + Argon:GetTextWidth(sLabel, sFont) + RY(22), RY(52))
	vButton:SetPos(x, y)
	vButton.Hover = 0

	vButton.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
		Draw.Shadow(RNDX, RY(12), 0, 0, w, h - RY(4), C.shadowCard, RY(3), RY(4))
		RNDX.Draw(RY(12), 0, 0, w, h - RY(4), color_white)

		local iArrow = RY(14)
		local iOffset = self.Hover * RY(4)
		surface.SetDrawColor(C.ink)
		surface.SetMaterial(UI.Mat("icons/arrow"))
		surface.DrawTexturedRectRotated(RY(28) - iOffset, (h - RY(4)) / 2, iArrow * 1.67, iArrow, 180)
		draw.SimpleText(sLabel, sFont, RY(42), (h - RY(4)) / 2, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	vButton.DoClick = fnClick

	return vButton
end


function UI.CreateArrowButton(vParent, iSize, bLeft, fnClick)
	local RNDX = Argon.RNDX

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(iSize, iSize)
	vButton.Hover = 0

	vButton.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
		local flScale = 1 + self.Hover * 0.06
		local iS = w * flScale
		local iO = (w - iS) / 2

		Draw.Shadow(RNDX, RY(12), iO, iO, iS, iS, C.shadowCard, RY(4), RY(6))
		RNDX.Draw(RY(12), iO, iO, iS, iS, color_white)

		surface.SetDrawColor(C.ink)
		surface.SetMaterial(UI.Mat("icons/chevron"))
		surface.DrawTexturedRectRotated(w / 2, h / 2, RY(11), RY(19), bLeft and 180 or 0)
	end

	vButton.DoClick = fnClick

	return vButton
end


function UI.DrawPageTitle(x, y, sTitle, sSubtitle, iTitleSize)
	
	draw.SimpleText(sTitle, UI.Font(iTitleSize or 30, "Bold"), x, y + RY(7), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if sSubtitle then
		draw.SimpleText(sSubtitle, UI.Font(16, "Medium"), x, y + RY(42), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local tWrapCache = {}
local iWrapCacheSize = 0
local WRAP_CACHE_MAX = 256


function UI.WrapText(sText, sFont, iMaxW)
	local sKey = sFont .. "|" .. iMaxW .. "|" .. sText
	if tWrapCache[sKey] then return tWrapCache[sKey] end

	local tLines, sLine = {}, ""
	for sWord in string.gmatch(sText, "%S+") do
		local sTry = sLine == "" and sWord or sLine .. " " .. sWord
		if sLine ~= "" and Argon:GetTextWidth(sTry, sFont) > iMaxW then
			tLines[#tLines + 1] = sLine
			sLine = sWord
		else
			sLine = sTry
		end
	end
	if sLine ~= "" then tLines[#tLines + 1] = sLine end

	if iWrapCacheSize > WRAP_CACHE_MAX then
		tWrapCache, iWrapCacheSize = {}, 0
	end
	tWrapCache[sKey] = tLines
	iWrapCacheSize = iWrapCacheSize + 1

	return tLines
end


function UI.DrawWrapped(sText, sFont, x, y, iMaxW, cColor, flLineHeight, iAlignX)
	local tLines = UI.WrapText(sText, sFont, iMaxW)
	local iLineH = draw.GetFontHeight(sFont) * (flLineHeight or 1.35)

	for i, sLine in ipairs(tLines) do
		draw.SimpleText(sLine, sFont, x, y + (i - 1) * iLineH, cColor, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	return #tLines * iLineH
end


function UI.CountTo(tState, sKey, iTarget)
	local flCurrent = tState[sKey] or iTarget
	flCurrent = UI.Approach(flCurrent, iTarget, NUMBER_SPEED)
	if math.abs(flCurrent - iTarget) < 0.5 then flCurrent = iTarget end
	tState[sKey] = flCurrent

	return math.Round(flCurrent)
end


function UI.GetRarityIndex(flPercent, sKind)
	local tThresholds = Aeris.Shop.Config.RarityThresholds[sKind or "eggs"]
	for i, flMin in ipairs(tThresholds) do
		if flPercent >= flMin then return i end
	end

	return #UI.Rarities
end

function UI.GetRarity(flPercent, sKind)
	local iIndex = UI.GetRarityIndex(flPercent, sKind)

	return UI.Rarities[iIndex], iIndex
end

function UI.FormatPercent(flPercent)
	if flPercent >= 10 or flPercent == math.floor(flPercent) then
		return math.Round(flPercent) .. " %"
	end

	return (string.format("%.1f", flPercent):gsub("%.", ",")) .. " %"
end

function UI.PlayerIsPokemon()
	return LocalPlayer():GetCharacterType() == "pokemon"
end


local ICON_RES = 256
local ICON_FOV = 30
local tModelIcons = {}
local MAT_ICON_ALPHA = Material("models/debug/debugwhite")

local function RenderModelIcon(sModel)
	local eModel = ClientsideModel(sModel, RENDERGROUP_OTHER)
	if not IsValid(eModel) then return false end

	eModel:SetNoDraw(true)

	local vMin, vMax = eModel:GetRenderBounds()
	local vCenter = (vMin + vMax) * 0.5
	local flSize = math.max(vMax.x - vMin.x, vMax.y - vMin.y, vMax.z - vMin.z, 1)
	local flDist = flSize / (2 * math.tan(math.rad(ICON_FOV) / 2)) * 1.15
	local vDir = Vector(1, 0.9, 0.55):GetNormalized()
	local vEye = vCenter + vDir * flDist

	local sName = "aeris_shop_icon_" .. util.CRC(sModel)
	local tTexture = GetRenderTargetEx(sName, ICON_RES, ICON_RES, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)

	local bOldClipping = DisableClipping(true)
	render.PushRenderTarget(tTexture)
		
		render.SetWriteDepthToDestAlpha(false)
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)
		cam.Start3D(vEye, (vCenter - vEye):Angle(), ICON_FOV, 0, 0, ICON_RES, ICON_RES)
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(0.75, 0.75, 0.8)
			render.SetModelLighting(BOX_TOP, 1, 1, 1)
			render.SetModelLighting(BOX_FRONT, 0.9, 0.9, 0.95)
			eModel:DrawModel()

			
			render.OverrideColorWriteEnable(true, false)
			render.MaterialOverride(MAT_ICON_ALPHA)
			eModel:DrawModel()
			render.MaterialOverride()
			render.OverrideColorWriteEnable(false)
			render.SuppressEngineLighting(false)
		cam.End3D()
		render.OverrideAlphaWriteEnable(false)
		render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(bOldClipping)

	eModel:Remove()

	return CreateMaterial(sName, "UnlitGeneric", {
		["$basetexture"] = tTexture:GetName(),
		["$translucent"] = "1",
		["$vertexcolor"] = "1",
		["$vertexalpha"] = "1"
	})
end


function UI.DrawModelIcon(sModel, x, y, iSize, cColor)
	if not isstring(sModel) or sModel == "" then return end

	local mIcon = tModelIcons[sModel]
	if mIcon == nil then
		mIcon = Aeris.ZA.UI.GetModelThumb(sModel) or RenderModelIcon(sModel)
		tModelIcons[sModel] = mIcon
	end
	if not mIcon then return end

	surface.SetDrawColor(cColor or color_white)
	surface.SetMaterial(mIcon)
	surface.DrawTexturedRect(x, y, iSize, iSize)
end


Aeris.Shop.Pages = Aeris.Shop.Pages or {}


function Aeris.Shop:RegisterPage(sPage, fnBuild)
	self.Pages[sPage] = fnBuild
end

function Aeris.Shop:GetRoot()
	return IsValid(self.vRoot) and self.vRoot or nil
end


function Aeris.Shop:OpenPage(sPage, tArgs, iDirection)
	local vRoot = self:GetRoot()
	if not vRoot then
		Aeris:OpenMainFrame("shop")
		vRoot = self:GetRoot()
		if not vRoot then return end
	end

	local fnBuild = self.Pages[sPage]
	if not fnBuild then return end

	iDirection = iDirection or 1

	local vOld = vRoot.vPage
	if IsValid(vOld) then
		Aeris:PlaySound("shop_menu_change", 0.4)
		vOld:SetMouseInputEnabled(false)
		vOld:MoveTo(-PAGE_SLIDE * iDirection, 0, PAGE_DURATION, 0, 0.4)
		vOld:AlphaTo(0, PAGE_DURATION * 0.7, 0, function()
			if IsValid(vOld) then vOld:Remove() end
		end)
	end

	local vPage = vRoot:Add("DPanel")
	vPage:SetSize(vRoot:GetSize())
	vPage:SetPos(PAGE_SLIDE * iDirection, 0)
	vPage:SetPaintBackground(false)
	vPage:SetAlpha(0)
	vPage:MoveTo(0, 0, PAGE_DURATION, 0, 0.4)
	vPage:AlphaTo(255, PAGE_DURATION)
	vPage.PageID = sPage
	vRoot.vPage = vPage
	vRoot.sPage = sPage

	fnBuild(vPage, tArgs or {})
	hook.Run("Aeris:Shop:PageOpened", sPage, tArgs)

	return vPage
end

function Aeris.Shop:GetCurrentPage()
	local vRoot = self:GetRoot()

	return vRoot and vRoot.sPage
end

function Aeris.Shop:RefreshPage(tArgs)
	local vRoot = self:GetRoot()
	if not vRoot or not IsValid(vRoot.vPage) then return end

	local sPage = vRoot.sPage
	vRoot.vPage:Remove()

	local vPage = vRoot:Add("DPanel")
	vPage:SetSize(vRoot:GetSize())
	vPage:SetPaintBackground(false)
	vRoot.vPage = vPage
	self.Pages[sPage](vPage, tArgs or {})
end


local vActiveOverlay

function UI.GetOverlay()
	return IsValid(vActiveOverlay) and vActiveOverlay or nil
end


function UI.CreateOverlay(tOpts)
	tOpts = tOpts or {}

	local vFrame = Aeris.vMainFrame
	if not IsValid(vFrame) then return end

	if IsValid(vActiveOverlay) then vActiveOverlay:Remove() end

	local RNDX = Argon.RNDX
	local vOverlay = vFrame:Add("DPanel")
	vOverlay:SetSize(vFrame:GetSize())
	vOverlay:SetPos(0, 0)
	
	vOverlay:MoveToFront()
	vOverlay:SetMouseInputEnabled(true)
	vOverlay:SetKeyboardInputEnabled(tOpts.keyboard == true)
	vOverlay:SetAlpha(0)
	vOverlay:AlphaTo(255, 0.25)
	vOverlay.Opened = RealTime()
	vOverlay.RaysAlpha = (tOpts.noRays or tOpts.light) and 0 or 1
	vOverlay.RaysColor = tOpts.raysColor or Color(120, 180, 255)
	vActiveOverlay = vOverlay

	vOverlay.Paint = function(self, w, h)
		if not RNDX then return end

		RNDX.Draw(0, 0, 0, w, h, color_white, RNDX.BLUR)
		if tOpts.light then
			RNDX.Draw(0, 0, 0, w, h, C.overlayLight)
		else
			UI.Gradient(RNDX, 0, 0, 0, w, h, C.overlayTop, C.overlayBottom)
		end

		if self.RaysAlpha > 0.01 then
			local cRays = ColorAlpha(self.RaysColor, 255 * 0.5 * self.RaysAlpha)
			UI.DrawRays(w / 2, self.RaysY or h / 2, h * 1.7, cRays, RealTime() * 8)
		end

		if self.PaintContent then self:PaintContent(w, h) end

		if tOpts.onSkip then
			local sLabel = tOpts.skipLabel or "Passer l'animation"
			local sFont = UI.Font(14, "SemiBold")
			local iTextW = Argon:GetTextWidth(sLabel, sFont)
			local iX = w - RY(48) - iTextW
			draw.SimpleText(sLabel, sFont, iX, h - RY(57), C.white70, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.KeyCap(RNDX, "Échap", iX - RY(10) - RY(52), h - RY(57))
		end
	end

	vOverlay.Think = function(self)
		if IsValid(Aeris.vMainFrame) then
			Aeris.vMainFrame.CloseCooldown = CurTime() + 0.3
		end

		local bDown = input.IsKeyDown(KEY_ESCAPE)
		
		if bDown and not self.EscapeDown and RealTime() - self.Opened > 0.2 then
			if tOpts.onSkip then tOpts.onSkip(self) end
			timer.Simple(0, function()
				gui.HideGameUI()
				if Aeris.Escape and IsValid(Aeris.Escape.vMainFrame) then Aeris.Escape.vMainFrame:Remove() end
			end)
		end
		self.EscapeDown = bDown

		if self.OnThink then self:OnThink() end
	end

	function vOverlay:Close(fnDone)
		if self.Closing then return end
		self.Closing = true
		self:SetMouseInputEnabled(false)
		self:AlphaTo(0, 0.25, 0, function()
			if IsValid(self) then self:Remove() end
			if fnDone then fnDone() end
		end)
	end

	return vOverlay
end


local RESERVED_DURATION = 0.45
local cReservedTint = ColorAlpha(C.brand, 255 * 0.35)
local cModalShadow = Color(10, 33, 82, 255 * 0.25)

function UI.CreateReservedOverlay(vRoot, sText, fnOk)
	local RNDX = Argon.RNDX
	local iX, iY = RY(36), RY(123)
	local iW, iH = vRoot:GetWide() - iX * 2, RY(924)
	local flOpened = RealTime()
	local mPokeball = Argon:Material("aeris/stats_v2/pokeball.png")

	local vBlur = vRoot:Add("DPanel")
	vBlur:SetPos(0, 0)
	vBlur:SetSize(vRoot:GetSize())
	vBlur.Paint = function(self, w, h)
		local flIn = UI.Ease(math.Clamp((RealTime() - flOpened) / 0.3, 0, 1))
		RNDX.Draw(RY(28), iX, iY, iW, iH, ColorAlpha(color_white, 255 * flIn), RNDX.BLUR)
		RNDX.Draw(RY(28), iX, iY, iW, iH, ColorAlpha(cReservedTint, cReservedTint.a * flIn))
	end

	local iModalW, iModalH = RY(616), RY(481)
	local iModalX, iModalY = vRoot:GetWide() / 2 - iModalW / 2, RY(346)
	local fTitle, fText = UI.Font(32, "Bold"), UI.Font(18, "Medium")

	local vModal = vBlur:Add("DPanel")
	vModal:SetSize(iModalW, iModalH)
	vModal:SetPos(iModalX, iModalY + RY(40))
	vModal:SetAlpha(0)
	vModal:MoveTo(iModalX, iModalY, RESERVED_DURATION, 0.1, 0.3)
	vModal:AlphaTo(255, RESERVED_DURATION * 0.6, 0.1)
	vModal.Paint = function(self, w, h)
		Draw.Shadow(RNDX, RY(28), 0, 0, w, h, cModalShadow, RY(16), RY(48))
		RNDX.Draw(RY(28), 0, 0, w, h, color_white)

		local flPop = UI.EaseOutBack(math.Clamp((RealTime() - flOpened - 0.2) / RESERVED_DURATION, 0, 1))
		local iCircle = RY(120) * flPop
		local flBob = math.sin(RealTime() * 2) * RY(4)
		local flWobble = math.sin(RealTime() * 1.3) * 8
		RNDX.DrawCircle(w / 2, RY(104), iCircle, C.surface)
		surface.SetDrawColor(255, 255, 255, 255 * math.Clamp(flPop, 0, 1))
		surface.SetMaterial(mPokeball)
		surface.DrawTexturedRectRotated(w / 2, RY(104) + flBob, RY(72) * flPop, RY(72) * flPop, flWobble)

		UI.DrawTag(RNDX, "RÉSERVÉ AUX JOUEURS POKÉMON", w / 2, RY(180), C.purple, TEXT_ALIGN_CENTER, 13)
		draw.SimpleText("Interface réservée aux Pokémon", fTitle, w / 2, RY(244), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.DrawWrapped(sText, fText, w / 2, RY(280), RY(520), C.textSoft, 1.2, TEXT_ALIGN_CENTER)
	end

	local vButton = UI.CreateButton(vModal, {
		text = "Compris",
		style = "primary",
		onClick = fnOk
	})
	vButton:SetPos(iModalW / 2 - vButton:GetWide() / 2, RY(389))

	return vBlur
end


local tToasts = {}
local TOAST_DURATION = 4

function UI.Toast(sText, sIcon, cIconColor)
	tToasts[#tToasts + 1] = {
		text = sText,
		icon = sIcon or "icons/check",
		color = cIconColor or C.green,
		start = RealTime()
	}
end

hook.Add("DrawOverlay", "aeris/shop/toasts", function()
	if #tToasts == 0 then return end

	local RNDX = Argon and Argon.RNDX
	if not RNDX then return end

	local sFont = UI.Font(14, "SemiBold")
	local iY = ScrH() - RY(100)

	for i = #tToasts, 1, -1 do
		local tToast = tToasts[i]
		local flAge = RealTime() - tToast.start
		if flAge > TOAST_DURATION then
			table.remove(tToasts, i)
			continue
		end

		local flIn = UI.Ease(math.Clamp(flAge / 0.3, 0, 1))
		local flOut = math.Clamp((TOAST_DURATION - flAge) / 0.3, 0, 1)
		local flAlpha = flIn * flOut
		local iW = RY(66) + Argon:GetTextWidth(tToast.text, sFont) + RY(20)
		local iH = RY(44)
		local iX = ScrW() / 2 - iW / 2
		local iTy = iY + (1 - flIn) * RY(30)

		Draw.Shadow(RNDX, iH / 2, iX, iTy, iW, iH, ColorAlpha(C.shadowCard, C.shadowCard.a * flAlpha), RY(4), RY(10))
		RNDX.Draw(iH / 2, iX, iTy, iW, iH, ColorAlpha(C.ink, 255 * flAlpha))
		RNDX.DrawMaterial(0, iX + RY(20), iTy + iH / 2 - RY(8), RY(20), RY(15),
			ColorAlpha(tToast.color, 255 * flAlpha), UI.Mat(tToast.icon))
		draw.SimpleText(tToast.text, sFont, iX + RY(50), iTy + iH / 2,
			ColorAlpha(color_white, 255 * flAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		iY = iY - iH - RY(10)
	end
end)


function UI.CreateDiamondBalance(vParent)
	local RNDX = Argon.RNDX
	local vFrame = Aeris.vMainFrame
	local sFont = UI.Font(22, "Bold")
	local iW, iH = RY(200), RY(62)

	local vBalance = vParent:Add("DPanel")
	vBalance:SetSize(iW, iH)
	vBalance.State = {}

	vBalance.Think = function(self)
		local vMoney = IsValid(vFrame) and vFrame.vMoney
		if not IsValid(vMoney) then return end

		self:SetPos(vMoney:GetX() - RY(16) - self:GetWide(), vMoney:GetY())
	end

	vBalance.Paint = function(self, w, h)
		if not RNDX then return end

		local iDiamonds = UI.CountTo(self.State, "value", Aeris.Shop:GetDiamonds())
		local sText = UI.FormatNumber(iDiamonds)
		local iWanted = RY(78) + Argon:GetTextWidth(sText, sFont) + RY(28)
		if iWanted > w then self:SetWide(iWanted) end

		Draw.Shadow(RNDX, h / 2, 0, 0, w, h, C.shadowCard, RY(4), RY(8))
		RNDX.Draw(h / 2, 0, 0, w, h, color_white)
		RNDX.DrawMaterial(0, RY(26), h / 2 - RY(13), RY(30), RY(26), color_white, UI.Mat("icons/diamond"))
		draw.SimpleText(sText, sFont, RY(70), h / 2 + RY(2), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("Diamants", UI.Font(11, "Medium"), RY(70), h / 2 + RY(2), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	vBalance:Think()

	return vBalance
end

