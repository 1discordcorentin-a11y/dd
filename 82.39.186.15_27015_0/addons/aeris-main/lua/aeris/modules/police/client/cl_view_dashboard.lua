-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_dashboard.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors

local TILE_H = 118
local COLUMN_GAP = 24

UI.EventIcons = {
	arrest = "badge",
	report = "report",
	fine = "fine",
	jail = "jail",
	wanted = "wanted",
	alert = "alert",
	complaint = "complaint",
	staff = "team",
}

function UI.EventRow(vList, tEvent)
	return UI.Row(vList, 58, function(_, w, h)
		UI.Icon(UI.EventIcons[tEvent.type] or "log", RY(18), h / 2 - RY(12), RY(24), COLORS.navyLight)
		local iDateW = UI.TextWidth(UI.Date(tEvent.created_at), UI.Font(16, "Medium"))
		draw.SimpleText(UI.Fit(tEvent.content, UI.Font(18, "SemiBold"), w - iDateW - RY(90)), UI.Font(18, "SemiBold"),
			RY(58), h / 2, COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(UI.Date(tEvent.created_at), UI.Font(16, "Medium"), w - RY(18), h / 2, COLORS.muted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end)
end

local function createTiles(vBody, tData)
	local tTiles = {
		{label = "Agents en service", value = #tData.officers, icon = "team", view = "roster"},
		{label = "Rapports ouverts", value = tData.open, icon = "report", view = "reports"},
		{label = "Avis de recherche", value = tData.wanted, icon = "wanted", view = "wanted"},
		{label = "Plaintes à traiter", value = tData.complaints, icon = "complaint", view = "complaints"},
		{label = "Amendes impayées", value = DarkRP.formatMoney(tData.unpaid), icon = "fine", view = "events",
			params = {type = "fine"}},
	}
	local iGap = RY(16)
	local iTileW = (vBody:GetWide() - iGap * (#tTiles - 1)) / #tTiles

	for i, tTile in ipairs(tTiles) do
		local vTile = vBody:Add("Aeris:Button")
		vTile:SetText("")
		vTile:SetPos((i - 1) * (iTileW + iGap), 0)
		vTile:SetSize(iTileW, RY(TILE_H))
		vTile.Paint = function(self, w, h)
			self.flHover = UI.Approach(self.flHover, self:IsHovered())
			UI.Box(RY(20), 0, 0, w, h, COLORS.surface:Lerp(COLORS.white, self.flHover),
				ColorAlpha(COLORS.brandLight, 255 * self.flHover))
			UI.Icon(tTile.icon, w - RY(52), RY(18), RY(32), COLORS.brandLight)
			draw.SimpleText(tTile.value, UI.Font(36, "ExtraBold"), RY(22), RY(18), COLORS.ink)
			draw.SimpleText(tTile.label, UI.Font(18, "SemiBold"), RY(22), h - RY(20), COLORS.muted, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_BOTTOM)
		end
		vTile.DoClick = function()
			UI.Navigate(tTile.view, table.Copy(tTile.params or {}))
		end
	end
end

local function createSection(vBody, sTitle, x, y, w, h)
	UI.Label(vBody, sTitle, x, y)
	local vList = UI.Scroll(vBody)
	vList:SetPos(x, y + RY(32))
	vList:SetSize(w, h - RY(32))

	return vList
end

local function fillDrafts(vList, tDrafts)
	for _, tDraft in ipairs(tDrafts) do
		UI.Row(vList, 62, function(_, w, h)
			draw.SimpleText("n°" .. tDraft.id, UI.Font(18, "Bold"), RY(18), h / 2, COLORS.goldDark, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.Fit(tDraft.name, UI.Font(19, "Bold"), w - RY(230)), UI.Font(19, "Bold"), RY(84), h / 2,
				COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Compléter", UI.Font(17, "Bold"), w - RY(18), h / 2, COLORS.brand, TEXT_ALIGN_RIGHT,
				TEXT_ALIGN_CENTER)
		end, function()
			UI.Navigate("report", {id = tonumber(tDraft.id)})
		end)
	end

	if #tDrafts == 0 then UI.Empty(vList, "Aucun brouillon en attente.") end
end

local function createPrisoner(vList, tPrisoner)
	local flStart = CurTime()
	local vRow = UI.Row(vList, 70, function(_, w, h)
		local iLeft = tPrisoner.remaining - (tPrisoner.online and math.floor(CurTime() - flStart) or 0)
		draw.SimpleText(UI.Fit(tPrisoner.name, UI.Font(19, "Bold"), w - RY(290)), UI.Font(19, "Bold"), RY(18),
			h / 2 + RY(2), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(UI.Fit(tPrisoner.reason .. (tPrisoner.online and "" or " · hors ligne"), UI.Font(16, "Medium"),
			w - RY(290)), UI.Font(16, "Medium"), RY(18), h / 2 + RY(4), COLORS.muted)
		draw.SimpleText(UI.Clock(math.max(0, iLeft)), UI.Font(22, "Bold"), w - RY(150), h / 2, COLORS.ink,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end)
	if not Aeris.Police.Can(LocalPlayer(), "Release") then return end

	local vRelease = UI.Button(vRow, "Libérer", "ghost", function()
		Aeris.Police.Request("release", {steamid = tPrisoner.steamid, slot = tPrisoner.slot})
	end)
	vRelease:SetSize(RY(116), RY(44))
	vRow.PerformLayout = function(_, w, h)
		vRelease:SetPos(w - RY(130), h / 2 - RY(22))
	end
end

UI.RegisterView("dashboard", {
	name = "Tableau de bord",
	subtitle = "L'activité du poste en direct",
	icon = "dashboard",
	build = function(vBody)
		UI.Handlers.dashboard = function(tData)
			vBody:Clear()
			createTiles(vBody, tData)

			local iTop = RY(TILE_H + 26)
			local iHeight = vBody:GetTall() - iTop
			local iLeftW = math.floor(vBody:GetWide() * 0.42)
			local iRightX = iLeftW + RY(COLUMN_GAP)

			fillDrafts(createSection(vBody, "Mes brouillons à compléter", 0, iTop, iLeftW, iHeight * 0.48), tData.drafts)

			local iJailY = iTop + iHeight * 0.52
			local vJail = createSection(vBody, "En cellule", 0, iJailY, iLeftW, iHeight * 0.48)
			for _, tPrisoner in ipairs(tData.prisoners) do
				createPrisoner(vJail, tPrisoner)
			end
			if #tData.prisoners == 0 then UI.Empty(vJail, "Les cellules sont vides.") end

			local vEvents = createSection(vBody, "Derniers événements", iRightX, iTop, vBody:GetWide() - iRightX, iHeight)
			for _, tEvent in ipairs(tData.events) do
				UI.EventRow(vEvents, tEvent)
			end
			if #tData.events == 0 then UI.Empty(vEvents, "Rien à signaler.") end
		end

		Aeris.Police.Request("dashboard")
	end,
})

