-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_components.lua
local UI = Aeris.Police.UI or {}
Aeris.Police.UI = UI
UI.Handlers = UI.Handlers or {}
UI.Views = UI.Views or {}

local HOVER_SPEED = 10
local ELLIPSIS = "…"
local MAX_CACHED_TEXTS = 2000
local FONT_BONUS = 3

local TOAST_TIME = 4
local TOAST_FADE = 0.2
local TOAST_MENU_X = 0.72

local MAT_GRADIENT_UP = Material("vgui/gradient-u")
local MAT_CLOSE = Material("aeris/close_icon.png", "smooth")

UI.Colors = {
	white = Color(255, 255, 255),
	surface = Color(231, 242, 253),
	soft = Color(244, 249, 255),
	ink = Color(11, 34, 82),
	text = Color(24, 40, 59),
	muted = Color(112, 134, 162),
	brand = Color(28, 123, 236),
	brandStrong = Color(36, 103, 249),
	brandLight = Color(92, 177, 253),
	navy = Color(43, 61, 103),
	navyDark = Color(29, 42, 76),
	navyLight = Color(62, 84, 136),
	navyText = Color(168, 188, 226),
	gold = Color(236, 184, 68),
	goldDark = Color(176, 122, 14),
	goldSoft = Color(253, 243, 217),
	red = Color(229, 72, 77),
	redSoft = Color(253, 231, 231),
	green = Color(38, 166, 106),
	greenSoft = Color(222, 246, 234),
	border = Color(211, 222, 235),
	shadow = Color(0, 0, 0, 50),
	skyTop = Color(91, 187, 246),
	skyBottom = Color(25, 128, 244),
}

local COLORS = UI.Colors
local tFitted = {}
local iFitted = 0

UI.Icons = {}
for _, sIcon in ipairs({
	"alert", "badge", "citizen", "complaint", "dashboard", "emblem", "fine", "jail", "log", "report", "team", "wanted",
}) do
	UI.Icons[sIcon] = Material("aeris/police/" .. sIcon .. ".png", "smooth mips")
end

function UI.Font(iSize, sWeight)
	return Aeris:Font(iSize + FONT_BONUS, sWeight or "Medium")
end

function UI.TextWidth(sText, sFont)
	surface.SetFont(sFont)

	return (surface.GetTextSize(sText))
end

local function shorten(sText, sFont, iMaxW)
	if UI.TextWidth(sText, sFont) <= iMaxW then return sText end

	local iLow, iHigh = 0, utf8.len(sText) or #sText
	while iLow < iHigh do
		local iMiddle = math.ceil((iLow + iHigh) / 2)
		if UI.TextWidth(utf8.sub(sText, 1, iMiddle) .. ELLIPSIS, sFont) <= iMaxW then
			iLow = iMiddle
		else
			iHigh = iMiddle - 1
		end
	end

	return utf8.sub(sText, 1, iLow) .. ELLIPSIS
end

function UI.Fit(sText, sFont, iMaxW)
	sText = tostring(sText or "")
	local sKey = sFont .. math.floor(iMaxW) .. sText
	if tFitted[sKey] then return tFitted[sKey] end

	if iFitted >= MAX_CACHED_TEXTS then
		tFitted = {}
		iFitted = 0
	end

	iFitted = iFitted + 1
	tFitted[sKey] = shorten(string.gsub(sText, "\n", " "), sFont, iMaxW)

	return tFitted[sKey]
end

function UI.Wrap(sText, sFont, iMaxW)
	local tLines = {}
	for _, sParagraph in ipairs(string.Explode("\n", sText)) do
		local sLine = ""
		for _, sWord in ipairs(string.Explode(" ", sParagraph)) do
			local sNext = sLine == "" and sWord or sLine .. " " .. sWord
			if sLine ~= "" and UI.TextWidth(sNext, sFont) > iMaxW then
				tLines[#tLines + 1] = sLine
				sLine = shorten(sWord, sFont, iMaxW)
			else
				sLine = shorten(sNext, sFont, iMaxW)
			end
		end
		tLines[#tLines + 1] = sLine
	end

	return tLines
end

function UI.Date(xTime)
	return os.date("%d/%m/%Y à %H:%M", tonumber(xTime) or 0)
end

function UI.Duration(iSeconds)
	local iHours = math.floor(iSeconds / 3600)
	local iMinutes = math.floor(iSeconds % 3600 / 60)
	if iHours > 0 then return iHours .. " h " .. string.format("%02d", iMinutes) end

	return iMinutes .. " min"
end

function UI.Clock(iSeconds)
	return string.format("%02d:%02d", math.floor(iSeconds / 60), iSeconds % 60)
end

function UI.Approach(flValue, bTarget)
	return Lerp(math.min(1, FrameTime() * HOVER_SPEED), flValue or 0, bTarget and 1 or 0)
end

function UI.Box(r, x, y, w, h, cColor, cOutline, iThickness)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	RNDX.Draw(r, x, y, w, h, cColor)
	if cOutline then RNDX.DrawOutlined(r, x, y, w, h, cOutline, iThickness or math.max(1, RY(1.5))) end
end

function UI.Card(r, x, y, w, h, cColor)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	RNDX.DrawShadows(r, x, y, w, h, COLORS.shadow, RY(10), RY(20))
	RNDX.Draw(r, x, y, w, h, cColor)
end

function UI.Icon(sIcon, x, y, iSize, cColor)
	surface.SetMaterial(UI.Icons[sIcon])
	surface.SetDrawColor(cColor)
	surface.DrawTexturedRect(x, y, iSize, iSize)
end

function UI.Tag(sText, x, y, cBack, cText, bRight)
	local sFont = UI.Font(16, "Bold")
	local iW, iH = UI.TextWidth(sText, sFont) + RY(24), RY(30)
	if bRight then x = x - iW end

	UI.Box(iH / 2, x, y - iH / 2, iW, iH, cBack)
	draw.SimpleText(sText, sFont, x + iW / 2, y, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return iW
end

function UI.PaintSky(_, w, h)
	surface.SetDrawColor(COLORS.skyBottom)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(MAT_GRADIENT_UP)
	surface.SetDrawColor(COLORS.skyTop)
	surface.DrawTexturedRect(0, 0, w, h)
end

local BUTTON_STYLES = {
	primary = {back = COLORS.brandStrong, hover = COLORS.brand, text = COLORS.white},
	navy = {back = COLORS.navy, hover = COLORS.navyLight, text = COLORS.white},
	gold = {back = COLORS.gold, hover = Color(246, 202, 98), text = COLORS.navyDark},
	green = {back = COLORS.green, hover = Color(56, 188, 126), text = COLORS.white},
	danger = {back = COLORS.white, hover = COLORS.redSoft, text = COLORS.red, border = COLORS.red},
	ghost = {back = COLORS.white, hover = COLORS.surface, text = COLORS.text, border = COLORS.border},
}

function UI.Button(vParent, sText, sStyle, fnClick)
	local tStyle = BUTTON_STYLES[sStyle]
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(UI.TextWidth(sText, UI.Font(20, "Bold")) + RY(48), RY(52))
	vButton.sLabel = sText
	vButton.Paint = function(self, w, h)
		self.flHover = UI.Approach(self.flHover, self:IsHovered() and self:IsEnabled())
		if not self:IsEnabled() then surface.SetAlphaMultiplier(0.45) end
		UI.Box(RY(14), 0, 0, w, h, tStyle.back:Lerp(tStyle.hover, self.flHover), tStyle.border)
		draw.SimpleText(UI.Fit(self.sLabel, UI.Font(20, "Bold"), w - RY(16)), UI.Font(20, "Bold"), w / 2, h / 2,
			tStyle.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end
	vButton.DoClick = fnClick

	return vButton
end

function UI.CloseButton(vParent, fnClick)
	local vClose = vParent:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(RY(48), RY(48))
	vClose.ClickSound = false
	vClose.Paint = function(self, w, h)
		self.flHover = UI.Approach(self.flHover, self:IsHovered())
		UI.Box(RY(12), 0, 0, w, h, COLORS.surface:Lerp(COLORS.redSoft, self.flHover))
		surface.SetMaterial(MAT_CLOSE)
		surface.SetDrawColor(COLORS.ink:Lerp(COLORS.red, self.flHover))
		surface.DrawTexturedRect(w / 2 - RY(8), h / 2 - RY(8), RY(16), RY(16))
	end
	vClose.DoClick = fnClick

	return vClose
end

function UI.Scroll(vParent)
	local vScroll = vParent:Add("DScrollPanel")
	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(6))
	vBar:SetHideButtons(true)
	vBar.Paint = nil
	vBar.btnGrip.Paint = function(_, w, h)
		UI.Box(w / 2, 0, 0, w, h, COLORS.border)
	end
	Aeris.SetupSmoothScroll(vScroll, vBar)

	return vScroll
end

function UI.Panel(vParent, fnPaint)
	local vPanel = vParent:Add("DPanel")
	vPanel.Paint = fnPaint or function() end

	return vPanel
end

function UI.Empty(vList, sText)
	local vEmpty = UI.Panel(vList, function(_, w, h)
		draw.SimpleText(sText, UI.Font(20, "SemiBold"), w / 2, h / 2, COLORS.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
	vEmpty:Dock(TOP)
	vEmpty:SetTall(RY(110))

	return vEmpty
end

function UI.Row(vList, iTall, fnPaint, fnClick)
	local vRow = vList:Add(fnClick and "Aeris:Button" or "DPanel")
	if fnClick then
		vRow:SetText("")
		vRow.DoClick = fnClick
	end
	vRow:Dock(TOP)
	vRow:DockMargin(0, 0, RY(12), RY(10))
	vRow:SetTall(RY(iTall))
	vRow.Paint = function(self, w, h)
		self.flHover = UI.Approach(self.flHover, fnClick and self:IsHovered())
		UI.Box(RY(16), 0, 0, w, h, COLORS.soft, COLORS.surface:Lerp(COLORS.brandLight, self.flHover))
		fnPaint(self, w, h)
	end

	return vRow
end

local function limitText(vEntry, iLimit)
	local sValue = vEntry:GetText()
	if (utf8.len(sValue) or 0) <= iLimit then return end

	local iCaret = vEntry:GetCaretPos()
	vEntry:SetText(utf8.sub(sValue, 1, iLimit))
	vEntry:SetCaretPos(math.min(iCaret, iLimit))
end

function UI.Entry(vParent, tOptions)
	local vBox = vParent:Add("DPanel")
	local vEntry = vBox:Add("DTextEntry")
	local iPadY = tOptions.multiline and RY(14) or 0

	vEntry:Dock(FILL)
	vEntry:DockMargin(RY(18), iPadY, RY(18), tOptions.multiline and RY(34) or 0)
	vEntry:SetFont(UI.Font(tOptions.size or 19, "Medium"))
	vEntry:SetMultiline(tOptions.multiline == true)
	vEntry:SetPaintBackground(false)
	vEntry:SetDrawLanguageID(false)
	vEntry:SetNumeric(tOptions.numeric == true)
	if tOptions.multiline then vEntry:SetVerticalScrollbarEnabled(true) end
	vEntry.OnChange = function(self)
		if tOptions.limit then limitText(self, tOptions.limit) end
		if tOptions.change then tOptions.change(self:GetText()) end
	end
	vEntry.Paint = function(self, _, h)
		if self:GetText() == "" then
			draw.SimpleText(tOptions.placeholder or "", self:GetFont(), RY(3), tOptions.multiline and RY(2) or h / 2,
				COLORS.muted, TEXT_ALIGN_LEFT, tOptions.multiline and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(COLORS.text, COLORS.brandLight, COLORS.text)
	end

	vBox.Paint = function(_, w, h)
		local bFocus = vEntry:HasFocus() and vEntry:IsKeyboardInputEnabled()
		UI.Box(RY(16), 0, 0, w, h, COLORS.soft, bFocus and COLORS.brand or COLORS.border)
		if tOptions.multiline and tOptions.limit then
			draw.SimpleText((utf8.len(vEntry:GetText()) or 0) .. " / " .. tOptions.limit, UI.Font(15, "Medium"),
				w - RY(16), h - RY(10), COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
	end
	vBox.vEntry = vEntry

	return vBox
end

local function paintChip(vChip, w, h, sText, bActive)
	vChip.flHover = UI.Approach(vChip.flHover, vChip:IsHovered() and vChip:IsEnabled())
	local cBack = bActive and COLORS.brandStrong or COLORS.white:Lerp(COLORS.surface, vChip.flHover)
	UI.Box(h / 2, 0, 0, w, h, cBack, not bActive and COLORS.border or nil)
	draw.SimpleText(sText, UI.Font(17, "SemiBold"), w / 2, h / 2, bActive and COLORS.white or COLORS.text,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function UI.Chips(vParent, tOptions)
	local vChips = UI.Panel(vParent)
	local tSelected = {}
	local iGap = RY(10)
	local iChipH = RY(40)
	local iX, iY = 0, 0

	for _, sText in ipairs(tOptions.items) do
		local iChipW = UI.TextWidth(sText, UI.Font(17, "SemiBold")) + RY(34)
		if iX > 0 and iX + iChipW > tOptions.width then
			iX = 0
			iY = iY + iChipH + iGap
		end

		local vChip = vChips:Add("Aeris:Button")
		vChip:SetText("")
		vChip:SetPos(iX, iY)
		vChip:SetSize(iChipW, iChipH)
		vChip:SetEnabled(not tOptions.locked)
		vChip.Paint = function(self, w, h)
			paintChip(self, w, h, sText, tSelected[sText])
		end
		vChip.DoClick = function()
			local bSelect = not tSelected[sText]
			if not tOptions.multiple then
				table.Empty(tSelected)
				bSelect = true
			elseif bSelect and table.Count(tSelected) >= tOptions.multiple then
				return
			end

			tSelected[sText] = bSelect or nil
			if tOptions.change then tOptions.change(sText) end
		end
		iX = iX + iChipW + iGap
	end

	vChips:SetSize(tOptions.width, #tOptions.items > 0 and iY + iChipH or 0)

	function vChips:Select(tValues)
		table.Empty(tSelected)
		for _, sText in ipairs(tValues) do
			tSelected[sText] = true
		end
	end

	function vChips:GetSelected()
		local tValues = {}
		for _, sText in ipairs(tOptions.items) do
			if tSelected[sText] then tValues[#tValues + 1] = sText end
		end

		return tValues
	end

	return vChips
end

function UI.Label(vParent, sText, x, y)
	local vLabel = UI.Panel(vParent, function(_, _, h)
		draw.SimpleText(sText, UI.Font(17, "Bold"), 0, h / 2, COLORS.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end)
	vLabel:SetPos(x, y)
	vLabel:SetSize(UI.TextWidth(sText, UI.Font(17, "Bold")) + RY(4), RY(24))

	return vLabel
end

function UI.Toast(sText, bError)
	if IsValid(UI.vToast) then UI.vToast:Remove() end

	local cAccent = bError and COLORS.red or COLORS.green
	local sFont = UI.Font(20, "Bold")
	local vToast = vgui.Create("DPanel")
	vToast:SetSize(UI.TextWidth(sText, sFont) + RY(84), RY(60))
	vToast:SetPos(ScrW() * (UI.IsOpen() and TOAST_MENU_X or 0.5) - vToast:GetWide() / 2, RY(52))
	vToast:SetDrawOnTop(true)
	vToast:SetMouseInputEnabled(false)
	vToast.Paint = function(_, w, h)
		UI.Box(h / 2, 0, 0, w, h, COLORS.navyDark, cAccent, RY(3))
		Argon.RNDX.DrawCircle(RY(32), h / 2, RY(16), cAccent)
		draw.SimpleText(sText, sFont, RY(54), h / 2, COLORS.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	vToast:SetAlpha(0)
	vToast:AlphaTo(255, TOAST_FADE)
	vToast:AlphaTo(0, TOAST_FADE, TOAST_TIME, function() vToast:Remove() end)
	UI.vToast = vToast
end

function UI.Popup(iW, iH, sTitle, sSubtitle, sIcon)
	if IsValid(UI.vPopup) then UI.vPopup:Remove() end

	local vPopup = vgui.Create("Aeris:Frame")
	vPopup:SetSize(RY(iW), RY(iH))
	vPopup:Center()
	vPopup:MakePopup()
	vPopup.Paint = function(self, w, h)
		local bClipping = DisableClipping(true)
		surface.SetDrawColor(0, 0, 0, 130)
		surface.DrawRect(-self:GetX(), -self:GetY(), ScrW(), ScrH())
		DisableClipping(bClipping)

		UI.Card(RY(30), 0, 0, w, h, COLORS.white)
		UI.Box(RY(30), 0, 0, w, RY(104), COLORS.navy)
		surface.SetDrawColor(COLORS.navy)
		surface.DrawRect(0, RY(60), w, RY(44))
		surface.SetDrawColor(COLORS.gold)
		surface.DrawRect(0, RY(104), w, RY(5))
		UI.Icon(sIcon, RY(28), RY(24), RY(56), sIcon == "emblem" and COLORS.white or COLORS.gold)
		draw.SimpleText(sTitle, UI.Font(29, "Bold"), RY(102), RY(24), COLORS.white)
		draw.SimpleText(UI.Fit(sSubtitle, UI.Font(18, "Medium"), w - RY(190)), UI.Font(18, "Medium"), RY(102),
			RY(58), COLORS.navyText)
	end
	vPopup:SetAlpha(0)
	vPopup:AlphaTo(255, 0.15)
	UI.vPopup = vPopup

	return vPopup
end

