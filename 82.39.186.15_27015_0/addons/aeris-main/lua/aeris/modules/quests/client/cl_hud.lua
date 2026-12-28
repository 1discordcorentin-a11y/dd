-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/cl_hud.lua
local Quests = Aeris.Quests
local CFG = Quests.Config

local CARD_W, CARD_H, GAUGE_H = 560, 104, 26
local CARD_TOP, LOW_CARD_TOP, CARD_GAP = 24, 194, 12
local RADIUS, PAD = 22, 16
local BADGE_SIZE, BADGE_RING, ICON_PAD = 72, 4, 8
local PIP_H, PIP_GAP = 10, 6
local KEYS_H, KEY_H, KEY_PAD, KEY_GAP = 44, 30, 9, 18
local TIME_DANGER = 30
local END_TIME, END_FADE = 7, 0.35
local END_ICON = 78
local PULSE_SPEED = 6
local FILL_SPEED = 6
local MARKER_HIDE = 150
local NPC_LIFT = Vector(0, 0, 95)
local FAIL_ICON = "aeris/close_icon.png"

local COLOR_TRACK = Color(11, 34, 82, 30)
local COLOR_DONE = Color(38, 166, 106)
local COLOR_DANGER = Color(229, 72, 77)
local COLOR_ALERT = Color(242, 140, 30)
local COLOR_COLD, COLOR_HOT = Color(92, 177, 253), Color(242, 90, 40)

local gauge = 0
local pips = {}
local ending

local function drawText(sText, iSize, sWeight, iX, iY, cText, iAlign)
	draw.SimpleText(sText, Aeris.HUD.Font(iSize, sWeight), iX, iY, cText, iAlign or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawPill(RNDX, sText, iRight, iCY, cBack, cText)
	local iW, iH = Argon:GetTextWidth(sText, Aeris.HUD.Font(14, "Bold")) + RY(22), RY(28)
	RNDX.Draw(iH / 2, iRight - iW, iCY - iH / 2, iW, iH, cBack)
	drawText(sText, 14, "Bold", iRight - iW / 2, iCY, cText, TEXT_ALIGN_CENTER)
end

local function drawPanel(RNDX, iW, iH, flOffset)
	local iFree = ScrW() - ((Aeris.HUD.iCardRight or 0) + RY(CARD_GAP)) * 2
	local iTop = iW <= iFree and CARD_TOP or LOW_CARD_TOP
	local iX, iY = (ScrW() - iW) / 2, RY(iTop) + (flOffset or 0)
	Quests.iCardInset = iTop - CARD_TOP + CARD_H + CARD_GAP
	RNDX.DrawShadows(RY(RADIUS), iX, iY, iW, iH, Aeris.HUD.Colors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(RADIUS), iX, iY, iW, iH, Aeris.HUD.Colors.Panel)

	return iX, iY
end

local function drawBadge(RNDX, sIcon, cRing, iX, iCY, iSize)
	local iIcon = iSize - RY(ICON_PAD) * 2
	RNDX.DrawCircle(iX + iSize / 2, iCY, iSize, Aeris.HUD.Colors.Surface)
	RNDX.DrawMaterial(0, iX + (iSize - iIcon) / 2, iCY - iIcon / 2, iIcon, iIcon, color_white, Argon:Material(sIcon))
	RNDX.DrawCircleOutlined(iX + iSize / 2, iCY, iSize, cRing, RY(BADGE_RING))
end

local function drawPips(RNDX, tRun, tQuest, iX, iY, iW)
	local iGap, iH = RY(PIP_GAP), RY(PIP_H)
	local cPip = tRun.ready and COLOR_DONE or tQuest.color
	local iPipW = (iW - iGap * (tQuest.goal - 1)) / tQuest.goal
	for iPip = 1, tQuest.goal do
		local iPipX = iX + (iPip - 1) * (iPipW + iGap)
		pips[iPip] = math.Approach(pips[iPip] or 0, iPip <= tRun.step and 1 or 0, FrameTime() * FILL_SPEED)
		RNDX.Draw(iH / 2, iPipX, iY, iPipW, iH, COLOR_TRACK)
		if pips[iPip] > 0 then RNDX.Draw(iH / 2, iPipX, iY, math.max(iPipW * pips[iPip], iH), iH, cPip) end
	end
end

local function drawGauge(RNDX, tKind, iX, iY, iW)
	local flLevel, cGauge = tKind.GetGauge()
	local iH = RY(PIP_H)
	gauge = Lerp(math.min(FrameTime() * FILL_SPEED * 2, 1), gauge, flLevel)
	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_TRACK)
	RNDX.Draw(iH / 2, iX, iY, math.max(iW * gauge, iH), iH, cGauge or COLOR_COLD:Lerp(COLOR_HOT, gauge))
end

local function drawKeys(RNDX, tQuest, iY)
	local sKeyFont, sTextFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(13, "Bold")
	local iH, iGap = RY(KEY_H), RY(KEY_GAP)
	local iW = iGap
	for _, tKey in ipairs(tQuest.keys) do
		tKey.keyW = Argon:GetTextWidth(tKey[1], sKeyFont) + RY(KEY_PAD) * 2
		tKey.w = tKey.keyW + RY(8) + Argon:GetTextWidth(tKey[2], sTextFont)
		iW = iW + tKey.w + iGap
	end

	local iX, iPanelH = (ScrW() - iW) / 2, RY(KEYS_H)
	RNDX.DrawShadows(iPanelH / 2, iX, iY, iW, iPanelH, Aeris.HUD.Colors.Shadow, RY(6), RY(16))
	RNDX.Draw(iPanelH / 2, iX, iY, iW, iPanelH, Aeris.HUD.Colors.Panel)
	iX = iX + iGap
	local iCY = iY + iPanelH / 2
	for _, tKey in ipairs(tQuest.keys) do
		RNDX.Draw(RY(9), iX, iCY - iH / 2, tKey.keyW, iH, Aeris.HUD.Colors.Brand)
		drawText(tKey[1], 12, "Bold", iX + tKey.keyW / 2, iCY, color_white, TEXT_ALIGN_CENTER)
		drawText(tKey[2], 13, "Bold", iX + tKey.keyW + RY(8), iCY, Aeris.HUD.Colors.Text)
		iX = iX + tKey.w + iGap
	end
end

local function drawLine(tRun, tQuest, tKind, iX, iY)
	if tRun.ready then return drawText(tQuest.back, 14, "Bold", iX, iY, COLOR_DONE) end

	local bAlert = tKind.IsAlert and tKind.IsAlert()
	local cLine = Aeris.HUD.Colors.Muted
	if bAlert then
		cLine = ColorAlpha(COLOR_ALERT, 200 + 55 * math.sin(RealTime() * PULSE_SPEED))
	end
	drawText(tKind.GetHint and tKind.GetHint() or tQuest.steps, 14, bAlert and "Bold" or "Medium", iX, iY, cLine)
end

local function drawRun(RNDX, tRun)
	local tQuest, tKind = CFG.List[tRun.id], Quests.Kinds[tRun.id]
	local bGauge = tKind.GetGauge ~= nil and not tRun.ready
	local iExtra = bGauge and GAUGE_H or 0
	local iW, iH = RY(CARD_W), RY(CARD_H + iExtra)
	local iX, iY = drawPanel(RNDX, iW, iH)
	Quests.iCardInset = Quests.iCardInset + iExtra + (tRun.ready and 0 or KEYS_H + CARD_GAP)
	local iBadge = RY(BADGE_SIZE)
	drawBadge(RNDX, tQuest.icon, tRun.ready and COLOR_DONE or tQuest.color, iX + RY(PAD), iY + iH / 2, iBadge)

	local iTextX, iRight = iX + RY(PAD * 2) + iBadge, iX + iW - RY(PAD + 4)
	local iLeft = math.max(math.ceil(tRun.finish - CurTime()), 0)
	local bDanger = iLeft <= TIME_DANGER
	drawText(tQuest.title, 19, "Bold", iTextX, iY + RY(28), Aeris.HUD.Colors.Text)
	drawPill(RNDX, string.FormattedTime(iLeft, "%02i:%02i"), iRight, iY + RY(28),
		bDanger and COLOR_DANGER or Aeris.HUD.Colors.Surface, bDanger and color_white or Aeris.HUD.Colors.Brand)
	drawLine(tRun, tQuest, tKind, iTextX, iY + RY(56))
	drawText(tRun.step .. " / " .. tQuest.goal, 14, "Bold", iRight, iY + RY(56), Aeris.HUD.Colors.Text,
		TEXT_ALIGN_RIGHT)
	drawPips(RNDX, tRun, tQuest, iTextX, iY + RY(76), iRight - iTextX)
	if bGauge then drawGauge(RNDX, tKind, iTextX, iY + RY(76 + GAUGE_H - 4), iRight - iTextX) end
	if not tRun.ready then drawKeys(RNDX, tQuest, iY + iH + RY(CARD_GAP)) end
end

local function getMarker(tRun)
	local tQuest = CFG.List[tRun.id]
	if tRun.ready then return Quests:GetPlace(tRun.id).pos + NPC_LIFT, tQuest.npc, COLOR_DONE end

	local tKind = Quests.Kinds[tRun.id]
	if not tKind.GetMarker then return end

	local vMarker, sLabel = tKind.GetMarker()

	return vMarker, sLabel or tQuest.marker, tQuest.color
end

local function drawMarker(tRun)
	local vMarker, sLabel, cMarker = getMarker(tRun)
	if not vMarker then return end

	local flDistance = LocalPlayer():GetPos():Distance(vMarker)
	if flDistance > MARKER_HIDE then Aeris.HUD.DrawMarker(vMarker, sLabel, flDistance, cMarker) end
end

function Quests:ShowEnd(sId, bSuccess, bReward, iXP, iMoney)
	ending = {
		quest = CFG.List[sId],
		success = bSuccess,
		reward = bReward,
		gain = Aeris.Leveling:FormatReward(iXP, iMoney),
		start = RealTime(),
	}
	pips, gauge = {}, 0
	Aeris:PlaySound(bSuccess and "common_decide" or "message", 0.5)
	if bSuccess then
		surface.PlaySound("buttons/bell1.wav")
		self.FX.Burst(LocalPlayer():WorldSpaceCenter(), 70, ending.quest.color, 260)
		self.FX.Ring(LocalPlayer():GetPos(), 300, ending.quest.color, 1)
	end
end

local function getEnding(tEnding)
	local tQuest = tEnding.quest
	if not tEnding.success then return "Quête échouée", tQuest.title, FAIL_ICON, COLOR_DANGER end
	if not tEnding.reward then
		return "Quête réussie !", "+" .. tEnding.gain, tQuest.icon, COLOR_DONE
	end

	local tItem = Aeris.Items[tQuest.reward]
	local bIcon = tItem.icon and not tItem.model

	return "Récompense exclusive !", tItem.name, bIcon and tItem.icon or tQuest.icon, COLOR_DONE
end

local function drawEnding(RNDX)
	local flAge = RealTime() - ending.start
	if flAge > END_TIME then
		ending = nil

		return
	end

	local sTitle, sLine, sIcon, cRing = getEnding(ending)
	local flShown = math.ease.OutBack(math.Clamp(flAge / END_FADE, 0, 1))
		* math.Clamp((END_TIME - flAge) / END_FADE, 0, 1)
	local iIcon = RY(END_ICON)
	local iTextW = math.max(Argon:GetTextWidth(sTitle, Aeris.HUD.Font(20, "Bold")),
		Argon:GetTextWidth(sLine, Aeris.HUD.Font(16, "Medium")))
	local iW, iH = iTextW + iIcon + RY(PAD * 4), RY(CARD_H)
	local iX, iY = drawPanel(RNDX, iW, iH, (flShown - 1) * RY(CARD_H + CARD_TOP * 2))
	drawBadge(RNDX, sIcon, cRing, iX + RY(PAD), iY + iH / 2, iIcon)
	drawText(sTitle, 20, "Bold", iX + iIcon + RY(PAD * 2), iY + iH / 2 - RY(15), cRing)
	drawText(sLine, 16, "Medium", iX + iIcon + RY(PAD * 2), iY + iH / 2 + RY(16), Aeris.HUD.Colors.Text)
end

hook.Add("HUDPaint", "aeris/quests/draw", function()
	local RNDX = Argon.RNDX
	Quests.iCardInset = 0
	if not RNDX or Aeris.HUD.ShouldDraw() == false or IsValid(Aeris.NPC.vDialog) then return end

	local tRun = Quests.Run
	if tRun then
		drawMarker(tRun)

		return drawRun(RNDX, tRun)
	end
	if ending then drawEnding(RNDX) end
end)

