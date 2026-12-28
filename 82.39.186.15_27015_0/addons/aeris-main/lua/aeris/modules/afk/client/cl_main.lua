-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/afk/client/cl_main.lua
local CFG = Aeris.Afk.Config

local POLL_INTERVAL = 0.25
local FADE_IN, FADE_OUT = 1, 0.4
local OFFER_BITS = 4
local DOCK_H, DOCK_GAP, DOCK_BOTTOM = 104, 18, 40
local CARD_W, LEAVE_W = 350, 280
local CARD_PAD, ICON_SIZE = 18, 56
local BUTTON_W, BUTTON_H = 118, 48
local ANSWER_Y, ANSWER_H = 262, 52
local ANSWER_TIME, ANSWER_FADE = 4, 0.3

local COLOR_BACK = Color(10, 18, 48)
local COLOR_MUTED = Color(206, 220, 248)
local COLOR_POINTS = Color(255, 226, 130)

local OFFER_ICONS = {
	xp = {path = "aeris/phone/icons/star.png", size = 30, back = "brand"},
	money = {path = "aeris/coin.png", size = 37, back = "goldSoft"},
	diamonds = {path = "aeris/diamond.png", size = 37, back = "surface"}
}

local IGNORED_KEYS = {
	[KEY_LALT] = true,
	[KEY_RALT] = true,
	[KEY_TAB] = true,
	[KEY_LWIN] = true,
	[KEY_RWIN] = true,
	[KEY_LCONTROL] = true,
	[KEY_RCONTROL] = true,
	[KEY_LSHIFT] = true,
	[KEY_RSHIFT] = true,
	[KEY_CAPSLOCK] = true,
	[KEY_F12] = true
}

local OFFER_TITLES = {
	xp = function(iAmount) return iAmount .. " XP" end,
	money = function(iAmount) return DarkRP.formatMoney(iAmount) end,
	diamonds = function(iAmount) return iAmount .. (iAmount > 1 and " diamants" or " diamant") end
}

local tState
local vOverlay
local tAnswer = {text = "", given = false, endsAt = 0}

local function getNewJumps()
	return math.min(math.floor((CurTime() - tState.counted) / CFG.JumpInterval), tState.remaining)
end

local function getPoints()
	return tState.points + math.max(getNewJumps(), 0)
end

local function sendLeave()
	net.Start("Aeris.Afk:Leave")
	net.SendToServer()
end

local function paintButton(self, w, h, bEnabled)
	local COLORS = Aeris.Police.UI.Colors
	self.flHover = Aeris.Police.UI.Approach(self.flHover, bEnabled and self:IsHovered())
	Argon.RNDX.Draw(RY(14), 0, 0, w, h,
		bEnabled and COLORS.brandStrong:Lerp(COLORS.brandLight, self.flHover) or COLORS.surface)
	draw.SimpleText("Échanger", Aeris:Font(20, "Bold"), w / 2, h / 2, bEnabled and COLORS.white or COLORS.muted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintLeave(self, w, h)
	local COLORS = Aeris.Police.UI.Colors
	self.flHover = Aeris.Police.UI.Approach(self.flHover, self:IsHovered())
	Argon.RNDX.Draw(RY(22), 0, 0, w, h, COLORS.brandStrong:Lerp(COLORS.brandLight, self.flHover))
	draw.SimpleText("Reprendre la partie", Aeris:Font(24, "Bold"), w / 2, h / 2 + RY(4), COLORS.white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	draw.SimpleText("ou appuie sur une touche", Aeris:Font(18, "Medium"), w / 2, h / 2 + RY(9), COLORS.surface,
		TEXT_ALIGN_CENTER)
end

local function paintOffer(tOffer, sTitle, w, h)
	local COLORS = Aeris.Police.UI.Colors
	local tIcon = OFFER_ICONS[tOffer.id]
	local iCenter = RY(CARD_PAD + ICON_SIZE / 2)
	local iSize = RY(tIcon.size)
	Argon.RNDX.Draw(RY(22), 0, 0, w, h, COLORS.white)
	Argon.RNDX.DrawCircle(iCenter, h / 2, RY(ICON_SIZE), COLORS[tIcon.back])
	surface.SetMaterial(Argon:Material(tIcon.path))
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRect(iCenter - iSize / 2, (h - iSize) / 2, iSize, iSize)

	local iX = RY(CARD_PAD + ICON_SIZE + 14)
	draw.SimpleText(sTitle, Aeris:Font(25, "Bold"), iX, h / 2 + RY(4), COLORS.ink, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM)
	draw.SimpleText(tOffer.cost .. " points", Aeris:Font(19, "Medium"), iX, h / 2 + RY(7), COLORS.muted)
end

local function addOffer(iOffer, x, y)
	local tOffer = CFG.Offers[iOffer]
	local sTitle = OFFER_TITLES[tOffer.id](tOffer.amount)

	local vCard = vOverlay:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(RY(CARD_W), RY(DOCK_H))
	vCard.Paint = function(_, w, h) paintOffer(tOffer, sTitle, w, h) end

	local vButton = vCard:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(BUTTON_W), RY(BUTTON_H))
	vButton:SetPos(RY(CARD_W - BUTTON_W - CARD_PAD), RY((DOCK_H - BUTTON_H) / 2))
	vButton.Paint = function(self, w, h) paintButton(self, w, h, getPoints() >= tOffer.cost) end
	vButton.DoClick = function()
		if getPoints() < tOffer.cost then return end

		net.Start("Aeris.Afk:Exchange")
		net.WriteUInt(iOffer, OFFER_BITS)
		net.SendToServer()
	end
end

local function getHint()
	if getNewJumps() >= tState.remaining then return "Limite du jour atteinte, reviens demain" end

	return "1 mouton = 1 point, encore " .. tState.remaining - getNewJumps() .. " aujourd'hui"
end

local function paintAnswer(w, flAlpha)
	local flLeft = tAnswer.endsAt - RealTime()
	if flLeft <= 0 then return end

	local UI = Aeris.Police.UI
	local sFont = Aeris:Font(24, "Bold")
	local iW, iH = UI.TextWidth(tAnswer.text, sFont) + RY(56), RY(ANSWER_H)
	surface.SetAlphaMultiplier(flAlpha * math.min(flLeft / ANSWER_FADE, (ANSWER_TIME - flLeft) / ANSWER_FADE, 1))
	UI.Box(iH / 2, (w - iW) / 2, RY(ANSWER_Y), iW, iH, UI.Colors.white)
	draw.SimpleText(tAnswer.text, sFont, w / 2, RY(ANSWER_Y) + iH / 2, tAnswer.given and UI.Colors.green
		or UI.Colors.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(flAlpha)
end

local function paintCounter(w)
	draw.SimpleText("MODE AFK", Aeris:Font(26, "Bold"), w / 2, RY(44), COLOR_MUTED, TEXT_ALIGN_CENTER)
	draw.SimpleText(string.Comma(getPoints(), " "), Aeris:Font(112, "ExtraBold"), w / 2, RY(76), COLOR_POINTS,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(getHint(), Aeris:Font(24, "Medium"), w / 2, RY(204), color_white, TEXT_ALIGN_CENTER)
end

local function paintOverlay(self, w, h)
	surface.SetDrawColor(COLOR_BACK)
	surface.DrawRect(0, 0, w, h)

	local flAlpha = math.Clamp((RealTime() - self.flOpened) / FADE_IN, 0, 1) * self:GetAlpha() / 255
	surface.SetAlphaMultiplier(flAlpha)
	Aeris.Afk.Scene.Paint(self.tScene, CurTime() - self.flStart, getNewJumps() < tState.remaining, flAlpha, w, h)

	paintCounter(w)
	paintAnswer(w, flAlpha)
	surface.SetAlphaMultiplier(self:GetAlpha() / 255)
end

local function build()
	vOverlay = vgui.Create("EditablePanel")
	vOverlay:SetSize(ScrW(), ScrH())
	vOverlay:MakePopup()
	vOverlay.flOpened = RealTime()
	vOverlay.flStart = tState.start
	vOverlay.tScene = Aeris.Afk.Scene.Create()
	vOverlay.Paint = paintOverlay
	vOverlay.OnRemove = function(self) Aeris.Afk.Scene.Remove(self.tScene) end
	vOverlay.OnKeyCodePressed = function(_, iKey)
		if not IGNORED_KEYS[iKey] then sendLeave() end
	end

	local iStep = RY(CARD_W + DOCK_GAP)
	local iX = (ScrW() - iStep * #CFG.Offers - RY(LEAVE_W)) / 2
	local iY = ScrH() - RY(DOCK_BOTTOM + DOCK_H)
	for iOffer = 1, #CFG.Offers do
		addOffer(iOffer, iX + iStep * (iOffer - 1), iY)
	end

	local vLeave = vOverlay:Add("Aeris:Button")
	vLeave:SetText("")
	vLeave:SetSize(RY(LEAVE_W), RY(DOCK_H))
	vLeave:SetPos(iX + iStep * #CFG.Offers, iY)
	vLeave.Paint = paintLeave
	vLeave.DoClick = sendLeave
end

local function close()
	if not IsValid(vOverlay) then return end

	local vClosing = vOverlay
	vOverlay = nil
	vClosing:SetMouseInputEnabled(false)
	vClosing:SetKeyboardInputEnabled(false)
	vClosing:AlphaTo(0, FADE_OUT, 0, function() vClosing:Remove() end)
end

net.Receive("Aeris.Afk:State", function()
	if not net.ReadBool() then return close() end

	local flCounted = net.ReadFloat()
	local flStart = IsValid(vOverlay) and tState.start or flCounted
	tState = {start = flStart, counted = flCounted, points = net.ReadUInt(32), remaining = net.ReadUInt(16)}
	if not IsValid(vOverlay) then build() end
end)

net.Receive("Aeris.Afk:Exchange", function()
	local bGiven = net.ReadBool()
	tAnswer = {
		text = net.ReadString(),
		given = bGiven,
		endsAt = RealTime() + ANSWER_TIME
	}
	Aeris:PlaySound(bGiven and "npc/success" or "error", 0.5)
end)

hook.Add("OnScreenSizeChanged", "aeris/afk/rebuild", function()
	if not IsValid(vOverlay) then return end

	vOverlay:Remove()
	build()
end)

local iMouseX, iMouseY = 0, 0
local aLastEyes = Angle()

local function hasMovedMouse()
	local iX, iY = gui.MousePos()
	local aEyes = LocalPlayer():EyeAngles()
	local bMoved = iX ~= iMouseX or iY ~= iMouseY or aEyes ~= aLastEyes
	iMouseX, iMouseY, aLastEyes = iX, iY, aEyes

	return bMoved
end

local function hasKeyDown()
	for iKey = KEY_FIRST + 1, KEY_LAST do
		if input.IsKeyDown(iKey) then return true end
	end

	return input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)
end

local function isActive()
	if Aeris.TitleScreen:IsOpen() or LocalPlayer():IsSpeaking() then return true end

	return system.HasFocus() and (hasMovedMouse() or hasKeyDown())
end

local flNextPing = 0

timer.Create("aeris/afk/detect-activity", POLL_INTERVAL, 0, function()
	if IsValid(LocalPlayer()) == false or RealTime() < flNextPing or not isActive() then return end

	flNextPing = RealTime() + CFG.ActivityInterval
	net.Start("Aeris.Afk:Activity")
	net.SendToServer()
end)

