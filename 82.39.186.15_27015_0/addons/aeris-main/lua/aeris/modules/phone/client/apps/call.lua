-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/call.lua
local Phone = Aeris.Phone
local STATE = Phone.CALL_STATE
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local BACK_TOP, BACK_BOTTOM = Color(52, 66, 128), Color(16, 20, 44)
local ENDED_TIME = 2.2
local LABELS = {
	[STATE.OUTGOING] = "Appel en cours…",
	[STATE.INCOMING] = "Appel entrant",
	[STATE.NONE] = "",
}

local function GetLabel(tCall)
	if tCall.state == STATE.ACTIVE then return D.Duration(CurTime() - tCall.since) end
	if tCall.state == STATE.NONE then return tCall.reason end

	return LABELS[tCall.state]
end

local function DrawPulse(x, y)
	for i = 0, 2 do
		local flPhase = (RealTime() * 0.6 + i / 3) % 1
		D.Circle(x, y, 140 + flPhase * 130, ColorAlpha(C.white, (1 - flPhase) * 34))
	end
end

function Phone:GetVoiceKey()
	return string.upper(input.LookupBinding("+voicerecord") or "?")
end

local function DrawVoiceHint(sNumber)
	local bTalking = LocalPlayer():IsSpeaking()
	D.Box(24, 60, 470, 280, 62, ColorAlpha(C.white, bTalking and 56 or 26))
	D.Icon("sound", 94, 501, 28, bTalking and C.green or C.white)
	D.Text(bTalking and "On vous entend" or "Maintenez " .. Phone:GetVoiceKey(), 17, "Bold", 122, 482, C.white)
	D.Text(bTalking and "votre voix passe par Motisma" or "pour parler au téléphone", 14, "Medium", 122, 504,
		ColorAlpha(C.white, 190))
end

local function LabelledButton(sId, sIcon, sLabel, x, y, cColor, cIcon)
	local bClicked = D.IconButton(sId, sIcon, x, y, 76, cColor, cIcon)
	D.Text(sLabel, 15, "SemiBold", x, y + 48, C.white, TEXT_ALIGN_CENTER)

	return bClicked
end

local function DrawButtons(tCall)
	if tCall.state == STATE.INCOMING then
		if LabelledButton("refuse", "hangup", "Refuser", 110, 660, C.red) then Phone:AnswerCall(false) end
		if LabelledButton("answer", "phone", "Répondre", 290, 660, C.green) then Phone:AnswerCall(true) end
		return
	end

	if tCall.state == STATE.NONE then return end

	local bActive = tCall.state == STATE.ACTIVE
	if LabelledButton("hangup", "hangup", "Raccrocher", bActive and 110 or 200, 660, C.red) then Phone:EndCall() end
	if not bActive then return end

	if LabelledButton("hide-call", "keypad", "Applications", 290, 660, ColorAlpha(C.white, 40)) then
		Phone.bCallHidden = true
	end
end

function Phone:IsCallScreenOpen()
	if self.Call.state ~= STATE.NONE then return not self.bCallHidden end

	return self.Call.reason ~= nil and CurTime() - self.Call.since < ENDED_TIME
end

Phone:RegisterApp("call", {
	Brightness = 0.92,
	Draw = function()
		local tCall = Phone.Call
		local sName = Phone:GetName(tCall.number)
		D.Gradient(0, 0, Screen.W, Screen.H, BACK_TOP, BACK_BOTTOM)
		if tCall.state ~= STATE.NONE then DrawPulse(200, 230) end

		D.Avatar(sName, tCall.number, 200, 230, 140)
		D.Text(D.Fit(sName, 32, "Bold", 350), 32, "Bold", 200, 330, C.white, TEXT_ALIGN_CENTER)
		D.Text(Phone:FormatNumber(tCall.number), 16, "Medium", 200, 372, ColorAlpha(C.white, 170), TEXT_ALIGN_CENTER)
		D.Text(GetLabel(tCall), 19, "SemiBold", 200, 404, C.white, TEXT_ALIGN_CENTER)
		if tCall.state == STATE.ACTIVE then DrawVoiceHint(tCall.number) end

		DrawButtons(tCall)
	end,
})

hook.Add("Aeris:Phone:CallChanged", "aeris/phone/show-call", function()
	Phone.bCallHidden = false
	Screen:Blur()
end)

local HUD_SPEED = 10
local flShown = 0

hook.Add("HUDPaint", "aeris/phone/draw-incoming-call", function()
	local tCall = Phone.Call
	local bVisible = Phone.State ~= nil and tCall.state ~= STATE.NONE and not Phone:IsUsing()
	flShown = Lerp(math.min(FrameTime() * HUD_SPEED, 1), flShown, bVisible and 1 or 0)
	if flShown < 0.01 or not tCall.number then return end

	local iW, iH = RY(380), RY(84)
	local x, y = (ScrW() - iW) / 2, RY(28 + (Aeris.HUD.iTopInset or 0)) - (1 - flShown) * RY(140)
	local bRinging = tCall.state == STATE.INCOMING
	Argon.RNDX.Draw(RY(22), x, y, iW, iH, BACK_BOTTOM)
	Argon.RNDX.DrawOutlined(RY(22), x, y, iW, iH, C.accent, RY(2))
	Argon.RNDX.DrawCircle(x + RY(44), y + iH / 2, RY(52), bRinging and C.green or C.accent)

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(Argon:Material("aeris/phone/icons/phone.png"))
	local flShake = bRinging and math.sin(RealTime() * 40) * 12 or 0
	surface.DrawTexturedRectRotated(x + RY(44), y + iH / 2, RY(28), RY(28), flShake)

	local sKey = Phone:GetToggleKey()
	local sHint = bRinging and "Appuyez sur " .. sKey .. " pour prendre Motisma" or GetLabel(tCall)
	if tCall.state == STATE.ACTIVE then sHint = sHint .. "  ·  " .. Phone:GetVoiceKey() .. " pour parler" end

	draw.SimpleText(Phone:GetName(tCall.number), Aeris:Font(22, "Bold"), x + RY(84), y + RY(18), color_white)
	draw.SimpleText(sHint, Aeris:Font(15, "Medium"), x + RY(84), y + RY(46), C.hint)
end)

