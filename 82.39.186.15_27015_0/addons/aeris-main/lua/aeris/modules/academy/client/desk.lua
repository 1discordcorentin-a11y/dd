-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/desk.lua
local Academy = Aeris.Academy
local UI = Academy.UI
local Pen = Academy.Pen
local CFG = Academy.Config
local cColors = UI.Colors

local WIDTH, HEIGHT = 1080, 720
local HEADER, PAD, SIDE = 92, 28, 210
local ROW, GAP = 58, 8
local COUNT_WIDTH, COUNT_BUTTON, TOTAL_WIDTH = 108, 28, 56
local SEARCH_DELAY = 0.4

local MODES = {
	{mode = Academy.MODE_LOCKED, name = "Verrouillé", hint = "Vous seul écrivez", icon = "verrou"},
	{mode = Academy.MODE_CHALK, name = "Sur invitation", hint = "Élèves avec la craie", icon = "craie"},
	{mode = Academy.MODE_FREE, name = "Libre", hint = "Tout le monde écrit", icon = "main"},
}
local TEMPLATES = {
	{id = "types", name = "Table des types", hint = "Les 18 types, forces et faiblesses"},
	{id = "starters", name = "Triangle des débutants", hint = "Feu, Plante, Eau"},
	{id = "heading", name = "En-tête du jour", hint = "Date, nom et titre du cours", ask = "Titre du cours"},
	{id = "rules", name = "Lignes d'écriture", hint = "Lignes et marge"},
}

local vDesk, vContent, vRegister, eDeskBoard, sTab
local received = {}
local quizDraft = {}
local quizCount, quizDuration = 5, 2

local function send(sAction, fnWrite)
	if not IsValid(eDeskBoard) then return end

	net.Start("Aeris.Academy:Manage")
	net.WriteEntity(eDeskBoard)
	net.WriteString(sAction)
	if fnWrite then fnWrite() end
	net.SendToServer()
end

local function writeNumber(iNumber, iBits)
	return function() net.WriteUInt(iNumber, iBits) end
end

local function formatDate(xTime)
	return os.date("%d/%m à %H:%M", tonumber(xTime) or 0)
end

local function addTitle(vParent, sText)
	local vTitle = vParent:Add("DPanel")
	vTitle:Dock(TOP)
	vTitle:SetTall(RY(40))
	vTitle.Paint = function(_, _, h)
		UI.DrawText(sText, 22, "Bold", 0, h / 2, cColors.navy)
	end
end

local function addNote(vParent, sText)
	local vNote = vParent:Add("DPanel")
	vNote:Dock(TOP)
	vNote:SetTall(RY(64))
	vNote.Paint = function(_, w, h)
		UI.DrawText(sText, 19, "Medium", w / 2, h / 2, cColors.muted, TEXT_ALIGN_CENTER)
	end
end

local function addRow(vParent, xTitle, xHint)
	local vRow = vParent:Add("DPanel")
	vRow:Dock(TOP)
	vRow:SetTall(RY(ROW))
	vRow:DockMargin(0, 0, RY(10), RY(GAP))
	vRow:DockPadding(0, RY(9), RY(10), RY(9))
	vRow.Paint = function(self, w, h)
		local sTitle = isfunction(xTitle) and xTitle() or xTitle
		local sHint = isfunction(xHint) and xHint() or xHint
		local fMax = w - RY(32) - (self.buttons or 0)
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, cColors.card)
		UI.DrawText(UI.Fit(sTitle, 20, "Bold", fMax), 20, "Bold", RY(16), sHint and h * 0.33 or h / 2, cColors.navy)
		if sHint then
			UI.DrawText(UI.Fit(sHint, 17, "Medium", fMax), 17, "Medium", RY(16), h * 0.7, cColors.muted)
		end
	end

	return vRow
end

local function addRowButton(vRow, iWidth, tOptions)
	tOptions.font = 18
	local vButton = UI.Button(vRow, tOptions)
	vButton:Dock(RIGHT)
	vButton:SetWide(RY(iWidth))
	vButton:DockMargin(RY(8), 0, 0, 0)
	vRow.buttons = (vRow.buttons or 0) + RY(iWidth + 8)

	return vButton
end

local function closeDesk()
	if IsValid(vDesk) then vDesk:Remove() end
end

local function confirm(sTitle, sText, sConfirm, fnAction)
	Aeris.Modals:CreateModal({
		title = sTitle, content = sText, confirm = sConfirm, type = "two-choices", callback = fnAction,
	})
end

local function askText(sTitle, sPlaceholder, fnAction)
	Aeris.Modals:CreateModal({
		title = sTitle, confirm = "Valider", type = "textentry", placeholder = sPlaceholder,
		callback = function(_, tResult)
			local sText = string.Trim(tResult.entry_value or "")
			if sText ~= "" then fnAction(sText) end
		end,
	})
end

local function getClass()
	local tStudents = {}
	for _, pPlayer in player.Iterator() do
		if Academy:IsInClass(pPlayer, eDeskBoard) then tStudents[#tStudents + 1] = pPlayer end
	end
	table.sort(tStudents, function(a, b) return a:Nick() < b:Nick() end)

	return tStudents
end

local tabs = {}
local rebuild

local function addChoices(vPage, tChoices, fnActive, fnClick)
	local vChoices = vPage:Add("DPanel")
	vChoices:Dock(TOP)
	vChoices:SetTall(RY(84))
	vChoices:DockMargin(0, 0, RY(10), RY(16))
	vChoices.Paint = nil

	for i, tChoice in ipairs(tChoices) do
		local vChoice = vChoices:Add("Aeris:Button")
		vChoice:SetText("")
		vChoice:Dock(LEFT)
		vChoice:DockMargin(0, 0, RY(GAP), 0)
		vChoice.active = 0
		vChoice.Paint = function(self, w, h)
			local fTarget = fnActive(i) and 1 or self:IsHovered() and 0.12 or 0
			self.active = Lerp(math.min(FrameTime() * 12, 1), self.active, fTarget)
			local cText = cColors.navy:Lerp(color_white, self.active > 0.5 and 1 or 0)
			Argon.RNDX.Draw(RY(14), 0, 0, w, h, cColors.card:Lerp(cColors.accent, self.active))
			UI.DrawIcon(tChoice.icon, RY(38), h / 2, RY(34), cText)
			UI.DrawText(tChoice.name, 21, "Bold", RY(68), h * 0.36, cText)
			UI.DrawText(tChoice.hint, 16, "Medium", RY(68), h * 0.66, cText)
		end
		vChoice.DoClick = function() fnClick(i) end
	end
	vChoices.PerformLayout = function(self, w)
		for _, vChoice in ipairs(self:GetChildren()) do
			vChoice:SetWide((w - RY(GAP) * #tChoices) / #tChoices)
		end
	end
end

function tabs.class(vPage)
	addTitle(vPage, "Qui peut écrire ?")
	addChoices(vPage, MODES, function(i)
		return IsValid(eDeskBoard) and eDeskBoard:GetMode() == MODES[i].mode
	end, function(i)
		send("mode", writeNumber(MODES[i].mode, 2))
	end)

	local tStudents, tAbsent = getClass(), {}
	addTitle(vPage, "Élèves dans la salle (" .. #tStudents .. ")")
	if #tStudents == 0 then return addNote(vPage, "Aucun élève à proximité du tableau.") end

	for _, pStudent in ipairs(tStudents) do
		local vRow = addRow(vPage, pStudent:Nick(), function()
			return IsValid(pStudent) and Academy:HasChalk(pStudent) and "A la craie" or "Sans craie"
		end)
		addRowButton(vRow, 190, {
			text = function()
				return IsValid(pStudent) and Academy:HasChalk(pStudent) and "Reprendre la craie" or "Donner la craie"
			end,
			click = function()
				if not IsValid(pStudent) then return end

				local bGive = not Academy:HasChalk(pStudent)
				send("chalk", function()
					net.WriteEntity(pStudent)
					net.WriteBool(bGive)
				end)
			end,
		})
		local tPresent = {color = cColors.success, hover = cColors.successHover}
		tPresent.text = function() return tAbsent[pStudent] and "Absent" or "Présent" end
		tPresent.click = function()
			tAbsent[pStudent] = not tAbsent[pStudent]
			tPresent.color = tAbsent[pStudent] and cColors.muted or cColors.success
			tPresent.hover = tAbsent[pStudent] and cColors.muted or cColors.successHover
		end
		addRowButton(vRow, 110, tPresent)
	end

	local iSession = 1
	addTitle(vPage, "Type de séance")
	addChoices(vPage, CFG.Sessions, function(i) return i == iSession end, function(i) iSession = i end)

	local vCall = UI.Button(vPage, {
		icon = "valide",
		text = function() return "Enregistrer l'appel : " .. CFG.Sessions[iSession].name end,
		click = function()
			local tPresent = {}
			for _, pStudent in ipairs(tStudents) do
				if IsValid(pStudent) and not tAbsent[pStudent] then tPresent[#tPresent + 1] = pStudent end
			end
			send("rollcall", function()
				net.WriteUInt(iSession, 2)
				net.WriteUInt(#tPresent, 7)
				for _, pStudent in ipairs(tPresent) do
					net.WriteEntity(pStudent)
				end
			end)
		end,
	})
	vCall:Dock(TOP)
	vCall:SetTall(RY(50))
	vCall:DockMargin(0, RY(6), RY(10), RY(10))
end

local function getTrainers()
	local tTrainers = {}
	for _, pPlayer in player.Iterator() do
		local bNear = IsValid(eDeskBoard) and pPlayer:GetPos():Distance(eDeskBoard:GetPos()) < CFG.ClassDistance
		if bNear and pPlayer ~= LocalPlayer() and pPlayer:GetCharacterType() == "trainer" then
			tTrainers[#tTrainers + 1] = pPlayer
		end
	end
	table.sort(tTrainers, function(a, b) return a:Nick() < b:Nick() end)

	return tTrainers
end

function tabs.diplomas(vPage)
	addTitle(vPage, "Diplôme de dresseur")
	addNote(vPage, "Il débloque deux emplacements de Pokémon dans l'équipe du dresseur.")

	local tTrainers = getTrainers()
	addTitle(vPage, "Dresseurs dans la salle (" .. #tTrainers .. ")")
	if #tTrainers == 0 then return addNote(vPage, "Aucun dresseur à proximité du tableau.") end

	for _, pTrainer in ipairs(tTrainers) do
		local sName = pTrainer:Nick()
		local vRow = addRow(vPage, sName, function()
			return IsValid(pTrainer) and Academy:HasDiploma(pTrainer) and "Diplômé" or "Pas encore diplômé"
		end)
		addRowButton(vRow, 190, {
			text = "Remettre le diplôme",
			enabled = function() return IsValid(pTrainer) and not Academy:HasDiploma(pTrainer) end,
			click = function()
				confirm("Confirmer la remise", "Remettre le diplôme de dresseur à " .. sName .. " ?", "Remettre", function()
					if not IsValid(pTrainer) then return end

					send("diploma", function() net.WriteEntity(pTrainer) end)
				end)
			end,
		})
	end
end

local function showTemplate(sTemplate, sArgument)
	send("template", function()
		net.WriteString(sTemplate)
		net.WriteString(sArgument or "")
	end)
	closeDesk()
end

local function buildTypeGrid(vPage)
	local vGrid = vPage:Add("DIconLayout")
	vGrid:Dock(TOP)
	vGrid:SetSpaceX(RY(GAP))
	vGrid:SetSpaceY(RY(GAP))
	vGrid:DockMargin(0, 0, 0, RY(16))

	for sType, tType in SortedPairsByMemberValue(Aeris.Config.PokemonTypes, "name") do
		local vType = UI.Button(vGrid, {
			text = tType.name, font = 18, color = tType.color2, hover = tType.color1,
			click = function() showTemplate("sheet", sType) end,
		})
		vType:SetSize(RY(120), RY(42))
	end
end

function tabs.lessons(vPage)
	addTitle(vPage, "Mes leçons")
	local vSave = UI.Button(vPage, {
		text = "Enregistrer le tableau actuel", icon = "lecon",
		click = function()
			askText("Nom de la leçon", "Ex. : Les Baies", function(sTitle)
				send("savelesson", function() net.WriteString(sTitle) end)
			end)
		end,
	})
	vSave:Dock(TOP)
	vSave:SetTall(RY(46))
	vSave:DockMargin(0, 0, RY(10), RY(GAP))

	for _, tLesson in ipairs(received.lessons or {}) do
		local vRow = addRow(vPage, tLesson.title, "Enregistrée le " .. formatDate(tLesson.time))
		addRowButton(vRow, 46, {
			icon = "vider", color = cColors.soft, hover = cColors.danger, textColor = cColors.navy,
			click = function()
				confirm("Supprimer la leçon", tLesson.title, "Supprimer", function()
					send("deletelesson", writeNumber(tonumber(tLesson.id), 32))
				end)
			end,
		})
		addRowButton(vRow, 130, {
			text = "Afficher",
			click = function()
				send("showlesson", writeNumber(tonumber(tLesson.id), 32))
				closeDesk()
			end,
		})
	end

	addTitle(vPage, "Leçons prêtes")
	for _, tTemplate in ipairs(TEMPLATES) do
		local vRow = addRow(vPage, tTemplate.name, tTemplate.hint)
		addRowButton(vRow, 130, {
			text = "Afficher",
			click = function()
				if not tTemplate.ask then return showTemplate(tTemplate.id) end

				askText(tTemplate.name, tTemplate.ask, function(sText) showTemplate(tTemplate.id, sText) end)
			end,
		})
	end

	addTitle(vPage, "Fiche d'un type")
	buildTypeGrid(vPage)
end

local function addStepper(vParent, fnText, fnChange)
	local vStepper = vParent:Add("DPanel")
	vStepper:Dock(TOP)
	vStepper:SetTall(RY(ROW))
	vStepper:DockMargin(0, 0, RY(10), RY(GAP))
	vStepper:DockPadding(RY(10), RY(9), RY(10), RY(9))
	vStepper.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, cColors.card)
		UI.DrawText(fnText(), 20, "Bold", w / 2, h / 2, cColors.navy, TEXT_ALIGN_CENTER)
	end
	for iStep, tSide in pairs({[-1] = {LEFT, "−"}, [1] = {RIGHT, "+"}}) do
		local vButton = UI.Button(vStepper, {
			text = tSide[2], font = 26, color = cColors.soft, hover = cColors.softHover, textColor = cColors.accent,
			click = function() fnChange(iStep) end,
		})
		vButton:Dock(tSide[1])
		vButton:SetWide(RY(56))
	end
end

local function sendQuiz(bGenerated)
	send("quizstart", function()
		net.WriteUInt(CFG.Quiz.Durations[quizDuration], 6)
		net.WriteBool(bGenerated)
		net.WriteUInt(bGenerated and quizCount or #quizDraft, 4)
		for _, tQuestion in ipairs(bGenerated and {} or quizDraft) do
			net.WriteString(tQuestion.text)
			net.WriteUInt(#tQuestion.answers, 3)
			for _, sAnswer in ipairs(tQuestion.answers) do
				net.WriteString(sAnswer)
			end
			net.WriteUInt(tQuestion.correct, 3)
		end
	end)
	closeDesk()
end

local function buildQuestionEditor()
	local vWindow = UI.Window(720, 560, "Nouvelle question", "quiz")
	local iCorrect, tEntries = 1, {}

	local vQuestion, vQuestionEntry = UI.Entry(vWindow, "La question", CFG.Quiz.MaxQuestionLength)
	vQuestion:SetPos(RY(PAD), RY(HEADER))
	vQuestion:SetSize(vWindow:GetWide() - RY(PAD * 2), RY(50))

	for i = 1, 4 do
		local fY = RY(HEADER + 66 + (i - 1) * 60)
		local vCorrect = UI.Button(vWindow, {
			icon = "valide", click = function() iCorrect = i end,
		})
		vCorrect:SetPos(RY(PAD), fY)
		vCorrect:SetSize(RY(50), RY(50))
		vCorrect.Paint = function(self, w, h)
			Argon.RNDX.Draw(RY(10), 0, 0, w, h, iCorrect == i and cColors.success or cColors.card)
			UI.DrawIcon("valide", w / 2, h / 2, RY(28), iCorrect == i and color_white or cColors.border)
		end

		local sPlaceholder = "Réponse " .. i .. (i > 2 and " (facultatif)" or "")
		local vAnswer, vEntry = UI.Entry(vWindow, sPlaceholder, CFG.Quiz.MaxAnswerLength)
		vAnswer:SetPos(RY(PAD + 60), fY)
		vAnswer:SetSize(vWindow:GetWide() - RY(PAD * 2 + 60), RY(50))
		tEntries[i] = vEntry
	end

	local function read()
		local tQuestion = {text = string.Trim(vQuestionEntry:GetText()), answers = {}}
		for i, vEntry in ipairs(tEntries) do
			local sAnswer = string.Trim(vEntry:GetText())
			if sAnswer ~= "" then
				tQuestion.answers[#tQuestion.answers + 1] = sAnswer
				if i == iCorrect then tQuestion.correct = #tQuestion.answers end
			end
		end

		return tQuestion.text ~= "" and #tQuestion.answers >= 2 and tQuestion.correct and tQuestion or nil
	end

	local vAdd = UI.Button(vWindow, {
		text = "Ajouter la question", icon = "valide",
		enabled = function() return read() ~= nil end,
		click = function()
			quizDraft[#quizDraft + 1] = read()
			vWindow:Remove()
			rebuild()
		end,
	})
	vAdd:SetPos(RY(PAD), vWindow:GetTall() - RY(PAD + 52))
	vAdd:SetSize(vWindow:GetWide() - RY(PAD * 2), RY(52))
end

function tabs.quiz(vPage)
	local tQuiz = Academy.Quizzes[eDeskBoard]
	if tQuiz then
		addTitle(vPage, "Quiz en cours")
		local vRow = addRow(vPage, function()
			local tNow = Academy.Quizzes[eDeskBoard]
			if not tNow then return "Quiz terminé" end

			return tNow.index and "Question " .. tNow.index .. " / " .. tNow.total or "Résultats affichés"
		end, "Projeté sur le tableau, l'écriture reste dessous")
		addRowButton(vRow, 120, {
			text = "Arrêter", color = cColors.danger, hover = cColors.dangerHover,
			click = function()
				send("quizstop")
				closeDesk()
			end,
		})
		addRowButton(vRow, 120, {text = "Suivant", click = function() send("quiznext") end})
	end

	addTitle(vPage, "Temps par question")
	addStepper(vPage, function()
		return CFG.Quiz.Durations[quizDuration] .. " secondes"
	end, function(iStep)
		quizDuration = math.Clamp(quizDuration + iStep, 1, #CFG.Quiz.Durations)
	end)

	addTitle(vPage, "Quiz automatique sur les types")
	addStepper(vPage, function()
		return quizCount .. (quizCount > 1 and " questions" or " question")
	end, function(iStep)
		quizCount = math.Clamp(quizCount + iStep, 1, CFG.Quiz.MaxQuestions)
	end)
	local vStart = UI.Button(vPage, {
		text = "Lancer le quiz des types", icon = "quiz", click = function() sendQuiz(true) end,
	})
	vStart:Dock(TOP)
	vStart:SetTall(RY(48))
	vStart:DockMargin(0, 0, RY(10), RY(14))

	addTitle(vPage, "Mon quiz (" .. #quizDraft .. " / " .. CFG.Quiz.MaxQuestions .. ")")
	for i, tQuestion in ipairs(quizDraft) do
		local vRow = addRow(vPage, tQuestion.text, "Bonne réponse : " .. tQuestion.answers[tQuestion.correct])
		addRowButton(vRow, 46, {
			icon = "vider", color = cColors.soft, hover = cColors.danger, textColor = cColors.navy,
			click = function()
				table.remove(quizDraft, i)
				rebuild()
			end,
		})
	end

	local vActions = vPage:Add("DPanel")
	vActions:Dock(TOP)
	vActions:SetTall(RY(48))
	vActions:DockMargin(0, 0, RY(10), RY(10))
	vActions.Paint = nil
	local vAdd = UI.Button(vActions, {
		text = "Ajouter une question", color = cColors.card, hover = cColors.softHover, textColor = cColors.accent,
		enabled = function() return #quizDraft < CFG.Quiz.MaxQuestions end, click = buildQuestionEditor,
	})
	vAdd:Dock(LEFT)
	local vLaunch = UI.Button(vActions, {
		text = "Lancer mon quiz", icon = "quiz",
		enabled = function() return #quizDraft > 0 end, click = function() sendQuiz(false) end,
	})
	vLaunch:Dock(RIGHT)
	vActions.PerformLayout = function(_, w)
		vAdd:SetWide((w - RY(GAP)) / 2)
		vLaunch:SetWide((w - RY(GAP)) / 2)
	end
end

function tabs.history(vPage)
	addTitle(vPage, "Versions effacées de ce tableau")
	if not received.archives or #received.archives == 0 then
		return addNote(vPage, "Rien n'a encore été effacé.")
	end

	for _, tArchive in ipairs(received.archives) do
		local vRow = addRow(vPage, tArchive.reason, formatDate(tArchive.time) .. ", " .. tArchive.count .. " éléments")
		addRowButton(vRow, 130, {
			text = "Remettre",
			click = function()
				send("restore", writeNumber(tonumber(tArchive.id), 32))
				closeDesk()
			end,
		})
	end
end

local function addCount(vRow, tStudent, iSession)
	local vCount = vRow:Add("DPanel")
	vCount:Dock(RIGHT)
	vCount:SetWide(RY(COUNT_WIDTH))
	vCount:DockPadding(RY(6), RY(6), RY(6), RY(6))
	vCount.Paint = function(_, w, h)
		local iCount = tStudent.sessions[iSession]
		UI.DrawText(iCount, 20, "Bold", w / 2, h / 2, iCount > 0 and cColors.navy or cColors.muted, TEXT_ALIGN_CENTER)
	end

	for _, tSide in ipairs({{dock = LEFT, text = "−"}, {dock = RIGHT, text = "+", add = true}}) do
		local vButton = UI.Button(vCount, {
			text = tSide.text, color = cColors.soft, hover = cColors.softHover, textColor = cColors.accent, radius = 8,
			enabled = function() return tSide.add or tStudent.sessions[iSession] > 0 end,
			click = function()
				send("presence", function()
					net.WriteString(tStudent.steamid)
					net.WriteUInt(tonumber(tStudent.slot), 8)
					net.WriteUInt(iSession, 2)
					net.WriteBool(tSide.add == true)
				end)
			end,
		})
		vButton:Dock(tSide.dock)
		vButton:SetWide(RY(COUNT_BUTTON))
	end
end

local function addStudent(vParent, tStudent)
	local iRate = tStudent.answers > 0 and math.Round(tStudent.correct / tStudent.answers * 100) or 0
	local vRow = addRow(vParent, tStudent.name, string.format(
		"Personnage %d, %d quiz, %d %% de réussite, %d points", tStudent.slot, tStudent.quizzes, iRate, tStudent.points
	))
	vRow.buttons = RY(COUNT_WIDTH * #CFG.Sessions + TOTAL_WIDTH)

	local vTotal = vRow:Add("DPanel")
	vTotal:Dock(RIGHT)
	vTotal:SetWide(RY(TOTAL_WIDTH))
	vTotal.Paint = function(_, w, h)
		local iTotal = 0
		for _, iCount in ipairs(tStudent.sessions) do
			iTotal = iTotal + iCount
		end
		UI.DrawText(iTotal, 22, "Bold", w / 2, h / 2, cColors.accent, TEXT_ALIGN_CENTER)
	end
	for iSession = #CFG.Sessions, 1, -1 do
		addCount(vRow, tStudent, iSession)
	end
end

local function addCountHeader(vPage)
	local vHeader = vPage:Add("DPanel")
	vHeader:Dock(TOP)
	vHeader:SetTall(RY(30))
	vHeader:DockMargin(0, 0, RY(20), 0)
	vHeader.Paint = function(_, w, h)
		local fX = w - RY(TOTAL_WIDTH)
		UI.DrawText("Total", 16, "Bold", fX + RY(TOTAL_WIDTH) / 2, h / 2, cColors.muted, TEXT_ALIGN_CENTER)
		for iSession = #CFG.Sessions, 1, -1 do
			fX = fX - RY(COUNT_WIDTH)
			local sName = CFG.Sessions[iSession].short
			UI.DrawText(sName, 16, "Bold", fX + RY(COUNT_WIDTH) / 2, h / 2, cColors.muted, TEXT_ALIGN_CENTER)
		end
	end
end

local function fillRegister()
	local tRegister = received.register
	vRegister:Clear()
	if tRegister.found == 0 then
		return addNote(vRegister, vRegister.search and "Aucun élève trouvé."
			or "Le registre se remplit avec l'appel et les quiz.")
	end

	for _, tStudent in ipairs(tRegister.students) do
		addStudent(vRegister, tStudent)
	end
	if tRegister.found > #tRegister.students then
		addNote(vRegister, string.format("%d élèves affichés sur %d", #tRegister.students, tRegister.found))
	end
end

function tabs.register(vPage)
	local iSort = 1
	addTitle(vPage, "Registre des élèves")

	local vTools = vPage:Add("DPanel")
	vTools:Dock(TOP)
	vTools:SetTall(RY(46))
	vTools:DockMargin(0, 0, RY(10), RY(GAP))
	vTools.Paint = nil
	local vSearch, vEntry = UI.Entry(vTools, "Chercher un élève", CFG.SearchLength)

	local function request()
		timer.Create("aeris/academy/request-register", SEARCH_DELAY, 1, function()
			if not IsValid(vEntry) then return end

			vRegister.search = string.Trim(vEntry:GetText()) ~= ""
			send("register", function()
				net.WriteString(vEntry:GetText())
				net.WriteUInt(iSort, 2)
			end)
		end)
	end

	local vSort = UI.Button(vTools, {
		text = function() return "Tri : " .. CFG.RegisterSorts[iSort] end,
		click = function()
			iSort = iSort % #CFG.RegisterSorts + 1
			request()
		end,
	})
	vSort:Dock(RIGHT)
	vSort:SetWide(RY(190))
	vSort:DockMargin(RY(GAP), 0, 0, 0)
	vSearch:Dock(FILL)
	vEntry:SetUpdateOnType(true)
	vEntry.OnValueChange = request

	addCountHeader(vPage)
	vRegister = vPage:Add("DPanel")
	vRegister:Dock(TOP)
	vRegister.Paint = nil
	vRegister.PerformLayout = function(self) self:SizeToChildren(false, true) end
end

function tabs.teachers(vPage)
	addTitle(vPage, "Professeurs")
	local tKnown = {}
	for _, tTeacher in ipairs(received.teachers or {}) do
		tKnown[tTeacher.steamid .. "_" .. tTeacher.slot] = true
		local sHint = "Nommé par " .. tTeacher.added_by .. " le " .. formatDate(tTeacher.time)
		local vRow = addRow(vPage, tTeacher.name, sHint)
		addRowButton(vRow, 110, {
			text = "Retirer", color = cColors.danger, hover = cColors.dangerHover,
			click = function()
				send("removeteacher", function()
					net.WriteString(tTeacher.steamid)
					net.WriteUInt(tonumber(tTeacher.slot), 8)
				end)
			end,
		})
	end
	if table.IsEmpty(tKnown) then addNote(vPage, "Aucun professeur pour le moment.") end

	addTitle(vPage, "Nommer un joueur")
	for _, pPlayer in player.Iterator() do
		if not Academy:IsTeacher(pPlayer) then
			local vRow = addRow(vPage, pPlayer:Nick(), "Donne la gestion des tableaux, des leçons et des quiz")
			addRowButton(vRow, 110, {
				text = "Nommer",
				click = function()
					send("addteacher", function() net.WriteEntity(pPlayer) end)
				end,
			})
		end
	end
end

local TABS = {
	{id = "class", name = "Classe", icon = "classe"},
	{id = "lessons", name = "Leçons", icon = "lecon", request = "lessons"},
	{id = "quiz", name = "Quiz", icon = "quiz"},
	{id = "history", name = "Historique", icon = "temps", request = "archives"},
	{id = "register", name = "Registre", icon = "eleve", request = "register"},
	{id = "diplomas", name = "Diplômes", icon = "valide", teacher = true},
	{id = "teachers", name = "Professeurs", icon = "verrou", request = "teachers", staff = true},
}

rebuild = function()
	if not IsValid(vDesk) then return end
	if IsValid(vContent) then vContent:Remove() end

	vContent = UI.Scroll(vDesk)
	vContent:SetPos(RY(PAD + SIDE + 20), RY(HEADER))
	vContent:SetSize(vDesk:GetWide() - RY(PAD * 2 + SIDE + 14), vDesk:GetTall() - RY(HEADER + PAD))
	tabs[sTab](vContent)
end

local function selectTab(tTab)
	sTab = tTab.id
	if tTab.request then send(tTab.request) end
	rebuild()
end

local function buildTabs()
	local fY = RY(HEADER)
	for _, tTab in ipairs(TABS) do
		local bVisible = not tTab.staff or Aeris:IsStaff(LocalPlayer())
		if tTab.teacher then bVisible = Academy:IsTeacher(LocalPlayer()) end
		if bVisible then
			local vTab = vDesk:Add("Aeris:Button")
			vTab:SetText("")
			vTab:SetPos(RY(PAD), fY)
			vTab:SetSize(RY(SIDE), RY(52))
			vTab.active = 0
			vTab.Paint = function(self, w, h)
				local fTarget = sTab == tTab.id and 1 or self:IsHovered() and 0.15 or 0
				self.active = Lerp(math.min(FrameTime() * 12, 1), self.active, fTarget)
				local cText = self.active > 0.5 and color_white or cColors.navy
				Argon.RNDX.Draw(RY(12), 0, 0, w, h, cColors.card:Lerp(cColors.accent, self.active))
				UI.DrawIcon(tTab.icon, RY(30), h / 2, RY(26), cText)
				UI.DrawText(tTab.name, 20, "Bold", RY(54), h / 2, cText)
			end
			vTab.DoClick = function() selectTab(tTab) end
			fY = fY + RY(52 + GAP)
		end
	end
end

function Academy:OpenDesk(eBoard)
	closeDesk()
	eDeskBoard = eBoard
	vDesk = UI.Window(WIDTH, HEIGHT, "Bureau du professeur", "classe")
	buildTabs()
	selectTab(TABS[1])
end

local function showInspection(tInfo)
	local tLines = {tInfo.name}
	if tInfo.steamid then tLines[2] = tInfo.steamid end
	local vWindow = UI.Window(560, 270, "Qui a écrit ?", "enquete")
	local vText = vWindow:Add("DPanel")
	vText:SetPos(RY(PAD), RY(HEADER))
	vText:SetSize(vWindow:GetWide() - RY(PAD * 2), RY(74))
	vText.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, cColors.card)
		UI.DrawText(tLines[1], 24, "Bold", RY(18), tLines[2] and h * 0.34 or h / 2, cColors.navy)
		if tLines[2] then UI.DrawText(tLines[2], 18, "Medium", RY(18), h * 0.7, cColors.muted) end
	end

	local fWidth = (vWindow:GetWide() - RY(PAD * 2 + 10)) / 2
	for i, tAction in ipairs({
		{name = "Effacer ce trait", action = "removeop"},
		{name = "Effacer tous ses traits", action = "removeauthor"},
	}) do
		local vButton = UI.Button(vWindow, {
			text = tAction.name, color = i == 2 and cColors.danger or nil, hover = i == 2 and cColors.dangerHover or nil,
			click = function()
				send(tAction.action, writeNumber(tInfo.id, 24))
				vWindow:Remove()
			end,
		})
		vButton:SetPos(RY(PAD) + (i - 1) * (fWidth + RY(10)), vWindow:GetTall() - RY(PAD + 50))
		vButton:SetSize(fWidth, RY(50))
	end
end

local function updateStudent(tUpdated)
	for _, tStudent in ipairs(received.register and received.register.students or {}) do
		if tStudent.steamid == tUpdated.steamid and tStudent.slot == tUpdated.slot then
			tStudent.sessions = tUpdated.sessions
		end
	end
end

net.Receive("Aeris.Academy:Desk", function()
	local sKind = net.ReadString()
	local tData = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))) or "", false, true) or {}
	if sKind == "inspect" then return showInspection(tData) end

	if sKind == "student" then return updateStudent(tData) end

	received[sKind] = tData
	if sKind == "register" then
		if IsValid(vRegister) then fillRegister() end

		return
	end
	for _, tTab in ipairs(TABS) do
		if tTab.request == sKind and tTab.id == sTab then rebuild() end
	end
end)

local INSPECT_REACH = 40

local function getSegmentDistance(fX, fY, fX1, fY1, fX2, fY2)
	local fDeltaX, fDeltaY = fX2 - fX1, fY2 - fY1
	local fLength = fDeltaX * fDeltaX + fDeltaY * fDeltaY
	local fPart = fLength > 0 and math.Clamp(((fX - fX1) * fDeltaX + (fY - fY1) * fDeltaY) / fLength, 0, 1) or 0

	return math.Distance(fX, fY, fX1 + fDeltaX * fPart, fY1 + fDeltaY * fPart)
end

local function getOpDistance(tOp, fX, fY)
	local fBest = math.huge
	if tOp.kind == Academy.KIND_TEXT then
		local iX, iY, sText = Academy.Codec.DecodeText(tOp.data)
		for _, tLine in ipairs((Academy.Strokes.LayoutText(iX, iY, sText, tOp.size))) do
			fBest = math.min(fBest, math.Distance(fX, fY, tLine[1], tLine[2]))
		end

		return fBest
	end

	local tPoints = Academy.Codec.GetPoints(tOp)
	for i = 1, math.max(#tPoints - 3, 1), 2 do
		fBest = math.min(fBest, getSegmentDistance(
			fX, fY, tPoints[i], tPoints[i + 1], tPoints[i + 2] or tPoints[i], tPoints[i + 3] or tPoints[i + 1]
		))
	end

	return fBest
end

function Academy:Inspect(tCanvas, fX, fY)
	local tFound, fBest = nil, INSPECT_REACH
	for i = #tCanvas.ops, 1, -1 do
		local tOp = tCanvas.ops[i]
		if tOp.id and tOp.kind ~= self.KIND_BRUSH then
			local fReach = tOp.kind == self.KIND_TEXT and CFG.TextSizes[tOp.size] * 3 or 0
			local fDistance = getOpDistance(tOp, fX, fY) - fReach
			if fDistance < fBest then tFound, fBest = tOp, fDistance end
		end
	end
	if not tFound then return end

	eDeskBoard = tCanvas.ent
	send("inspect", writeNumber(tFound.id, 24))
end

