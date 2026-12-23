-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/ld_spawnpoint/client/cl_menu.lua
-- LD_SpawnPoint · menu gestion LDUI (FR) + selection type/cible
LD_SpawnPoint = LD_SpawnPoint or {}

local UI, S, C
local NET = LD_SpawnPoint.NET
local FRAME
local FILTER = "all" -- all | job | category | default | map
local TAB = "place" -- place | list
local LIST_HOST -- panel scroll spawns
local PICKER_HOST -- panel scroll selection job/categorie
local PANEL_PLACE -- onglet placement
local PANEL_LIST -- onglet spawns enregistres
local rebuildPicker -- forward decl
local rebuildList -- forward decl
local nextDuplicate = 0

local function sendRemove(id)
	net.Start(NET.Remove)
	net.WriteUInt(id, 32)
	net.SendToServer()
end

local function sendDuplicate(id)
	net.Start(NET.Duplicate)
	net.WriteUInt(id, 32)
	net.SendToServer()
end

local function sendTeleport(id)
	net.Start(NET.Teleport)
	net.WriteUInt(id, 32)
	net.SendToServer()
end

local function sectionLabel(parent, text)
	local lbl = vgui.Create("DPanel", parent)
	lbl:Dock(TOP)
	lbl:DockMargin(0, S(4), 0, S(6))
	lbl:SetTall(S(20))
	lbl.Paint = function()
		draw.SimpleText(text, "LD.Overline", 0, S(2), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return lbl
end

local function makeChip(parent, id, label, isActiveFn, onClick)
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetTall(S(28))
	btn._id = id
	btn._label = label
	btn.Paint = function(self, w, h)
		local active = isActiveFn(self._id)
		local bg = active and C.inset or C.void
		draw.RoundedBox(S(4), 0, 0, w, h, bg)
		surface.SetDrawColor(active and C.red or C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(self._label, "LD.Caption", w * 0.5, h * 0.5, active and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	btn.DoClick = onClick
	return btn
end

local function buildRow(host, pt)
	local rgb = LD_SpawnPoint.KindRGB[pt.kind] or { 180, 180, 180 }
	local kindLabel = LD_SpawnPoint.KindLabel[pt.kind] or pt.kind
	local targetLabel = LD_SpawnPoint.FormatTarget(pt.kind, pt.target)

	local row = vgui.Create("DPanel", host)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, S(6))
	row:SetTall(S(64))
	row.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(rgb[1], rgb[2], rgb[3], 255)
		surface.DrawRect(0, 0, S(3), h)

		draw.SimpleText(string.format("#%d", pt.id), "LD.Overline", S(14), S(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(kindLabel .. " — " .. targetLabel, "LD.Body", S(14), S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(
			string.format("%.0f  %.0f  %.0f", pt.pos.x, pt.pos.y, pt.pos.z),
			"LD.Caption",
			S(14),
			S(44),
			C.muted,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_TOP
		)
	end

	local actW = S(86)
	local gap = S(6)

	local btnDel = UI.Button(row, "SUPPR.", "ghost", function()
		if not IsValid(FRAME) then return end
		UI.Confirm(FRAME, "Supprimer le spawn", string.format("Confirmer la suppression du spawn #%d ?", pt.id), function()
			sendRemove(pt.id)
		end, nil, "SUPPRIMER")
	end)
	btnDel:SetWide(actW)
	btnDel._font = "LD.Caption"

	local btnDup = UI.Button(row, "COPIER", "secondary", function(button)
		if RealTime() < nextDuplicate then return end
		nextDuplicate = RealTime() + 1.5
		button:SetEnabled(false)
		sendDuplicate(pt.id)
		timer.Simple(1.5, function()
			if IsValid(button) then button:SetEnabled(true) end
		end)
	end)
	btnDup:SetWide(actW)
	btnDup._font = "LD.Caption"

	local btnTp = UI.Button(row, "TP", "primary", function()
		sendTeleport(pt.id)
	end)
	btnTp:SetWide(actW)
	btnTp._font = "LD.Caption"

	row.PerformLayout = function(self, w, h)
		local y = (h - S(28)) * 0.5
		local x = w - S(12) - actW
		btnDel:SetPos(x, y)
		btnDel:SetSize(actW, S(28))
		x = x - gap - actW
		btnDup:SetPos(x, y)
		btnDup:SetSize(actW, S(28))
		x = x - gap - actW
		btnTp:SetPos(x, y)
		btnTp:SetSize(actW, S(28))
	end

	return row
end

--- Badge compteur de spawns (rouge si 0).
-- @param parent Panel
-- @param count number
-- @return Panel
local function spawnBadge(parent, count)
	local badge = vgui.Create("DPanel", parent)
	badge:SetMouseInputEnabled(false)
	badge._count = count
	badge.Paint = function(self, w, h)
		local zero = (self._count or 0) <= 0
		local bg = zero and C.inset or C.void
		draw.RoundedBox(S(4), 0, 0, w, h, bg)
		surface.SetDrawColor(zero and C.red or C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		local label = zero and "AUCUN" or string.format("%d", self._count)
		local col = zero and C.red or C.muted
		draw.SimpleText(label, "LD.Caption", w * 0.5, h * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	return badge
end

--- Ligne selectionnable (job ou categorie).
-- @param host Panel
-- @param opts table {kind, target, title, subtitle?, count, r,g,b}
local function buildPickerRow(host, opts)
	local count = opts.count or 0
	local zero = count <= 0
	local kind = opts.kind
	local target = opts.target
	local r, g, b = opts.r or 180, opts.g or 180, opts.b or 180

	local row = vgui.Create("DButton", host)
	row:SetText("")
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, S(4))
	row:SetTall(S(36))
	row._hover = 0
	row.Think = function(self)
		self._hover = Lerp(FrameTime() * 14, self._hover, self:IsHovered() and 1 or 0)
	end
	row.Paint = function(self, w, h)
		local _, curTarget = LD_SpawnPoint.GetToolSelection()
		local selected = curTarget == target and select(1, LD_SpawnPoint.GetToolSelection()) == kind
		if zero and not selected then
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor(22 + self._hover * 28))
			surface.DrawRect(0, 0, w, h)
		end
		draw.RoundedBox(S(4), 0, 0, w, h, selected and C.inset or C.void)
		surface.SetDrawColor(selected and C.red or (zero and C.red or C.border))
		surface.DrawOutlinedRect(0, 0, w, h, selected and 2 or 1)
		surface.SetDrawColor(r, g, b, 255)
		surface.DrawRect(0, 0, S(3), h)

		draw.SimpleText(opts.title, "LD.Body", S(12), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if opts.subtitle and opts.subtitle ~= "" then
			surface.SetFont("LD.Body")
			local tw = surface.GetTextSize(opts.title)
			draw.SimpleText(opts.subtitle, "LD.Caption", S(16) + tw, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return true
	end
	row.DoClick = function()
		LD_SpawnPoint.SetToolSelection(kind, target)
		surface.PlaySound("garrysmod/ui_click.wav")
	end

	local badge = spawnBadge(row, count)
	row.PerformLayout = function(self, w, h)
		local bw = zero and S(64) or S(40)
		badge:SetSize(bw, S(22))
		badge:SetPos(w - bw - S(8), (h - S(22)) * 0.5)
	end

	return row
end

--- Affiche l'onglet demande (place | list).
-- @param id string
local function showTab(id)
	TAB = id
	if IsValid(PANEL_PLACE) then PANEL_PLACE:SetVisible(id == "place") end
	if IsValid(PANEL_LIST) then PANEL_LIST:SetVisible(id == "list") end
	if id == "list" and IsValid(LIST_HOST) then
		rebuildList()
	elseif id == "place" and IsValid(PICKER_HOST) then
		rebuildPicker()
	end
end

--- Reconstruit la liste de selection job/categorie.
rebuildPicker = function()
	if not IsValid(PICKER_HOST) then return end
	PICKER_HOST:Clear()

	local kind = select(1, LD_SpawnPoint.GetToolSelection())

	if kind ~= "job" and kind ~= "category" then
		local hint = vgui.Create("DPanel", PICKER_HOST)
		hint:Dock(TOP)
		hint:SetTall(S(28))
		hint.Paint = function(_, w, h)
			local label = kind == "default" and "Spawn monde — aucune cible requise."
				or kind == "map" and "Spawn carte — aucune cible requise."
				or "Aucune cible."
			draw.SimpleText(label, "LD.Caption", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		PICKER_HOST:SetTall(S(32))
		return
	end

	local totalH = 0

	if kind == "job" then
		local groups = LD_SpawnPoint.ListJobsByCategory()
		local cur = select(2, LD_SpawnPoint.GetToolSelection())
		local matched = false

		for _, group in ipairs(groups) do
			local hdr = vgui.Create("DPanel", PICKER_HOST)
			hdr:Dock(TOP)
			hdr:DockMargin(0, S(4), 0, S(4))
			hdr:SetTall(S(18))
			local catCount = 0
			for _, j in ipairs(group.jobs) do
				catCount = catCount + LD_SpawnPoint.CountSpawns("job", j.command)
			end
			hdr.Paint = function(_, w, h)
				draw.SimpleText(string.upper(group.name), "LD.Overline", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(
					string.format("%d metier(s)  ·  %d spawn(s)", #group.jobs, catCount),
					"LD.Caption",
					w,
					h * 0.5,
					C.muted,
					TEXT_ALIGN_RIGHT,
					TEXT_ALIGN_CENTER
				)
			end
			totalH = totalH + S(26)

			for _, j in ipairs(group.jobs) do
				local count = LD_SpawnPoint.CountSpawns("job", j.command)
				local jr, jg, jb = LD_SpawnPoint.GetTargetRGB("job", j.command)
				buildPickerRow(PICKER_HOST, {
					kind = "job",
					target = j.command,
					title = j.name,
					count = count,
					r = jr, g = jg, b = jb,
				})
				totalH = totalH + S(40)
				if j.command == cur then matched = true end
			end
		end

		if not matched then
			-- Selectionne le 1er job sans spawn, sinon le 1er
			local pick
			for _, group in ipairs(groups) do
				for _, j in ipairs(group.jobs) do
					if LD_SpawnPoint.CountSpawns("job", j.command) <= 0 then
						pick = j.command
						break
					end
				end
				if pick then break end
			end
			if not pick and groups[1] and groups[1].jobs[1] then
				pick = groups[1].jobs[1].command
			end
			if pick then
				LD_SpawnPoint.SetToolSelection("job", pick)
			end
		end
	else
		-- Categories
		local cats = LD_SpawnPoint.ListCategories()
		local cur = select(2, LD_SpawnPoint.GetToolSelection())
		local matched = false

		for _, name in ipairs(cats) do
			local count = LD_SpawnPoint.CountSpawns("category", name)
			local cr, cg, cb = LD_SpawnPoint.GetTargetRGB("category", name)
			buildPickerRow(PICKER_HOST, {
				kind = "category",
				target = name,
				title = name,
				count = count,
				r = cr, g = cg, b = cb,
			})
			totalH = totalH + S(40)
			if name == cur then matched = true end
		end

		if not matched then
			local pick
			for _, name in ipairs(cats) do
				if LD_SpawnPoint.CountSpawns("category", name) <= 0 then
					pick = name
					break
				end
			end
			pick = pick or cats[1]
			if pick then
				LD_SpawnPoint.SetToolSelection("category", pick)
			end
		end
	end

	PICKER_HOST:SetTall(math.max(S(40), totalH + S(8)))
end

--- Reconstruit uniquement la liste des spawns (filtre).
rebuildList = function()
	if not IsValid(LIST_HOST) then return end
	LIST_HOST:Clear()

	local list = LD_SpawnPoint.ClientCache or {}
	local shown = 0
	for _, pt in ipairs(list) do
		if FILTER == "all" or pt.kind == FILTER then
			buildRow(LIST_HOST, pt)
			shown = shown + 1
		end
	end

	if shown == 0 then
		sectionLabel(LIST_HOST, "Aucun spawn pour ce filtre.")
		local hint = vgui.Create("DPanel", LIST_HOST)
		hint:Dock(TOP)
		hint:SetTall(S(48))
		hint.Paint = function(_, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			draw.SimpleText(
				"Choisissez un type ci-dessus, puis placez avec l'outil (clic gauche).",
				"LD.Body",
				S(12),
				h * 0.5,
				C.muted,
				TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER
			)
		end
	end

	LIST_HOST:SetTall(math.max(S(80), shown * S(70) + S(48)))
	LIST_HOST._shown = shown
	LIST_HOST._total = #list

	if IsValid(FRAME) and IsValid(FRAME._spmCount) then
		FRAME._spmCount._shown = shown
		FRAME._spmCount._total = #list
	end
end

--- Ouvre / reconstruit le menu de gestion des spawns.
function LD_SpawnPoint.OpenMenu()
	local ply = LocalPlayer()
	if not LD_SpawnPoint.CanManage(ply) then
		notification.AddLegacy("Accès refusé — superadmin requis.", NOTIFY_ERROR, 3)
		return
	end

	-- LDUI peut finir de charger après ce fichier.
	local kit = _G.LDUI
	if not kit or not kit.S or not kit.C or not kit.Frame then
		notification.AddLegacy("L’interface LDUI est indisponible.", NOTIFY_ERROR, 3)
		return
	end

	UI, S, C = kit, kit.S, kit.C
	LD_SpawnPoint.RequestSync()

	if IsValid(FRAME) then
		UI.CloseFrame(FRAME)
		FRAME = nil
	end

	local fr = UI.Frame({
		title = "SPAWN POINTS",
		overline = "CLEARANCE // ADMIN  ·  SPM",
		dept = "admin",
		wFrac = 0.55,
		hFrac = 0.82,
		minW = 720,
		minH = 560,
		maxW = 1100,
		maxH = 1000,
		draggable = true,
		footerH = 52,
	})
	FRAME = fr

	local content = fr._content
	content:DockPadding(S(16), S(12), S(16), S(8))

	--------------------------------------------------------------------
	-- Onglets
	--------------------------------------------------------------------
	local tabs = vgui.Create("DPanel", content)
	tabs:Dock(TOP)
	tabs:SetTall(S(32))
	tabs:DockMargin(0, 0, 0, S(10))
	tabs.Paint = function() end

	local tabDefs = {
		{ "place", "PLACEMENT" },
		{ "list", "SPAWNS ENREGISTRES" },
	}
	for _, def in ipairs(tabDefs) do
		local chip = makeChip(tabs, def[1], def[2], function(id)
			return TAB == id
		end, function(self)
			showTab(self._id)
		end)
		chip:Dock(LEFT)
		chip:SetWide(S(def[1] == "list" and 180 or 120))
		chip:DockMargin(0, 0, S(8), 0)
	end

	--------------------------------------------------------------------
	-- Panel PLACEMENT (plein espace)
	--------------------------------------------------------------------
	PANEL_PLACE = vgui.Create("DPanel", content)
	PANEL_PLACE:Dock(FILL)
	PANEL_PLACE.Paint = function() end

	sectionLabel(PANEL_PLACE, "TYPE & CIBLE  ·  outil")

	local placeBox = vgui.Create("DPanel", PANEL_PLACE)
	placeBox:Dock(FILL)
	placeBox:DockMargin(0, 0, 0, 0)
	placeBox.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local kindRow = vgui.Create("DPanel", placeBox)
	kindRow:Dock(TOP)
	kindRow:SetTall(S(32))
	kindRow:DockMargin(S(10), S(10), S(10), S(4))
	kindRow.Paint = function() end

	local kindDefs = {
		{ "job", "METIER" },
		{ "category", "CATEGORIE" },
		{ "default", "MONDE" },
		{ "map", "CARTE" },
	}
	for _, def in ipairs(kindDefs) do
		local chip = makeChip(kindRow, def[1], def[2], function(id)
			return select(1, LD_SpawnPoint.GetToolSelection()) == id
		end, function(self)
			LD_SpawnPoint.SetToolSelection(self._id, "")
			rebuildPicker()
		end)
		chip:Dock(LEFT)
		chip:SetWide(S(110))
		chip:DockMargin(0, 0, S(6), 0)
	end

	local legend = vgui.Create("DPanel", placeBox)
	legend:Dock(TOP)
	legend:SetTall(S(18))
	legend:DockMargin(S(10), 0, S(10), S(4))
	legend.Paint = function(_, w, h)
		draw.SimpleText("AUCUN = aucun spawn place  ·  chiffre = spawns lies", "LD.Caption", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local previewLbl = vgui.Create("DPanel", placeBox)
	previewLbl:Dock(BOTTOM)
	previewLbl:SetTall(S(22))
	previewLbl:DockMargin(S(10), 0, S(10), S(6))
	previewLbl.Paint = function(_, w, h)
		local kind, target = LD_SpawnPoint.GetToolSelection()
		local kindLbl = LD_SpawnPoint.KindLabel[kind] or kind
		local tgtLbl = LD_SpawnPoint.FormatTarget(kind, target)
		local count = (kind == "job" or kind == "category") and LD_SpawnPoint.CountSpawns(kind, target) or LD_SpawnPoint.CountSpawns(kind)
		local countTxt = string.format("%d spawn(s)", count)
		draw.SimpleText(
			string.format("Actif : %s  →  %s  ·  %s  |  Clic gauche outil = placer", kindLbl, tgtLbl, countTxt),
			"LD.Caption",
			0,
			h * 0.5,
			count <= 0 and C.red or C.text,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER
		)
	end

	local pickerScroll = vgui.Create("DScrollPanel", placeBox)
	pickerScroll:Dock(FILL)
	pickerScroll:DockMargin(S(10), 0, S(10), S(4))
	UI.StyleScroll(pickerScroll)

	PICKER_HOST = vgui.Create("DPanel", pickerScroll)
	PICKER_HOST:Dock(TOP)
	PICKER_HOST.Paint = function() end

	--------------------------------------------------------------------
	-- Panel SPAWNS ENREGISTRES
	--------------------------------------------------------------------
	PANEL_LIST = vgui.Create("DPanel", content)
	PANEL_LIST:Dock(FILL)
	PANEL_LIST.Paint = function() end

	sectionLabel(PANEL_LIST, "FILTRER LES SPAWNS")

	local filters = vgui.Create("DPanel", PANEL_LIST)
	filters:Dock(TOP)
	filters:SetTall(S(32))
	filters:DockMargin(0, 0, 0, S(8))
	filters.Paint = function() end

	local chips = {
		{ "all", "TOUS" },
		{ "job", "METIERS" },
		{ "category", "CATEGORIES" },
		{ "default", "MONDE" },
		{ "map", "CARTE" },
	}
	for _, c in ipairs(chips) do
		local chip = makeChip(filters, c[1], c[2], function(id)
			return FILTER == id
		end, function(self)
			FILTER = self._id
			rebuildList()
		end)
		chip:Dock(LEFT)
		chip:SetWide(S(96))
		chip:DockMargin(0, 0, S(6), 0)
	end

	local scroll = vgui.Create("DScrollPanel", PANEL_LIST)
	scroll:Dock(FILL)
	UI.StyleScroll(scroll)

	LIST_HOST = vgui.Create("DPanel", scroll)
	LIST_HOST:Dock(TOP)
	LIST_HOST.Paint = function() end

	-- Footer
	local footer = fr._footer
	if IsValid(footer) then
		footer:DockPadding(S(16), S(8), S(16), S(8))
		local countLbl = vgui.Create("DPanel", footer)
		countLbl:Dock(LEFT)
		countLbl:SetWide(S(260))
		countLbl._shown = 0
		countLbl._total = 0
		fr._spmCount = countLbl
		countLbl.Paint = function(self, w, h)
			draw.SimpleText(
				string.format("%d / %d  ·  %s", self._shown or 0, self._total or 0, game.GetMap()),
				"LD.Caption",
				0,
				h * 0.5,
				C.muted,
				TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER
			)
		end

		local refresh = UI.Button(footer, "ACTUALISER", "secondary", function()
			LD_SpawnPoint.RequestSync()
		end)
		refresh:Dock(RIGHT)
		refresh:SetWide(S(120))
		refresh:SetTall(S(32))
	end

	-- Affiche l'onglet courant (place par defaut)
	rebuildPicker()
	rebuildList()
	showTab(TAB or "place")
end

-- Rafraichit listes quand le serveur renvoie un sync
LD_SpawnPoint._OnSync = function()
	if IsValid(FRAME) then
		if IsValid(PICKER_HOST) then rebuildPicker() end
		if IsValid(LIST_HOST) then rebuildList() end
	end
end

concommand.Add("ld_spm", function()
	LD_SpawnPoint.OpenMenu()
end)

