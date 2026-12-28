-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/quiz.lua
Aeris.Academy.Quizzes = Aeris.Academy.Quizzes or {}

local Academy = Aeris.Academy
local UI = Academy.UI
local CFG = Academy.Config
local cColors = UI.Colors

local ANSWER_KEYS = {[KEY_1] = 1, [KEY_2] = 2, [KEY_3] = 3, [KEY_4] = 4}
local ANSWER_KEYS_PAD = {[KEY_PAD_1] = 1, [KEY_PAD_2] = 2, [KEY_PAD_3] = 3, [KEY_PAD_4] = 4}
local ANSWER_COLORS = {Color(233, 74, 92), Color(36, 123, 249), Color(240, 158, 32), Color(38, 166, 100)}
local ANSWERS = 4
local SCREEN_WIDTH = 1792
local PROJECTION_DISTANCE = 1500
local PROJECTION_LIFT = 0.5
local HOLD_TIME = 0.3

local cScreen = Color(236, 245, 255, 250)
local cScreenEdge = Color(92, 177, 253)
local cTrack = Color(203, 221, 246)
local cDim = Color(255, 255, 255, 150)
local cMedals = {Color(240, 180, 40), Color(160, 174, 192), Color(196, 128, 78)}

net.Receive("Aeris.Academy:Quiz", function()
	local eBoard, iPhase = net.ReadEntity(), net.ReadUInt(2)
	local tLast = Academy.Quizzes[eBoard]
	if iPhase == Academy.QUIZ_NONE then
		Academy.Quizzes[eBoard] = nil

		return
	end

	local tQuiz = {phase = iPhase, answers = {}, counts = {}, ranking = {}, shown = RealTime()}
	Academy.Quizzes[eBoard] = tQuiz
	if iPhase == Academy.QUIZ_RESULTS then
		tQuiz.total = net.ReadUInt(4)
		for i = 1, net.ReadUInt(3) do
			tQuiz.ranking[i] = {name = net.ReadString(), points = net.ReadUInt(10), correct = net.ReadUInt(4)}
		end
		Aeris:PlaySound("common_decide_poke")

		return
	end

	tQuiz.index, tQuiz.total, tQuiz.text = net.ReadUInt(4), net.ReadUInt(4), net.ReadString()
	for i = 1, net.ReadUInt(3) do
		tQuiz.answers[i] = net.ReadString()
	end
	tQuiz.ends, tQuiz.duration, tQuiz.count = net.ReadFloat(), net.ReadUInt(6), net.ReadUInt(7)
	if tLast and tLast.index == tQuiz.index then tQuiz.mine = tLast.mine end
	if iPhase ~= Academy.QUIZ_REVEAL then return end

	tQuiz.correct = net.ReadUInt(3)
	for i = 1, #tQuiz.answers do
		tQuiz.counts[i] = net.ReadUInt(7)
	end
	if tQuiz.mine then Aeris:PlaySound(tQuiz.mine == tQuiz.correct and "common_decide_poke" or "common_cancel") end
end)

net.Receive("Aeris.Academy:QuizCount", function()
	local tQuiz = Academy.Quizzes[net.ReadEntity()]
	if tQuiz then tQuiz.count = net.ReadUInt(7) end
end)

local function getMyQuiz()
	local pPlayer = LocalPlayer()
	for eBoard, tQuiz in pairs(Academy.Quizzes) do
		if not IsValid(eBoard) then
			Academy.Quizzes[eBoard] = nil
		elseif Academy:IsInClass(pPlayer, eBoard) then
			return tQuiz, eBoard
		end
	end
end

local fHoldKeys = 0

local function answer(iAnswer)
	local tQuiz, eBoard = getMyQuiz()
	if not tQuiz or tQuiz.phase ~= Academy.QUIZ_QUESTION or tQuiz.mine or not tQuiz.answers[iAnswer] then return end

	tQuiz.mine = iAnswer
	fHoldKeys = RealTime() + HOLD_TIME
	Aeris:PlaySound("common_select")
	net.Start("Aeris.Academy:Answer")
	net.WriteEntity(eBoard)
	net.WriteUInt(iAnswer, 3)
	net.SendToServer()
end

local function isAnswering()
	if fHoldKeys > RealTime() then return true end

	local tQuiz = getMyQuiz()

	return tQuiz ~= nil and tQuiz.phase == Academy.QUIZ_QUESTION and not tQuiz.mine
end

hook.Add("PlayerButtonDown", "aeris/academy/answer-quiz", function(pPlayer, iButton)
	if pPlayer ~= LocalPlayer() or not IsFirstTimePredicted() then return end

	local iAnswer = ANSWER_KEYS[iButton] or ANSWER_KEYS_PAD[iButton]
	if iAnswer then answer(iAnswer) end
end)

hook.Add("Aeris:Loaded", "aeris/academy/protect-quick-slots", function()
	for i = 1, ANSWERS do
		local sAction = "aeris_quick_slot_" .. i
		local fnAction = Aeris.Bind.Actions[sAction]
		if fnAction then
			Aeris.Bind:RegisterAction(sAction, function()
				if not isAnswering() then fnAction() end
			end)
		end
	end
end)

local function drawTimer(tQuiz, fX, fY, fWidth, fHeight)
	local fLeft = math.Clamp((tQuiz.ends - CurTime()) / tQuiz.duration, 0, 1)
	draw.RoundedBox(fHeight / 2, fX, fY, fWidth, fHeight, cTrack)
	if fLeft * fWidth > fHeight then
		draw.RoundedBox(fHeight / 2, fX, fY, fWidth * fLeft, fHeight, fLeft < 0.25 and cColors.danger or cColors.accent)
	end
end

local function drawProjectedAnswer(tQuiz, i, fX, fY, fWidth, fHeight)
	local bReveal = tQuiz.phase == Academy.QUIZ_REVEAL
	local bCorrect = bReveal and tQuiz.correct == i
	local cText = (not bReveal or bCorrect) and color_white or cColors.muted
	draw.RoundedBox(RY(24), fX, fY, fWidth, fHeight, ANSWER_COLORS[i])
	if bReveal and not bCorrect then draw.RoundedBox(RY(24), fX, fY, fWidth, fHeight, cDim) end

	UI.DrawText(i, 64, "Bold", fX + RY(56), fY + fHeight / 2, cText, TEXT_ALIGN_CENTER)
	UI.DrawText(
		UI.Fit(tQuiz.answers[i], 52, "Bold", fWidth - RY(230)), 52, "Bold", fX + RY(112), fY + fHeight / 2, cText
	)
	if not bReveal then return end

	if bCorrect then UI.DrawIcon("valide", fX + fWidth - RY(130), fY + fHeight / 2, RY(64), color_white) end
	UI.DrawText(tQuiz.counts[i], 56, "Bold", fX + fWidth - RY(50), fY + fHeight / 2, cText, TEXT_ALIGN_CENTER)
end

local function drawQuestion(tQuiz, fWidth, fHeight)
	local fPad = RY(60)
	local iLeft = math.max(math.ceil(tQuiz.ends - CurTime()), 0)
	UI.DrawText("Question " .. tQuiz.index .. " / " .. tQuiz.total, 38, "Bold", fPad, RY(58), cColors.accent)
	UI.DrawText(
		tQuiz.count .. (tQuiz.count > 1 and " réponses" or " réponse"), 38, "SemiBold",
		fWidth - fPad, RY(58), cColors.muted, TEXT_ALIGN_RIGHT
	)
	if tQuiz.phase == Academy.QUIZ_QUESTION then
		UI.DrawText(iLeft, 60, "Bold", fWidth / 2, RY(58), cColors.navy, TEXT_ALIGN_CENTER)
		drawTimer(tQuiz, fPad, RY(104), fWidth - fPad * 2, RY(14))
	end

	tQuiz.lines = tQuiz.lines or UI.Wrap(tQuiz.text, 62, "Bold", fWidth - fPad * 2)
	for i, sLine in ipairs(tQuiz.lines) do
		local fY = RY(214) + (i - (#tQuiz.lines + 1) / 2) * RY(72)
		UI.DrawText(sLine, 62, "Bold", fWidth / 2, fY, cColors.navy, TEXT_ALIGN_CENTER)
	end

	local fGap, fTop = RY(24), RY(316)
	local fBoxWidth, fBoxHeight = (fWidth - fPad * 2 - fGap) / 2, (fHeight - fTop - fPad - fGap) / 2
	for i = 1, #tQuiz.answers do
		local iColumn, iRow = (i - 1) % 2, math.floor((i - 1) / 2)
		drawProjectedAnswer(
			tQuiz, i, fPad + iColumn * (fBoxWidth + fGap), fTop + iRow * (fBoxHeight + fGap), fBoxWidth, fBoxHeight
		)
	end
end

local function drawResults(tQuiz, fWidth, fHeight)
	UI.DrawText("Résultats du quiz", 66, "Bold", fWidth / 2, RY(78), cColors.navy, TEXT_ALIGN_CENTER)
	if #tQuiz.ranking == 0 then
		return UI.DrawText(
			"Personne n'a répondu.", 48, "SemiBold", fWidth / 2, fHeight / 2, cColors.muted, TEXT_ALIGN_CENTER
		)
	end

	local fRow, fX, fRowWidth = RY(98), RY(220), fWidth - RY(440)
	for i, tRow in ipairs(tQuiz.ranking) do
		local fY = RY(150) + (i - 1) * fRow
		draw.RoundedBox(RY(18), fX, fY, fRowWidth, fRow - RY(12), i == 1 and cColors.soft or color_white)
		draw.RoundedBox(RY(28), fX + RY(18), fY + RY(15), RY(56), RY(56), cMedals[i] or cColors.border)
		UI.DrawText(i, 40, "Bold", fX + RY(46), fY + RY(43), color_white, TEXT_ALIGN_CENTER)
		UI.DrawText(UI.Fit(tRow.name, 46, "Bold", fRowWidth * 0.5), 46, "Bold", fX + RY(100), fY + RY(43), cColors.navy)
		UI.DrawText(
			tRow.correct .. " / " .. tQuiz.total, 40, "SemiBold", fX + fRowWidth - RY(290), fY + RY(43),
			cColors.muted, TEXT_ALIGN_CENTER
		)
		UI.DrawText(
			tRow.points .. " pts", 46, "Bold", fX + fRowWidth - RY(30), fY + RY(43), cColors.accent, TEXT_ALIGN_RIGHT
		)
	end
end

function Academy:DrawProjection(eBoard)
	local tQuiz = self.Quizzes[eBoard]
	if not tQuiz then return end
	if EyePos():DistToSqr(eBoard:GetPos()) > PROJECTION_DISTANCE * PROJECTION_DISTANCE then return end

	local tSurface = CFG.Surface
	local fWidth = RY(SCREEN_WIDTH)
	local fScale = tSurface.width / fWidth
	local fHeight = tSurface.height / fScale
	local vOrigin = eBoard:LocalToWorld(
		Vector(tSurface.depth + PROJECTION_LIFT, -tSurface.width / 2, tSurface.height / 2)
	)
	local aAngles = eBoard:LocalToWorldAngles(Angle(0, 90, 90))

	cam.Start3D2D(vOrigin, aAngles, fScale)
		draw.RoundedBox(RY(10), RY(8), RY(8), fWidth - RY(16), fHeight - RY(16), cScreenEdge)
		draw.RoundedBox(RY(8), RY(14), RY(14), fWidth - RY(28), fHeight - RY(28), cScreen)
		if tQuiz.phase == self.QUIZ_RESULTS then
			drawResults(tQuiz, fWidth, fHeight)
		else
			drawQuestion(tQuiz, fWidth, fHeight)
		end
	cam.End3D2D()
end

local PANEL_WIDTH, ROW_HEIGHT = 620, 52
local fPanel = 0

local function drawAnswerRow(tQuiz, i, fX, fY, fWidth, fHeight)
	local bMine = tQuiz.mine == i
	local bReveal = tQuiz.phase == Academy.QUIZ_REVEAL
	local bCorrect = bReveal and tQuiz.correct == i
	local bFaded = tQuiz.mine and not bMine and not bCorrect
	local cBack = bCorrect and cColors.success or bMine and (bReveal and cColors.danger or cColors.accent) or color_white
	local cText = (bMine or bCorrect) and color_white or bFaded and cColors.muted or cColors.navy

	Argon.RNDX.Draw(RY(12), fX, fY, fWidth, fHeight, cBack)
	Argon.RNDX.Draw(RY(8), fX + RY(8), fY + RY(8), fHeight - RY(16), fHeight - RY(16), ANSWER_COLORS[i])
	UI.DrawText(i, 22, "Bold", fX + fHeight / 2, fY + fHeight / 2, color_white, TEXT_ALIGN_CENTER)
	UI.DrawText(
		UI.Fit(tQuiz.answers[i], 20, "SemiBold", fWidth - fHeight - RY(16)), 20, "SemiBold",
		fX + fHeight + RY(4), fY + fHeight / 2, cText
	)
end

local function getPanelTitle(tQuiz)
	if tQuiz.phase == Academy.QUIZ_REVEAL then
		if not tQuiz.mine then return "Trop tard, pas de réponse", cColors.muted end

		return tQuiz.mine == tQuiz.correct and "Bonne réponse !" or "Mauvaise réponse",
			tQuiz.mine == tQuiz.correct and cColors.success or cColors.danger
	end
	if tQuiz.mine then return "Réponse envoyée", cColors.accent end

	return "Répondez avec les touches 1 à " .. #tQuiz.answers, cColors.navy
end

hook.Add("HUDPaint", "aeris/academy/quiz-panel", function()
	local tQuiz = getMyQuiz()
	local bShown = tQuiz ~= nil and tQuiz.phase ~= Academy.QUIZ_RESULTS
	fPanel = bShown and Lerp(math.min(FrameTime() * 10, 1), fPanel, 1) or 0
	if not bShown then return end

	local fWidth, fPad, fGap, fRow = RY(PANEL_WIDTH), RY(16), RY(8), RY(ROW_HEIGHT)
	tQuiz.hudLines = tQuiz.hudLines or UI.Wrap(tQuiz.text, 22, "Bold", fWidth - fPad * 2)
	local iRows = math.ceil(#tQuiz.answers / 2)
	local fText = #tQuiz.hudLines * RY(28)
	local fHeight = fPad * 2 + RY(34) + fText + RY(12) + iRows * (fRow + fGap)
	local fX, fY = (ScrW() - fWidth) / 2, ScrH() - fPanel * (fHeight + RY(28))

	Argon.RNDX.DrawShadows(RY(20), fX, fY + RY(4), fWidth, fHeight, cColors.shadow, RY(14), RY(28))
	Argon.RNDX.Draw(RY(20), fX, fY, fWidth, fHeight, cColors.border)
	Argon.RNDX.Draw(RY(17), fX + RY(3), fY + RY(3), fWidth - RY(6), fHeight - RY(6), cColors.window)

	local sTitle, cTitle = getPanelTitle(tQuiz)
	UI.DrawText(sTitle, 20, "Bold", fX + fPad, fY + fPad + RY(10), cTitle)
	if tQuiz.phase == Academy.QUIZ_QUESTION then
		UI.DrawText(
			math.max(math.ceil(tQuiz.ends - CurTime()), 0) .. " s", 22, "Bold",
			fX + fWidth - fPad, fY + fPad + RY(10), cColors.accent, TEXT_ALIGN_RIGHT
		)
	end
	for i, sLine in ipairs(tQuiz.hudLines) do
		UI.DrawText(sLine, 22, "Bold", fX + fPad, fY + fPad + RY(34) + (i - 0.5) * RY(28), cColors.text)
	end

	local fTop, fBox = fY + fPad + RY(46) + fText, (fWidth - fPad * 2 - fGap) / 2
	for i = 1, #tQuiz.answers do
		local iColumn, iRow = (i - 1) % 2, math.floor((i - 1) / 2)
		drawAnswerRow(tQuiz, i, fX + fPad + iColumn * (fBox + fGap), fTop + iRow * (fRow + fGap), fBox, fRow)
	end
end)

