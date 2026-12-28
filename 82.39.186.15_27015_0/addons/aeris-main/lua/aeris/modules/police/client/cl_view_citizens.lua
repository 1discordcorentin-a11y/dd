-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_citizens.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local FIELD_H = 54
local DETAILED_EVENTS = {report = true, fine = true, jail = true, wanted = true}
local GENDERS = {male = "Homme", female = "Femme"}

UI.FineStatuses = {
	pending = {name = "En attente", back = COLORS.goldSoft, text = COLORS.goldDark},
	unpaid = {name = "Impayée", back = COLORS.redSoft, text = COLORS.red},
	paid = {name = "Payée", back = COLORS.greenSoft, text = COLORS.green},
}

UI.RegisterView("citizens", {
	name = "Casiers",
	subtitle = "Citoyens en ligne ; tapez un nom pour chercher aussi hors ligne",
	icon = "citizen",
	build = function(vBody, tParams)
		local function request()
			Aeris.Police.Request("citizens", {search = tParams.search})
		end

		local vSearch = UI.Search(vBody, "Prénom ou nom...", tParams.search, function(sText)
			tParams.search = sText
			request()
		end)
		vSearch:SetSize(RY(560), RY(FIELD_H))

		local vList = UI.Scroll(vBody)
		vList:SetPos(0, RY(FIELD_H + 22))
		vList:SetSize(vBody:GetWide(), vBody:GetTall() - RY(FIELD_H + 22))

		UI.Handlers.citizens = function(tData)
			vList:Clear()
			for _, tCitizen in ipairs(tData.rows) do
				UI.Row(vList, 66, function(_, w, h)
					Argon.RNDX.DrawCircle(RY(40), h / 2, RY(42), COLORS.brandLight)
					UI.Icon("citizen", RY(29), h / 2 - RY(11), RY(22), COLORS.white)
					draw.SimpleText(UI.Fit(tCitizen.name, UI.Font(21, "Bold"), w * 0.5), UI.Font(21, "Bold"), RY(78), h / 2,
						COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					local iX = w - RY(20)
					draw.SimpleText(tCitizen.online and "En ligne" or "Hors ligne", UI.Font(17, "SemiBold"), iX, h / 2,
						tCitizen.online and COLORS.green or COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					iX = iX - RY(110)
					if tCitizen.wanted then
						iX = iX - UI.Tag("Recherché", iX, h / 2, COLORS.redSoft, COLORS.red, true) - RY(10)
					end
					if tCitizen.jailed then
						iX = iX - UI.Tag("En cellule", iX, h / 2, COLORS.goldSoft, COLORS.goldDark, true) - RY(10)
					end
					if tCitizen.officer then UI.Tag("PokéPolice", iX, h / 2, COLORS.surface, COLORS.brand, true) end
				end, function()
					UI.Navigate("record", {steamid = tCitizen.steamid, slot = tCitizen.slot})
				end)
			end
			if #tData.rows == 0 then UI.Empty(vList, "Aucun citoyen trouvé.") end
		end

		request()
	end,
})

local function getEntries(tRecord)
	local tEntries = {}
	local function add(sGroup, tRow, tEntry)
		tEntry.group = sGroup
		tEntry.time = tonumber(tRow.created_at)
		tEntries[#tEntries + 1] = tEntry
	end

	for _, tRow in ipairs(tRecord.reports) do
		local tStatus = UI.ReportStatuses[tRow.status]
		add("Rapports", tRow, {
			icon = "report",
			title = "Rapport n°" .. tRow.id .. " : " .. table.concat(tRow.reasons, ", "),
			detail = CFG.Sanctions[tonumber(tRow.sanction)] .. " · par " .. tRow.author_name,
			tag = tStatus,
			click = function() UI.Navigate("report", {id = tonumber(tRow.id)}) end,
		})
	end
	for _, tRow in ipairs(tRecord.fines) do
		add("Amendes", tRow, {
			icon = "fine",
			title = DarkRP.formatMoney(tonumber(tRow.amount)) .. " : " .. tRow.reason,
			detail = "Par " .. tRow.officer_name,
			tag = UI.FineStatuses[tRow.status],
		})
	end
	for _, tRow in ipairs(tRecord.sentences) do
		local bActive = tonumber(tRow.remaining) > 0
		add("Cellule", tRow, {
			icon = "jail",
			title = UI.Duration(tonumber(tRow.duration)) .. " de cellule : " .. tRow.reason,
			detail = "Par " .. tRow.officer_name,
			tag = {
				name = bActive and "En cours" or "Terminée",
				back = bActive and COLORS.goldSoft or COLORS.greenSoft,
				text = bActive and COLORS.goldDark or COLORS.green,
			},
		})
	end
	for _, tRow in ipairs(tRecord.wanted) do
		local bActive = tonumber(tRow.active) == 1
		add("Avis", tRow, {
			icon = "wanted",
			title = "Avis de recherche : " .. tRow.reason,
			detail = "Danger " .. string.lower(CFG.Dangers[tonumber(tRow.danger)]) .. " · par " .. tRow.author_name,
			tag = {
				name = bActive and "Actif" or "Levé",
				back = bActive and COLORS.redSoft or COLORS.greenSoft,
				text = bActive and COLORS.red or COLORS.green,
			},
		})
	end
	for _, tRow in ipairs(tRecord.events) do
		add("Main courante", tRow, {
			icon = UI.EventIcons[tRow.type] or "log",
			title = tRow.content,
			detail = "",
			hidden = DETAILED_EVENTS[tRow.type],
		})
	end

	table.sort(tEntries, function(a, b) return a.time > b.time end)

	return tEntries
end

local function createEntry(vList, tEntry)
	UI.Row(vList, tEntry.detail == "" and 58 or 74, function(_, w, h)
		UI.Icon(tEntry.icon, RY(20), h / 2 - RY(14), RY(28), COLORS.navyLight)
		local bDetail = tEntry.detail ~= ""
		local sFont = UI.Font(bDetail and 20 or 18, bDetail and "Bold" or "SemiBold")
		draw.SimpleText(UI.Fit(tEntry.title, sFont, w - RY(430)), sFont, RY(66), h / 2 + (bDetail and RY(2) or 0),
			COLORS.text, TEXT_ALIGN_LEFT, bDetail and TEXT_ALIGN_BOTTOM or TEXT_ALIGN_CENTER)
		if bDetail then
			draw.SimpleText(UI.Fit(tEntry.detail, UI.Font(17, "Medium"), w - RY(430)), UI.Font(17, "Medium"), RY(66),
				h / 2 + RY(4), COLORS.muted)
		end
		if tEntry.tag then UI.Tag(tEntry.tag.name, w - RY(20), h / 2, tEntry.tag.back, tEntry.tag.text, true) end
		draw.SimpleText(UI.Date(tEntry.time), UI.Font(16, "Medium"), w - RY(tEntry.tag and 156 or 20), h / 2,
			COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end, tEntry.click)
end

local RECORD_GROUPS = {"Tout", "Rapports", "Amendes", "Cellule", "Avis", "Main courante"}

local function getSummary(tRecord)
	local iUnpaid = 0
	for _, tFine in ipairs(tRecord.fines) do
		if tFine.status == "unpaid" then iUnpaid = iUnpaid + tonumber(tFine.amount) end
	end

	return {
		{label = "Rapports", value = #tRecord.reports},
		{label = "Amendes", value = #tRecord.fines},
		{label = "Reste à payer", value = DarkRP.formatMoney(iUnpaid)},
		{label = "Séjours en cellule", value = #tRecord.sentences},
	}
end

local function createSummary(vBody, tRecord)
	local tTiles = getSummary(tRecord)
	local iGap = RY(14)
	local iTileW = (vBody:GetWide() - iGap * (#tTiles - 1)) / #tTiles
	local vSummary = UI.Panel(vBody, function()
		for i, tTile in ipairs(tTiles) do
			local iX = (i - 1) * (iTileW + iGap)
			UI.Box(RY(18), iX, 0, iTileW, RY(88), COLORS.surface)
			draw.SimpleText(tTile.value, UI.Font(29, "ExtraBold"), iX + RY(20), RY(14), COLORS.ink)
			draw.SimpleText(tTile.label, UI.Font(17, "SemiBold"), iX + RY(20), RY(52), COLORS.muted)
		end
	end)
	vSummary:SetSize(vBody:GetWide(), RY(88))
end

local function getIdentity(tCitizen)
	local tParts = {tCitizen.online and "En ligne" or "Hors ligne"}
	if GENDERS[tCitizen.gender] then tParts[#tParts + 1] = GENDERS[tCitizen.gender] end
	if tCitizen.age then tParts[#tParts + 1] = tCitizen.age .. " ans" end
	if tCitizen.height then tParts[#tParts + 1] = tCitizen.height .. " cm" end

	return table.concat(tParts, " · ")
end

UI.RegisterView("record", {
	name = "Casier",
	subtitle = "Chargement...",
	icon = "citizen",
	build = function(vBody, tParams)
		UI.Handlers.record = function(tRecord)
			vBody:Clear()
			local tCitizen = tRecord.citizen
			UI.SetHeader("Casier de " .. tCitizen.name, getIdentity(tCitizen))
			createSummary(vBody, tRecord)

			local tEntries = getEntries(tRecord)
			local vList = UI.Scroll(vBody)
			vList:SetPos(0, RY(170))
			vList:SetSize(vBody:GetWide(), vBody:GetTall() - RY(170 + 70))

			local function showGroup(sGroup)
				vList:Clear()
				local bFound = false
				for _, tEntry in ipairs(tEntries) do
					if tEntry.group == sGroup or (sGroup == RECORD_GROUPS[1] and not tEntry.hidden) then
						createEntry(vList, tEntry)
						bFound = true
					end
				end
				if not bFound then UI.Empty(vList, "Rien dans cette rubrique.") end
			end

			local vGroups = UI.Chips(vBody, {items = RECORD_GROUPS, width = vBody:GetWide(), change = showGroup})
			vGroups:SetPos(0, RY(110))
			vGroups:Select({RECORD_GROUPS[1]})
			showGroup(RECORD_GROUPS[1])

			local iY = vBody:GetTall() - RY(52)
			local vBack = UI.Button(vBody, "Retour", "ghost", function() UI.Navigate("citizens") end)
			vBack:SetPos(0, iY)

			local vReport = UI.Button(vBody, "Nouveau rapport", "primary", function()
				UI.Navigate("report", {steamid = tCitizen.steamid, slot = tCitizen.slot, name = tCitizen.name})
			end)
			vReport:SetPos(vBody:GetWide() - vReport:GetWide(), iY)

			local tActive = tRecord.wanted[1]
			if tActive and tonumber(tActive.active) == 1 then return end
			if not Aeris.Police.Can(LocalPlayer(), "ManageWanted") then return end

			local vWanted = UI.Button(vBody, "Lancer un avis", "danger", function()
				UI.Navigate("wanted", {citizen = tCitizen})
			end)
			vWanted:SetPos(vBody:GetWide() - vReport:GetWide() - vWanted:GetWide() - RY(14), iY)
		end

		Aeris.Police.Request("record", {steamid = tParams.steamid, slot = tParams.slot})
	end,
})

