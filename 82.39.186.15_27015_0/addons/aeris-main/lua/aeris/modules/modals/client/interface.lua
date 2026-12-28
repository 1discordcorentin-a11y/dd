-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/modals/client/interface.lua
local CFG = Aeris.Modals.Config
local tAnim = CFG.Anim

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

local function EaseOutQuart(fl)
	return 1 - (1 - fl) ^ 4
end

local function GetAnimProgress(flElapsed, flDuration, flDelay)
	if flElapsed <= flDelay then return 0 end
	return math.Clamp(EaseOutCubic((flElapsed - flDelay) / flDuration), 0, 1)
end

local function AnimColor(cColor, flAnim)
	return ColorAlpha(cColor, cColor.a * flAnim)
end

local function AnimatePanelIn(vPanel, flDuration, flDelay)
	if not IsValid(vPanel) then return end

	vPanel:SetAlpha(0)
	vPanel:AlphaTo(255, flDuration, flDelay or 0)
end

function Aeris.Modals:CreateModal(tData)

	local RNDX = Argon.RNDX

	if IsValid(self.vMainMenu) then
		self.vMainMenu:Remove()
	end

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(RY(635), RY(229))
	vFrame:MakePopup()
	self.vMainMenu = vFrame
	vFrame.Paint = function(self, w, h)
		local x, y = -self:GetX(), -self:GetY()
		local old = DisableClipping(true)
		RNDX.Draw(0, x, y, ScrW(), ScrH(), AnimColor(Aeris:Color(0, 0, 0, 255 * 0.5), self.flBackground or 0))
		DisableClipping(old)

		local flTime = self.flOpenTime or 0
		local flContent = GetAnimProgress(flTime, tAnim.content, tAnim.contentDelay)
		local iSlide = RY(tAnim.contentSlide) * (1 - EaseOutQuart(flContent))

        RNDX.DrawShadows(0, 0, 0, w, h, Aeris:Color(255, 255, 255, 255*0.5), RY(20), RY(20) * 2)
		RNDX.Draw(RY(20), 0, 0, w, h, Aeris:Color(234, 240, 248))
		RNDX.DrawMaterial(RY(20), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.02), Argon:Material("aeris/modals/pattern.png"))

		RNDX.DrawMaterial(0, 0, 0, RY(182), RY(39), color_white, Argon:Material("aeris/modals/corner1.png"))
		RNDX.DrawMaterial(0, w - RY(182), h - RY(39), RY(182), RY(39), color_white, Argon:Material("aeris/modals/corner2.png"))

		RNDX.DrawOutlined(RY(20), 0, 0, w, h, color_white, RY(4))

		draw.SimpleText(tData.title:upper(), Aeris:Font(34, "Bold"), w / 2, RY(56) + iSlide, AnimColor(Aeris:Color(15, 42, 78), flContent), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(tData.content, Aeris:Font(20, "Bold"), w / 2, RY(94) + iSlide, AnimColor(Aeris:Color(15, 42, 78), flContent), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local vCloseButton = vFrame:Add("Aeris:Button")
	vCloseButton:SetSize(RY(39), RY(39))
	vCloseButton:SetPos(vFrame:GetWide() - vCloseButton:GetWide() - RY(25), RY(25))
	vCloseButton:SetText("")
	vCloseButton.Paint = function(self, w, h)
		RNDX.DrawShadows(RY(6), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.3), RY(10), RY(10) * 2)
		RNDX.Draw(RY(6), 0, 0, w, h, Aeris:Color(244, 247, 249))
		RNDX.DrawMaterial(RY(6), 0, 0, w, h, Aeris:Color(235, 235, 235), Argon:Material("vgui/gradient-d"))
		RNDX.DrawMaterial(0, w / 2 - RY(16) / 2, h / 2 - RY(16) / 2, RY(16), RY(16), color_black, Argon:Material("aeris/close_icon.png"))
	end
	vCloseButton.ClickSound = false 
	vCloseButton.DoClick = function()
		vFrame:Close()
	end

	if tData.custom_draw then
		local iExtraHeight = tData.custom_draw(vFrame)
		vFrame:SetTall(vFrame:GetTall() + iExtraHeight)
	end

	local vButtonsContainer = vFrame:Add("DPanel")
	vButtonsContainer:Dock(BOTTOM)
	vButtonsContainer:SetTall(RY(42))
	vButtonsContainer:DockMargin(RY(72), 0, RY(72), RY(24))
	vButtonsContainer:SetPaintBackground(false)

	local vEntry
	local vEntryBackground
	if tData.type == "textentry" then
		vEntryBackground = vFrame:Add("DPanel")
		vEntryBackground:Dock(BOTTOM)
		vEntryBackground:SetTall(RY(42))
		vEntryBackground:DockMargin(RY(72), 0, RY(72), RY(20))
		vEntryBackground:SetTall(RY(40))
		vEntryBackground.Paint = function(self, w, h)
			RNDX.DrawShadows(RY(15), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.3), RY(10), RY(10) * 2)
			RNDX.Draw(RY(15), 0, 0, w, h, Aeris:Color(237, 240, 245))
			RNDX.DrawOutlined(RY(15), 0, 0, w, h, color_white, RY(2))
		end

		vFrame:SetTall(vFrame:GetTall() + RY(42))

		vEntry = vEntryBackground:Add("DTextEntry")
		vEntry:Dock(FILL)
		vEntry:DockMargin(RY(17), RY(12), RY(17), RY(12))
		vEntry:SetFont(Aeris:Font(20, "Medium"))
		vEntry:SetTextColor(Aeris:Color(15, 42, 78))
		vEntry:SetPlaceholderText(tData.placeholder)
		vEntry:SetText(tData.value or "")
		vEntry:SetPlaceholderColor(Aeris:Color(15, 42, 78, 255 * 0.5))
		vEntry:SetDrawLanguageID(false)
		vEntry:SetCursorColor(Aeris:Color(15, 42, 78))
		vEntry:SetHighlightColor(Aeris.Modals.Constants["colors"]["confirm_background"])
		vEntry.Paint = function(self, w, h)
			if (self.GetPlaceholderText && self.GetPlaceholderColor && self:GetPlaceholderText() && self:GetPlaceholderText():Trim() != "" && self:GetPlaceholderColor() && (!self:GetText() || self:GetText() == "")) then

				local oldText = self:GetText()

				local str = self:GetPlaceholderText()
				if (str:StartsWith("#")) then str = str:sub(2) end
				str = language.GetPhrase(str)

				self:SetText(str)
				self:DrawTextEntryText(self:GetPlaceholderColor(), self:GetHighlightColor(), self:GetCursorColor())
				self:SetText(oldText)
				return
			end
			self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())
		end
	end


	if tData.type == "two-choices" then

		local vSecondChoice = vButtonsContainer:Add("Aeris:Button")
		vSecondChoice:Dock(LEFT)
		vSecondChoice:SetText("")
		vSecondChoice:SetTall(RY(42))
		vSecondChoice.Paint = function(self, w, h)
			RNDX.DrawShadows(RY(15), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.3), RY(10), RY(10) * 2)
			RNDX.Draw(RY(15), 0, 0, w, h, Aeris:Color(237, 240, 245))
			draw.SimpleText((tData.second_choice_text or "Annuler"):upper(), Aeris:Font(20, "Bold"), w / 2, h / 2, Aeris:Color(15, 42, 78), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			RNDX.DrawOutlined(RY(15), 0, 0, w, h, color_white, RY(2))
		end
		vSecondChoice.ClickSound = "common_cancel"
		vSecondChoice.DoClick = function()
			vFrame.NoSound = true
			vFrame:Close()
			if tData.second_choice_callback then
				tData.second_choice_callback(self)
			end
		end

		vSecondChoice.Think = function()
			if tData.type == "two-choices" then
				vSecondChoice:SetWide(vButtonsContainer:GetWide() / 2 - RY(25) / 2)
			end
		end

	end

	local vConfirm = vButtonsContainer:Add("Aeris:Button")
	vConfirm:Dock(tData.type == "two-choices" and RIGHT or FILL)
	vConfirm:SetText("")
	vConfirm.Paint = function(self, w, h)
		RNDX.DrawShadows(RY(15), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.3), RY(10), RY(10) * 2)
		RNDX.Draw(RY(15), 0, 0, w, h, Aeris:Color(24, 87, 213))
		draw.SimpleText((tData.confirm or "Confirmer"):upper(), Aeris:Font(20, "Medium"), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vConfirm.DoClick = function()
		vFrame:Close()
		local tCallbackData = {}
		if tData.type == "textentry" and IsValid(vEntry) then
			tCallbackData.entry_value = vEntry:GetText()
		end
		if tData.callback then
			tData.callback(self, tCallbackData)
		end
	end

	vConfirm.Think = function()
		if tData.type == "two-choices" then
			vConfirm:SetWide(vButtonsContainer:GetWide() / 2 - RY(25) / 2)
		end
	end

	local iFrameW, iFrameH = vFrame:GetWide(), vFrame:GetTall()

	vFrame.bClosing = false
	vFrame.flOpenTime = 0
	vFrame.flBackground = 0
	vFrame.iOpenAnim = 0

	vFrame.Close = function(self, bInstant)
		if self.bClosing then return end

		if bInstant then
			self:Remove()
			return
		end

		self.bClosing = true
		self:AlphaTo(0, tAnim.close, 0, function()
			if IsValid(self) then
				self:Remove()
			end
		end)
	end

	vFrame.Think = function(self)
		if input.IsKeyDown(KEY_ESCAPE) and self.CloseCooldown < CurTime() and not self.bClosing then
			self:Close()
			gui.HideGameUI()
			return
		end

		if self.bClosing then return end

		self.flOpenTime = self.flOpenTime + FrameTime()
		self.flBackground = Lerp(FrameTime() * 6, self.flBackground, GetAnimProgress(self.flOpenTime, tAnim.background, 0))

		if self.iOpenAnim < 1 then
			self.iOpenAnim = math.min(1, self.iOpenAnim + FrameTime() * 8)
			local flScale = Lerp(EaseOutCubic(self.iOpenAnim), tAnim.scaleFrom, 1)
			self:SetSize(iFrameW * flScale, iFrameH * flScale)
		end

		self:Center()
	end

	vCloseButton.iBaseX = vCloseButton:GetX()
	vCloseButton.iBaseY = vCloseButton:GetY()
	vCloseButton.flOpen = 0
	vCloseButton.Think = function(self)
		if not IsValid(vFrame) or vFrame.bClosing then return end

		local flTarget = GetAnimProgress(vFrame.flOpenTime or 0, tAnim.closeBtn, tAnim.closeBtnDelay)
		self.flOpen = Lerp(FrameTime() * 12, self.flOpen, flTarget)

		self:SetPos(self.iBaseX, self.iBaseY - RY(tAnim.closeBtnSlide) * (1 - EaseOutQuart(self.flOpen)))
		self:SetAlpha(255 * self.flOpen)
	end
	vCloseButton:SetAlpha(0)

	AnimatePanelIn(vButtonsContainer, tAnim.element, tAnim.buttonsDelay)

	if IsValid(vEntryBackground) then
		AnimatePanelIn(vEntryBackground, tAnim.element, tAnim.entryDelay)
	end

	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, tAnim.open, 0)

	return vFrame

end



