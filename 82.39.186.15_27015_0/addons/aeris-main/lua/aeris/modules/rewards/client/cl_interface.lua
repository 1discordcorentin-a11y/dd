-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rewards/client/cl_interface.lua
local FONT_OFFSET = 5

local WINDOW_W = 1240
local WINDOW_H = 715
local BORDER = 10
local CONTENT_X = 68
local CONTENT_Y = 56
local HEADER_H = 83
local DAYS_Y = 167
local GRID_COLUMNS = 3
local CARD_W = 240
local CARD_H = 236
local CARD_GAP = 20
local CARD_PAD = 16
local CARD_TITLE_Y = 26.8
local BIG_X = 852
local BIG_W = 320
local BIG_H = 492
local BIG_PAD = 24
local CLOSE_SIZE = 56
local PILL_H = 56
local WATERMARK_X = 1120
local WATERMARK_Y = 751

local OPEN_DURATION = 0.55
local OPEN_SLIDE = 70
local CLOSE_DURATION = 0.25
local CARD_DELAY = 0.15
local CARD_STAGGER = 0.06
local CARD_DURATION = 0.4
local CARD_SLIDE = 30
local HOVER_SPEED = 10
local CLAIM_POP_DURATION = 0.5
local PARTICLE_DURATION = 0.8
local PARTICLE_SPREAD = 0.45
local PARTICLE_MIN = 6
local PARTICLE_MAX = 20
local PARTICLE_PER_DIAMONDS = 5
local PILL_BUMP_DURATION = 0.2
local COUNT_SPEED = 6
local OVERLAY_ALPHA = 255 * 0.55
local BLUR_MIN_ALPHA = 0.3

local MAT_DIAMOND = Material("aeris/rewards/diamond.png", "smooth")
local MAT_DIAMOND_CLAIMED = Material("aeris/rewards/diamond_claimed.png", "smooth")
local MAT_DIAMOND_LOCKED = Material("aeris/rewards/diamond_locked.png", "smooth")
local MAT_DIAMOND_BIG = Material("aeris/rewards/diamond_big.png", "smooth")
local MAT_CHECK = Material("aeris/rewards/check.png", "smooth")
local MAT_LOCK = Material("aeris/rewards/lock.png", "smooth")
local MAT_CLOSE = Material("aeris/rewards/close.png", "smooth")
local MAT_POKEBALL = Material("aeris/rewards/pokeball.png", "smooth")
local MAT_RAYS = Material("aeris/rewards/rays.png", "smooth")
local MAT_GRADIENT_UP = Material("vgui/gradient-u")

local cOverlay = Aeris:Color(11, 34, 82, 0)
local cBorder = Aeris:Color(92, 177, 253)
local cWindowBg = Aeris:Color(231, 242, 253)
local cNavy = Aeris:Color(11, 34, 82)
local cNavyLocked = Aeris:Color(14, 40, 80)
local cBlue = Aeris:Color(36, 103, 249)
local cBlueHover = Aeris:Color(66, 128, 255)
local cBlueDark = Aeris:Color(30, 92, 212)
local cBlueText = Aeris:Color(22, 119, 242)
local cGrey = Aeris:Color(79, 101, 128)
local cStatusBg = Aeris:Color(228, 238, 253)
local cCardBorder = Aeris:Color(0, 0, 0, 255 * 0.1)
local cLockedBorder = Aeris:Color(0, 0, 0, 255 * 0.12)
local cLockedBg = Aeris:Color(254, 254, 254)
local cShadow = Aeris:Color(0, 0, 0, 255 * 0.25)
local cShadowStrong = Aeris:Color(0, 0, 0, 255 * 0.49)
local cBarTop = Aeris:Color(0, 192, 232)
local cBarBottom = Aeris:Color(28, 123, 236)
local cBigStatus = Aeris:Color(11, 34, 82, 255 * 0.35)
local cWatermark = Aeris:Color(11, 34, 82, 255 * 0.06)
local cRays = Aeris:Color(255, 255, 255, 255 * 0.16)
local cGlow = Aeris:Color(92, 177, 253, 0)
local cFlash = Aeris:Color(255, 255, 255, 0)
local cParticle = Aeris:Color(255, 255, 255)

Aeris.Rewards.State = Aeris.Rewards.State or {claimed = 0, canClaim = false}

local vOverlay
local bClaimPending = false
local tClaimAnim = {day = 0, time = 0}

local function Font(iSize, sWeight)
	return Aeris:Font(iSize + FONT_OFFSET, sWeight)
end

local function DrawCentered(sText, sFont, x, y, cColor)
	draw.SimpleText(sText, sFont, x, y, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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

local function Pulse(flSpeed)
	return (math.sin(RealTime() * flSpeed) + 1) / 2
end

local function GetReward(iDay)
	return Aeris.Rewards.Config.Days[iDay] or 0
end

local function GetDayState(iDay)
	local tState = Aeris.Rewards.State
	if iDay <= tState.claimed then return "claimed" end
	if tState.canClaim and iDay == tState.claimed + 1 then return "today" end

	local iBaseline = tState.canClaim and tState.claimed + 1 or tState.claimed

	return "locked", iDay - iBaseline
end

local function GetLockedLabel(iDaysAhead)
	if iDaysAhead <= 1 then return "DEMAIN" end

	return ("DANS %d JOURS"):format(iDaysAhead)
end

local function GetClaimPop(iDay)
	if tClaimAnim.day ~= iDay then return 1, 1 end

	local flProgress = Progress(tClaimAnim.time, CLAIM_POP_DURATION)

	return EaseOutBack(flProgress), flProgress
end

local function DrawGradientV(RNDX, iRadius, x, y, w, h, cTop, cBottom)
	RNDX.Draw(iRadius, x, y, w, h, cBottom)
	RNDX.DrawMaterial(iRadius, x, y, w, h, cTop, MAT_GRADIENT_UP)
end

local function DrawMaterialCentered(mMat, x, y, w, h, cColor)
	surface.SetMaterial(mMat)
	surface.SetDrawColor(cColor or color_white)
	surface.DrawTexturedRect(x - w / 2, y - h / 2, w, h)
end

local function DrawStrikeText(sText, sFont, x, y, cColor, flStrike)
	DrawCentered(sText, sFont, x, y, cColor)

	local iTextW = Argon:GetTextWidth(sText, sFont)
	surface.SetDrawColor(cColor)
	surface.DrawRect(x - iTextW / 2, y, iTextW * flStrike, RY(2))
end

local function GetCardLayout(flVisualH, flAmountH, flStatusH)
	local flTitleH = 21.6
	local flGap = (CARD_H - CARD_PAD * 2 - flTitleH - flVisualH - flAmountH - flStatusH) / 3
	local flVisualY = CARD_PAD + flTitleH + flGap
	local flAmountY = flVisualY + flVisualH + flGap + flAmountH / 2

	return flVisualY, flAmountY, CARD_H - CARD_PAD - flStatusH
end

local function PaintStatus(RNDX, w, flY, flH, sText, cBg, cText, cOutline)
	local iPad = RY(CARD_PAD)

	if cBg then
		RNDX.Draw(RY(12), iPad, RY(flY), w - iPad * 2, RY(flH), cBg)
	end

	if cOutline then
		RNDX.DrawOutlined(RY(12), iPad, RY(flY), w - iPad * 2, RY(flH), cOutline, RY(1))
	end

	DrawCentered(sText, Font(16, "Bold"), w / 2, RY(flY + flH / 2), cText)
end

local function PaintCardClaimed(self, RNDX, w, h)
	local flVisualY, flAmountY, flStatusY = GetCardLayout(74, 24, 39)
	local flPop, flProgress = GetClaimPop(self.iDay)
	local iCX = w / 2
	local iVisualX = iCX - RY(42)

	RNDX.Draw(RY(16), 0, 0, w, h, color_white)
	RNDX.DrawOutlined(RY(16), 0, 0, w, h, cCardBorder, RY(2))

	DrawCentered("JOUR " .. self.iDay, Font(18, "Bold"), iCX, RY(CARD_TITLE_Y), cGrey)

	DrawMaterialCentered(MAT_DIAMOND_CLAIMED, iCX, RY(flVisualY + 37), RY(84), RY(74))

	local flBadge = RY(52) * flPop
	local iBadgeX = iVisualX + RY(16 + 26)
	local iBadgeY = RY(flVisualY + 11 + 26)
	local iBadgeLeft = iBadgeX - flBadge / 2
	local iBadgeTop = iBadgeY - flBadge / 2
	RNDX.DrawShadows(flBadge / 2, iBadgeLeft, iBadgeTop + RY(4), flBadge, flBadge, cShadow, RY(4), RY(8))
	RNDX.DrawCircle(iBadgeX, iBadgeY, flBadge, color_white)
	RNDX.DrawCircle(iBadgeX, iBadgeY, flBadge - RY(8) * flPop, cBlue)
	DrawMaterialCentered(MAT_CHECK, iBadgeX, iBadgeY, RY(26) * flPop, RY(26) * flPop)

	local sAmount = GetReward(self.iDay) .. " diamants"
	DrawStrikeText(sAmount, Font(20, "Bold"), iCX, RY(flAmountY), cGrey, EaseOutCubic(flProgress))
	PaintStatus(RNDX, w, flStatusY, 39, "RÉCUPÉRÉ", cStatusBg, cBlueDark)

	if flProgress < 1 then
		cFlash.a = 255 * 0.8 * (1 - flProgress)
		RNDX.Draw(RY(16), 0, 0, w, h, cFlash)
	end
end

local function PaintTodayTag(RNDX, w)
	local sFont = Font(13, "Bold")
	local sText = "AUJOURD'HUI"
	local iTagW = Argon:GetTextWidth(sText, sFont) + RY(24)
	local iTagH = RY(23.6)
	local iTagX = w / 2 - iTagW / 2

	RNDX.Draw(RY(30), iTagX, -RY(18), iTagW, iTagH, cNavy)
	DrawCentered(sText, sFont, w / 2, -RY(18) + iTagH / 2, color_white)
end

local function PaintCardToday(self, RNDX, w, h)
	local flVisualY, flAmountY, flStatusY = GetCardLayout(80, 26.4, 44)
	local iCX = w / 2
	local flBob = math.sin(RealTime() * 2.5) * RY(4)

	local bOldClip = DisableClipping(true)
	cGlow.a = 255 * (0.25 + 0.35 * Pulse(3))
	RNDX.DrawShadows(RY(16), 0, 0, w, h, cGlow, RY(8 + 6 * Pulse(3)), RY(16))
	RNDX.DrawShadows(RY(16), 0, RY(4), w, h, cShadow, RY(4), RY(8))
	DisableClipping(bOldClip)

	RNDX.Draw(RY(16), 0, 0, w, h, color_white)
	RNDX.DrawOutlined(RY(16), 0, 0, w, h, cBlue, RY(3))

	DrawCentered("JOUR " .. self.iDay, Font(18, "Bold"), iCX, RY(CARD_TITLE_Y), cNavy)
	DrawMaterialCentered(MAT_DIAMOND, iCX, RY(flVisualY + 40) + flBob, RY(92), RY(80))
	DrawCentered(GetReward(self.iDay) .. " diamants", Font(22, "Bold"), iCX, RY(flAmountY), cNavy)

	local iPad = RY(CARD_PAD)
	local iLift = RY(2) * self.flHover
	local cButton = bClaimPending and cBlueDark or (self.flHover > 0.5 and cBlueHover or cBlue)
	RNDX.DrawShadows(RY(12), iPad, RY(flStatusY + 4) - iLift, w - iPad * 2, RY(44), cShadow, RY(4), RY(8))
	RNDX.Draw(RY(12), iPad, RY(flStatusY) - iLift, w - iPad * 2, RY(44), cButton)
	DrawCentered("RÉCUPÉRER", Font(18, "Bold"), iCX, RY(flStatusY + 22) - iLift, color_white)

	bOldClip = DisableClipping(true)
	PaintTodayTag(RNDX, w)
	DisableClipping(bOldClip)
end

local function PaintCardLocked(self, RNDX, w, h, iDaysAhead)
	local flVisualY, flAmountY, flStatusY = GetCardLayout(74, 24, 39)
	local iCX = w / 2
	local iVisualX = iCX - RY(42)

	RNDX.Draw(RY(16), 0, 0, w, h, cLockedBg)
	RNDX.DrawOutlined(RY(16), 0, 0, w, h, cLockedBorder, RY(2))

	DrawCentered("JOUR " .. self.iDay, Font(18, "Bold"), iCX, RY(CARD_TITLE_Y), cNavyLocked)
	DrawMaterialCentered(MAT_DIAMOND_LOCKED, iCX, RY(flVisualY + 37), RY(84), RY(74))

	local iBadgeX = iVisualX + RY(48 + 16)
	local iBadgeY = RY(flVisualY + 48 + 16)
	RNDX.DrawShadows(RY(16), iBadgeX - RY(16), iBadgeY - RY(12), RY(32), RY(32), cShadow, RY(4), RY(8))
	RNDX.DrawCircle(iBadgeX, iBadgeY, RY(32), color_white)
	DrawMaterialCentered(MAT_LOCK, iBadgeX, iBadgeY, RY(16), RY(16), cNavyLocked)

	DrawCentered(GetReward(self.iDay) .. " diamants", Font(20, "Bold"), iCX, RY(flAmountY), cNavyLocked)
	PaintStatus(RNDX, w, flStatusY, 39, GetLockedLabel(iDaysAhead), nil, cGrey, cCardBorder)
end

local function PaintCard(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local sState, iDaysAhead = GetDayState(self.iDay)
	self.flHover = Approach(self.flHover, sState == "today" and self:IsHovered())

	if sState == "claimed" then
		local bOldClip = DisableClipping(true)
		RNDX.DrawShadows(RY(16), 0, RY(4), w, h, cShadow, RY(2), RY(4))
		DisableClipping(bOldClip)

		PaintCardClaimed(self, RNDX, w, h)
	elseif sState == "today" then
		PaintCardToday(self, RNDX, w, h)
	else
		PaintCardLocked(self, RNDX, w, h, iDaysAhead)
	end
end

local function PaintBigStatus(self, RNDX, w, sState, iDaysAhead)
	local iPad = RY(BIG_PAD)
	local flStatusH = 49.6
	local iY = RY(BIG_H - BIG_PAD - flStatusH)
	local iH = RY(flStatusH)
	local sFont = Font(18, "Bold")

	if sState == "today" then
		local iLift = RY(2) * self.flHover
		RNDX.DrawShadows(RY(12), iPad, iY + RY(4) - iLift, w - iPad * 2, iH, cShadow, RY(4), RY(8))
		RNDX.Draw(RY(12), iPad, iY - iLift, w - iPad * 2, iH, color_white)
		DrawCentered("RÉCUPÉRER", sFont, w / 2, iY + iH / 2 - iLift, cBlueDark)

		return
	end

	local sText = sState == "claimed" and "RÉCUPÉRÉ" or GetLockedLabel(iDaysAhead)
	RNDX.Draw(RY(12), iPad, iY, w - iPad * 2, iH, cBigStatus)
	DrawCentered(sText, sFont, w / 2, iY + iH / 2, color_white)
end

local function PaintBigCard(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local sState, iDaysAhead = GetDayState(self.iDay)
	local bToday = sState == "today"
	local iCX = w / 2
	self.flHover = Approach(self.flHover, bToday and self:IsHovered())

	local bOldClip = DisableClipping(true)
	if bToday then
		cGlow.a = 255 * (0.35 + 0.4 * Pulse(3))
		RNDX.DrawShadows(RY(22), 0, 0, w, h, cGlow, RY(10 + 8 * Pulse(3)), RY(20))
	end
	RNDX.DrawShadows(RY(22), 0, RY(4), w, h, cShadow, RY(4), RY(8))
	DisableClipping(bOldClip)

	DrawGradientV(RNDX, RY(22), 0, 0, w, h, cBlue, cBlueDark)

	surface.SetMaterial(MAT_RAYS)
	surface.SetDrawColor(cRays)
	surface.DrawTexturedRectRotated(iCX, RY(250.5), RY(420), RY(420), RealTime() * (bToday and 20 or 8))

	RNDX.DrawOutlined(RY(22), 0, 0, w, h, cBorder, RY(3))

	local sTagFont = Font(13, "Bold")
	local iTagW = Argon:GetTextWidth("GROS LOT", sTagFont) + RY(24)
	RNDX.Draw(RY(30), iCX - iTagW / 2, RY(BIG_PAD), iTagW, RY(23.6), color_white)
	DrawCentered("GROS LOT", sTagFont, iCX, RY(BIG_PAD + 11.8), cBlueDark)
	DrawCentered("JOUR " .. self.iDay, Font(30, "ExtraBold"), iCX, RY(BIG_PAD + 31.6 + 18), color_white)

	local flBob = math.sin(RealTime() * 2) * RY(6)
	local flBreath = 1 + 0.04 * Pulse(2)
	DrawMaterialCentered(MAT_DIAMOND_BIG, iCX, RY(122.7 + 74) + flBob, RY(170) * flBreath, RY(148) * flBreath)

	DrawCentered(GetReward(self.iDay), Font(64, "ExtraBold"), iCX, RY(333.8), color_white)
	DrawCentered("DIAMANTS", Font(18, "Bold"), iCX, RY(376.6), color_white)

	PaintBigStatus(self, RNDX, w, sState, iDaysAhead)

	local flPop, flProgress = GetClaimPop(self.iDay)
	if flProgress < 1 then
		cFlash.a = 255 * 0.6 * (1 - flProgress) * flPop
		RNDX.Draw(RY(22), 0, 0, w, h, cFlash)
	end
end

local function PaintHeader(RNDX)
	DrawGradientV(RNDX, RY(10), RY(CONTENT_X), RY(CONTENT_Y), RY(10), RY(HEADER_H), cBarTop, cBarBottom)

	local iTextX = RY(CONTENT_X + 28)
	local sTitleFont = Font(52, "Bold")
	draw.SimpleText("RÉCOMPENSES", sTitleFont, iTextX, RY(CONTENT_Y + 27.5), cNavy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(
		"Connectez-vous chaque jour pour gagner des diamants",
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

	local sAmount = Aeris:FormatMoney(math.Round(self.flShownDiamonds or iTarget))
	local sLabelFont = Font(12, "Medium")
	local sAmountFont = Font(20, "Bold")
	local iTextW = math.max(Argon:GetTextWidth("Vos diamants", sLabelFont), Argon:GetTextWidth(sAmount, sAmountFont))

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
		surface.SetMaterial(MAT_POKEBALL)
		surface.SetDrawColor(cWatermark)
		surface.DrawTexturedRectRotated(RY(WATERMARK_X), RY(WATERMARK_Y), RY(520), RY(520), RealTime() * 4)
	render.SetScissorRect(0, 0, 0, 0, false)

	PaintHeader(RNDX)
	PaintBalance(self, RNDX, w)
end

local function PaintCloseButton(self, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	self.flHover = Approach(self.flHover, self:IsHovered())

	local bOldClip = DisableClipping(true)
	RNDX.DrawShadows(RY(13), 0, RY(4), w, h, cShadowStrong, RY(6), RY(12))
	DisableClipping(bOldClip)

	RNDX.Draw(RY(13), 0, 0, w, h, self.flHover > 0.5 and cBlueHover or cBlue)

	surface.SetMaterial(MAT_CLOSE)
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRectRotated(w / 2, h / 2, RY(22), RY(22), -90 * self.flHover)
end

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

			surface.SetMaterial(MAT_DIAMOND)
			surface.SetDrawColor(cParticle)
			surface.DrawTexturedRectRotated(x, y, flSize, flSize * 0.87, tParticle.spin * flProgress)
		end
	end
end

local function SpawnParticles(iDay)
	if not IsValid(vOverlay) then return end

	local vWindow = vOverlay.vWindow
	local vCard = vOverlay.tCards[iDay]
	if not IsValid(vWindow) or not IsValid(vCard) or not vWindow.iPillIconX then return end

	local x0, y0 = vCard:LocalToScreen(vCard:GetWide() / 2, vCard:GetTall() / 2)
	local x1, y1 = vWindow:LocalToScreen(vWindow.iPillIconX, vWindow.iPillIconY)
	local iCount = math.Clamp(math.floor(GetReward(iDay) / PARTICLE_PER_DIAMONDS), PARTICLE_MIN, PARTICLE_MAX)

	vOverlay.tParticles = vOverlay.tParticles or {}

	for i = 1, iCount do
		table.insert(vOverlay.tParticles, {
			index = i,
			start = RealTime() + PARTICLE_SPREAD * (i - 1) / iCount,
			x0 = x0 + math.Rand(-RY(30), RY(30)),
			y0 = y0 + math.Rand(-RY(30), RY(30)),
			x1 = x1,
			y1 = y1,
			cx = (x0 + x1) / 2 + math.Rand(-RY(200), RY(200)),
			cy = math.min(y0, y1) - math.Rand(RY(60), RY(220)),
			spin = math.Rand(-360, 360)
		})
	end

	vWindow.flCountFrom = RealTime() + PARTICLE_DURATION
end

local function AnimateCard(vCard, iIndex)
	local iX, iY = vCard:GetPos()
	local flDelay = CARD_DELAY + CARD_STAGGER * iIndex
	local flStart = RealTime() + flDelay

	vCard:SetAlpha(0)
	vCard.Think = function(self)
		local flProgress = Progress(flStart, CARD_DURATION)
		self:SetAlpha(255 * EaseOutCubic(flProgress))
		self:SetPos(iX, iY + RY(CARD_SLIDE) * (1 - EaseOutBack(flProgress)))

		if flProgress >= 1 then self.Think = nil end
	end
end

local function OnCardClick(self)
	if bClaimPending or GetDayState(self.iDay) ~= "today" then return end

	bClaimPending = true
	net.Start("Aeris.Rewards:Claim")
	net.SendToServer()
end

local function CreateCard(vWindow, iDay, x, y, w, h, fnPaint)
	local vCard = vWindow:Add("DButton")
	vCard:SetText("")
	vCard:SetPos(RY(x), RY(y))
	vCard:SetSize(RY(w), RY(h))
	vCard.iDay = iDay
	vCard.flHover = 0
	vCard.Paint = fnPaint
	vCard.DoClick = OnCardClick
	vCard.OnCursorEntered = function(self)
		local bClaimable = GetDayState(self.iDay) == "today"
		self:SetCursor(bClaimable and "hand" or "arrow")
		if bClaimable then Aeris:PlaySound("common_select", 0.4) end
	end

	return vCard
end

local function CreateCards(vWindow)
	local tCards = {}
	local iDays = #Aeris.Rewards.Config.Days

	for iDay = 1, iDays - 1 do
		local iColumn = (iDay - 1) % GRID_COLUMNS
		local iRow = math.floor((iDay - 1) / GRID_COLUMNS)
		local x = CONTENT_X + iColumn * (CARD_W + CARD_GAP)
		local y = DAYS_Y + iRow * (CARD_H + CARD_GAP)

		tCards[iDay] = CreateCard(vWindow, iDay, x, y, CARD_W, CARD_H, PaintCard)
		AnimateCard(tCards[iDay], iDay)
	end

	tCards[iDays] = CreateCard(vWindow, iDays, BIG_X, DAYS_Y, BIG_W, BIG_H, PaintBigCard)
	AnimateCard(tCards[iDays], iDays)

	return tCards
end

local function CloseRewards()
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

function Aeris.Rewards:HasPending()
	return self.State.canClaim
end

function Aeris.Rewards:OpenMenu()
	if IsValid(vOverlay) and not vOverlay.flCloseStart then return end
	if IsValid(vOverlay) then vOverlay:Remove() end
	if not Aeris.Shop:GetRoot() then Aeris.Shop:OpenShop() end

	vOverlay = Aeris.vMainFrame:Add("EditablePanel")
	vOverlay:SetSize(ScrW(), ScrH())
	vOverlay:MoveToFront()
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
	vClose.DoClick = CloseRewards

	vOverlay.tCards = CreateCards(vWindow)

	Aeris:PlaySound("gift/spawn", 0.6)
end

net.Receive("Aeris.Rewards:Sync", function()
	local tState = Aeris.Rewards.State
	tState.claimed = net.ReadUInt(4)
	tState.canClaim = net.ReadBool()

	local bOpen = net.ReadBool()
	local bJustClaimed = net.ReadBool()
	bClaimPending = false

	if bJustClaimed then
		tClaimAnim.day = tState.claimed
		tClaimAnim.time = RealTime()
		Aeris:PlaySound("case_reward", 0.7)
		SpawnParticles(tState.claimed)
	end

	if bOpen then
		Aeris.Rewards:OpenMenu()
	end
end)

concommand.Add("aeris_rewards", function()
	net.Start("Aeris.Rewards:Request")
	net.SendToServer()
end)

