-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/ui.lua
Aeris.Academy.UI = {}

local UI = Aeris.Academy.UI

UI.Colors = {
	navy = Color(11, 34, 82),
	text = Color(24, 40, 59),
	muted = Color(92, 113, 140),
	accent = Color(36, 103, 249),
	accentHover = Color(66, 128, 255),
	soft = Color(228, 238, 253),
	softHover = Color(212, 228, 252),
	window = Color(231, 242, 253),
	border = Color(92, 177, 253),
	card = Color(255, 255, 255),
	line = Color(11, 34, 82, 26),
	shadow = Color(11, 34, 82, 70),
	danger = Color(229, 72, 77),
	dangerHover = Color(240, 98, 102),
	success = Color(34, 170, 96),
	successHover = Color(52, 190, 114),
	bar = Color(255, 255, 255, 240),
	tooltip = Color(11, 34, 82, 235),
	overlay = Color(11, 34, 82, 130),
}

local cColors = UI.Colors
local HOVER_SPEED = 14
local OPEN_TIME = 0.2

local icons = {}

function UI.GetIcon(sName)
	icons[sName] = icons[sName] or Material("aeris/academie/ui/" .. sName .. ".png", "smooth mips")

	return icons[sName]
end

function UI.DrawIcon(sName, fX, fY, fSize, cColor)
	surface.SetMaterial(UI.GetIcon(sName))
	surface.SetDrawColor(cColor)
	surface.DrawTexturedRect(fX - fSize / 2, fY - fSize / 2, fSize, fSize)
end

function UI.DrawText(sText, iSize, sWeight, fX, fY, cColor, iAlignX, iAlignY)
	return draw.SimpleText(
		sText, Aeris:Font(iSize, sWeight), fX, fY, cColor,
		iAlignX or TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_CENTER
	)
end

function UI.Fit(sText, iSize, sWeight, fMaxWidth)
	surface.SetFont(Aeris:Font(iSize, sWeight))
	if surface.GetTextSize(sText) <= fMaxWidth then return sText end

	local iLength = utf8.len(sText) or #sText
	while iLength > 1 and surface.GetTextSize(utf8.sub(sText, 1, iLength) .. "...") > fMaxWidth do
		iLength = iLength - 1
	end

	return utf8.sub(sText, 1, iLength) .. "..."
end

function UI.Wrap(sText, iSize, sWeight, fMaxWidth)
	surface.SetFont(Aeris:Font(iSize, sWeight))

	local tLines, sLine = {}, ""
	for sWord in string.gmatch(sText, "%S+") do
		local sTry = sLine == "" and sWord or sLine .. " " .. sWord
		if sLine ~= "" and surface.GetTextSize(sTry) > fMaxWidth then
			tLines[#tLines + 1] = sLine
			sLine = sWord
		else
			sLine = sTry
		end
	end
	tLines[#tLines + 1] = sLine

	return tLines
end

function UI.Button(vParent, tOptions)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton.hover = 0
	vButton.Paint = function(self, w, h)
		local bEnabled = not tOptions.enabled or tOptions.enabled()
		self:SetCursor(bEnabled and "hand" or "no")
		self.hover = Lerp(math.min(FrameTime() * HOVER_SPEED, 1), self.hover, bEnabled and self:IsHovered() and 1 or 0)

		local cBack = tOptions.color or cColors.accent
		local cHover = tOptions.hover or cColors.accentHover
		if bEnabled then
			cBack = cBack:Lerp(cHover, self.hover)
		else
			cBack = cColors.soft
		end
		Argon.RNDX.Draw(RY(tOptions.radius or 10), 0, 0, w, h, cBack)

		local cText = bEnabled and (tOptions.textColor or color_white) or cColors.muted
		local sText = isfunction(tOptions.text) and tOptions.text() or tOptions.text
		local iFont = tOptions.font or 19
		surface.SetFont(Aeris:Font(iFont, "Bold"))
		local fWidth = sText and surface.GetTextSize(sText) or 0
		local fIcon = tOptions.icon and RY(tOptions.iconSize or 20) or 0
		local fGap = fIcon > 0 and fWidth > 0 and RY(8) or 0
		local fX = (w - fWidth - fIcon - fGap) / 2
		if tOptions.icon then UI.DrawIcon(tOptions.icon, fX + fIcon / 2, h / 2, fIcon, cText) end
		if sText then UI.DrawText(sText, iFont, "Bold", fX + fIcon + fGap, h / 2, cText) end
	end
	vButton.DoClick = function()
		if tOptions.enabled and not tOptions.enabled() then return end

		tOptions.click(vButton)
	end

	return vButton
end

function UI.Entry(vParent, sPlaceholder, iMaxLength)
	local vBack = vParent:Add("DPanel")
	vBack.Paint = function(self, w, h)
		local bFocus = self.entry:HasFocus()
		Argon.RNDX.Draw(RY(10), 0, 0, w, h, cColors.card)
		Argon.RNDX.DrawOutlined(RY(10), 0, 0, w, h, bFocus and cColors.accent or cColors.line, RY(2))
	end

	local vEntry = vBack:Add("DTextEntry")
	vBack.entry = vEntry
	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(12), RY(4), RY(12), RY(4))
	vEntry:SetFont(Aeris:Font(19, "Medium"))
	vEntry:SetDrawLanguageID(false)
	vEntry.AllowInput = function(self)
		return iMaxLength and (utf8.len(self:GetText()) or 0) >= iMaxLength
	end
	vEntry.Paint = function(self)
		if self:GetText() == "" and not self:HasFocus() then
			UI.DrawText(sPlaceholder, 19, "Medium", 0, self:GetTall() / 2, cColors.muted)
		end
		self:DrawTextEntryText(cColors.text, cColors.accent, cColors.text)
	end

	return vBack, vEntry
end

function UI.Scroll(vParent)
	local vScroll = vParent:Add("DScrollPanel")
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(8))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, w, h)
		Argon.RNDX.Draw(w / 2, 0, 0, w, h, cColors.border)
	end

	return vScroll
end

function UI.Window(iWidth, iHeight, sTitle, sIcon)
	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(RY(iWidth), RY(iHeight))
	vFrame:Center()
	vFrame:MakePopup()
	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, OPEN_TIME)
	vFrame.Paint = function(self, w, h)
		local bClipping = DisableClipping(true)
		Argon.RNDX.Draw(0, -self:GetX(), -self:GetY(), ScrW(), ScrH(), cColors.overlay)
		Argon.RNDX.DrawShadows(RY(24), 0, RY(6), w, h, cColors.shadow, RY(20), RY(40))
		DisableClipping(bClipping)
		Argon.RNDX.Draw(RY(24), 0, 0, w, h, cColors.border)
		Argon.RNDX.Draw(RY(19), RY(5), RY(5), w - RY(10), h - RY(10), cColors.window)
		Argon.RNDX.Draw(RY(12), RY(28), RY(24), RY(48), RY(48), cColors.accent)
		UI.DrawIcon(sIcon, RY(52), RY(48), RY(30), color_white)
		UI.DrawText(sTitle, 32, "Bold", RY(92), RY(48), cColors.navy)
	end

	local vClose = UI.Button(vFrame, {
		icon = "quitter", color = cColors.card, hover = cColors.danger, textColor = cColors.navy,
		click = function() vFrame:Remove() end,
	})
	vClose:SetSize(RY(44), RY(44))
	vClose:SetPos(vFrame:GetWide() - RY(72), RY(26))

	return vFrame
end

function UI.Tooltip(vButton, sText)
	vButton.PaintOver = function(self, w)
		if self.hover < 0.05 then return end

		surface.SetFont(Aeris:Font(18, "SemiBold"))
		local fWidth = surface.GetTextSize(sText) + RY(24)
		local fY = -RY(44) + RY(6) * (1 - self.hover)
		local bClipping = DisableClipping(true)
		surface.SetAlphaMultiplier(self.hover)
		Argon.RNDX.Draw(RY(8), (w - fWidth) / 2, fY, fWidth, RY(32), cColors.tooltip)
		UI.DrawText(sText, 18, "SemiBold", w / 2, fY + RY(16), color_white, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
		DisableClipping(bClipping)
	end
end

