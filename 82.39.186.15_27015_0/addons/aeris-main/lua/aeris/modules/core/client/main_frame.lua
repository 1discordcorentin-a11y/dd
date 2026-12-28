-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/main_frame.lua
local COLOR_BG_TOP = Color(91, 187, 246)
local COLOR_BG_BOTTOM = Color(25, 128, 244)
local COLOR_WATERMARK = Color(255, 255, 255, 255 * 0.12)
local COLOR_PILL = Color(255, 255, 255, 255 * 0.92)
local COLOR_ACCENT = Color(36, 103, 249)
local COLOR_ACCENT_HOVER = Color(36, 103, 249, 255 * 0.1)
local COLOR_TAB_TEXT = Color(14, 40, 80)
local COLOR_NAVY = Color(11, 34, 82)
local COLOR_SHADOW = Color(11, 34, 82, 255 * 0.18)
local COLOR_SHADOW_DARK = Color(0, 0, 0, 255 * 0.25)
local COLOR_CLOSE_HOVER = Color(229, 72, 77)
local COLOR_ALERT = Color(229, 72, 77)

local MAT_GRADIENT = Material("vgui/gradient-d")

local ANIM_SPEED = 12
local OPEN_DURATION = 0.25
local MONEY_COUNT_SPEED = 6
local ALERT_PULSE_SPEED = 4
local ALERT_PULSE_SIZE = 0.08

local function DrawVerticalGradient(RNDX, iRadius, x, y, w, h, cTop, cBottom, iFlags)
	RNDX.Draw(iRadius, x, y, w, h, cTop, iFlags)
	RNDX.DrawMaterial(iRadius, x, y, w, h, cBottom, MAT_GRADIENT, iFlags)
end

function Aeris:DrawAlertBadge(iCenterX, iCenterY)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local iSize = RY(30) * (1 + math.sin(RealTime() * ALERT_PULSE_SPEED) * ALERT_PULSE_SIZE)
	local old = DisableClipping(true)
	RNDX.DrawCircle(iCenterX, iCenterY, iSize + RY(6), color_white)
	RNDX.DrawCircle(iCenterX, iCenterY, iSize, COLOR_ALERT)
	draw.SimpleText("!", self:Font(22, "Bold"), iCenterX, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	DisableClipping(old)
end

local function GetSortedTabs()
	local tSorted = {}
	for sTabID, tTab in pairs(Aeris.tMainFrameTabs or {}) do
		tSorted[#tSorted + 1] = {id = sTabID, tab = tTab}
	end

	table.sort(tSorted, function(a, b)
		local iOrderA = a.tab.order or math.huge
		local iOrderB = b.tab.order or math.huge
		if iOrderA ~= iOrderB then return iOrderA < iOrderB end

		return a.id < b.id
	end)

	return tSorted
end

local function CreateBackground(vFrame, RNDX)
	local vBackground = vFrame:Add("DPanel")
	vBackground:SetSize(vFrame:GetSize())
	vBackground:SetMouseInputEnabled(false)
	vBackground.Paint = function(_, w, h)
		DrawVerticalGradient(RNDX, 0, 0, 0, w, h, COLOR_BG_TOP, COLOR_BG_BOTTOM)

		local flBreath = 1 + math.sin(RealTime() * 0.6) * 0.015
		RNDX.DrawCircleOutlined(RY(190), RY(1010), RY(900) * flBreath, COLOR_WATERMARK, RY(34))
	end
end

local function CreateTabsBar(vFrame, vContent, RNDX, sSelectedTab)
	local tSorted = GetSortedTabs()
	local sFont = Aeris:Font(23, "Bold")
	local iPadding = RY(7)
	local iGap = RY(6)
	local iTabH = RY(56)
	local iTabPadX = RY(26)
	local iIconSize = RY(20)
	local iIconGap = RY(10)

	local vBar = vFrame:Add("DPanel")
	vBar:SetTall(iTabH + iPadding * 2)
	vBar:SetPos(RY(527), RY(78) - vBar:GetTall() / 2)
	vBar.ActiveX, vBar.ActiveW = 0, 0
	vBar.Buttons = {}

	local function SelectTab(sTabID, tTab)
		if sSelectedTab == sTabID then return end
		sSelectedTab = sTabID

		vContent:Clear()
		vContent:SetAlpha(0)
		vContent:AlphaTo(255, OPEN_DURATION)
		tTab.func(vContent)

		hook.Run("Aeris:MainFrameTabChanged", sTabID)
	end

	local iX = iPadding
	for _, tData in ipairs(tSorted) do
		local sTabID, tTab = tData.id, tData.tab
		local mIcon = tTab.icon and Argon:Material(tTab.icon)
		local iTextW = Argon:GetTextWidth(tTab.name, sFont)
		local iW = iTabPadX * 2 + iTextW

		local vButton = vBar:Add("Aeris:Button")
		vButton:SetPos(iX, iPadding)
		vButton:SetSize(iW, iTabH)
		vButton:SetText("")
		vButton.TabID = sTabID
		vButton.Selected = sSelectedTab == sTabID and 1 or 0
		vButton.Hover = 0
		vButton.BaseW = iW
		vButton.IconW = mIcon and iIconSize + iIconGap or 0

		vButton.Paint = function(self, w, h)
			local flDelta = FrameTime() * ANIM_SPEED
			self.Selected = Lerp(flDelta, self.Selected, sSelectedTab == sTabID and 1 or 0)
			self.Hover = Lerp(flDelta, self.Hover, self:IsHovered() and 1 or 0)

			if self.Hover > 0.01 then
				local cHover = ColorAlpha(COLOR_ACCENT_HOVER, COLOR_ACCENT_HOVER.a * self.Hover * (1 - self.Selected))
				RNDX.Draw(h / 2, 0, 0, w, h, cHover)
			end

			local cText = COLOR_TAB_TEXT:Lerp(color_white, self.Selected)
			local iContentX = iTabPadX
			if mIcon and self.Selected > 0.01 then
				local iIcon = iIconSize * self.Selected
				local cIcon = ColorAlpha(cText, 255 * self.Selected)
				RNDX.DrawMaterial(0, iContentX + (iIconSize - iIcon) / 2, h / 2 - iIcon / 2, iIcon, iIcon, cIcon, mIcon)
			end
			iContentX = iContentX + self.IconW * self.Selected

			draw.SimpleText(tTab.name, sFont, iContentX, h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if tTab.hasAlert and tTab.hasAlert() then Aeris:DrawAlertBadge(w - RY(10), RY(4)) end
		end

		vButton.ClickSound = "common_tab"
		vButton.DoClick = function()
			SelectTab(sTabID, tTab)
		end

		if sSelectedTab == sTabID then
			vBar.ActiveX, vBar.ActiveW = iX, iW + vButton.IconW
			tTab.func(vContent)
		end

		vBar.Buttons[#vBar.Buttons + 1] = vButton
		iX = iX + iW + iGap
	end

	vBar.Think = function(self)
		local iCurrentX = iPadding
		for _, vButton in ipairs(self.Buttons) do
			local iButtonW = math.Round(vButton.BaseW + vButton.IconW * vButton.Selected)
			vButton:SetPos(iCurrentX, iPadding)
			vButton:SetWide(iButtonW)
			iCurrentX = iCurrentX + iButtonW + iGap
		end

		self:SetWide(iCurrentX - iGap + iPadding)
	end
	vBar:Think()

	vBar.Paint = function(self, w, h)
		local old = DisableClipping(true)
		RNDX.DrawShadows(h / 2, 0, RY(24), w, h, COLOR_SHADOW, RY(24), RY(48))
		DisableClipping(old)

		RNDX.Draw(h / 2, 0, 0, w, h, COLOR_PILL)

		for _, vButton in ipairs(self.Buttons) do
			if vButton.TabID ~= sSelectedTab then continue end

			local flDelta = FrameTime() * ANIM_SPEED
			self.ActiveX = Lerp(flDelta, self.ActiveX, vButton:GetX())
			self.ActiveW = Lerp(flDelta, self.ActiveW, vButton:GetWide())
		end

		RNDX.DrawShadows(iTabH / 2, self.ActiveX, iPadding + RY(4), self.ActiveW, iTabH, COLOR_SHADOW_DARK, RY(4), RY(8))
		RNDX.Draw(iTabH / 2, self.ActiveX, iPadding, self.ActiveW, iTabH, COLOR_ACCENT)
	end

	return vBar
end

local function CreateCloseButton(vFrame, RNDX)
	local mClose = Argon:Material("aeris/inventory_v2/close.png")
	local iSize = RY(62)
	local iIconSize = RY(22)

	local vClose = vFrame:Add("Aeris:Button")
	vClose:SetSize(iSize, iSize)
	vClose:SetPos(vFrame:GetWide() - RY(48) - iSize, RY(78) - iSize / 2)
	vClose:SetText("")
	vClose.Hover = 0

	vClose.Paint = function(self, w, h)
		self.Hover = Lerp(FrameTime() * ANIM_SPEED, self.Hover, self:IsHovered() and 1 or 0)

		local old = DisableClipping(true)
		RNDX.DrawShadows(RY(13), 0, RY(4), w, h, COLOR_SHADOW_DARK, RY(6), RY(12))
		DisableClipping(old)

		RNDX.Draw(RY(13), 0, 0, w, h, color_white)

		local flRotation = self.Hover * 90
		local cIcon = COLOR_NAVY:Lerp(COLOR_CLOSE_HOVER, self.Hover)
		surface.SetDrawColor(cIcon)
		surface.SetMaterial(mClose)
		surface.DrawTexturedRectRotated(w / 2, h / 2, iIconSize, iIconSize, flRotation)
	end

	vClose.ClickSound = false

	vClose.DoClick = function()
		vFrame:Remove()
	end

	return vClose
end

local function CreateMoney(vFrame, vClose, RNDX)
	local mCoin = Argon:Material("aeris/coin.png")
	local sFont = Aeris:Font(29, "Bold")
	local iCoinSize = RY(42)
	local iH = RY(62)

	local vMoney = vFrame:Add("DPanel")
	vMoney:SetTall(iH)
	vMoney.Displayed = 0

	vMoney.Think = function(self)
		local iMoney = LocalPlayer():getDarkRPVar("money") or 0
		self.Displayed = Lerp(FrameTime() * MONEY_COUNT_SPEED, self.Displayed, iMoney)
		if math.abs(self.Displayed - iMoney) < 1 then
			self.Displayed = iMoney
		end

		local sMoney = Aeris:FormatMoney(math.Round(self.Displayed))
		if sMoney == self.Text then return end

		self.Text = sMoney
		local iW = RY(10) + iCoinSize + RY(10) + Argon:GetTextWidth(Aeris:FormatMoney(iMoney), sFont) + RY(22)
		self:SetWide(iW)
		self:SetPos(vClose:GetX() - RY(24) - iW, RY(78) - iH / 2)
	end

	vMoney.Paint = function(self, w, h)
		local old = DisableClipping(true)
		RNDX.DrawShadows(h / 2, 0, RY(4), w, h, COLOR_SHADOW_DARK, RY(4), RY(8))
		DisableClipping(old)

		RNDX.Draw(h / 2, 0, 0, w, h, color_white)
		RNDX.DrawMaterial(0, RY(10), h / 2 - iCoinSize / 2, iCoinSize, iCoinSize, color_white, mCoin)
		draw.SimpleText(self.Text or "", sFont, RY(10) + iCoinSize + RY(10), h / 2, COLOR_NAVY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	vMoney:Think()

	return vMoney
end

function Aeris:CreateFullFrame()
	local RNDX = Argon.RNDX
	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:SetPos(0, 0)
	vFrame:MakePopup()
	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, OPEN_DURATION)

	CreateBackground(vFrame, RNDX)

	local vContent = vFrame:Add("DPanel")
	vContent:SetSize(vFrame:GetSize())
	vContent:SetPaintBackground(false)

	return vFrame, vContent, CreateCloseButton(vFrame, RNDX)
end

function Aeris:OpenMainFrame(sTab)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local sSelectedTab = sTab or "unlock"
	if Aeris.Epreuve.AreMenusBlocked() then return end

	if IsValid(self.vMainFrame) then
		self.vMainFrame:Remove()
	end

	local vFrame, vContent, vClose = self:CreateFullFrame()
	self.vMainFrame = vFrame

	local vBar = CreateTabsBar(vFrame, vContent, RNDX, sSelectedTab)
	vFrame.vTabsBar = vBar
	vFrame.vMoney = CreateMoney(vFrame, vClose, RNDX)

	local iBarY = vBar:GetY()
	vBar:SetY(iBarY - RY(40))
	vBar:MoveTo(vBar:GetX(), iBarY, 0.4, 0, 0.3)
end

concommand.Add("aeris_mainframe", function()
	Aeris:OpenMainFrame()
end)

hook.Add("PlayerButtonDown", "Aeris:MainFrameOpenF4", function(pPlayer, iButton)
	if iButton ~= KEY_F4 or not IsFirstTimePredicted() then return end
	if IsValid(Aeris.vMainFrame) then
		Aeris.vMainFrame:Remove()
		return
	end

	Aeris:OpenMainFrame("unlock")
end)

