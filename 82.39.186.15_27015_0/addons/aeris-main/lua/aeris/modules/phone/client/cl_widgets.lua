-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_widgets.lua
local Phone = Aeris.Phone
local Screen = Phone.Screen

Phone.Draw = Phone.Draw or {}

local D = Phone.Draw

D.ox, D.oy = 0, 0
D.tClips = D.tClips or {}

D.Colors = {
	background = Color(243, 245, 250),
	card = Color(255, 255, 255),
	line = Color(226, 230, 238),
	text = Color(24, 30, 46),
	muted = Color(122, 131, 150),
	hint = Color(166, 174, 190),
	accent = Color(255, 107, 74),
	accentDark = Color(232, 78, 52),
	teal = Color(48, 180, 168),
	green = Color(46, 196, 102),
	red = Color(238, 62, 62),
	blue = Color(47, 127, 224),
	shadow = Color(20, 30, 60, 38),
	press = Color(20, 30, 60, 18),
	veil = Color(10, 14, 28, 150),
	white = Color(255, 255, 255),
}

local C = D.Colors
local ICON_PATH = "aeris/phone/icons/"
local AVATAR_COLORS = {
	Color(255, 122, 89), Color(47, 127, 224), Color(122, 92, 255), Color(48, 180, 168),
	Color(240, 106, 184), Color(255, 171, 44), Color(86, 170, 72), Color(84, 104, 190),
}

D.AvatarColors = AVATAR_COLORS

local function Px(flValue)
	return math.Round(flValue * Screen.flScale)
end

D.Px = Px

function D.Font(iSize, sWeight)
	sWeight = sWeight or "Medium"
	local sKey = iSize .. sWeight
	local sFont = Screen.tFonts[sKey]
	if sFont then return sFont end

	sFont = "Aeris:Phone:" .. sKey .. ":" .. Screen.iForHeight
	surface.CreateFont(sFont, {font = "Campton " .. sWeight, size = Px(iSize), weight = 0})
	Screen.tFonts[sKey] = sFont

	return sFont
end

function D.Box(r, x, y, w, h, cColor, iFlags)
	Argon.RNDX.Draw(r * Screen.flScale, Px(x + D.ox), Px(y + D.oy), Px(w), Px(h), cColor, iFlags)
end

function D.Outline(r, x, y, w, h, cColor, flThickness)
	Argon.RNDX.DrawOutlined(r * Screen.flScale, Px(x + D.ox), Px(y + D.oy), Px(w), Px(h), cColor, Px(flThickness))
end

function D.Shadow(r, x, y, w, h, flSpread)
	Argon.RNDX.DrawShadows(r * Screen.flScale, Px(x + D.ox), Px(y + D.oy), Px(w), Px(h), C.shadow, Px(flSpread),
		Px(flSpread))
end

function D.Card(r, x, y, w, h, cColor)
	D.Shadow(r, x, y + 2, w, h, 8)
	D.Box(r, x, y, w, h, cColor or C.card)
end

function D.Circle(x, y, iDiameter, cColor)
	D.Box(iDiameter / 2, x - iDiameter / 2, y - iDiameter / 2, iDiameter, iDiameter, cColor,
		Argon.RNDX.SHAPE_CIRCLE)
end

function D.Ring(x, y, iDiameter, cColor, flThickness)
	Argon.RNDX.DrawOutlined(iDiameter / 2 * Screen.flScale, Px(x + D.ox - iDiameter / 2),
		Px(y + D.oy - iDiameter / 2), Px(iDiameter), Px(iDiameter), cColor, Px(flThickness), Argon.RNDX.SHAPE_CIRCLE)
end

function D.Gradient(x, y, w, h, cTop, cBottom)
	local iX, iY, iW, iH = Px(x + D.ox), Px(y + D.oy), Px(w), Px(h)
	surface.SetDrawColor(cBottom)
	surface.DrawRect(iX, iY, iW, iH)
	surface.SetDrawColor(cTop)
	surface.SetMaterial(Argon:Material("vgui/gradient-u"))
	surface.DrawTexturedRect(iX, iY, iW, iH)
end

function D.Material(r, x, y, w, h, mMaterial, cColor)
	Argon.RNDX.DrawMaterial(r * Screen.flScale, Px(x + D.ox), Px(y + D.oy), Px(w), Px(h), cColor or C.white,
		mMaterial)
end

function D.Icon(sName, x, y, iSize, cColor)
	local iX, iY, iPixels = Px(x + D.ox - iSize / 2), Px(y + D.oy - iSize / 2), Px(iSize)
	surface.SetDrawColor(cColor or C.white)
	surface.SetMaterial(Argon:Material(ICON_PATH .. sName .. ".png"))
	surface.DrawTexturedRect(iX, iY, iPixels, iPixels)
end

function D.Image(mMaterial, x, y, w, h, cColor)
	surface.SetDrawColor(cColor or C.white)
	surface.SetMaterial(mMaterial)
	surface.DrawTexturedRect(Px(x + D.ox), Px(y + D.oy), Px(w), Px(h))
end

function D.Text(sText, iSize, sWeight, x, y, cColor, iAlignX, iAlignY)
	return draw.SimpleText(sText, D.Font(iSize, sWeight), Px(x + D.ox), Px(y + D.oy), cColor,
		iAlignX or TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
end

function D.TextWidth(sText, iSize, sWeight)
	surface.SetFont(D.Font(iSize, sWeight))

	return surface.GetTextSize(sText) / Screen.flScale
end

function D.Fit(sText, iSize, sWeight, flWidth)
	if D.TextWidth(sText, iSize, sWeight) <= flWidth then return sText end

	local iLength = utf8.len(sText) or 0
	while iLength > 1 do
		iLength = iLength - 1
		local sShort = string.TrimRight(utf8.sub(sText, 1, iLength)) .. "…"
		if D.TextWidth(sShort, iSize, sWeight) <= flWidth then return sShort end
	end

	return "…"
end

local function BreakWord(sWord, iSize, sWeight, flWidth, tLines)
	while D.TextWidth(sWord, iSize, sWeight) > flWidth do
		local iLength = utf8.len(sWord)
		while iLength > 1 and D.TextWidth(utf8.sub(sWord, 1, iLength), iSize, sWeight) > flWidth do
			iLength = iLength - 1
		end

		tLines[#tLines + 1] = utf8.sub(sWord, 1, iLength)
		sWord = utf8.sub(sWord, iLength + 1)
	end

	return sWord
end

function D.Wrap(sText, iSize, sWeight, flWidth)
	local sKey = iSize .. sWeight .. flWidth .. sText
	local tLines = Screen.tWrapped[sKey]
	if tLines then return tLines end

	tLines = {}
	local sLine = ""
	for _, sWord in ipairs(string.Explode(" ", sText)) do
		local sTry = sLine == "" and sWord or sLine .. " " .. sWord
		if D.TextWidth(sTry, iSize, sWeight) > flWidth then
			if sLine ~= "" then tLines[#tLines + 1] = sLine end
			sTry = BreakWord(sWord, iSize, sWeight, flWidth, tLines)
		end

		sLine = sTry
	end

	tLines[#tLines + 1] = sLine
	Screen.tWrapped[sKey] = tLines

	return tLines
end

function D.PushClip(x, y, w, h)
	local tParent = D.tClips[#D.tClips]
	x, y = x + D.ox, y + D.oy
	local iRight, iBottom = x + w, y + h
	if tParent then
		x, y = math.max(x, tParent.x), math.max(y, tParent.y)
		iRight = math.min(iRight, tParent.x + tParent.w)
		iBottom = math.min(iBottom, tParent.y + tParent.h)
	end

	local tClip = {x = x, y = y, w = math.max(iRight - x, 0), h = math.max(iBottom - y, 0)}
	D.tClips[#D.tClips + 1] = tClip
	render.SetScissorRect(Px(tClip.x), Px(tClip.y), Px(tClip.x + tClip.w), Px(tClip.y + tClip.h), true)
end

function D.PopClip()
	D.tClips[#D.tClips] = nil
	local tClip = D.tClips[#D.tClips]
	if not tClip then return render.SetScissorRect(0, 0, 0, 0, false) end

	render.SetScissorRect(Px(tClip.x), Px(tClip.y), Px(tClip.x + tClip.w), Px(tClip.y + tClip.h), true)
end

function D.Background(cColor)
	D.Box(0, 0, 0, Screen.W, Screen.H, cColor or C.background)
end

function D.Avatar(sName, sNumber, x, y, iDiameter)
	local cColor = AVATAR_COLORS[tonumber(sNumber) % #AVATAR_COLORS + 1]
	D.Circle(x, y, iDiameter, cColor)

	local sLetter = Phone:IsContact(sNumber) and string.upper(utf8.sub(sName, 1, 1))
	if sLetter then
		D.Text(sLetter, math.Round(iDiameter * 0.46), "Bold", x, y, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		D.Icon("contacts", x, y, iDiameter * 0.56)
	end
end

function D.IconButton(sId, sIcon, x, y, iDiameter, cColor, cIcon)
	local bClicked, bHovered, bHeld = Screen:Button(sId, x - iDiameter / 2, y - iDiameter / 2, iDiameter, iDiameter)
	local flScale = 1 - Screen:Anim(sId, bHeld and 0.1 or 0, 24)
	if cColor then
		D.Circle(x, y, iDiameter * flScale, cColor)
	elseif bHovered then
		D.Circle(x, y, iDiameter, C.press)
	end

	D.Icon(sIcon, x, y, iDiameter * 0.52 * flScale, cIcon or C.white)

	return bClicked
end

function D.TextButton(sId, sText, x, y, w, h, cColor, cText, sIcon)
	local bClicked, bHovered, bHeld = Screen:Button(sId, x, y, w, h)
	D.Box(h / 2.6, x, y, w, h, cColor)
	if bHovered then D.Box(h / 2.6, x, y, w, h, bHeld and C.shadow or C.press) end

	local iSize = math.Round(h * 0.38)
	local flTextWidth = D.TextWidth(sText, iSize, "SemiBold")
	local flIcon = sIcon and iSize * 1.5 or 0
	local flStart = x + (w - flTextWidth - flIcon) / 2
	if sIcon then D.Icon(sIcon, flStart + iSize * 0.6, y + h / 2, iSize * 1.3, cText) end

	D.Text(sText, iSize, "SemiBold", flStart + flIcon, y + h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return bClicked
end

function D.Header(sTitle, sIcon)
	local iTop = Screen.Top
	D.Box(0, 0, 0, Screen.W, iTop + 56, C.card)
	D.Box(0, 0, iTop + 55, Screen.W, 1, C.line)
	if D.IconButton("back", "back", 28, iTop + 28, 40, nil, C.text) then Screen:Back() end

	D.Text(D.Fit(sTitle, 21, "SemiBold", 270), 21, "SemiBold", 56, iTop + 28, C.text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	if not sIcon then return end

	return D.IconButton("header", sIcon, Screen.W - 30, iTop + 28, 40, nil, C.accent)
end

D.HeaderBottom = Screen.Top + 56

function D.Field(sId, x, y, w, h, tOptions)
	local tPage = Screen:GetPage()
	tPage.fields = tPage.fields or {}

	local sValue = tPage.fields[sId] or tOptions.default or ""
	local bFocused = Screen.sField == sId
	if bFocused and Screen.sFieldValue then
		sValue = Screen.sFieldValue
		tPage.fields[sId] = sValue
	end

	if Screen:Button("field" .. sId, x, y, w, h) then
		Screen.sFieldValue = sValue
		Screen:Focus(sId, sValue, tOptions.max)
	end

	D.Box(h / 2.6, x, y, w, h, tOptions.color or C.background)
	D.Outline(h / 2.6, x, y, w, h, bFocused and C.accent or C.line, 1.5)

	local iSize = tOptions.size or 17
	local iPad = 16
	D.PushClip(x + iPad - 2, y, w - iPad * 2 + 6, h)

	local sBefore = bFocused and utf8.sub(sValue, 1, Screen.vPanel.vEntry:GetCaretPos()) or sValue
	local flCaret = D.TextWidth(sBefore, iSize, "Medium")
	local flShift = math.max(flCaret - (w - iPad * 2), 0)
	if sValue == "" and not bFocused then
		D.Text(tOptions.placeholder, iSize, "Medium", x + iPad, y + h / 2, C.hint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		D.Text(sValue, iSize, "Medium", x + iPad - flShift, y + h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if bFocused and RealTime() % 1 < 0.55 then
		D.Box(0, x + iPad - flShift + flCaret, y + h / 2 - iSize * 0.6, 1.6, iSize * 1.2, C.accent)
	end

	D.PopClip()

	local bSubmitted = bFocused and Screen.bSubmitted
	if bSubmitted then Screen.bSubmitted = false end

	return sValue, bSubmitted
end

function D.ClearField(sId)
	local tPage = Screen:GetPage()
	tPage.fields[sId] = ""
	Screen.sFieldValue = ""
	if Screen.sField ~= sId then return end

	Screen.vPanel.vEntry:SetText("")
	Screen.vPanel.vEntry:RequestFocus()
end

function D.Empty(sIcon, sText)
	D.Icon(sIcon, Screen.W / 2, 350, 84, C.line)
	D.Text(sText, 17, "Medium", Screen.W / 2, 408, C.muted, TEXT_ALIGN_CENTER)
end

local DAYS = {"dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"}
local MONTHS = {
	"janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre",
	"décembre",
}

function D.LongDate(iTime)
	local tDate = os.date("*t", iTime)

	return DAYS[tDate.wday] .. " " .. tDate.day .. " " .. MONTHS[tDate.month]
end

function D.ShortDate(iTime)
	if os.date("%Y%j", iTime) == os.date("%Y%j") then return os.date("%H:%M", iTime) end

	return os.date("%d/%m", iTime)
end

function D.Duration(iSeconds)
	return string.format("%02d:%02d", math.floor(iSeconds / 60), iSeconds % 60)
end

