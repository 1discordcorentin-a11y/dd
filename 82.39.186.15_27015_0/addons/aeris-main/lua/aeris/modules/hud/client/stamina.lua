-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/stamina.lua
local tFly = Aeris.Fight.Config.Fly

local HINT_COOKIE = "aeris_fly_learned"
local HINT_FLIGHTS = 3
local HINT_TIME = 14
local LEARN_TIME = 3
local FADE_RATE = 10
local HOVER_SPEED = 90
local DIVE_SPEED = -260
local BOOST_RATIO = 1.1
local PULSE_RATE = 9

local COLOR_LOW = Color(229, 72, 77)
local COLOR_MID = Color(242, 176, 30)
local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)
local COLOR_SEPARATOR = Color(0, 0, 0, 255 * 0.1)

local KEY_NAMES = {
	SPACE = "ESPACE",
	SHIFT = "MAJ",
	RSHIFT = "MAJ DROITE",
	RCTRL = "CTRL DROITE",
	ENTER = "ENTRÉE",
}

local HINTS = {
	{label = "Monter", bind = "+jump"},
	{label = "Descendre, se poser", bind = "+duck"},
	{label = "Accélérer", bind = "+speed"},
	{label = "Arrêter de voler"},
}

local flFlightStart
local flHintAlpha = 0
local flWarningAlpha = 0
local flStamina = 1

local function GetKeyLabel(sBind)
	local sKey
	if sBind then
		sKey = input.LookupBinding(sBind)
	else
		sKey = Aeris.Bind:GetBindValue("aeris_fly_toggle_key", KEY_V)
	end

	sKey = (sKey and sKey ~= "" and sKey or "?"):upper()

	return KEY_NAMES[sKey] or sKey
end

local function DrawKey(sKey, iX, iCY)
	local sFont = Aeris.HUD.Font(15, "Bold")
	local iH = RY(32)
	local iW = math.max(iH, Argon:GetTextWidth(sKey, sFont) + RY(18))
	Argon.RNDX.Draw(RY(10), iX, iCY - iH / 2, iW, iH, Aeris.HUD.Colors.Surface)
	draw.SimpleText(
		sKey, sFont, iX + iW / 2, iCY, Aeris.HUD.Colors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)

	return iW
end

local function GetStatus(pLocal, bFlying)
	if not bFlying then return Aeris.Fight:CanStartFlying(pLocal) and "Décoller" or "Ailes au repos" end

	local vVelocity = pLocal:GetVelocity()
	local flSpeed = vVelocity:Length()
	if flSpeed < HOVER_SPEED then return "Sur place" end
	if vVelocity:Length2D() < HOVER_SPEED then return vVelocity.z > 0 and "Montée" or "Descente" end
	if vVelocity.z < DIVE_SPEED then return "En piqué" end

	return flSpeed > tFly.CruiseSpeed * BOOST_RATIO and "Pleine vitesse" or "En vol"
end

local function GetStaminaColor(flSeconds, bExhausted)
	if bExhausted or flSeconds <= tFly.StaminaWarning then return COLOR_LOW end

	return flSeconds <= tFly.StaminaWarning * 2 and COLOR_MID or Aeris.HUD.Colors.Brand
end

local function DrawStaminaBar(iX, iY, iW, colBar)
	local iH = RY(7)
	Argon.RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_TRACK)
	Argon.RNDX.Draw(iH / 2, iX, iY, math.max(iW * flStamina, iH), iH, colBar)
end

local function DrawPill(pLocal, bFlying, flSeconds)
	local tColors = Aeris.HUD.Colors
	local bExhausted = Aeris.Fight:IsFlyExhausted(pLocal)
	local bStamina = pLocal:InPVP() and flStamina < 0.995
	local sLabelFont, sValueFont = Aeris.HUD.Font(13, "Bold"), Aeris.HUD.Font(20, "Bold")
	local sStatus = GetStatus(pLocal, bFlying)
	local bKeys = not bFlying and Aeris.Fight:CanStartFlying(pLocal)
	local sKey = GetKeyLabel("+jump")

	local iPadX, iPadY, iGap, iIconSize = RY(8), RY(6), RY(14), RY(60)
	local iColW = math.max(Argon:GetTextWidth(sStatus, sValueFont), RY(110))
	local iKeyW = 0
	if bKeys then
		iKeyW = math.max(RY(32), Argon:GetTextWidth(sKey, Aeris.HUD.Font(15, "Bold")) + RY(18)) + RY(58)
	end

	local iH = iIconSize + iPadY * 2
	local iW = iPadX * 2 + iIconSize + iGap * 2 + iColW + iKeyW
	local iX, iY = RY(40), ScrH() - RY(40) - iH
	local iCY = iY + iH / 2
	Argon.RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	Argon.RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	Argon.RNDX.DrawCircleMaterial(
		iX + iPadX + iIconSize / 2, iCY, iIconSize, color_white, Argon:Material("aeris/hud/fly.png")
	)

	local iColX = iX + iPadX + iIconSize + iGap
	local iShift = bStamina and RY(7) or 0
	Aeris.HUD.DrawSpacedText("VOL", sLabelFont, iColX, iCY - RY(20) - iShift, tColors.Muted, 0.1)
	draw.SimpleText(
		sStatus, sValueFont, iColX, iCY + RY(12) - iShift, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
	if bStamina then
		DrawStaminaBar(iColX, iCY + RY(21), iColW, GetStaminaColor(flSeconds, bExhausted))
	end

	if not bKeys then return iX, iY end

	local iSepX = iColX + iColW + iGap
	Argon.RNDX.Draw(0, iSepX - RY(6), iCY - RY(16), RY(2), RY(32), COLOR_SEPARATOR)
	local iCapW = DrawKey(sKey, iSepX + RY(8), iCY)
	draw.SimpleText(
		"x2", Aeris.HUD.Font(15, "Bold"), iSepX + iCapW + RY(16), iCY, tColors.Muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)

	return iX, iY
end

local function DrawHints(iX, iBottom)
	local tColors = Aeris.HUD.Colors
	local iPad, iRow = RY(16), RY(40)
	local sFont = Aeris.HUD.Font(15, "Bold")
	local iKeyW, iLabelW = 0, 0
	for _, tHint in ipairs(HINTS) do
		iKeyW = math.max(iKeyW, Argon:GetTextWidth(GetKeyLabel(tHint.bind), sFont) + RY(18), RY(32))
		iLabelW = math.max(iLabelW, Argon:GetTextWidth(tHint.label, sFont))
	end

	local sTitle = "Tu vas là où tu regardes"
	local iW = math.max(iKeyW + iLabelW + RY(12), Argon:GetTextWidth(sTitle, sFont)) + iPad * 2
	local iH = iRow * (#HINTS + 1) + iPad
	local iY = iBottom - iH - RY(12) + RY(16) * (1 - flHintAlpha)

	surface.SetAlphaMultiplier(flHintAlpha)
	Argon.RNDX.Draw(RY(20), iX, iY, iW, iH, tColors.Panel)
	draw.SimpleText(
		sTitle, sFont, iX + iPad, iY + iPad / 2 + iRow / 2, tColors.Brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
	for iIndex, tHint in ipairs(HINTS) do
		local iCY = iY + iPad / 2 + iRow * (iIndex + 0.5)
		DrawKey(GetKeyLabel(tHint.bind), iX + iPad, iCY)
		draw.SimpleText(
			tHint.label, sFont, iX + iPad + iKeyW + RY(12), iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end
	surface.SetAlphaMultiplier(1)
end

local function DrawWarning(flSeconds)
	local sFont = Aeris.HUD.Font(20, "Bold")
	local sText = "Pose-toi ! Plus que " .. math.max(math.ceil(flSeconds), 1) .. " s de vol"
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(56), RY(56)
	local iX, iY = ScrW() / 2 - iW / 2, ScrH() * 0.68
	local flPulse = 0.85 + 0.15 * math.sin(RealTime() * PULSE_RATE)

	surface.SetAlphaMultiplier(flWarningAlpha * flPulse)
	Argon.RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_LOW)
	draw.SimpleText(
		sText, sFont, ScrW() / 2, iY + iH / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
	surface.SetAlphaMultiplier(1)
end

local function UpdateLearning(bFlying)
	if bFlying then
		flFlightStart = flFlightStart or CurTime()
	elseif flFlightStart then
		if CurTime() - flFlightStart > LEARN_TIME then
			cookie.Set(HINT_COOKIE, cookie.GetNumber(HINT_COOKIE, 0) + 1)
		end
		flFlightStart = nil
	end

	return bFlying and CurTime() - flFlightStart < HINT_TIME
		and cookie.GetNumber(HINT_COOKIE, 0) < HINT_FLIGHTS
end

hook.Add("HUDPaint", "Aeris.HUD.Stamina", function()
	if not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local pLocal = LocalPlayer()
	if not Aeris.Fight:PlayerCanFly(pLocal) or not Argon.RNDX then return end

	local bFlying = pLocal:GetIsFlying()
	local flDrain = tFly.StaminaDrain * Aeris.Weather.GetFlyDrainMultiplier(pLocal:GetPos())
	local flSeconds = pLocal:GetFlyStamina() / flDrain
	local bWarning = bFlying and pLocal:InPVP() and flSeconds <= tFly.StaminaWarning
	local flStep = math.min(FrameTime() * FADE_RATE, 1)
	flStamina = Lerp(flStep, flStamina, pLocal:GetFlyStaminaPercent())
	flHintAlpha = Lerp(flStep, flHintAlpha, UpdateLearning(bFlying) and 1 or 0)
	flWarningAlpha = Lerp(flStep, flWarningAlpha, bWarning and 1 or 0)

	local iX, iY = DrawPill(pLocal, bFlying, flSeconds)
	if flHintAlpha > 0.01 then DrawHints(iX, iY) end
	if flWarningAlpha > 0.01 then DrawWarning(flSeconds) end
end)

