-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/npc/client/dialog.lua
local FRAME_W = 1040
local FRAME_MARGIN = 44
local HEADROOM = 44
local PADDING = 28
local PANEL_MIN_H = 200
local PANEL_RADIUS = 22
local TEXT_TOP = 40
local TEXT_MIN_LINES = 2
local LINE_H = 40
local FOOTER_H = 34
local NAME_H = 42
local PORTRAIT_W, PORTRAIT_H = 176, 216
local DOT_SIZE, DOT_ACTIVE_W, DOT_GAP = 8, 26, 7
local CHOICE_MIN_W, CHOICE_MAX_W = 300, 640
local CHOICE_PAD_X, CHOICE_PAD_Y = 24, 15
local CHOICE_ICON = 18
local CHOICE_GAP = 10
local CHOICE_LINE_H = 28
local CHOICE_SHADOW = 14
local CHOICE_LIFT = 10
local SCREEN_TOP = 60
local SLIDE = 18
local OPEN_TIME = 0.3
local FADE_TIME = 0.18
local FADE_STEP = 0.05

local COLOR_DOT = Color(11, 34, 82, 255 * 0.16)

local MAT_ARROW = Material("aeris/hdv/arrow_r.png", "smooth noclamp")

local UI = Aeris.NPC.UI

local function CountLines(sText)
	return #string.Explode("\n", sText)
end

local function DrawProgress(iCurrent, iCount, iX, iCenterY)
	if iCount < 2 then return end

	local iSize = RY(DOT_SIZE)
	for iDot = 1, iCount do
		local bActive = iDot == iCurrent
		local iW = bActive and RY(DOT_ACTIVE_W) or iSize
		Argon.RNDX.Draw(iSize / 2, iX, iCenterY - iSize / 2, iW, iSize, bActive and Aeris.HUD.Colors.Brand or COLOR_DOT)
		iX = iX + iW + RY(DOT_GAP)
	end
end

local function DrawHint(sLabel, iRight, iCenterY)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local sKey = (input.LookupBinding("+use") or "e"):upper()
	local sFont, sKeyFont = Aeris:Font(21, "Medium"), Aeris:Font(20, "Bold")
	local iKeyH = RY(FOOTER_H)
	local iKeyW = math.max(iKeyH, Argon:GetTextWidth(sKey, sKeyFont) + RY(18))
	local iKeyX = iRight - iKeyW

	RNDX.Draw(RY(10), iKeyX, iCenterY - iKeyH / 2, iKeyW, iKeyH, tColors.Brand)
	draw.SimpleText(sKey, sKeyFont, iKeyX + iKeyW / 2, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(sLabel, sFont, iKeyX - RY(12), iCenterY, tColors.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function CreateChoice(vScroll, sLabel, iIndex, fnOnClick)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local sFont = Aeris:Font(26, "SemiBold")
	local flHover = 0

	local vChoice = vScroll:Add("Aeris:Button")
	vChoice:Dock(TOP)
	vChoice:DockMargin(RY(CHOICE_SHADOW), iIndex > 1 and RY(CHOICE_GAP) or 0, RY(CHOICE_SHADOW), 0)
	vChoice:SetTall(CountLines(sLabel) * RY(CHOICE_LINE_H) + RY(CHOICE_PAD_Y) * 2)
	vChoice:SetText("")
	vChoice.DoClick = fnOnClick
	vChoice.Paint = function(self, w, h)
		flHover = math.Approach(flHover, self:IsHovered() and 1 or 0, FrameTime() * 7)
		local flEase = math.ease.OutCubic(flHover)
		local cText = tColors.Text:Lerp(color_white, flEase)
		local iTextY = h / 2 - CountLines(sLabel) * RY(CHOICE_LINE_H) / 2
		local iIcon = RY(CHOICE_ICON)

		UI.DrawPanel(RY(16), 0, 0, w, h)
		RNDX.Draw(RY(16), 0, 0, w, h, ColorAlpha(tColors.Brand, 255 * flEase))
		draw.DrawText(sLabel, sFont, RY(CHOICE_PAD_X) + RY(6) * flEase, iTextY, cText)
		RNDX.DrawMaterial(0, w - RY(CHOICE_PAD_X) - iIcon + RY(5) * flEase, (h - iIcon) / 2, iIcon, iIcon,
			tColors.Brand:Lerp(color_white, flEase), MAT_ARROW)
	end

	return vChoice
end

function Aeris.NPC:StyleDialog(vFrame, eNPC)
	local vSelector = vFrame.vSelector
	local bPortrait = IsValid(eNPC)
	local iTextX = RY(PADDING) + (bPortrait and RY(PORTRAIT_W + PADDING) or 0)
	local sTextFont = Aeris:Font(31, "Medium")
	local sWrapped, sWrappedFrom

	vFrame:SetWide(math.min(RY(FRAME_W), ScrW() - RY(FRAME_MARGIN) * 2))
	local iTextW = vFrame:GetWide() - iTextX - RY(PADDING)
	if bPortrait then
		local vPortrait = UI.CreatePortrait(vFrame, eNPC, nil, UI.PORTRAIT_FACE, RY(PANEL_RADIUS))
		vPortrait:SetPos(RY(PADDING), 0)
		vPortrait:SetSize(RY(PORTRAIT_W), RY(PORTRAIT_H))
	end

	local function LayoutFrame()
		local iLines = TEXT_MIN_LINES
		for _, sText in ipairs(vFrame:GetTexts()) do
			iLines = math.max(iLines, CountLines(DarkRP.textWrap(sText, sTextFont, iTextW)))
		end

		local iPanelH = RY(TEXT_TOP) + iLines * RY(LINE_H) + RY(12) + RY(FOOTER_H) + RY(20)
		vFrame:SetTall(RY(HEADROOM) + math.max(iPanelH, RY(PANEL_MIN_H)))

		local iX = (ScrW() - vFrame:GetWide()) / 2
		vFrame.iRestY = ScrH() - vFrame:GetTall() - RY(FRAME_MARGIN)
		vFrame:SetPos(iX, vFrame.iRestY + RY(SLIDE))
		vFrame:MoveTo(iX, vFrame.iRestY, OPEN_TIME, 0, 0.3)
	end

	function vFrame:LayoutSelector()
		local iX = self:GetX() + self:GetWide() - vSelector:GetWide() + RY(CHOICE_SHADOW)
		local iY = self.iRestY + RY(HEADROOM - CHOICE_LIFT) - vSelector:GetTall()
		vSelector:SetPos(iX, iY)
		if self.bShowSelector ~= true then return end

		vSelector:SetPos(iX, iY + RY(SLIDE))
		vSelector:MoveTo(iX, iY, OPEN_TIME, 0, 0.3)
		for iChoice, vChoice in ipairs(vSelector.tChoices) do
			vChoice:SetAlpha(0)
			vChoice:AlphaTo(255, FADE_TIME, (iChoice - 1) * FADE_STEP)
		end
	end

	function vFrame:BuildChoices(tButtons, fnGetLabel)
		LayoutFrame()

		local sFont = Aeris:Font(26, "SemiBold")
		local iExtraW = RY(CHOICE_PAD_X) * 2 + RY(CHOICE_ICON) + RY(24)
		local iW, iH = RY(CHOICE_MIN_W), RY(CHOICE_SHADOW) * 2

		local vScroll = vSelector:Add("DScrollPanel")
		vScroll:Dock(FILL)
		vScroll:DockMargin(0, RY(CHOICE_SHADOW), 0, RY(CHOICE_SHADOW))
		vScroll:GetVBar():SetHideButtons(true)
		vScroll:GetVBar():SetWide(RY(8))
		vScroll:GetVBar().Paint = nil
		vScroll:GetVBar().btnGrip.Paint = function(_, w, h)
			Argon.RNDX.Draw(w / 2, 0, 0, w, h, Aeris.HUD.Colors.Brand)
		end

		vSelector.tChoices = {}
		for iIndex, tButton in ipairs(tButtons) do
			local sLabel = DarkRP.textWrap(fnGetLabel(tButton), sFont, RY(CHOICE_MAX_W) - iExtraW)
			local vChoice = CreateChoice(vScroll, sLabel, iIndex, function()
				if tButton.callback then tButton.callback(vFrame, eNPC) end
			end)
			vSelector.tChoices[iIndex] = vChoice
			iW = math.max(iW, Argon:GetTextWidth(sLabel, sFont) + iExtraW)
			iH = iH + vChoice:GetTall() + (iIndex > 1 and RY(CHOICE_GAP) or 0)
		end

		local iMaxH = self.iRestY + RY(HEADROOM - CHOICE_LIFT) - RY(SCREEN_TOP)
		vSelector:SetSize(iW + RY(CHOICE_SHADOW) * 2, math.min(iH, iMaxH))
		self:LayoutSelector()
	end

	vSelector.Paint = nil

	vFrame.Paint = function(self, w, h)
		local iTop = RY(HEADROOM)
		local iFooterY = h - RY(20) - RY(FOOTER_H) / 2

		if sWrappedFrom ~= self.sTypewriterFull then
			sWrappedFrom = self.sTypewriterFull
			sWrapped = DarkRP.textWrap(sWrappedFrom, sTextFont, iTextW)
		end

		local bComplete = self:IsTypewriterComplete()
		local sVisible = bComplete and sWrapped or utf8.sub(sWrapped, 1, math.max(self.iTypewriterChars, 1))

		UI.DrawPanel(RY(PANEL_RADIUS), 0, iTop, w, h - iTop)
		UI.DrawName(self:GetNPCName(), iTextX, iTop - RY(NAME_H) / 2, 27, RY(NAME_H))

		for iLine, sLine in ipairs(string.Explode("\n", sVisible)) do
			draw.SimpleText(sLine, sTextFont, iTextX, iTop + RY(TEXT_TOP) + (iLine - 1) * RY(LINE_H),
				Aeris.HUD.Colors.Text)
		end

		DrawProgress(self.iCurrText, #self:GetTexts(), iTextX, iFooterY)
		if self:CanSkipText() then DrawHint(bComplete and "Continuer" or "Passer", w - RY(PADDING), iFooterY) end
	end
end

