-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/precache/client/cl_interface.lua
local CFG = Aeris.Precache.Config
local COLORS = CFG.Colors

local RY = function(x) return ScrH() * (x / 1080) end
local RealTime = RealTime
local FrameTime = FrameTime
local math_Clamp = math.Clamp

local LEFT, CENTER, RIGHT = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TOP, BOTTOM = TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

local MAT_GRADIENT_H = Material("gui/gradient")
local MAT_GRADIENT_V = Material("gui/gradient_down")

local MATERIALS = {}
for sKey, sPath in pairs(CFG.Materials) do
	MATERIALS[sKey] = Material(sPath, "smooth mips")
end

local PANEL_W, PANEL_H = 1180, 736
local DONE_W, DONE_H = 760, 603
local BORDER = 10
local PAD_X, PAD_Y = 56, 48
local CONTENT_W = PANEL_W - BORDER * 2 - PAD_X * 2
local CARD_W, CARD_H, CARD_GAP = (CONTENT_W - 16) / 2, 92, 16
local FOOTER_Y = 546
local STAT_GAP = 12
local BUBBLE_COUNT = 26

local ANIM = {
	background = 0.5,
	panel = 0.6,
	header = 0.15,
	progress = 0.25,
	cards = 0.35,
	cardStagger = 0.07,
	footer = 0.6,
	element = 0.45,
	morph = 0.7,
	close = 0.35
}

local STATUS = {
	scan = {text = "Analyse", bg = COLORS.track, fg = COLORS.link},
	waiting = {text = "En attente", bg = COLORS.white, fg = COLORS.text, outline = true},
	active = {text = "En cours", bg = COLORS.track, fg = COLORS.link},
	done = {text = "Terminé", bg = COLORS.brandStrong, fg = COLORS.white}
}

local scratch = Color(255, 255, 255)

local function A(cColor, flAlpha)
	scratch.r, scratch.g, scratch.b = cColor.r, cColor.g, cColor.b
	scratch.a = cColor.a * flAlpha

	return scratch
end

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

local function EaseOutBack(fl)
	local c1 = 1.70158
	local c3 = c1 + 1

	return 1 + c3 * (fl - 1) ^ 3 + c1 * (fl - 1) ^ 2
end

local function Progress(flTime, flDelay, flDuration)
	return math_Clamp((flTime - flDelay) / (flDuration or ANIM.element), 0, 1)
end

local function Reveal(flTime, flDelay)
	local fl = EaseOutCubic(Progress(flTime, flDelay))

	return fl, RY(24) * (1 - fl)
end

local function FormatNumber(iValue)
	return string.Comma(math.floor(iValue), ".")
end

local function FormatDuration(flSeconds)
	local iSeconds = math.max(0, math.ceil(flSeconds))

	return string.format("%d:%02d", math.floor(iSeconds / 60), iSeconds % 60)
end

local function Font(iSize, sWeight)
	return Aeris:Font(iSize + 5, sWeight)
end

local function DrawCard(RNDX, iX, iY, iW, iH, flRadius, cFill, flAlpha)
	local old = DisableClipping(true)
	RNDX.Draw(flRadius, iX, iY + RY(4), iW, iH, A(COLORS.shadow, flAlpha))
	DisableClipping(old)
	RNDX.Draw(flRadius, iX, iY, iW, iH, A(cFill, flAlpha))
	RNDX.DrawOutlined(flRadius, iX, iY, iW, iH, A(COLORS.cardBorder, flAlpha), RY(2))
end

local function DrawIcon(RNDX, sIcon, iCX, iCY, iSize, cColor, flAlpha)
	local mIcon = MATERIALS[sIcon]
	if not mIcon then return end

	RNDX.DrawMaterial(0, iCX - iSize / 2, iCY - iSize / 2, iSize, iSize, A(cColor, flAlpha), mIcon)
end

local function DrawBackground(RNDX, vFrame, w, h, flAlpha)
	surface.SetDrawColor(A(COLORS.gradientBottom, flAlpha))
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(MAT_GRADIENT_H)
	surface.SetDrawColor(A(COLORS.gradientTop, flAlpha))
	surface.DrawTexturedRect(0, 0, w, h)
	surface.SetMaterial(MAT_GRADIENT_V)
	surface.SetDrawColor(A(COLORS.gradientTop, flAlpha * 0.6))
	surface.DrawTexturedRect(0, 0, w, h)

	local flTime = RealTime()

	if MATERIALS.pokeball then
		surface.SetMaterial(MATERIALS.pokeball)
		surface.SetDrawColor(A(COLORS.white, flAlpha * 0.12))
		surface.DrawTexturedRectRotated(w - RY(290), h - RY(230), RY(1100), RY(1100), flTime * 4)
		surface.SetDrawColor(A(COLORS.white, flAlpha * 0.1))
		surface.DrawTexturedRectRotated(RY(120), RY(100), RY(520), RY(520), -flTime * 6)
	end

	for _, tBubble in ipairs(vFrame.tBubbles) do
		local flTravel = h + tBubble.size * 2
		local iY = h + tBubble.size - (tBubble.offset + flTime * tBubble.speed) % flTravel
		local iX = tBubble.x * w + math.sin(flTime * tBubble.sway + tBubble.offset) * RY(18)
		RNDX.DrawCircle(iX, iY, tBubble.size, A(COLORS.white, flAlpha * tBubble.alpha))
	end
end

local function DrawProgressBar(RNDX, vFrame, iX, iY, flAlpha)
	local iH = RY(28)
	local iInset = RY(4)
	local iW = RY(CONTENT_W)

	DrawCard(RNDX, iX, iY, iW, iH, RY(30), COLORS.white, flAlpha)

	local iFillMax = iW - iInset * 2
	local iFillW = iFillMax * vFrame.flShown
	if iFillW < iH - iInset * 2 then return end

	local iFillX, iFillY, iFillH = iX + iInset, iY + iInset, iH - iInset * 2
	RNDX.Draw(RY(30), iFillX, iFillY, iFillW, iFillH, A(COLORS.brandStrong, flAlpha))
	RNDX.DrawMaterial(RY(30), iFillX, iFillY, iFillW, iFillH, A(COLORS.cyan, flAlpha), MAT_GRADIENT_H)

	local iShineW = RY(160)
	local iShineX = iFillX - iShineW + (RealTime() * RY(520)) % (iFillW + iShineW)
	local iLeft = math.max(iFillX, iShineX)
	local iRight = math.min(iFillX + iFillW, iShineX + iShineW)
	if iRight - iLeft < iFillH then return end

	RNDX.Draw(RY(30), iLeft, iFillY, iRight - iLeft, iFillH, A(COLORS.white, flAlpha * 0.25))
end

local function GetCategoryStatus(tState, tCat, iIndex)
	if tState.phase == "scan" then return STATUS.scan end
	if tCat.loaded >= #tCat.items then return STATUS.done end
	if iIndex == tState.catIndex then return STATUS.active end

	return STATUS.waiting
end

local function DrawCategory(RNDX, vFrame, tCat, iIndex, iX, iY, iW, flAlpha)
	local tState = Aeris.Precache.State
	local tStatus = GetCategoryStatus(tState, tCat, iIndex)
	local iH = RY(CARD_H)

	DrawCard(RNDX, iX, iY, iW, iH, RY(16), COLORS.card, flAlpha)

	local flDone = vFrame.tCardDone[iIndex] or 0
	flDone = Lerp(FrameTime() * 8, flDone, tStatus == STATUS.done and 1 or 0)
	vFrame.tCardDone[iIndex] = flDone

	local iCX, iCY = iX + RY(22 + 28), iY + iH / 2
	local flPop = 1 + math.sin(flDone * math.pi) * 0.15
	local iCircle = RY(56) * flPop
	RNDX.DrawCircle(iCX, iCY, iCircle, A(COLORS.white, flAlpha))
	RNDX.DrawCircleOutlined(iCX, iCY, iCircle, A(COLORS.cardBorder, flAlpha), RY(2))
	RNDX.DrawCircle(iCX, iCY, iCircle * flDone, A(COLORS.brandStrong, flAlpha))
	DrawIcon(RNDX, tCat.icon, iCX, iCY, RY(26) * flPop, COLORS.ink:Lerp(COLORS.white, flDone), flAlpha)

	surface.SetFont(Font(13, "Bold"))
	local iPillTextW = surface.GetTextSize(tStatus.text)
	local iPillW, iPillH = iPillTextW + RY(24), RY(30)
	local iPillX = iX + iW - RY(20) - iPillW
	local iPillY = iCY - iPillH / 2
	RNDX.Draw(RY(30), iPillX, iPillY, iPillW, iPillH, A(tStatus.bg, flAlpha))
	if tStatus.outline then
		RNDX.DrawOutlined(RY(30), iPillX, iPillY, iPillW, iPillH, A(COLORS.buttonBorder, flAlpha), RY(1))
	end
	draw.SimpleText(tStatus.text, Font(13, "Bold"), iPillX + iPillW / 2, iCY, A(tStatus.fg, flAlpha), CENTER, CENTER)

	local iTextX = iX + RY(94)
	local iTextR = iPillX - RY(16)
	local iCount = tState.phase == "scan" and #tCat.items or tCat.loaded
	local sCount = FormatNumber(iCount) .. " / " .. FormatNumber(#tCat.items)
	draw.SimpleText(tCat.name, Font(18, "Bold"), iTextX, iY + RY(18), A(COLORS.textMenu, flAlpha), LEFT, TOP)
	draw.SimpleText(sCount, Font(14, "SemiBold"), iTextR, iY + RY(22), A(COLORS.text, flAlpha), RIGHT, TOP)

	local iBarY, iBarW = iY + RY(58), iTextR - iTextX
	local flTarget = #tCat.items > 0 and tCat.loaded / #tCat.items or 0
	if tState.phase ~= "scan" and #tCat.items == 0 then flTarget = 1 end

	tCat.flBar = Lerp(FrameTime() * 10, tCat.flBar or 0, flTarget)
	RNDX.Draw(RY(8), iTextX, iBarY, iBarW, RY(8), A(COLORS.track, flAlpha))
	if tCat.flBar * iBarW >= RY(8) then
		RNDX.Draw(RY(8), iTextX, iBarY, iBarW * tCat.flBar, RY(8), A(COLORS.brandStrong, flAlpha))
	end
end

local function GetCurrentLabel(vFrame, tState, iMaxW)
	if tState.phase == "scan" then return "Analyse des fichiers du serveur..." end

	local sCurrent = tState.current or "Préchargement terminé"
	if sCurrent == vFrame.sLastCurrent then return vFrame.sCurrentLabel end

	surface.SetFont(Font(14, "SemiBold"))
	local sLabel = sCurrent
	while #sLabel > 4 and surface.GetTextSize(sLabel) > iMaxW do
		sLabel = "..." .. string.sub(sLabel, 8)
	end

	vFrame.sLastCurrent = sCurrent
	vFrame.sCurrentLabel = sLabel

	return sLabel
end

local function DrawLoading(RNDX, vFrame, iPX, iPY, flAlpha)
	local tState = Aeris.Precache.State
	local flTime = vFrame.flTime
	local iCX, iCY = iPX + RY(BORDER + PAD_X), iPY + RY(BORDER + PAD_Y)
	local iCW = RY(CONTENT_W)

	local flA, iOff = Reveal(flTime, ANIM.header)
	flA = flA * flAlpha
	RNDX.Draw(RY(8), iCX, iCY + iOff, RY(8), RY(85), A(COLORS.brand, flA))
	RNDX.DrawMaterial(RY(8), iCX, iCY + iOff, RY(8), RY(85), A(COLORS.cyan, flA), MAT_GRADIENT_V)
	draw.SimpleText("CHARGEMENT", Font(52, "Bold"), iCX + RY(24), iCY + iOff - RY(4), A(COLORS.ink, flA), LEFT, TOP)
	draw.SimpleText("Préparation des ressources du serveur", Font(18, "Bold"), iCX + RY(24), iCY + iOff + RY(60),
		A(COLORS.link, flA), LEFT, TOP)

	local sPercent = math.floor(vFrame.flShown * 100) .. "%"
	local iSteps = #tState.categories
	local sStep = "Étape " .. math.min(tState.catIndex, iSteps) .. " / " .. iSteps
	draw.SimpleText(sPercent, Font(72, "Bold"), iCX + iCW, iCY + iOff - RY(10), A(COLORS.ink, flA), RIGHT, TOP)
	draw.SimpleText(sStep, Font(14, "SemiBold"), iCX + iCW, iCY + iOff + RY(68), A(COLORS.text, flA), RIGHT, TOP)

	flA, iOff = Reveal(flTime, ANIM.progress)
	flA = flA * flAlpha
	local iBarY = iCY + RY(117) + iOff
	DrawProgressBar(RNDX, vFrame, iCX, iBarY, flA)

	local flETA = Aeris.Precache:GetETA()
	local sETA = "Temps restant : " .. (flETA and FormatDuration(flETA) or "--:--")
	draw.SimpleText(GetCurrentLabel(vFrame, tState, iCW - RY(260)), Font(14, "SemiBold"), iCX, iBarY + RY(40),
		A(COLORS.text, flA), LEFT, TOP)
	draw.SimpleText(sETA, Font(14, "SemiBold"), iCX + iCW, iBarY + RY(40), A(COLORS.text, flA), RIGHT, TOP)

	local iGridY = iCY + RY(206)
	for iIndex, tCat in ipairs(tState.categories) do
		local flCardA, iCardOff = Reveal(flTime, ANIM.cards + (iIndex - 1) * ANIM.cardStagger)
		local iCol, iRow = (iIndex - 1) % 2, math.floor((iIndex - 1) / 2)
		local iX = iCX + iCol * RY(CARD_W + CARD_GAP)
		local iY = iGridY + iRow * RY(CARD_H + CARD_GAP) + iCardOff
		local bAlone = iCol == 0 and iIndex == #tState.categories
		DrawCategory(RNDX, vFrame, tCat, iIndex, iX, iY, bAlone and iCW or RY(CARD_W), flCardA * flAlpha)
	end

	flA, iOff = Reveal(flTime, ANIM.footer)
	flA = flA * flAlpha
	local iFootY = iCY + RY(FOOTER_Y) + iOff
	RNDX.Draw(0, iCX, iFootY, iCW, RY(2), A(COLORS.cardBorder, flA))

	local iTipCY = iFootY + RY(50)
	RNDX.DrawCircle(iCX + RY(20), iTipCY, RY(40), A(COLORS.brandStrong, flA))
	DrawIcon(RNDX, "tip", iCX + RY(20), iTipCY, RY(20), COLORS.white, flA)

	local tTips = CFG.Tips
	local flTipCycle = RealTime() / CFG.TipInterval
	local iTip = math.floor(flTipCycle) % #tTips + 1
	local flTipFade = math_Clamp(math.min(flTipCycle % 1, 1 - flTipCycle % 1) * CFG.TipInterval * 2, 0, 1)
	draw.SimpleText("Astuce : " .. tTips[iTip], Font(16, "Bold"), iCX + RY(52), iTipCY, A(COLORS.text, flA * flTipFade),
		LEFT, CENTER)
end

local function DrawDone(RNDX, vFrame, iPX, iPY, iPW, flAlpha)
	local tState = Aeris.Precache.State
	local flTime = vFrame.flDoneTime
	local iMidX = iPX + iPW / 2
	local iY0 = iPY + RY(BORDER + 56)

	local flPop = EaseOutBack(Progress(flTime, 0.1, 0.5))
	local iCircle = RY(112) * flPop
	local old = DisableClipping(true)
	RNDX.DrawCircle(iMidX, iY0 + RY(56) + RY(4), iCircle, A(COLORS.shadow, flAlpha))
	DisableClipping(old)
	RNDX.DrawCircle(iMidX, iY0 + RY(56), iCircle, A(COLORS.brandStrong, flAlpha))

	local flCheck = Progress(flTime, 0.35, 0.3)
	DrawIcon(RNDX, "check", iMidX, iY0 + RY(56), RY(56) * EaseOutBack(flCheck), COLORS.white, flAlpha * flCheck)

	local flA, iOff = Reveal(flTime, 0.3)
	flA = flA * flAlpha
	local sSummary = string.format("%s ressources préchargées en %s", FormatNumber(tState.total),
		FormatDuration(tState.duration or 0))
	draw.SimpleText("C'EST PRÊT", Font(52, "Bold"), iMidX, iY0 + RY(136) + iOff, A(COLORS.ink, flA), CENTER, TOP)
	draw.SimpleText(sSummary, Font(18, "Bold"), iMidX, iY0 + RY(200) + iOff, A(COLORS.link, flA), CENTER, TOP)

	local iStatsW = RY(DONE_W - BORDER * 2 - 112)
	local iStats = #tState.categories
	local iStatW = (iStatsW - RY(STAT_GAP) * (iStats - 1)) / iStats
	local iStatX = iMidX - iStatsW / 2
	for iIndex, tCat in ipairs(tState.categories) do
		local flStatA, iStatOff = Reveal(flTime, 0.4 + iIndex * 0.06)
		flStatA = flStatA * flAlpha
		local iX = iStatX + (iIndex - 1) * (iStatW + RY(STAT_GAP))
		local iY = iY0 + RY(254) + iStatOff
		RNDX.Draw(RY(16), iX, iY, iStatW, RY(86), A(COLORS.white, flStatA))
		RNDX.DrawOutlined(RY(16), iX, iY, iStatW, RY(86), A(COLORS.cardBorder, flStatA), RY(2))
		local iStatCX = iX + iStatW / 2
		draw.SimpleText(FormatNumber(#tCat.items), Font(22, "Bold"), iStatCX, iY + RY(14), A(COLORS.ink, flStatA), CENTER, TOP)
		draw.SimpleText(tCat.name, Font(14, "SemiBold"), iStatCX, iY + RY(50), A(COLORS.text, flStatA), CENTER, TOP)
	end

	local flLeft = math.max(0, CFG.DoneDelay - flTime)
	local sAuto = string.format("Fermeture automatique dans %d secondes", math.ceil(flLeft))
	flA = Reveal(flTime, 0.7) * flAlpha
	draw.SimpleText(sAuto, Font(14, "SemiBold"), iMidX, iY0 + RY(452), A(COLORS.text, flA), CENTER, TOP)
end

local function PaintButton(vButton, w, h, bPrimary, sText)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	vButton.flHover = Lerp(FrameTime() * 12, vButton.flHover or 0, vButton:IsHovered() and 1 or 0)
	local flLift = RY(2) * vButton.flHover

	local old = DisableClipping(true)
	RNDX.Draw(RY(12), 0, RY(4), w, h - RY(4), A(COLORS.shadow, 1))
	DisableClipping(old)

	if bPrimary then
		RNDX.Draw(RY(12), 0, -flLift, w, h - RY(4), COLORS.brandStrong:Lerp(COLORS.brand, vButton.flHover))
		draw.SimpleText(sText, Font(20, "Bold"), w / 2, (h - RY(4)) / 2 - flLift, COLORS.white, CENTER, CENTER)
		return
	end

	RNDX.Draw(RY(12), 0, -flLift, w, h - RY(4), COLORS.white:Lerp(COLORS.panel, vButton.flHover))
	RNDX.DrawOutlined(RY(12), 0, -flLift, w, h - RY(4), COLORS.buttonBorder, RY(1))
	draw.SimpleText(sText, Font(18, "Bold"), w / 2, (h - RY(4)) / 2 - flLift, COLORS.ink, CENTER, CENTER)
end

local function CreateButton(vFrame, sText, bPrimary, fnClick)
	local vButton = vFrame:Add("DButton")
	vButton:SetText("")
	vButton:SetAlpha(0)
	vButton.Paint = function(self, w, h)
		PaintButton(self, w, h, bPrimary, sText)
	end
	vButton.DoClick = function()
		Aeris:PlaySound("common_decide", 0.4)
		fnClick()
	end

	return vButton
end

local function GetPanelRect(vFrame)
	local w, h = vFrame:GetWide(), vFrame:GetTall()
	local flMorph = EaseOutCubic(vFrame.flMorph)
	local iPW = RY(Lerp(flMorph, PANEL_W, DONE_W))
	local iPH = RY(Lerp(flMorph, PANEL_H, DONE_H))

	local flIntro = EaseOutBack(Progress(vFrame.flTime, 0.05, ANIM.panel))
	local iPX = (w - iPW) / 2
	local iPY = (h - iPH) / 2 + RY(60) * (1 - flIntro)

	return iPX, iPY, iPW, iPH, math_Clamp(flIntro, 0, 1)
end

local function LayoutButtons(vFrame)
	local iPX, iPY, iPW, iPH, flIntro = GetPanelRect(vFrame)
	local vSkip, vPlay = vFrame.vSkip, vFrame.vPlay

	if IsValid(vSkip) then
		local iW, iH = RY(130), RY(52)
		local iX = iPX + iPW - RY(BORDER + PAD_X) - iW
		local iY = iPY + RY(BORDER + PAD_Y + FOOTER_Y + 26)
		local flReveal = Reveal(vFrame.flTime, ANIM.footer)
		vSkip:SetPos(iX, iY)
		vSkip:SetSize(iW, iH)
		vSkip:SetAlpha(255 * flReveal * flIntro * (1 - vFrame.flMorph))
		vSkip:SetVisible(vFrame.flMorph < 0.5)
	end

	if IsValid(vPlay) and vFrame.flDoneTime then
		local iW, iH = RY(DONE_W - BORDER * 2 - 112), RY(68)
		local flReveal, iOff = Reveal(vFrame.flDoneTime, 0.6)
		vPlay:SetPos(iPX + (iPW - iW) / 2, iPY + RY(BORDER + 56 + 364) + iOff)
		vPlay:SetSize(iW, iH)
		vPlay:SetAlpha(255 * flReveal)
		vPlay:SetVisible(true)
	end
end

local function CreateBubbles()
	local tBubbles = {}
	for i = 1, BUBBLE_COUNT do
		tBubbles[i] = {
			x = math.Rand(0, 1),
			size = RY(math.Rand(6, 22)),
			speed = RY(math.Rand(20, 70)),
			sway = math.Rand(0.3, 1.2),
			offset = math.Rand(0, 2000),
			alpha = math.Rand(0.08, 0.25)
		}
	end

	return tBubbles
end

function Aeris.Precache:CloseInterface()
	local vFrame = self.vFrame
	if not IsValid(vFrame) then
		self:Finish()
		return
	end

	if vFrame.bClosing then return end
	vFrame.bClosing = true

	vFrame:AlphaTo(0, ANIM.close, 0, function()
		if IsValid(vFrame) then vFrame:Remove() end
	end)
end

local function FrameThink(vFrame)
	local tState = Aeris.Precache.State
	if not tState then return end

	vFrame.flTime = vFrame.flTime + FrameTime()

	local flTarget = Aeris.Precache:GetProgress()
	if tState.phase == "done" then flTarget = 1 end

	vFrame.flShown = Lerp(FrameTime() * 6, vFrame.flShown, flTarget)

	if tState.phase == "done" and not vFrame.flDoneTime and vFrame.flShown > 0.995 then
		vFrame.flDoneTime = 0
		surface.PlaySound("garrysmod/save_load1.wav")
	end

	if vFrame.flDoneTime then
		vFrame.flDoneTime = vFrame.flDoneTime + FrameTime()
		vFrame.flMorph = math.min(1, vFrame.flMorph + FrameTime() / ANIM.morph)

		if vFrame.flDoneTime >= CFG.DoneDelay then
			Aeris.Precache:CloseInterface()
		end
	end

	LayoutButtons(vFrame)

	if not vFrame.bClosing then
		vFrame:MoveToFront()
	end
end

local function FramePaint(vFrame, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local flBg = EaseOutCubic(Progress(vFrame.flTime, 0, ANIM.background))
	DrawBackground(RNDX, vFrame, w, h, flBg)

	local iPX, iPY, iPW, iPH, flIntro = GetPanelRect(vFrame)
	local old = DisableClipping(true)
	RNDX.DrawShadows(RY(35), iPX, iPY, iPW, iPH, A(COLORS.shadow, flIntro), RY(20), RY(30))
	DisableClipping(old)
	RNDX.Draw(RY(35), iPX, iPY, iPW, iPH, A(COLORS.panelBorder, flIntro))
	RNDX.Draw(RY(25), iPX + RY(BORDER), iPY + RY(BORDER), iPW - RY(BORDER * 2), iPH - RY(BORDER * 2),
		A(COLORS.panel, flIntro))

	local flLoadingAlpha = flIntro * math_Clamp(1 - vFrame.flMorph * 2.5, 0, 1)
	if flLoadingAlpha > 0 then
		DrawLoading(RNDX, vFrame, iPX, iPY, flLoadingAlpha)
	end

	if vFrame.flDoneTime and vFrame.flMorph > 0.6 then
		DrawDone(RNDX, vFrame, iPX, iPY, iPW, 1)
	end

	local sNote = "Le préchargement évite les saccades en jeu. Il n'a lieu qu'à la connexion."
	draw.SimpleText(sNote, Font(14, "SemiBold"), w / 2, h - RY(32), A(COLORS.white, flBg), CENTER, BOTTOM)
end

function Aeris.Precache:OpenInterface()
	if IsValid(self.vFrame) then self.vFrame:Remove() end

	local vFrame = vgui.Create("EditablePanel")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:SetPos(0, 0)
	vFrame:MakePopup()
	vFrame:SetKeyboardInputEnabled(false)
	vFrame.flTime = 0
	vFrame.flShown = 0
	vFrame.flMorph = 0
	vFrame.tCardDone = {}
	vFrame.tBubbles = CreateBubbles()
	vFrame.Think = FrameThink
	vFrame.Paint = FramePaint
	vFrame.OnRemove = function()
		Aeris.Precache.vFrame = nil
		Aeris.Precache:Finish()
	end
	self.vFrame = vFrame

	if CFG.AllowSkip then
		vFrame.vSkip = CreateButton(vFrame, "Passer", false, function()
			Aeris.Precache:CloseInterface()
		end)
	end

	vFrame.vPlay = CreateButton(vFrame, "JOUER", true, function()
		Aeris.Precache:CloseInterface()
	end)
	vFrame.vPlay:SetVisible(false)
end

