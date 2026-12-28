-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tagreward/client/cl_interface.lua
local FONT_OFFSET = 5

local WINDOW_W = 1240
local WINDOW_H = 782
local BORDER = 10
local CONTENT_X = 68
local CONTENT_Y = 56
local CONTENT_W = WINDOW_W - CONTENT_X * 2
local HEADER_H = 83
local CLOSE_SIZE = 56
local PILL_H = 56
local PAYOUT_Y = 167
local PAYOUT_H = 118
local CARDS_Y = 313
local CARD_GAP = 24
local CARD_W = (CONTENT_W - CARD_GAP) / 2
local CARD_H = 368
local CARD_PAD = 30
local FOOTER_Y = 717
local WATERMARK_X = 1110
local WATERMARK_Y = 741
local BUTTON_Y = 283
local BUTTON_H = 56
local STEAM_EDIT_URL = "https://steamcommunity.com/my/edit/info"
local STEAM_COPIED_DURATION = 15

local OPEN_DURATION = 0.55
local OPEN_SLIDE = 70
local CLOSE_DURATION = 0.25
local CARD_DELAY = 0.12
local CARD_STAGGER = 0.08
local CARD_DURATION = 0.45
local CARD_SLIDE = 30
local CARD_LIFT = 4
local HOVER_SPEED = 10
local BADGE_POP_DURATION = 0.45
local PULSE_DURATION = 1.4
local SHIMMER_PERIOD = 2.2
local DASH_LENGTH = 6
local DASH_GAP = 4
local DASH_SPEED = 12
local SPINNER_DOTS = 8
local SPINNER_SPEED = 10
local PARTICLE_DURATION = 0.8
local PARTICLE_SPREAD = 0.45
local PARTICLE_MIN = 6
local PARTICLE_MAX = 20
local PARTICLE_PER_DIAMONDS = 5
local PILL_BUMP_DURATION = 0.2
local COUNT_SPEED = 6
local OVERLAY_ALPHA = 255 * 0.55
local BLUR_MIN_ALPHA = 0.3
local SECONDS_PER_HOUR = 3600
local SECONDS_PER_MINUTE = 60

local MAT_DIAMOND = Material("aeris/rewards/diamond.png", "smooth")
local MAT_CLOSE = Material("aeris/rewards/close.png", "smooth")
local MAT_POKEBALL = Material("aeris/rewards/pokeball.png", "smooth")
local MAT_CLOCK = Material("aeris/tagreward/clock.png", "smooth")
local MAT_CHECK = Material("aeris/tagreward/check.png", "smooth")
local MAT_STEAM = Material("aeris/tagreward/steam.png", "smooth")
local MAT_DISCORD = Material("aeris/tagreward/discord.png", "smooth")
local MAT_GRADIENT_UP = Material("vgui/gradient-u")

local cOverlay = Aeris:Color(11, 34, 82, 0)
local cBorder = Aeris:Color(92, 177, 253)
local cWindowBg = Aeris:Color(231, 242, 253)
local cNavy = Aeris:Color(11, 34, 82)
local cText = Aeris:Color(24, 40, 59)
local cGrey = Aeris:Color(79, 101, 128)
local cMuted = Aeris:Color(124, 146, 173)
local cBlue = Aeris:Color(36, 103, 249)
local cBlueHover = Aeris:Color(66, 128, 255)
local cBlueText = Aeris:Color(22, 119, 242)
local cAccent = Aeris:Color(28, 123, 236)
local cAccentDark = Aeris:Color(30, 92, 212)
local cCyan = Aeris:Color(0, 192, 232)
local cDiscord = Aeris:Color(76, 116, 247)
local cDiscordHover = Aeris:Color(96, 136, 255)
local cSoft = Aeris:Color(228, 238, 253)
local cCardBorder = Aeris:Color(0, 0, 0, 255 * 0.1)
local cButtonBorder = Aeris:Color(0, 0, 0, 255 * 0.2)
local cShadow = Aeris:Color(0, 0, 0, 255 * 0.25)
local cShadowStrong = Aeris:Color(0, 0, 0, 255 * 0.49)
local cBarTop = Aeris:Color(0, 192, 232)
local cBarBottom = Aeris:Color(28, 123, 236)
local cWatermark = Aeris:Color(11, 34, 82, 255 * 0.06)
local cShimmer = Aeris:Color(255, 255, 255, 255 * 0.45)
local cPulse = Aeris:Color(0, 192, 232, 0)
local cGlow = Aeris:Color(92, 177, 253, 0)
local cDim = Aeris:Color(255, 255, 255, 0)
local cParticle = Aeris:Color(255, 255, 255)

Aeris.TagReward.State = Aeris.TagReward.State or {
	endTime = 0,
	steam = false,
	linked = false,
	discord = false,
	discordName = "",
	linkPending = false
}

local State = Aeris.TagReward.State
local Config = Aeris.TagReward.Config

local vOverlay
local bActionPending = false
local flNextVerify = 0
local flSteamCopied = 0

local function Font(iSize, sWeight)
	return Aeris:Font(iSize + FONT_OFFSET, sWeight)
end

local function GetTextWidth(sText, sFont)
	surface.SetFont(sFont)

	return (surface.GetTextSize(sText))
end

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

local function EaseOutBack(fl)
	local flC1 = 1.70158
	local flC3 = flC1 + 1

	return 1 + flC3 * (fl - 1) ^ 3 + flC1 * (fl - 1) ^ 2
end

local function Progress(flStart, flDuration)
	return math.Clamp((RealTime() - flStart) / flDuration, 0, 1)
end

local function Approach(flValue, bTarget)
	return Lerp(math.min(1, FrameTime() * HOVER_SPEED), flValue or 0, bTarget and 1 or 0)
end

local function DrawMaterialCentered(mMat, x, y, w, h, cColor, flAngle)
	surface.SetMaterial(mMat)
	surface.SetDrawColor(cColor or color_white)
	surface.DrawTexturedRectRotated(x, y, w, h, flAngle or 0)
end

local function DrawGradientV(RNDX, iRadius, x, y, w, h, cTop, cBottom)
	RNDX.Draw(iRadius, x, y, w, h, cBottom)
	RNDX.DrawMaterial(iRadius, x, y, w, h, cTop, MAT_GRADIENT_UP)
end

local function GetRemaining()
	return math.max(0, State.endTime - CurTime())
end

local function FormatCountdown(flSeconds)
	local iSeconds = math.ceil(flSeconds)
	local iHours = math.floor(iSeconds / SECONDS_PER_HOUR)
	local iMinutes = math.floor(iSeconds % SECONDS_PER_HOUR / SECONDS_PER_MINUTE)
	local iRest = iSeconds % SECONDS_PER_MINUTE

	if iHours > 0 then
		return string.format("%d:%02d:%02d", iHours, iMinutes, iRest)
	end

	return string.format("%02d:%02d", iMinutes, iRest)
end

local function GetHourlyGain()
	local iSteam = State.steam and Config.SteamDiamonds or 0
	local iDiscord = State.discord and Config.DiscordDiamonds or 0

	return iSteam + iDiscord
end

local function GetSteamName()
	local ply = LocalPlayer()
	local sName = ply.SteamName and ply:SteamName() or ply:Nick()
	local iStart, iEnd = string.find(string.lower(sName), string.lower(Config.SteamTag), 1, true)
	if not iStart then return sName end

	local sStripped = string.sub(sName, 1, iStart - 1) .. string.sub(sName, iEnd + 1)
	sStripped = string.gsub(sStripped, "[%[%(]%s*[%]%)]", "")
	sStripped = string.gsub(sStripped, "^[%s|/%-]+", "")
	sStripped = string.gsub(sStripped, "[%s|/%-]+$", "")

	return sStripped
end

local function TruncateText(sText, sFont, iMaxW)
	if GetTextWidth(sText, sFont) <= iMaxW then return sText end

	while #sText > 1 and GetTextWidth(sText .. "…", sFont) > iMaxW do
		sText = string.sub(sText, 1, -2)
	end

	return sText .. "…"
end

local function WrapText(sText, sFont, iMaxW)
	local tLines = {}
	local sLine = ""

	for sWord in string.gmatch(sText, "%S+") do
		local sTry = sLine == "" and sWord or sLine .. " " .. sWord

		if sLine ~= "" and GetTextWidth(sTry, sFont) > iMaxW then
			table.insert(tLines, sLine)
			sLine = sWord
		else
			sLine = sTry
		end
	end

	table.insert(tLines, sLine)

	return tLines
end

local function DrawDashedRect(x, y, w, h, iRadius, iThickness, cColor)
	local iDash = RY(DASH_LENGTH)
	local iStep = iDash + RY(DASH_GAP)
	local flOffset = RealTime() * RY(DASH_SPEED) % iStep

	surface.SetDrawColor(cColor)

	for flPos = x + iRadius - iStep + flOffset, x + w - iRadius, iStep do
		local flStart = math.max(flPos, x + iRadius)
		local flLen = math.min(flPos + iDash, x + w - iRadius) - flStart
		if flLen <= 0 then continue end

		surface.DrawRect(flStart, y, flLen, iThickness)
		surface.DrawRect(flStart, y + h - iThickness, flLen, iThickness)
	end

	for flPos = y + iRadius - iStep + flOffset, y + h - iRadius, iStep do
		local flStart = math.max(flPos, y + iRadius)
		local flLen = math.min(flPos + iDash, y + h - iRadius) - flStart
		if flLen <= 0 then continue end

		surface.DrawRect(x, flStart, iThickness, flLen)
		surface.DrawRect(x + w - iThickness, flStart, iThickness, flLen)
	end
end

local function DrawSpinner(RNDX, x, y, iRadius, cColor)
	local flBase = RealTime() * SPINNER_SPEED
	local iAlpha = cColor.a

	for i = 1, SPINNER_DOTS do
		local flAngle = (i / SPINNER_DOTS) * math.pi * 2
		local flTrail = (flBase - i) % SPINNER_DOTS / SPINNER_DOTS

		cColor.a = iAlpha * (1 - flTrail)
		RNDX.DrawCircle(x + math.cos(flAngle) * iRadius, y + math.sin(flAngle) * iRadius, RY(5), cColor)
	end

	cColor.a = iAlpha
end

local function PaintHeader(RNDX)
	DrawGradientV(RNDX, RY(10), RY(CONTENT_X), RY(CONTENT_Y), RY(10), RY(HEADER_H), cBarTop, cBarBottom)

	local iTextX = RY(CONTENT_X + 28)
	local iTitleY = RY(CONTENT_Y + 27.5)
	draw.SimpleText("TAG REWARD", Font(52, "Bold"), iTextX, iTitleY, cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(
		"Affichez le tag Aeris et recevez des diamants toutes les heures",
		Font(18, "Bold"),
		iTextX,
		RY(CONTENT_Y + 72),
		cBlueText,
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER
	)
end

local function PaintBalance(self, RNDX, w)
	local iTarget = Aeris.Shop:GetDiamonds()

	if RealTime() >= (self.flCountFrom or 0) then
		self.flShownDiamonds = Lerp(math.min(1, FrameTime() * COUNT_SPEED), self.flShownDiamonds or iTarget, iTarget)
		if math.abs(self.flShownDiamonds - iTarget) < 0.5 then self.flShownDiamonds = iTarget end
	end

	local sAmount = Aeris:FormatMoney(math.Round(self.flShownDiamonds))
	local sLabelFont = Font(12, "Medium")
	local sAmountFont = Font(20, "Bold")
	local iTextW = math.max(GetTextWidth("Vos diamants", sLabelFont), GetTextWidth(sAmount, sAmountFont))

	local flBump = 1 + 0.1 * (1 - Progress(self.flPillBump or 0, PILL_BUMP_DURATION))
	local iPillW = (RY(14 + 30 + 10 + 20) + iTextW) * flBump
	local iPillH = RY(PILL_H) * flBump
	local iRight = w - RY(CONTENT_X + CLOSE_SIZE + 16)
	local iCY = RY(CONTENT_Y + PILL_H / 2)
	local iX = iRight - iPillW
	local iY = iCY - iPillH / 2

	RNDX.DrawShadows(iPillH / 2, iX, iY + RY(4), iPillW, iPillH, cShadow, RY(4), RY(8))
	RNDX.Draw(iPillH / 2, iX, iY, iPillW, iPillH, color_white)
	RNDX.DrawOutlined(iPillH / 2, iX, iY, iPillW, iPillH, cCardBorder, RY(1))

	local iIconX = iX + RY(14 + 15) * flBump
	DrawMaterialCentered(MAT_DIAMOND, iIconX, iCY, RY(30) * flBump, RY(26) * flBump)
	self.iPillIconX, self.iPillIconY = iIconX, iCY

	local iTextX = iX + RY(14 + 30 + 10) * flBump
	draw.SimpleText("Vos diamants", sLabelFont, iTextX, iCY - RY(12), cGrey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sAmount, sAmountFont, iTextX, iCY + RY(7), cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintWindow(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local iBorder = RY(BORDER)
	local bOldClip = DisableClipping(true)
	RNDX.DrawShadows(RY(35), 0, RY(10), w, h, cShadow, RY(20), RY(40))
	DisableClipping(bOldClip)

	RNDX.Draw(RY(35), 0, 0, w, h, cBorder)
	RNDX.Draw(RY(25), iBorder, iBorder, w - iBorder * 2, h - iBorder * 2, cWindowBg)

	local iScreenX, iScreenY = self:LocalToScreen(iBorder, iBorder)
	render.SetScissorRect(iScreenX, iScreenY, iScreenX + w - iBorder * 2, iScreenY + h - iBorder * 2, true)
		DrawMaterialCentered(MAT_POKEBALL, RY(WATERMARK_X), RY(WATERMARK_Y), RY(520), RY(520), cWatermark, RealTime() * 4)
	render.SetScissorRect(0, 0, 0, 0, false)

	PaintHeader(RNDX)
	PaintBalance(self, RNDX, w)

	draw.SimpleText(
		"Les diamants sont versés automatiquement, même menu fermé. Pour revenir ici, tapez !tag dans le chat.",
		Font(14, "SemiBold"),
		RY(CONTENT_X),
		RY(FOOTER_Y),
		cText,
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER
	)
end

local function PaintCloseButton(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	self.flHover = Approach(self.flHover, self:IsHovered())

	local bOldClip = DisableClipping(true)
	RNDX.DrawShadows(RY(13), 0, RY(4), w, h, cShadowStrong, RY(6), RY(12))
	DisableClipping(bOldClip)

	RNDX.Draw(RY(13), 0, 0, w, h, self.flHover > 0.5 and cBlueHover or cBlue)
	DrawMaterialCentered(MAT_CLOSE, w / 2, h / 2, RY(22), RY(22), color_white, -90 * self.flHover)
end

local function PaintCardBase(self, RNDX, w, h)
	local bOldClip = DisableClipping(true)
	local flHover = self.flHover
	RNDX.DrawShadows(RY(16), 0, RY(4 + CARD_LIFT * flHover), w, h, cShadow, RY(2 + 6 * flHover), RY(4 + 10 * flHover))
	DisableClipping(bOldClip)

	RNDX.Draw(RY(16), 0, 0, w, h, color_white)
	RNDX.DrawOutlined(RY(16), 0, 0, w, h, cCardBorder, RY(2))
end

local function PaintProgress(self, RNDX, x, y, w)
	local iBarH = RY(14)
	local flTarget = 1 - GetRemaining() / Config.Cooldown
	self.flBar = Lerp(math.min(1, FrameTime() * 4), self.flBar or 0, flTarget)

	RNDX.Draw(iBarH / 2, x, y, w, iBarH, cSoft)

	local iFillW = math.max(iBarH, w * self.flBar)
	DrawGradientV(RNDX, iBarH / 2, x, y, iFillW, iBarH, cBarTop, cAccent)

	local flShimmer = RealTime() % SHIMMER_PERIOD / SHIMMER_PERIOD
	local iShimmerX = x - RY(80) + (iFillW + RY(160)) * flShimmer
	local iScreenX, iScreenY = self:LocalToScreen(x, y)
	render.SetScissorRect(iScreenX, iScreenY, iScreenX + iFillW, iScreenY + iBarH, true)
		draw.NoTexture()
		surface.SetDrawColor(cShimmer)
		surface.DrawTexturedRectRotated(iShimmerX, y + iBarH / 2, RY(30), iBarH * 3, -20)
	render.SetScissorRect(0, 0, 0, 0, false)

	local flFlash = 1 - Progress(vOverlay.flPaidAt or 0, 0.8)
	if flFlash > 0 then
		cDim.a = 255 * 0.8 * flFlash
		RNDX.Draw(iBarH / 2, x, y, w, iBarH, cDim)
	end
end

local function PaintPayout(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	self.flHover = Approach(self.flHover, self:IsHovered())
	PaintCardBase(self, RNDX, w, h)

	local iCY = h / 2
	local iPad = RY(CARD_PAD)
	local flTick = math.sin(RealTime() * math.pi * 2) * 6

	RNDX.DrawCircle(iPad + RY(30), iCY, RY(60), cSoft)
	DrawMaterialCentered(MAT_CLOCK, iPad + RY(30), iCY, RY(30), RY(30), cNavy, flTick)

	local iTextX = RY(118)
	local sCountdown = FormatCountdown(GetRemaining())
	local sLabel = "PROCHAIN VERSEMENT DANS"
	draw.SimpleText(sLabel, Font(12, "Medium"), iTextX, RY(32.8), cGrey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sCountdown, Font(44, "Bold"), iTextX, RY(68.2), cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	self.flGain = Lerp(math.min(1, FrameTime() * COUNT_SPEED), self.flGain or 0, GetHourlyGain())
	local sGain = "+" .. math.Round(self.flGain)
	local sGainFont = Font(28, "Bold")
	local sLabelFont = Font(12, "Medium")
	local iRight = w - iPad
	local iGainW = math.max(GetTextWidth("GAIN PAR HEURE", sLabelFont), RY(38) + GetTextWidth(sGain, sGainFont))

	draw.SimpleText("GAIN PAR HEURE", sLabelFont, iRight, RY(40.2), cGrey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sGain, sGainFont, iRight, RY(68.2), cNavy, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local iIconX = iRight - GetTextWidth(sGain, sGainFont) - RY(8 + 15)
	DrawMaterialCentered(MAT_DIAMOND, iIconX, RY(68.2), RY(30), RY(26))
	self.iDiamondX, self.iDiamondY = iIconX, RY(68.2)

	local iBarX = RY(446)
	local iBarW = iRight - iGainW - RY(28) - iBarX
	PaintProgress(self, RNDX, iBarX, RY(38.6), iBarW)

	local iGain = GetHourlyGain()
	local sInfo = iGain > 0
		and string.format("Vous recevrez %d diamants si vos tags sont toujours affichés.", iGain)
		or "Affichez au moins un tag pour recevoir des diamants."
	local sInfoFont = Font(14, "SemiBold")
	sInfo = TruncateText(sInfo, sInfoFont, iBarW)
	draw.SimpleText(sInfo, sInfoFont, iBarX, RY(71), cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintBadge(self, RNDX, w, sText, cDot, bPulse)
	if self.sLastBadge ~= sText then
		if self.sLastBadge then self.flBadgePop = RealTime() end
		self.sLastBadge = sText
	end

	local sFont = Font(14, "Bold")
	local flScale = self.flBadgePop and EaseOutBack(Progress(self.flBadgePop, BADGE_POP_DURATION)) or 1
	local iBadgeW = (RY(14 + 10 + 8 + 14) + GetTextWidth(sText, sFont)) * flScale
	local iBadgeH = RY(32.8) * flScale
	local iX = w - RY(CARD_PAD) - iBadgeW
	local iCY = RY(60)

	RNDX.Draw(iBadgeH / 2, iX, iCY - iBadgeH / 2, iBadgeW, iBadgeH, cSoft)

	local iDotX = iX + RY(14 + 5) * flScale
	if bPulse then
		local flPulse = RealTime() % PULSE_DURATION / PULSE_DURATION
		cPulse.a = 255 * 0.6 * (1 - flPulse)
		RNDX.DrawCircle(iDotX, iCY, RY(10 + 14 * flPulse), cPulse)
	end

	RNDX.DrawCircle(iDotX, iCY, RY(10) * flScale, cDot)
	draw.SimpleText(sText, sFont, iX + RY(14 + 10 + 8) * flScale, iCY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintTagPill(self, RNDX, x, iCY, sTag, bActive)
	local sFont = Font(18, "Bold")
	local iPillW = GetTextWidth(bActive and sTag or "+ " .. sTag, sFont) + RY(32)
	local iPillH = RY(33.6)
	local iY = iCY - iPillH / 2

	if bActive then
		self.flGlow = (self.flGlow or 0) + FrameTime()
		cGlow.a = 255 * 0.35 * (math.sin(self.flGlow * 3) + 1) / 2
		RNDX.DrawShadows(iPillH / 2, x, iY, iPillW, iPillH, cGlow, RY(4), RY(10))
		RNDX.Draw(iPillH / 2, x, iY, iPillW, iPillH, color_white)
		RNDX.DrawOutlined(iPillH / 2, x, iY, iPillW, iPillH, cBorder, RY(2))
		draw.SimpleText(sTag, sFont, x + iPillW / 2, iCY, cNavy, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return iPillW
	end

	DrawDashedRect(x, iY, iPillW, iPillH, RY(8), RY(2), cMuted)
	draw.SimpleText("+ " .. sTag, sFont, x + iPillW / 2, iCY, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return iPillW
end

local function PaintCondition(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local tSpec = self.tSpec
	local bActive = tSpec.isActive()
	local iPad = RY(CARD_PAD)

	self.flHover = Approach(self.flHover, self:IsHovered() or self:IsChildHovered())
	PaintCardBase(self, RNDX, w, h)

	RNDX.DrawCircle(iPad + RY(30), RY(60), RY(60), tSpec.iconBg)
	local iIconW, iIconH = RY(tSpec.iconW), RY(tSpec.iconH)
	DrawMaterialCentered(tSpec.icon, iPad + RY(30), RY(60), iIconW, iIconH, color_white, 6 * self.flHover)

	local iTitleX = iPad + RY(76)
	draw.SimpleText(tSpec.title, Font(22, "Bold"), iTitleX, RY(50.8), cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(tSpec.reward, Font(12, "Medium"), iTitleX, RY(75.2), cGrey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local sBadge, cDot = tSpec.getBadge(bActive)
	PaintBadge(self, RNDX, w, sBadge, cDot, bActive)

	local sDescFont = Font(16, "Bold")
	self.tLines = self.tLines or WrapText(tSpec.desc, sDescFont, w - iPad * 2)
	for i, sLine in ipairs(self.tLines) do
		draw.SimpleText(sLine, sDescFont, iPad, RY(121.2 + 22.4 * (i - 1)), cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local iBoxY = RY(174.8)
	RNDX.Draw(RY(12), iPad, iBoxY, w - iPad * 2, RY(88), cWindowBg)
	local sLabelFont = Font(12, "Medium")
	draw.SimpleText(tSpec.previewLabel, sLabelFont, iPad + RY(20), RY(198), cGrey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local sNameFont = Font(20, "Bold")
	local iRowY = RY(230)
	local sName = TruncateText(tSpec.getName(), sNameFont, RY(260))
	local iNameW = GetTextWidth(sName, sNameFont)
	draw.SimpleText(sName, sNameFont, iPad + RY(20), iRowY, cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if tSpec.showPill() then
		PaintTagPill(self, RNDX, iPad + RY(30) + iNameW, iRowY, tSpec.tag, bActive)
	end

	if tSpec.paintFooter then tSpec.paintFooter(self, RNDX, w, bActive) end
end

local function PaintSteamFooter(self, RNDX, w, bActive)
	local iPad = RY(CARD_PAD)
	local iY = RY(BUTTON_Y)
	local iH = RY(BUTTON_H)
	local iBoxW = w - iPad * 2
	local sFont = Font(18, "Bold")

	self.flIncluded = Approach(self.flIncluded, bActive)
	if not bActive then return end

	RNDX.Draw(RY(12), iPad, iY, iBoxW, iH, cSoft)

	local sText = "Inclus dans le prochain versement"
	local iTextW = GetTextWidth(sText, sFont)
	local iStartX = w / 2 - (iTextW + RY(30)) / 2
	local flCheck = EaseOutBack(self.flIncluded)

	DrawMaterialCentered(MAT_CHECK, iStartX + RY(10), iY + iH / 2, RY(20) * flCheck, RY(20) * flCheck, cAccentDark)
	draw.SimpleText(sText, sFont, iStartX + RY(30), iY + iH / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintSteamButton(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX or State.steam then return end

	self.flHover = Approach(self.flHover, self:IsHovered())

	local bCopied = RealTime() < flSteamCopied
	local sText = bCopied and "Tag copié : collez-le dans votre pseudo" or "Copier le tag et ouvrir Steam"
	RNDX.Draw(RY(12), 0, -RY(2) * self.flHover, w, h, self.flHover > 0.5 and cBlueHover or cAccent)
	draw.SimpleText(sText, Font(18, "Bold"), w / 2, h / 2 - RY(2) * self.flHover, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function OnSteamClick()
	if State.steam then return end

	flSteamCopied = RealTime() + STEAM_COPIED_DURATION
	SetClipboardText(Config.SteamTag)
	gui.OpenURL(STEAM_EDIT_URL)
	Aeris:PlaySound("common_decide", 0.4)
end

local function GetDiscordButtonText()
	if not State.linked then
		return State.linkPending and "En attente de Discord…" or "Lier mon compte Discord", State.linkPending
	end

	if bActionPending then return "Vérification…", true end

	local flWait = flNextVerify - CurTime()
	if flWait > 0 then return string.format("Vérifier maintenant (%ds)", math.ceil(flWait)), false end

	return "Vérifier maintenant", false
end

local function PaintDiscordButton(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local sText, bBusy = GetDiscordButtonText()
	local bLink = not State.linked
	local bDisabled = bActionPending or (State.linked and flNextVerify > CurTime())

	self.flHover = Approach(self.flHover, self:IsHovered() and not bDisabled)
	self.flPress = Approach(self.flPress, self:IsDown())

	local flScale = 1 - 0.03 * self.flPress
	local iW, iH = w * flScale, h * flScale
	local x, y = (w - iW) / 2, (h - iH) / 2 - RY(2) * self.flHover

	local bOldClip = DisableClipping(true)
	RNDX.DrawShadows(RY(12), x, y + RY(4), iW, iH, cShadow, RY(4), RY(8 + 6 * self.flHover))
	DisableClipping(bOldClip)

	local cBg = bLink and (self.flHover > 0.5 and cDiscordHover or cDiscord) or color_white
	local cFg = bLink and color_white or cText
	if not bLink and self.flHover > 0.5 then
		cBg, cFg = cAccent, color_white
	end

	RNDX.Draw(RY(12), x, y, iW, iH, cBg)
	if not bLink then RNDX.DrawOutlined(RY(12), x, y, iW, iH, cButtonBorder, RY(1)) end

	local sFont = Font(20, "Bold")
	local iCX = w / 2
	if bBusy then
		local iTextW = GetTextWidth(sText, sFont)
		DrawSpinner(RNDX, iCX - iTextW / 2 - RY(4), y + iH / 2, RY(8), cFg)
		iCX = iCX + RY(14)
	end

	local cLabel = bDisabled and not bBusy and cMuted or cFg
	draw.SimpleText(sText, sFont, iCX, y + iH / 2, cLabel, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function OnDiscordClick()
	if bActionPending then return end

	if not State.linked then
		bActionPending = true
		net.Start("Aeris.TagReward:Link")
		net.SendToServer()
		Aeris:PlaySound("common_decide", 0.4)

		return
	end

	if flNextVerify > CurTime() then return end

	bActionPending = true
	flNextVerify = CurTime() + Config.VerifyCooldown
	net.Start("Aeris.TagReward:Verify")
	net.SendToServer()
	Aeris:PlaySound("common_decide", 0.4)
end

local tSteamSpec = {
	title = "PSEUDO STEAM",
	reward = string.format("+%d diamants / heure", Config.SteamDiamonds),
	desc = string.format("Ajoutez %s à votre pseudo Steam. Le tag est vérifié à chaque versement.", Config.SteamTag),
	previewLabel = "VOTRE PSEUDO STEAM",
	tag = Config.SteamTag,
	icon = MAT_STEAM,
	iconW = 28,
	iconH = 28,
	iconBg = cAccent,
	isActive = function() return State.steam end,
	getName = GetSteamName,
	showPill = function() return true end,
	getBadge = function(bActive)
		if bActive then return "ACTIF", cCyan end

		return "TAG ABSENT", cMuted
	end,
	paintFooter = PaintSteamFooter
}

local tDiscordSpec = {
	title = "TAG DISCORD",
	reward = string.format("+%d diamants / heure", Config.DiscordDiamonds),
	desc = string.format(
		"Liez votre compte Discord, puis affichez le tag de serveur %s sur votre profil.",
		Config.DiscordTag
	),
	previewLabel = "VOTRE PROFIL DISCORD",
	tag = Config.DiscordTag,
	icon = MAT_DISCORD,
	iconW = 28,
	iconH = 21,
	iconBg = cDiscord,
	isActive = function() return State.discord end,
	getName = function()
		if not State.linked then return "Compte non lié" end

		return State.discordName ~= "" and State.discordName or "Compte lié"
	end,
	showPill = function() return State.linked end,
	getBadge = function(bActive)
		if bActive then return "ACTIF", cCyan end
		if not State.linked then return "NON LIÉ", cMuted end

		return "TAG ABSENT", cMuted
	end
}

local function GetBezierPoint(tParticle, fl)
	local flInv = 1 - fl
	local x = flInv ^ 2 * tParticle.x0 + 2 * flInv * fl * tParticle.cx + fl ^ 2 * tParticle.x1
	local y = flInv ^ 2 * tParticle.y0 + 2 * flInv * fl * tParticle.cy + fl ^ 2 * tParticle.y1

	return x, y
end

local function PaintParticles(self)
	local tParticles = self.tParticles
	if not tParticles then return end

	for i = #tParticles, 1, -1 do
		local tParticle = tParticles[i]
		local flProgress = (RealTime() - tParticle.start) / PARTICLE_DURATION

		if flProgress >= 1 then
			table.remove(tParticles, i)
			self.vWindow.flPillBump = RealTime()
			Aeris:PlaySound("case_tick", 0.4, 90 + tParticle.index * 3)
		elseif flProgress > 0 then
			local x, y = GetBezierPoint(tParticle, EaseOutCubic(flProgress) ^ 1.5)
			local flSize = RY(34) * (1 - 0.4 * flProgress)

			DrawMaterialCentered(MAT_DIAMOND, x, y, flSize, flSize * 0.87, cParticle, tParticle.spin * flProgress)
		end
	end
end

local function SpawnParticles(iAmount)
	local vWindow = vOverlay.vWindow
	local vPayout = vOverlay.vPayout
	if not vWindow.iPillIconX or not vPayout.iDiamondX then return end

	local x0, y0 = vPayout:LocalToScreen(vPayout.iDiamondX, vPayout.iDiamondY)
	local x1, y1 = vWindow:LocalToScreen(vWindow.iPillIconX, vWindow.iPillIconY)
	local iCount = math.Clamp(math.floor(iAmount / PARTICLE_PER_DIAMONDS), PARTICLE_MIN, PARTICLE_MAX)

	vOverlay.tParticles = vOverlay.tParticles or {}

	for i = 1, iCount do
		table.insert(vOverlay.tParticles, {
			index = i,
			start = RealTime() + PARTICLE_SPREAD * (i - 1) / iCount,
			x0 = x0 + math.Rand(-RY(20), RY(20)),
			y0 = y0 + math.Rand(-RY(20), RY(20)),
			x1 = x1,
			y1 = y1,
			cx = (x0 + x1) / 2 + math.Rand(-RY(120), RY(120)),
			cy = math.min(y0, y1) - math.Rand(RY(60), RY(200)),
			spin = math.Rand(-360, 360)
		})
	end

	vWindow.flCountFrom = RealTime() + PARTICLE_DURATION
	vOverlay.flPaidAt = RealTime()
	Aeris:PlaySound("case_reward", 0.7)
end

local function AnimateCard(vCard, iIndex)
	local iX, iY = vCard:GetPos()
	local flStart = RealTime() + CARD_DELAY + CARD_STAGGER * iIndex

	vCard:SetAlpha(0)
	vCard.flHover = 0
	vCard.Think = function(self)
		local flProgress = Progress(flStart, CARD_DURATION)
		local flSlide = RY(CARD_SLIDE) * (1 - EaseOutBack(flProgress))

		self:SetAlpha(255 * EaseOutCubic(flProgress))
		self:SetPos(iX, iY + flSlide - RY(CARD_LIFT) * self.flHover)
	end
end

local function CreateCard(vWindow, x, y, w, h, fnPaint)
	local vCard = vWindow:Add("DPanel")
	vCard:SetPos(RY(x), RY(y))
	vCard:SetSize(RY(w), RY(h))
	vCard.Paint = fnPaint

	return vCard
end

local function CreateConditionCard(vWindow, x, tSpec, iIndex)
	local vCard = CreateCard(vWindow, x, CARDS_Y, CARD_W, CARD_H, PaintCondition)
	vCard.tSpec = tSpec
	AnimateCard(vCard, iIndex)

	return vCard
end

local function CreateCardButton(vCard, fnPaint, fnClick)
	local vButton = vCard:Add("DButton")
	vButton:SetText("")
	vButton:SetPos(RY(CARD_PAD), RY(BUTTON_Y))
	vButton:SetSize(RY(CARD_W - CARD_PAD * 2), RY(BUTTON_H))
	vButton.flHover = 0
	vButton.flPress = 0
	vButton.Paint = fnPaint
	vButton.DoClick = fnClick
	vButton.OnCursorEntered = function()
		Aeris:PlaySound("common_select", 0.4)
	end
end

local function CloseMenu()
	if not IsValid(vOverlay) or vOverlay.flCloseStart then return end

	vOverlay.flCloseStart = RealTime()
	vOverlay:SetMouseInputEnabled(false)
	vOverlay:SetKeyboardInputEnabled(false)
	Aeris:PlaySound("ccc/close", 0.5)
end

local function OverlayThink(self)
	local vWindow = self.vWindow
	local iTargetY = ScrH() / 2 - vWindow:GetTall() / 2

	if self.flCloseStart then
		local flProgress = Progress(self.flCloseStart, CLOSE_DURATION)
		self.flAlpha = 1 - EaseOutCubic(flProgress)
		vWindow:SetY(iTargetY + RY(OPEN_SLIDE) * EaseOutCubic(flProgress))
		vWindow:SetAlpha(255 * self.flAlpha)

		if flProgress >= 1 then self:Remove() end

		return
	end

	local flProgress = Progress(self.flOpenStart, OPEN_DURATION)
	self.flAlpha = EaseOutCubic(flProgress)
	vWindow:SetY(iTargetY + RY(OPEN_SLIDE) * (1 - EaseOutBack(flProgress)))
	vWindow:SetAlpha(255 * math.min(1, flProgress * 2))
end

local function PaintOverlay(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	if (self.flAlpha or 0) > BLUR_MIN_ALPHA then
		RNDX.Draw(0, 0, 0, w, h, color_white, RNDX.BLUR)
	end

	cOverlay.a = OVERLAY_ALPHA * (self.flAlpha or 0)
	RNDX.Draw(0, 0, 0, w, h, cOverlay)
end

function Aeris.TagReward:IsMenuOpen()
	return IsValid(vOverlay) and not vOverlay.flCloseStart
end

function Aeris.TagReward:OpenMenu()
	if self:IsMenuOpen() then return end
	if IsValid(vOverlay) then vOverlay:Remove() end

	vOverlay = vgui.Create("EditablePanel")
	vOverlay:SetSize(ScrW(), ScrH())
	vOverlay:MakePopup()
	vOverlay.flOpenStart = RealTime()
	vOverlay.flAlpha = 0
	vOverlay.Paint = PaintOverlay
	vOverlay.PaintOver = PaintParticles
	vOverlay.Think = OverlayThink

	local vWindow = vOverlay:Add("DPanel")
	vWindow:SetSize(RY(WINDOW_W), RY(WINDOW_H))
	vWindow:SetPos(ScrW() / 2 - vWindow:GetWide() / 2, ScrH())
	vWindow:SetAlpha(0)
	vWindow.flShownDiamonds = Aeris.Shop:GetDiamonds()
	vWindow.Paint = PaintWindow
	vOverlay.vWindow = vWindow

	local vClose = vWindow:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(RY(CLOSE_SIZE), RY(CLOSE_SIZE))
	vClose:SetPos(RY(WINDOW_W - CONTENT_X - CLOSE_SIZE), RY(CONTENT_Y))
	vClose.flHover = 0
	vClose.Paint = PaintCloseButton
	vClose.DoClick = CloseMenu

	local vPayout = CreateCard(vWindow, CONTENT_X, PAYOUT_Y, CONTENT_W, PAYOUT_H, PaintPayout)
	AnimateCard(vPayout, 0)
	vOverlay.vPayout = vPayout

	local vSteam = CreateConditionCard(vWindow, CONTENT_X, tSteamSpec, 1)
	CreateCardButton(vSteam, PaintSteamButton, OnSteamClick)

	local vDiscord = CreateConditionCard(vWindow, CONTENT_X + CARD_W + CARD_GAP, tDiscordSpec, 2)
	CreateCardButton(vDiscord, PaintDiscordButton, OnDiscordClick)

	Aeris:PlaySound("gift/spawn", 0.6)
end

net.Receive("Aeris.TagReward:Sync", function()
	State.endTime = CurTime() + net.ReadUInt(32)
	State.steam = net.ReadBool()
	State.linked = net.ReadBool()
	State.discord = net.ReadBool()
	State.discordName = net.ReadString()
	State.linkPending = net.ReadBool()

	local bOpen = net.ReadBool()
	local iPaid = net.ReadUInt(16)
	bActionPending = false

	if iPaid > 0 and Aeris.TagReward:IsMenuOpen() then
		SpawnParticles(iPaid)
	end

	if bOpen then Aeris.TagReward:OpenMenu() end
end)

net.Receive("Aeris.TagReward:OpenURL", function()
	gui.OpenURL(net.ReadString())
end)

concommand.Add("aeris_tag", function()
	net.Start("Aeris.TagReward:Request")
	net.SendToServer()
end)

