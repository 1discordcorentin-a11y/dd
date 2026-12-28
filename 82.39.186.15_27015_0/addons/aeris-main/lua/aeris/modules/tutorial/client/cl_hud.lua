-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tutorial/client/cl_hud.lua
local Tutorial = Aeris.Tutorial
local CFG = Tutorial.Config
local ACTIONS = Tutorial.ACTIONS
local STATES = Tutorial.STATES

local CARD_X, CARD_W = 40, 350
local TRAINER_Y, POKEMON_Y = 250, 196
local PARTY_GAP = 12
local PAD, RADIUS = 18, 22
local HEADER_H, TITLE_H, LINE_H, FOOTER_H = 50, 34, 28, 42
local KEY_H, KEY_PAD = 24, 8
local CHECK_SIZE, COIN_SIZE = 24, 24
local ROW_H = 32
local SUCCESS_TIME = 1.3
local ENDING_TIME = 25
local READ_RETRY = 1
local TITLE_SPACING = 0.1
local MARKER_LIFT = Vector(0, 0, 85)
local MARKER_HIDE_DISTANCE = 110
local MAT_CHECK = "aeris/rewards/check.png"
local MAT_COIN = "aeris/coin.png"

local COLOR_DONE = Color(38, 166, 106)
local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)
local COLOR_SKIPPED = Color(124, 146, 173, 255 * 0.6)

local function getPieces(sText)
	local tPieces = {}
	for sWord in string.gmatch(sText, "%S+") do
		local sBind, sSuffix = string.match(sWord, "^{(.+)}(%p*)$")
		tPieces[#tPieces + 1] = {text = sBind and Tutorial:GetKeyLabel(sBind) or sWord, key = sBind ~= nil}
		if sSuffix and sSuffix ~= "" then tPieces[#tPieces + 1] = {text = sSuffix, glued = true} end
	end

	return tPieces
end

local function getKeyWidth(sKey, sFont)
	return math.max(RY(KEY_H), Argon:GetTextWidth(sKey, sFont) + RY(KEY_PAD * 2))
end

local function layout(sText, sFont, sKeyFont, iMaxW)
	local tPieces = getPieces(sText)
	local iSpace = Argon:GetTextWidth(" ", sFont)
	local iX, iLine = 0, 1
	for _, tPiece in ipairs(tPieces) do
		tPiece.w = tPiece.key and getKeyWidth(tPiece.text, sKeyFont) or Argon:GetTextWidth(tPiece.text, sFont)
		if tPiece.glued then
			iX = iX - iSpace + RY(2)
		elseif iX > 0 and iX + tPiece.w > iMaxW then
			iX, iLine = 0, iLine + 1
		end
		tPiece.x, tPiece.line = iX, iLine
		iX = iX + tPiece.w + iSpace
	end

	return tPieces, iLine
end

local function drawKey(RNDX, sKey, sFont, iX, iCY, iW)
	RNDX.Draw(RY(7), iX, iCY - RY(KEY_H) / 2, iW, RY(KEY_H), Aeris.HUD.Colors.Brand)
	draw.SimpleText(sKey, sFont, iX + iW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawPieces(RNDX, tPieces, sFont, sKeyFont, iX, iY)
	for _, tPiece in ipairs(tPieces) do
		local iCY = iY + RY(LINE_H) * (tPiece.line - 0.5)
		if tPiece.key then
			drawKey(RNDX, tPiece.text, sKeyFont, iX + tPiece.x, iCY, tPiece.w)
		else
			draw.SimpleText(tPiece.text, sFont, iX + tPiece.x, iCY, Aeris.HUD.Colors.Text, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
		end
	end
end

local function getStateColor(iState, bCurrent)
	if iState == STATES.Done then return COLOR_DONE end
	if iState == STATES.Skipped then return COLOR_SKIPPED end

	return bCurrent and Aeris.HUD.Colors.Brand or COLOR_TRACK
end

local function drawBar(RNDX, iX, iY, iW, iState, bCurrent, iReadTime)
	if not bCurrent or not iReadTime then
		return RNDX.Draw(RY(3), iX, iY, iW, RY(6), getStateColor(iState, bCurrent))
	end

	RNDX.Draw(RY(3), iX, iY, iW, RY(6), COLOR_TRACK)
	RNDX.Draw(RY(3), iX, iY, iW * math.min(Tutorial.ReadTime / iReadTime, 1), RY(6), Aeris.HUD.Colors.Brand)
end

local function drawHeader(RNDX, iX, iY, iW, iCurrent, iReadTime)
	local iTotal = #Tutorial.States
	local sFont = Aeris.HUD.Font(10, "Bold")
	Aeris.HUD.DrawSpacedText("TUTORIEL", sFont, iX, iY + RY(12), Aeris.HUD.Colors.Muted, TITLE_SPACING)
	draw.SimpleText(iCurrent .. " / " .. iTotal, sFont, iX + iW, iY + RY(12), Aeris.HUD.Colors.Brand, TEXT_ALIGN_RIGHT)

	local iGap = RY(5)
	local iBarW = (iW - iGap * (iTotal - 1)) / iTotal
	for iStep, iState in ipairs(Tutorial.States) do
		local iBarX = iX + (iStep - 1) * (iBarW + iGap)
		drawBar(RNDX, iBarX, iY + RY(36), iBarW, iState, iStep == iCurrent, iReadTime)
	end
end

local function getCardY()
	local vStaff = Aeris.Admin.vMainMenu
	if IsValid(vStaff) then return vStaff:GetY() + vStaff:GetTall() + RY(PARTY_GAP) end
	if #Aeris.Party.Members > 0 and Aeris.Party.iHudBottom then return Aeris.Party.iHudBottom + RY(PARTY_GAP) end

	return RY(LocalPlayer():GetCharacterType() == "trainer" and TRAINER_Y or POKEMON_Y)
end

local function drawPanel(RNDX, iH)
	local iX, iY, iW = RY(CARD_X), getCardY(), RY(CARD_W)
	RNDX.DrawShadows(RY(RADIUS), iX, iY, iW, iH, Aeris.HUD.Colors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(RADIUS), iX, iY, iW, iH, Aeris.HUD.Colors.Panel)

	return iX + RY(PAD), iY, iW - RY(PAD * 2)
end

local function drawCheck(RNDX, iX, iCY)
	local iSize, iIcon = RY(CHECK_SIZE), RY(CHECK_SIZE * 0.6)
	RNDX.DrawCircle(iX + iSize / 2, iCY, iSize, COLOR_DONE)
	RNDX.DrawMaterial(0, iX + (iSize - iIcon) / 2, iCY - iIcon / 2, iIcon, iIcon, color_white, Argon:Material(MAT_CHECK))
end

local function drawTitle(RNDX, sTitle, iX, iY, bDone)
	local iCY = iY + RY(TITLE_H) / 2
	if bDone then
		drawCheck(RNDX, iX, iCY)
		iX = iX + RY(CHECK_SIZE + 10)
	end
	draw.SimpleText(sTitle, Aeris.HUD.Font(17, "Bold"), iX, iCY, bDone and COLOR_DONE or Aeris.HUD.Colors.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawFooter(RNDX, iX, iY, iW, sText)
	local sFont = Aeris.HUD.Font(11, "Bold")
	local sKey = Tutorial:GetKeyLabel("aeris_tutorial_key")
	local iKeyW = getKeyWidth(sKey, sFont)
	local iCY = iY + RY(FOOTER_H) / 2
	RNDX.Draw(0, iX, iY, iW, math.max(1, RY(1)), COLOR_TRACK)
	drawKey(RNDX, sKey, sFont, iX, iCY, iKeyW)
	draw.SimpleText(sText, Aeris.HUD.Font(11, "Medium"), iX + iKeyW + RY(10), iCY, Aeris.HUD.Colors.Muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawStep(RNDX, iStep, tStep, bDone)
	local sFont, sKeyFont = Aeris.HUD.Font(13, "Medium"), Aeris.HUD.Font(11, "Bold")
	local tPieces, iLines = layout(tStep.text, sFont, sKeyFont, RY(CARD_W - PAD * 2))
	local iFooterY = RY(HEADER_H + TITLE_H + LINE_H * iLines + 10)
	local iX, iY, iW = drawPanel(RNDX, iFooterY + RY(FOOTER_H))

	drawHeader(RNDX, iX, iY, iW, iStep, not bDone and tStep.read)
	drawTitle(RNDX, tStep.title, iX, iY + RY(HEADER_H), bDone)
	drawPieces(RNDX, tPieces, sFont, sKeyFont, iX, iY + RY(HEADER_H + TITLE_H))
	drawFooter(RNDX, iX, iY + iFooterY, iW, "Passer ou arrêter")
end

local function drawDiscovery(RNDX, tDiscovery, iX, iCY, iW)
	local sFont = Aeris.HUD.Font(11, "Bold")
	local sLabel = tDiscovery.bind and Tutorial:GetKeyLabel(tDiscovery.bind) or tDiscovery.place
	local iLabelW = getKeyWidth(sLabel, sFont)
	local iLabelX = iX + iW - iLabelW
	draw.SimpleText(tDiscovery.title, Aeris.HUD.Font(13, "Medium"), iX, iCY, Aeris.HUD.Colors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	if tDiscovery.bind then return drawKey(RNDX, sLabel, sFont, iLabelX, iCY, iLabelW) end

	RNDX.Draw(RY(7), iLabelX, iCY - RY(KEY_H) / 2, iLabelW, RY(KEY_H), Aeris.HUD.Colors.Surface)
	draw.SimpleText(sLabel, sFont, iLabelX + iLabelW / 2, iCY, Aeris.HUD.Colors.Brand, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function drawEnding(RNDX, tEnding)
	local iListY = RY(PAD + TITLE_H + LINE_H)
	local iFooterY = iListY + RY(ROW_H * #tEnding.list + 8)
	local iX, iY, iW = drawPanel(RNDX, iFooterY + RY(FOOTER_H))

	drawTitle(RNDX, "Tutoriel terminé !", iX, iY + RY(PAD - 4), true)
	draw.SimpleText("Il te reste à découvrir :", Aeris.HUD.Font(12, "Medium"), iX, iY + RY(PAD + TITLE_H + LINE_H / 2),
		Aeris.HUD.Colors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	for iRow, tDiscovery in ipairs(tEnding.list) do
		drawDiscovery(RNDX, tDiscovery, iX, iY + iListY + RY(ROW_H) * (iRow - 0.5), iW)
	end

	drawFooter(RNDX, iX, iY + iFooterY, iW, "Relire cette liste")
	if tEnding.reward == 0 then return end

	local iCoin, iCY = RY(COIN_SIZE), iY + iFooterY + RY(FOOTER_H) / 2
	RNDX.DrawMaterial(0, iX + iW - iCoin, iCY - iCoin / 2, iCoin, iCoin, color_white, Argon:Material(MAT_COIN))
	draw.SimpleText("+" .. Aeris:FormatMoney(tEnding.reward), Aeris.HUD.Font(14, "Bold"), iX + iW - iCoin - RY(6), iCY,
		COLOR_DONE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawMarker(tStep)
	local vTarget = Tutorial.vTarget
	if not vTarget or not tStep.marker then return end

	local fDistance = LocalPlayer():GetPos():Distance(vTarget)
	if fDistance < MARKER_HIDE_DISTANCE then return end

	Aeris.HUD.DrawMarker(vTarget + MARKER_LIFT, tStep.marker, fDistance, Aeris.HUD.Colors.Brand)
end

local function countReading(iStep, iReadTime)
	if vgui.CursorVisible() then return end

	Tutorial.ReadTime = Tutorial.ReadTime + RealFrameTime()
	if Tutorial.ReadTime < iReadTime then return end

	Tutorial.ReadTime = iReadTime - READ_RETRY
	Tutorial:SendAction(ACTIONS.Read, iStep)
end

hook.Add("HUDPaint", "aeris/tutorial/draw", function()
	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local tEnding = Tutorial.Ending
	if tEnding and tEnding.shown < ENDING_TIME then
		if not vgui.CursorVisible() then tEnding.shown = tEnding.shown + RealFrameTime() end

		return drawEnding(RNDX, tEnding)
	end

	local iStep, tStep = Tutorial:GetCurrent()
	if not iStep then return end

	local tSuccess = Tutorial.Success
	if tSuccess and RealTime() - tSuccess.at < SUCCESS_TIME then
		return drawStep(RNDX, tSuccess.step, CFG.List[CFG.Order[Tutorial.Kind][tSuccess.step]], true)
	end

	if tStep.read then countReading(iStep, tStep.read) end
	drawMarker(tStep)
	drawStep(RNDX, iStep, tStep, false)
end)

