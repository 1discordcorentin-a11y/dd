-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/npc/client/ui.lua
Aeris.NPC.UI = Aeris.NPC.UI or {}

local UI = Aeris.NPC.UI

UI.HEADROOM = 34
UI.FRAME_W = 1120
UI.PADDING = 26
UI.SIDE_W = 230
UI.MAIN_X = UI.PADDING * 2 + UI.SIDE_W
UI.MAIN_W = UI.FRAME_W - UI.MAIN_X - UI.PADDING
UI.CONTENT_Y = 74
UI.BAR_H = 40
UI.PAGE_BTN = 34
UI.ROW_H = 58

UI.PORTRAIT_FACE = {fov = 21, distance = 62, drop = 1, yaw = 0}
UI.PORTRAIT_BODY = {fov = 24, distance = 108, drop = 27, yaw = 18}

local HUD = Aeris.HUD.Colors

UI.Colors = {
	Panel = Color(252, 254, 255),
	Brand = HUD.Brand,
	BrandHover = Color(66, 151, 250),
	Text = HUD.Text,
	Soft = Color(86, 107, 136),
	Surface = HUD.Surface,
	Card = Color(241, 247, 254),
	CardHover = Color(224, 238, 253),
	Line = Color(11, 34, 82, 255 * 0.08),
	Disabled = Color(188, 202, 219),
	Danger = Color(229, 72, 77),
	DangerHover = Color(242, 102, 106),
	Good = Color(33, 158, 92),
	Chest = Color(139, 79, 224),
	SkyTop = Color(146, 205, 255),
	SkyBottom = Color(28, 123, 236)
}

local COLORS = UI.Colors
local COLOR_AMBIENT = Color(150, 150, 160)
local COLOR_FRAME_SHADOW = Color(4, 14, 38, 255 * 0.45)

local MAT_GRADIENT = Material("vgui/gradient-d")
local MAT_COIN = Material("aeris/coin.png", "smooth noclamp")
local MAT_CLOSE = Material("aeris/close_icon.png", "smooth noclamp")
local MAT_SEARCH = Material("aeris/hdv/search.png", "smooth noclamp")
local MAT_DROPDOWN = Material("aeris/hdv/dropdown.png", "smooth noclamp")
local MAT_ARROW_L = Material("aeris/hdv/arrow_l.png", "smooth noclamp")
local MAT_ARROW_R = Material("aeris/hdv/arrow_r.png", "smooth noclamp")

local OPEN_TIME = 0.22
local CLOSE_TIME = 0.16
local OPEN_SCALE = 0.95
local SLIDE_TIME = 0.28
local SLIDE_DISTANCE = 24
local CARD_TIME = 0.22
local CARD_DELAY = 0.04
local CARD_STAGGER = 0.03
local HOVER_SPEED = 12
local NAME_H = 42
local CLOSE_SIZE = 40
local PAGE_GAP = 4
local PAGE_MAX = 7

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

function UI.Fit(sText, sFont, iMaxW)
	if Argon:GetTextWidth(sText, sFont) <= iMaxW then return sText end

	for iChars = utf8.len(sText) - 1, 1, -1 do
		local sCut = utf8.sub(sText, 1, iChars):TrimRight() .. "..."
		if Argon:GetTextWidth(sCut, sFont) <= iMaxW then return sCut end
	end

	return "..."
end

function UI.DrawPanel(iRadius, iX, iY, iW, iH)
	Argon.RNDX.DrawShadows(iRadius, iX, iY, iW, iH, HUD.Shadow, RY(10), RY(24))
	Argon.RNDX.Draw(iRadius, iX, iY, iW, iH, HUD.Panel)
end

function UI.DrawName(sName, iX, iY, iSize, iH)
	local sFont = Aeris:Font(iSize, "Bold")
	local iW = Argon:GetTextWidth(sName, sFont) + RY(40)

	Argon.RNDX.Draw(iH / 2, iX, iY, iW, iH, COLORS.Brand)
	draw.SimpleText(sName, sFont, iX + iW / 2, iY + iH / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function UI.DrawSky(iRadius, iX, iY, iW, iH, cTint)
	local cTop = cTint and COLORS.SkyTop:Lerp(cTint, 0.35) or COLORS.SkyTop
	local cBottom = cTint and COLORS.SkyBottom:Lerp(cTint, 0.55) or COLORS.SkyBottom

	Argon.RNDX.Draw(iRadius, iX, iY, iW, iH, cTop)
	Argon.RNDX.DrawMaterial(iRadius, iX, iY, iW, iH, cBottom, MAT_GRADIENT)
end

function UI.GetPriceWidth(iPrice, sFont, iCoin)
	iCoin = iCoin or RY(20)

	return iCoin + RY(7) + Argon:GetTextWidth(Aeris:FormatMoney(iPrice), sFont)
end

function UI.DrawPrice(iPrice, iX, iCenterY, sFont, cText, iCoin)
	iCoin = iCoin or RY(20)
	Argon.RNDX.DrawMaterial(0, iX, iCenterY - iCoin / 2, iCoin, iCoin, color_white, MAT_COIN)
	draw.SimpleText(Aeris:FormatMoney(iPrice), sFont, iX + iCoin + RY(7), iCenterY, cText, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end

function UI.GetPriceColor(iPrice)
	return iPrice > (LocalPlayer():getDarkRPVar("money") or 0) and COLORS.Danger or COLORS.Text
end

function UI.DrawCard(vCard, iW, iH, bSelected)
	vCard.flHover = Lerp(FrameTime() * HOVER_SPEED, vCard.flHover or 0, vCard:IsHovered() and 1 or 0)

	Argon.RNDX.Draw(RY(16), 0, 0, iW, iH, COLORS.Card:Lerp(COLORS.CardHover, vCard.flHover))
	if bSelected then
		Argon.RNDX.DrawOutlined(RY(16), 0, 0, iW, iH, COLORS.Brand, RY(3))
	end
end

function UI.CreateText(vParent, sText)
	local vText = vParent:Add("DPanel")
	vText.Paint = function(_, w, h)
		draw.SimpleText(sText, Aeris:Font(22, "Medium"), w / 2, h / 2, COLORS.Soft, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end
	vText:SetAlpha(0)
	vText:AlphaTo(255, CARD_TIME, CARD_DELAY)

	return vText
end

function UI.SlideIn(vPanel, vFrame, flDelay, iSlideX, iSlideY)
	local iBaseX, iBaseY = vPanel:GetPos()

	vPanel.PlaySlide = function(self)
		self.flSlideStart = vFrame.flOpenTime
		flDelay = 0
	end

	vPanel.Think = function(self)
		if vFrame.bClosing then return end

		local flElapsed = vFrame.flOpenTime - (self.flSlideStart or 0) - flDelay
		local flEase = EaseOutCubic(math.Clamp(flElapsed / SLIDE_TIME, 0, 1))
		self:SetPos(iBaseX + RY(SLIDE_DISTANCE) * iSlideX * (1 - flEase),
			iBaseY + RY(SLIDE_DISTANCE) * iSlideY * (1 - flEase))
		self:SetAlpha(255 * flEase)
	end
	vPanel:SetAlpha(0)
end

local function GetHeadPos(eModel)
	for iBone = 0, eModel:GetBoneCount() - 1 do
		local vHead = eModel:GetBoneName(iBone):lower():find("head", 1, true) and eModel:GetBonePosition(iBone)
		if vHead then return vHead end
	end

	return Vector(0, 0, eModel:OBBMaxs().z * 0.85)
end

local function GetFade(vPanel)
	local flFade = 1
	while IsValid(vPanel) do
		flFade = flFade * vPanel:GetAlpha() / 255
		vPanel = vPanel:GetParent()
	end

	return flFade
end

function UI.CreatePortrait(vParent, eNPC, sFallback, tView, iRadius)
	local RNDX = Argon.RNDX

	local vPortrait = vParent:Add("DPanel")
	vPortrait:SetMouseInputEnabled(false)

	local vModel = vPortrait:Add("DModelPanel")
	vModel:Dock(FILL)
	vModel:SetPaintedManually(true)
	vModel:SetModel(IsValid(eNPC) and eNPC:GetModel() or sFallback)
	vModel:SetFOV(tView.fov)
	vModel:SetAmbientLight(COLOR_AMBIENT)
	vModel:SetDirectionalLight(BOX_FRONT, color_white)

	local eModel = vModel:GetEntity()
	vModel.LayoutEntity = function(self)
		self:SetAlpha(255 * GetFade(vPortrait))
		self:RunAnimation()
		if self.bFramed then return end

		self.bFramed = true
		eModel:SetAngles(Angle(0, tView.yaw, 0))
		eModel:SetupBones()
		local vHead = GetHeadPos(eModel) - Vector(0, 0, tView.drop)
		self:SetLookAt(vHead)
		self:SetCamPos(vHead + Vector(tView.distance, 0, 0))
	end

	vModel.PreDrawModel = function(self, eDrawn)
		if self:GetAlpha() == 255 then return end

		render.SetBlend(1)
		render.OverrideColorWriteEnable(true, false)
		eDrawn:DrawModel()
		render.OverrideColorWriteEnable(false)
		render.SetBlend(self:GetAlpha() / 255)
	end

	if IsValid(eNPC) then
		eModel:SetSkin(eNPC:GetSkin())
		if eNPC.IdleSequence then eModel:ResetSequence(eNPC.IdleSequence) end
		for _, tGroup in ipairs(eNPC:GetBodyGroups()) do
			eModel:SetBodygroup(tGroup.id, eNPC:GetBodygroup(tGroup.id))
		end
	end

	vPortrait.Paint = function(_, w, h)
		RNDX.DrawShadows(iRadius, 0, 0, w, h, HUD.Shadow, RY(10), RY(24))
		UI.DrawSky(iRadius, 0, 0, w, h)
		Argon:StencilMask(function()
			RNDX.Draw(iRadius, 0, 0, w, h, color_white)
		end, function()
			vModel:PaintManual()
			render.SetBlend(1)
		end)
		RNDX.DrawOutlined(iRadius, 0, 0, w, h, color_white, RY(4))
	end

	return vPortrait
end

function UI.CreateButton(vParent, xAction)
	local RNDX = Argon.RNDX
	local function GetAction()
		return isfunction(xAction) and xAction() or xAction
	end

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton.Paint = function(self, w, h)
		local tAction = GetAction()
		local cIdle, cHover = COLORS.Brand, COLORS.BrandHover
		local cText = color_white
		if not tAction.run then
			cIdle, cHover = COLORS.Disabled, COLORS.Disabled
		elseif tAction.danger then
			cIdle, cHover = COLORS.Danger, COLORS.DangerHover
		elseif tAction.soft then
			cIdle, cHover, cText = COLORS.Surface, COLORS.CardHover, COLORS.Brand
		end
		self.cFill = (self.cFill or cIdle):Lerp(self:IsHovered() and cHover or cIdle, FrameTime() * HOVER_SPEED)
		RNDX.Draw(RY(12), 0, 0, w, h, self.cFill)

		local sFont = Aeris:Font(21, "Bold")
		local iPriceX = Argon:GetTextWidth(tAction.label, sFont) + RY(12)
		local iTotalW = tAction.price and iPriceX + UI.GetPriceWidth(tAction.price, sFont) or iPriceX - RY(12)
		local iX = (w - iTotalW) / 2

		draw.SimpleText(tAction.label, sFont, iX, h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if tAction.price then
			UI.DrawPrice(tAction.price, iX + iPriceX, h / 2, sFont, cText)
		end
	end
	vButton.DoClick = function()
		local tAction = GetAction()
		if tAction.run then tAction.run() end
	end

	return vButton
end

function UI.CreateCloseButton(vParent, fnOnClick)
	local iSize = RY(CLOSE_SIZE)

	local vClose = vParent:Add("Aeris:Button")
	vClose:SetSize(iSize, iSize)
	vClose:SetText("")
	vClose.ClickSound = false
	vClose.Paint = function(self, w, h)
		self.flHover = Lerp(FrameTime() * HOVER_SPEED, self.flHover or 0, self:IsHovered() and 1 or 0)
		local iIcon = RY(14)
		Argon.RNDX.Draw(h / 2, 0, 0, w, h, COLORS.Brand:Lerp(COLORS.Danger, self.flHover))
		Argon.RNDX.DrawMaterial(0, (w - iIcon) / 2, (h - iIcon) / 2, iIcon, iIcon, color_white, MAT_CLOSE)
	end
	vClose.DoClick = fnOnClick

	return vClose
end

function UI.CreateFrame(tModule, iHeight, sTitle)
	if IsValid(tModule.vInterface) then tModule.vInterface:Remove() end

	local RNDX = Argon.RNDX
	local iFrameW, iFrameH = RY(UI.FRAME_W), RY(iHeight)

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(iFrameW, iFrameH)
	vFrame:Center()
	vFrame:MakePopup()
	vFrame:RequestFocus()
	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, OPEN_TIME, 0)
	vFrame.flOpenTime = 0
	Aeris:DrawBackground(vFrame)
	tModule.vInterface = vFrame

	vFrame.Think = function(self)
		if self.bClosing then return end

		local bGrowing = self.flOpenTime < OPEN_TIME
		self.flOpenTime = self.flOpenTime + FrameTime()
		if self.Tick then self:Tick() end
		if not bGrowing then return end

		local flScale = Lerp(EaseOutCubic(math.min(self.flOpenTime / OPEN_TIME, 1)), OPEN_SCALE, 1)
		self:SetSize(iFrameW * flScale, iFrameH * flScale)
		self:Center()
	end

	vFrame.Close = function(self)
		if self.bClosing then return end

		self.bClosing = true
		self:AlphaTo(0, CLOSE_TIME, 0, function()
			if IsValid(self) then self:Remove() end
		end)
	end

	vFrame.OnRemove = function(self)
		if tModule.vInterface == self then tModule.vInterface = nil end
	end

	vFrame.Paint = function(_, w, h)
		local iTop = RY(UI.HEADROOM)
		local iRadius = RY(24)

		local bOldClipping = DisableClipping(true)
		RNDX.DrawShadows(iRadius, 0, iTop + RY(6), w, h - iTop, COLOR_FRAME_SHADOW, RY(20), RY(40))
		DisableClipping(bOldClipping)

		RNDX.Draw(iRadius, 0, iTop, w, h - iTop, COLORS.Panel)
		UI.DrawName(sTitle, RY(UI.MAIN_X), iTop - RY(NAME_H) / 2, 27, RY(NAME_H))
	end

	local vClose = UI.CreateCloseButton(vFrame, function() vFrame:Close() end)
	vClose:SetPos(iFrameW - RY(UI.PADDING) - vClose:GetWide(), RY(UI.HEADROOM) - vClose:GetTall() / 2)
	UI.SlideIn(vClose, vFrame, 0.04, 0, -0.5)

	return vFrame
end

function UI.CreateSidebar(vFrame, eNPC, sFallbackModel, tAction)
	local iGap, iBarH = RY(10), RY(44)

	local vSide = vFrame:Add("DPanel")
	vSide:SetPos(RY(UI.PADDING), 0)
	vSide:SetSize(RY(UI.SIDE_W), vFrame:GetTall() - RY(UI.PADDING))

	local iW, iBottom = vSide:GetSize()
	if tAction then
		local vButton = UI.CreateButton(vSide, tAction)
		vButton:SetSize(iW, iBarH)
		vButton:SetPos(0, iBottom - iBarH)
		iBottom = iBottom - iBarH - iGap
	end

	vSide.Paint = function(_, w)
		local iMoney = LocalPlayer():getDarkRPVar("money") or 0
		local sFont = Aeris:Font(25, "Bold")
		local iPriceX = (w - UI.GetPriceWidth(iMoney, sFont, RY(26))) / 2
		Argon.RNDX.Draw(RY(12), 0, iBottom - iBarH, w, iBarH, COLORS.Surface)
		UI.DrawPrice(iMoney, iPriceX, iBottom - iBarH / 2, sFont, COLORS.Text, RY(26))
	end

	local vPortrait = UI.CreatePortrait(vSide, eNPC, sFallbackModel, UI.PORTRAIT_BODY, RY(20))
	vPortrait:SetSize(iW, iBottom - iBarH - iGap)

	UI.SlideIn(vSide, vFrame, 0.05, -1, 0)
end

function UI.OpenChests(vFrame)
	return {
		label = "Coffres cosmétiques",
		run = function()
			vFrame:Close()
			if Aeris.Shop and Aeris.Shop.OpenShop then
				Aeris.Shop:OpenShop("chests")
			end
		end
	}
end

function UI.CreateTabBar(vFrame, tLabels, fnGetTab, fnSelect)
	local RNDX = Argon.RNDX
	local iTabW, iBarH = RY(150), RY(UI.BAR_H)
	local flSlide = fnGetTab() - 1

	local vBar = vFrame:Add("DPanel")
	vBar:SetPos(RY(UI.MAIN_X), RY(UI.CONTENT_Y))
	vBar:SetSize(iTabW * #tLabels, iBarH)
	vBar.Paint = function(_, w, h)
		flSlide = Lerp(FrameTime() * 14, flSlide, fnGetTab() - 1)
		RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Surface)
		RNDX.Draw(RY(12), flSlide * iTabW, 0, iTabW, h, COLORS.Brand)
	end

	for iTab, xLabel in ipairs(tLabels) do
		local vTab = vBar:Add("Aeris:Button")
		vTab:SetPos((iTab - 1) * iTabW, 0)
		vTab:SetSize(iTabW, iBarH)
		vTab:SetText("")
		vTab.ClickSound = "common_tab"
		vTab.Paint = function(_, w, h)
			local cText = COLORS.Brand:Lerp(color_white, 1 - math.min(math.abs(flSlide - iTab + 1), 1))
			draw.SimpleText(isfunction(xLabel) and xLabel() or xLabel, Aeris:Font(21, "Bold"), w / 2, h / 2, cText,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		vTab.DoClick = function()
			fnSelect(iTab)
		end
	end
	UI.SlideIn(vBar, vFrame, 0.08, 0, -0.5)

	return vBar
end

function UI.CreateDropdown(vParent, iX, iY, iW, iH, tOptions, fnOnChange)
	local RNDX = Argon.RNDX
	local iCurrent = 1
	local sFont = Aeris:Font(19, "SemiBold")

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetPos(iX, iY)
	vButton:SetSize(iW, iH)
	vButton:SetText("")
	vButton.Paint = function(self, w, h)
		self.flHover = Lerp(FrameTime() * HOVER_SPEED, self.flHover or 0, self:IsHovered() and 1 or 0)
		RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Card:Lerp(COLORS.CardHover, self.flHover))
		draw.SimpleText(tOptions[iCurrent].label, sFont, RY(12), h / 2, COLORS.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		RNDX.DrawMaterial(0, w - RY(24), h / 2 - RY(7), RY(14), RY(14), COLORS.Brand, MAT_DROPDOWN)
	end

	function vButton:SetOptions(tNewOptions)
		tOptions = tNewOptions
		iCurrent = 1
		if IsValid(self.vMenu) then self.vMenu:Remove() end
	end

	vButton.DoClick = function(self)
		if IsValid(self.vMenu) then
			self.vMenu:Remove()
			return
		end

		local iPad = RY(5)
		local vMenu = vParent:Add("DPanel")
		self.vMenu = vMenu
		vMenu:SetPos(iX, iY + iH + RY(6))
		vMenu:SetSize(iW, #tOptions * iH + iPad * 2)
		vMenu:SetZPos(200)
		vMenu:DockPadding(iPad, iPad, iPad, iPad)
		vMenu.Paint = function(_, w, h)
			RNDX.Draw(RY(16), 0, 0, w, h, color_white)
			RNDX.DrawOutlined(RY(16), 0, 0, w, h, COLORS.CardHover, RY(2))
		end

		for iOption, tOption in ipairs(tOptions) do
			local vOption = vMenu:Add("Aeris:Button")
			vOption:Dock(TOP)
			vOption:SetTall(iH)
			vOption:SetText("")
			vOption.ClickSound = "common_sort"
			vOption.Paint = function(btn, w, h)
				if btn:IsHovered() then RNDX.Draw(RY(10), 0, 0, w, h, COLORS.Surface) end
				draw.SimpleText(tOption.label, sFont, RY(8), h / 2, iOption == iCurrent and COLORS.Brand or COLORS.Text,
					TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			vOption.DoClick = function()
				iCurrent = iOption
				vMenu:Remove()
				fnOnChange(tOption.id)
			end
		end
	end

	return vButton
end

function UI.CreateSearch(vParent, iX, iY, iW, iH, sPlaceholder, fnOnChange)
	local sFont = Aeris:Font(19, "SemiBold")

	local vSearch = vParent:Add("DPanel")
	vSearch:SetPos(iX, iY)
	vSearch:SetSize(iW, iH)
	vSearch.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Card)
		Argon.RNDX.DrawMaterial(0, w - RY(30), h / 2 - RY(9), RY(18), RY(18), COLORS.Brand, MAT_SEARCH)
	end

	local vEntry = vSearch:Add("DTextEntry")
	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(10), 0, RY(34), 0)
	vEntry:SetFont(sFont)
	vEntry:SetPaintBackground(false)
	vEntry:SetDrawLanguageID(false)
	vEntry.Paint = function(self, _, h)
		if self:GetText() == "" then
			draw.SimpleText(sPlaceholder, sFont, RY(3), h / 2, COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(COLORS.Text, HUD.BrandLight, COLORS.Text)
	end
	vEntry.OnChange = function(self)
		fnOnChange(self:GetText())
	end

	return vSearch
end

function UI.CreatePagination(vParent, tState, iX, iY, iW)
	local RNDX = Argon.RNDX

	local vPagination = vParent:Add("DPanel")
	vPagination:SetPos(iX, iY)
	vPagination:SetSize(iW, RY(UI.PAGE_BTN))
	vPagination:SetMouseInputEnabled(true)

	local function GetLayout(w)
		local iTotalPages = math.max(1, math.ceil(tState.CountItems() / tState.perPage))
		local iShow = math.min(iTotalPages, PAGE_MAX)
		local iStep = RY(UI.PAGE_BTN) + RY(PAGE_GAP)
		local iStartX = w / 2 - ((iShow + 2) * iStep - RY(PAGE_GAP)) / 2
		local iFirst = math.max(1, math.min(tState.page - 3, iTotalPages - PAGE_MAX + 1))

		return iTotalPages, iShow, iStep, iStartX, iFirst
	end

	local function DrawArrow(iArrowX, mArrow)
		local iBtn = RY(UI.PAGE_BTN)
		RNDX.DrawMaterial(0, iArrowX + iBtn / 2 - RY(7), iBtn / 2 - RY(7), RY(14), RY(14), COLORS.Brand, mArrow)
	end

	vPagination.Paint = function(_, w)
		local iTotalPages, iShow, iStep, iStartX, iFirst = GetLayout(w)
		if iTotalPages == 1 then return end

		local iBtn = RY(UI.PAGE_BTN)
		DrawArrow(iStartX, MAT_ARROW_L)
		DrawArrow(iStartX + (iShow + 1) * iStep, MAT_ARROW_R)

		for iPage = iFirst, math.min(iFirst + iShow - 1, iTotalPages) do
			local iPageX = iStartX + (iPage - iFirst + 1) * iStep
			local bCurrent = iPage == tState.page
			if bCurrent then
				RNDX.Draw(RY(10), iPageX, 0, iBtn, iBtn, COLORS.Brand)
			end
			draw.SimpleText(iPage, Aeris:Font(20, "Bold"), iPageX + iBtn / 2, iBtn / 2,
				bCurrent and color_white or COLORS.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	vPagination.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT then return end

		local iTotalPages, iShow, iStep, iStartX, iFirst = GetLayout(self:GetWide())
		local iMouseX = self:CursorPos()
		local iSlotIndex = math.floor((iMouseX - iStartX) / iStep)
		if iSlotIndex < 0 or iSlotIndex > iShow + 1 then return end

		local iPage = tState.page
		if iSlotIndex == 0 then
			iPage = iPage - 1
		elseif iSlotIndex == iShow + 1 then
			iPage = iPage + 1
		else
			iPage = iFirst + iSlotIndex - 1
		end

		iPage = math.Clamp(iPage, 1, iTotalPages)
		if iPage == tState.page then return end

		tState.page = iPage
		Aeris:PlaySound("page_scroll", 0.4)
		tState.RefreshGrid()
	end

	return vPagination
end

function UI.AnimateCard(vCard, iX, iY, iOrder)
	local iSlideY = RY(12)
	vCard:SetAlpha(0)
	vCard:SetPos(iX, iY + iSlideY)
	vCard.flAnim = -(CARD_DELAY + CARD_STAGGER * iOrder)
	vCard.Think = function(self)
		if self.flAnim >= CARD_TIME then return end

		self.flAnim = self.flAnim + FrameTime()
		if self.flAnim <= 0 then return end

		local flEase = EaseOutCubic(math.min(1, self.flAnim / CARD_TIME))
		self:SetAlpha(255 * flEase)
		self:SetPos(iX, iY + iSlideY * (1 - flEase))
	end
end

function UI.FillGrid(vGrid, tState, tItems, iCols, iGap, sEmpty, fnCreateCard, bAnimate)
	vGrid:Clear()
	tState.page = math.Clamp(tState.page, 1, math.max(1, math.ceil(#tItems / tState.perPage)))

	local iStart = (tState.page - 1) * tState.perPage
	for iOrder = 0, tState.perPage - 1 do
		local xItem = tItems[iStart + iOrder + 1]
		if not xItem then break end

		local vCard = fnCreateCard(vGrid, xItem)
		local iX = (iOrder % iCols) * (vCard:GetWide() + iGap)
		local iY = math.floor(iOrder / iCols) * (vCard:GetTall() + iGap)
		vCard:SetPos(iX, iY)
		if bAnimate ~= false then UI.AnimateCard(vCard, iX, iY, iOrder) end
	end
	if #tItems > 0 then return end

	local vEmpty = UI.CreateText(vGrid, sEmpty)
	vEmpty:SetPos(0, RY(60))
	vEmpty:SetSize(vGrid:GetWide(), RY(40))
end

function UI.CreateScroll(vParent)
	local vScroll = vParent:Add("DScrollPanel")
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(6))
	vBar:SetHideButtons(true)
	vBar.Paint = function(_, w, h)
		Argon.RNDX.Draw(w / 2, 0, 0, w, h, COLORS.Surface)
	end
	vBar.btnGrip.Paint = function(_, w, h)
		Argon.RNDX.Draw(w / 2, 0, 0, w, h, COLORS.Brand)
	end
	Aeris.SetupSmoothScroll(vScroll, vBar)

	return vScroll
end

function UI.CreateStage(vParent, iX, iY, iW, iH, tModel, fnGetTint)
	local iInset = RY(6)

	local vStage = vParent:Add("DPanel")
	vStage:SetPos(iX, iY)
	vStage:SetSize(iW, iH)
	vStage.Paint = function(_, w, h)
		UI.DrawSky(RY(16), 0, 0, w, h, fnGetTint and fnGetTint())
	end

	tModel.key = "vModel"
	tModel.size = {iW - iInset * 2, iH - iInset * 2}
	tModel.pos = {iInset, iInset}
	Aeris.ModelView:SetupPanel(vStage, tModel)

	return vStage
end

function UI.CreateRow(vList, iIndex, fnPaint)
	local vRow = vList:Add("DPanel")
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(14), 0)
	vRow:SetTall(RY(UI.ROW_H))
	vRow.Paint = function(_, w, h)
		if iIndex > 1 then Argon.RNDX.Draw(0, 0, 0, w, math.max(RY(1), 1), COLORS.Line) end
		fnPaint(w, h)
	end
	vRow:SetAlpha(0)
	vRow:AlphaTo(255, CARD_TIME, CARD_DELAY + CARD_STAGGER * (iIndex - 1))

	return vRow
end

function UI.CreateTotal(vParent, sLabel, fnGetTotal, fnGetColor, fnGetAction)
	local iW, iH = RY(UI.MAIN_W), RY(48)

	local vTotal = vParent:Add("DPanel")
	vTotal:SetSize(iW, iH)
	vTotal.Paint = function(_, _, h)
		local iTotal = fnGetTotal()
		local sFont = Aeris:Font(21, "SemiBold")
		draw.SimpleText(sLabel, sFont, RY(8), h / 2, COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.DrawPrice(iTotal, RY(22) + Argon:GetTextWidth(sLabel, sFont), h / 2, Aeris:Font(28, "Bold"),
			fnGetColor and fnGetColor(iTotal) or COLORS.Text, RY(28))
	end

	local vButton = UI.CreateButton(vTotal, fnGetAction)
	vButton:SetSize(RY(170), iH)
	vButton:SetPos(iW - RY(170), 0)

	return vTotal
end

