-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_reports.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local SEARCH_DELAY = 0.35
local FIELD_H = 54
local COLUMN_W = 640
local ALL = "Tous"

UI.ReportStatuses = {
	draft = {name = "Brouillon", back = COLORS.goldSoft, text = COLORS.goldDark},
	open = {name = "Ouvert", back = COLORS.surface, text = COLORS.brand},
	closed = {name = "Classé", back = COLORS.greenSoft, text = COLORS.green},
}

local STATUS_FILTERS = {[ALL] = false, ["Brouillons"] = "draft", ["Ouverts"] = "open", ["Classés"] = "closed"}
local STATUS_ORDER = {ALL, "Brouillons", "Ouverts", "Classés"}

function UI.Search(vParent, sPlaceholder, sValue, fnSearch)
	local vSearch = UI.Entry(vParent, {
		placeholder = sPlaceholder,
		limit = 40,
		change = function(sText)
			timer.Create("aeris/police/search", SEARCH_DELAY, 1, function()
				if IsValid(vParent) then fnSearch(sText) end
			end)
		end,
	})
	vSearch.vEntry:SetText(sValue or "")

	return vSearch
end

function UI.Pager(vParent, fnPage)
	local vPager = UI.Panel(vParent, function(self, w, h)
		draw.SimpleText("Page " .. (self.iPage or 1), UI.Font(18, "SemiBold"), w / 2, h / 2, COLORS.muted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
	vPager:SetSize(RY(420), RY(46))

	local vPrevious = UI.Button(vPager, "Précédent", "ghost", function() fnPage(vPager.iPage - 1) end)
	vPrevious:SetSize(RY(140), RY(46))
	local vNext = UI.Button(vPager, "Suivant", "ghost", function() fnPage(vPager.iPage + 1) end)
	vNext:SetSize(RY(140), RY(46))
	vNext:SetPos(RY(280), 0)

	function vPager:Update(iPage, bMore)
		self.iPage = iPage
		vPrevious:SetEnabled(iPage > 1)
		vNext:SetEnabled(bMore)
	end
	vPager:Update(1, false)

	return vPager
end

function UI.ReportRow(vList, tReport, bShowName)
	local tStatus = UI.ReportStatuses[tReport.status]
	local sReasons = #tReport.reasons > 0 and table.concat(tReport.reasons, ", ") or "Motif à préciser"

	UI.Row(vList, 76, function(_, w, h)
		draw.SimpleText("n°" .. tReport.id, UI.Font(19, "Bold"), RY(20), h / 2, COLORS.goldDark, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		local iTextW = w - RY(500)
		draw.SimpleText(UI.Fit(bShowName and tReport.name or sReasons, UI.Font(20, "Bold"), iTextW), UI.Font(20, "Bold"),
			RY(100), h / 2 + RY(2), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(UI.Fit(bShowName and sReasons or CFG.Sanctions[tonumber(tReport.sanction)], UI.Font(17, "Medium"),
			iTextW), UI.Font(17, "Medium"), RY(100), h / 2 + RY(4), COLORS.muted)
		draw.SimpleText(UI.Fit(tReport.author_name, UI.Font(17, "SemiBold"), RY(220)), UI.Font(17, "SemiBold"),
			w - RY(160), h / 2 + RY(2), COLORS.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(UI.Date(tReport.created_at), UI.Font(16, "Medium"), w - RY(160), h / 2 + RY(4), COLORS.muted,
			TEXT_ALIGN_RIGHT)
		UI.Tag(tStatus.name, w - RY(20), h / 2, tStatus.back, tStatus.text, true)
	end, function()
		UI.Navigate("report", {id = tonumber(tReport.id)})
	end)
end

UI.RegisterView("reports", {
	name = "Rapports",
	subtitle = "Rapports d'arrestation déposés par les agents",
	icon = "report",
	build = function(vBody, tParams)
		tParams.filter = tParams.filter or ALL
		tParams.page = tParams.page or 1

		local function request()
			Aeris.Police.Request("reports", {
				search = tParams.search,
				status = STATUS_FILTERS[tParams.filter] or nil,
				page = tParams.page,
			})
		end

		local vSearch = UI.Search(vBody, "Nom, agent, mot du récit ou numéro...", tParams.search, function(sText)
			tParams.search = sText
			tParams.page = 1
			request()
		end)
		vSearch:SetSize(RY(480), RY(FIELD_H))

		local vFilters = UI.Chips(vBody, {
			items = STATUS_ORDER,
			width = RY(460),
			change = function(sFilter)
				tParams.filter = sFilter
				tParams.page = 1
				request()
			end,
		})
		vFilters:Select({tParams.filter})
		vFilters:SetPos(RY(500), RY(7))

		local vNew = UI.Button(vBody, "Nouveau rapport", "primary", function()
			UI.Navigate("report", {})
		end)
		vNew:SetPos(vBody:GetWide() - vNew:GetWide(), RY(1))

		local vList = UI.Scroll(vBody)
		vList:SetPos(0, RY(FIELD_H + 22))
		vList:SetSize(vBody:GetWide(), vBody:GetTall() - RY(FIELD_H + 22 + 62))

		local vPager = UI.Pager(vBody, function(iPage)
			tParams.page = iPage
			request()
		end)
		vPager:SetPos(vBody:GetWide() / 2 - vPager:GetWide() / 2, vBody:GetTall() - RY(46))

		UI.Handlers.reports = function(tData)
			vList:Clear()
			vPager:Update(tData.page, tData.more)
			for _, tReport in ipairs(tData.rows) do
				UI.ReportRow(vList, tReport, true)
			end
			if #tData.rows == 0 then UI.Empty(vList, "Aucun rapport trouvé.") end
		end

		request()
	end,
})

function UI.CitizenPicker(vParent, iW, iH, fnPick)
	local vPicker = UI.Panel(vParent)
	vPicker:SetSize(iW, iH)

	local vSearch = UI.Search(vPicker, "Rechercher un citoyen, même hors ligne...", "", function(sText)
		Aeris.Police.Request("citizens", {search = sText})
	end)
	vSearch:SetSize(iW, RY(FIELD_H))

	local vList = UI.Scroll(vPicker)
	vList:SetPos(0, RY(FIELD_H + 10))
	vList:SetSize(iW, iH - RY(FIELD_H + 10))

	UI.Handlers.citizens = function(tData)
		if not IsValid(vList) then return end

		vList:Clear()
		for _, tCitizen in ipairs(tData.rows) do
			UI.Row(vList, 48, function(_, w, h)
				draw.SimpleText(UI.Fit(tCitizen.name, UI.Font(18, "SemiBold"), w - RY(150)), UI.Font(18, "SemiBold"), RY(16),
					h / 2, COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(tCitizen.online and "En ligne" or "Hors ligne", UI.Font(16, "Medium"), w - RY(16), h / 2,
					tCitizen.online and COLORS.green or COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end, function()
				fnPick(tCitizen)
			end)
		end
		if #tData.rows == 0 then UI.Empty(vList, "Personne ne correspond.") end
	end
	Aeris.Police.Request("citizens")

	return vPicker
end

local function createSuspectField(vBody, tReport, bLocked)
	local iW = RY(COLUMN_W)
	local vField = UI.Panel(vBody)
	vField:SetPos(0, RY(30))
	vField:SetSize(iW, RY(FIELD_H))

	local function showSuspect()
		vField:Clear()
		local vSuspect = UI.Panel(vField, function(_, w, h)
			UI.Box(RY(16), 0, 0, w, h, COLORS.surface)
			UI.Icon("citizen", RY(16), h / 2 - RY(13), RY(26), COLORS.brand)
			draw.SimpleText(UI.Fit(tReport.name, UI.Font(21, "Bold"), w - RY(330)), UI.Font(21, "Bold"), RY(56), h / 2,
				COLORS.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end)
		vSuspect:SetSize(iW, RY(FIELD_H))

		local vRecord = UI.Button(vSuspect, "Casier", "ghost", function()
			UI.Navigate("record", {steamid = tReport.steamid, slot = tReport.slot})
		end)
		vRecord:SetSize(RY(110), RY(42))
		vRecord:SetPos(iW - RY(bLocked and 116 or 242), RY(6))
		if bLocked then return end

		local vChange = UI.Button(vSuspect, "Changer", "ghost", function()
			tReport.steamid = nil
			vField:ShowPicker()
		end)
		vChange:SetSize(RY(120), RY(42))
		vChange:SetPos(iW - RY(126), RY(6))
	end

	function vField:ShowPicker()
		self:Clear()
		self:MoveToFront()
		self:SetTall(RY(330))
		local vBack = UI.Panel(self, function(_, w, h)
			UI.Card(RY(16), 0, 0, w, h, COLORS.white)
		end)
		vBack:Dock(FILL)
		UI.CitizenPicker(vBack, iW, RY(330), function(tCitizen)
			tReport.steamid = tCitizen.steamid
			tReport.slot = tCitizen.slot
			tReport.name = tCitizen.name
			self:SetTall(RY(FIELD_H))
			showSuspect()
		end)
	end

	if tReport.steamid then showSuspect() else vField:ShowPicker() end

	return vField
end

local function createEditor(vBody, tReport, tAgents)
	local bLocked = tReport.editable == false or not Aeris.Police.IsOnDuty(LocalPlayer())
	local iW = RY(COLUMN_W)
	local iY = RY(30 + FIELD_H + 18)

	UI.Label(vBody, "Personne mise en cause", 0, 0)

	UI.Label(vBody, "Motifs (" .. CFG.Limits.Reasons .. " maximum)", 0, iY)
	local vReasons = UI.Chips(vBody, {
		items = CFG.Reasons,
		width = iW,
		multiple = CFG.Limits.Reasons,
		locked = bLocked,
	})
	vReasons:SetPos(0, iY + RY(30))
	vReasons:Select(tReport.reasons)
	iY = iY + RY(48) + vReasons:GetTall()

	UI.Label(vBody, "Sanction", 0, iY)
	local vSanction = UI.Chips(vBody, {items = CFG.Sanctions, width = iW, locked = bLocked})
	vSanction:SetPos(0, iY + RY(30))
	vSanction:Select({CFG.Sanctions[tReport.sanction]})
	iY = iY + RY(48) + vSanction:GetTall()

	UI.Label(vBody, #tAgents > 0 and "Agents présents" or "Aucun autre agent à mentionner", 0, iY)
	local vAgentList = UI.Scroll(vBody)
	vAgentList:SetPos(0, iY + RY(30))
	vAgentList:SetSize(iW, vBody:GetTall() - iY - RY(30 + 70))
	local vAgents = UI.Chips(vAgentList, {
		items = tAgents,
		width = iW - RY(14),
		multiple = CFG.Limits.Agents,
		locked = bLocked,
	})
	vAgents:Select(tReport.agents)

	local iRightX = iW + RY(36)
	local iRightW = vBody:GetWide() - iRightX
	UI.Label(vBody, "Récit des faits", iRightX, 0)
	local vStory = UI.Entry(vBody, {
		multiline = true,
		limit = CFG.Limits.Story,
		placeholder = "Que s'est-il passé ? Où, quand, avec qui ?",
		size = 20,
	})
	vStory:SetPos(iRightX, RY(30))
	vStory:SetSize(iRightW, vBody:GetTall() - RY(30 + 74))
	vStory.vEntry:SetText(tReport.story)
	vStory.vEntry:SetEditable(not bLocked)

	createSuspectField(vBody, tReport, bLocked)

	local function save(sStatus)
		Aeris.Police.Request("savereport", {
			id = tReport.id,
			steamid = tReport.steamid,
			slot = tReport.slot,
			reasons = vReasons:GetSelected(),
			sanction = table.KeyFromValue(CFG.Sanctions, vSanction:GetSelected()[1]),
			agents = vAgents:GetSelected(),
			story = vStory.vEntry:GetText(),
			status = sStatus,
		})
	end

	local iButtonX = vBody:GetWide()
	local iButtonY = vBody:GetTall() - RY(52)
	local function addButton(sText, sStyle, fnClick)
		local vButton = UI.Button(vBody, sText, sStyle, fnClick)
		iButtonX = iButtonX - vButton:GetWide()
		vButton:SetPos(iButtonX, iButtonY)
		iButtonX = iButtonX - RY(14)
	end

	local vBack = UI.Button(vBody, "Retour", "ghost", function() UI.Navigate("reports") end)
	vBack:SetPos(0, iButtonY)

	if bLocked then
		local sLock = tReport.editable == false and "Lecture seule : rapport d'un autre agent ou classé."
			or "Prenez votre service pour modifier."
		local vLock = UI.Panel(vBody, function(_, w, h)
			draw.SimpleText(sLock, UI.Font(18, "SemiBold"), w, h / 2, COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end)
		vLock:SetPos(iRightX, iButtonY)
		vLock:SetSize(iRightW, RY(52))
		return
	end

	if tReport.status == "draft" then
		addButton("Déposer le rapport", "primary", function() save("open") end)
		addButton("Garder en brouillon", "ghost", function() save("draft") end)
	else
		addButton("Enregistrer", "primary", function() save(tReport.status) end)
		addButton(tReport.status == "open" and "Classer" or "Rouvrir", "green", function()
			save(tReport.status == "open" and "closed" or "open")
		end)
	end

	if tReport.id and (tReport.status == "draft" or Aeris.Police.Can(LocalPlayer(), "DeleteReport")) then
		addButton("Supprimer", "danger", function()
			Aeris.Modals:CreateModal({
				title = "Supprimer le rapport",
				content = "Le rapport n°" .. tReport.id .. " sera perdu définitivement.",
				confirm = "Supprimer",
				type = "two-choices",
				callback = function()
					Aeris.Police.Request("deletereport", {id = tReport.id})
				end,
			})
		end)
	end
end

local function getAgentChoices(tOfficers, tReport)
	local tNames, tSeen = {}, {}
	local function add(sName)
		if tSeen[sName] or sName == tReport.author_name then return end

		tSeen[sName] = true
		tNames[#tNames + 1] = sName
	end

	for _, sName in ipairs(tReport.agents) do add(sName) end
	for _, tOfficer in ipairs(tOfficers) do add(tOfficer.name) end

	return tNames
end

UI.RegisterView("report", {
	name = "Nouveau rapport",
	subtitle = "Remplissez les faits, puis déposez le rapport",
	icon = "report",
	build = function(vBody, tParams)
		local tReport = {
			steamid = tParams.steamid,
			slot = tParams.slot,
			name = tParams.name,
			reasons = tParams.reasons or {},
			agents = {},
			sanction = 1,
			story = tParams.story or "",
			status = "draft",
			author_name = LocalPlayer():Nick(),
		}

		UI.Handlers.roster = function(tData)
			vBody:Clear()
			createEditor(vBody, tReport, getAgentChoices(tData.officers, tReport))
		end

		UI.Handlers.report = function(tData)
			tReport = tData
			tReport.id = tonumber(tData.id)
			tReport.slot = tonumber(tData.slot)
			tReport.sanction = tonumber(tData.sanction)

			local tStatus = UI.ReportStatuses[tData.status]
			local sEditor = tData.editor_name ~= "" and " · modifié par " .. tData.editor_name or ""
			UI.SetHeader("Rapport n°" .. tData.id .. " · " .. tStatus.name,
				"Par " .. tData.author_name .. " le " .. UI.Date(tData.created_at) .. sEditor)
			Aeris.Police.Request("roster")
		end

		if tParams.id then
			Aeris.Police.Request("report", {id = tParams.id})
		else
			Aeris.Police.Request("roster")
		end
	end,
})

