-- oink.industries
-- lua source: addons/ld_ui_showcase/lua/ld_ui_showcase/client/cl_menu.lua
-- LD UI demo (shell Open) · kit≠ce fichier entier · LockDown/Raven · .cursor/DESIGN.md
LD_UIShowcase = LD_UIShowcase or {}

local S = function(v) return LD_UIShowcase.S(v) end
local C

local FRAME
local SCRATCH = Color(255, 255, 255, 255) -- mutate in Paint

local function notify(msg)
	notification.AddLegacy(msg, NOTIFY_GENERIC, 3)
	surface.PlaySound("buttons/button14.wav")
end

local function sectionLabel(parent, text)
	local lbl = vgui.Create("DPanel", parent)
	lbl:Dock(TOP)
	lbl:SetTall(S(28))
	lbl.Paint = function()
		draw.SimpleText(text, "LD.Overline", 0, S(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return lbl
end

--------------------------------------------------------------------
-- APERÇU — depts, chips, thèmes faction, type scale
--------------------------------------------------------------------
local function buildOverview(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	local intro = vgui.Create("DPanel", scroll)
	intro:Dock(TOP)
	intro:DockMargin(0, 0, S(8), S(12))
	intro:SetTall(S(72))
	intro.Paint = function(_, w, h)
		draw.SimpleText("COMPOSANTS · TYPO · COULEURS · MOTION", "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Charte LockDown — glass SCP", "LD.Headline", 0, S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Responsive S() · Dock · 1 blur racine · accent rouge ~10%", "LD.Small", 0, S(50), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local row = vgui.Create("DPanel", scroll)
	row:Dock(TOP)
	row:DockMargin(0, 0, S(8), S(12))
	row:SetTall(S(96))
	row.Paint = function() end

	local depts = {
		{"admin", "ADMIN", "Commande"},
		{"logistique", "LOGISTIQUE", "Supply"},
		{"secu", "SÉCURITÉ", "MTF / Guard"},
		{"recherche", "RECHERCHE", "Science"},
	}

	for i, d in ipairs(depts) do
		local card = LD_UIShowcase.Card(row, d[1])
		card:Dock(LEFT)
		card:DockMargin(0, 0, (i < #depts) and S(8) or 0, 0)
		card.PaintOver = function(_, w, h)
			draw.SimpleText(d[2], "LD.Subhead", S(14), S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(d[3], "LD.Caption", S(14), S(42), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("DEPT // " .. LDUI.Upper(d[1]), "LD.Overline", S(14), h - S(22), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	row.PerformLayout = function(self, w)
		local gap, n = S(8), #depts
		local cw = math.floor((w - gap * (n - 1)) / n)
		for _, child in ipairs(self:GetChildren()) do
			child:SetWide(cw)
		end
	end

	local chipRow = vgui.Create("DPanel", scroll)
	chipRow:Dock(TOP)
	chipRow:DockMargin(0, 0, S(8), S(16))
	chipRow:SetTall(S(28))
	chipRow.Paint = function() end

	local chips = {
		{"OK", C.ok, "ok"},
		{"WARN", C.warn, "warn"},
		{"ERR", C.err, "red"},
		{"INFO", C.info, "info"},
		{"SCP", C.scpBright, "scp"},
		{"D", C.classD, "classd"},
		{"FIM", C.fim, "fim"},
		{"IC", C.ic, "gold"},
		{"O5", C.o5Accent, "o5"},
		{"STAFF", C.staffAccent, "staff"},
	}
	for _, ch in ipairs(chips) do
		local chip = LD_UIShowcase.Chip(chipRow, ch[1], ch[2], ch[3])
		chip:Dock(LEFT)
		chip:DockMargin(0, 0, S(8), 0)
		chip:SetWide(S(ch[1] == "STAFF" and 72 or 56))
	end

	--------------------------------------------------------------------
	-- Thèmes faction
	--------------------------------------------------------------------
	local themeLbl = vgui.Create("DPanel", scroll)
	themeLbl:Dock(TOP)
	themeLbl:DockMargin(0, 0, S(8), S(8))
	themeLbl:SetTall(S(28))
	themeLbl.Paint = function()
		draw.SimpleText("THÈMES FACTION", "LD.Overline", 0, S(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local function paintFactionChrome(w, h, accent, borderA)
		surface.SetDrawColor(accent.r, accent.g, accent.b, 220)
		surface.DrawRect(0, 0, S(3), h)
		surface.SetDrawColor(accent.r, accent.g, accent.b, borderA or 40)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local function makeFactionCard(parent, data)
		local card = vgui.Create("DPanel", parent)
		card:Dock(LEFT)
		card:DockMargin(0, 0, S(8), 0)
		card._t = 0
		card._data = data
		if data.animate then
			card.Think = function(self)
				self._t = self._t + FrameTime()
			end
		end
		card.Paint = data.paint
		return card
	end

	-- Row 1: SCP (wide) + Classe D + FIM
	local themeRow1 = vgui.Create("DPanel", scroll)
	themeRow1:Dock(TOP)
	themeRow1:DockMargin(0, 0, S(8), S(8))
	themeRow1:SetTall(S(168))
	themeRow1.Paint = function() end

	local scpCard = makeFactionCard(themeRow1, {
		paint = function(_, w, h)
			LD_UIShowcase.PaintScpBg(w, h, { radius = S(6), intensity = 1 })
			draw.SimpleText("SCP / ANOMALIE", "LD.Overline", S(16), S(14), C.scpBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Rouge sombre", "LD.Headline", S(16), S(38), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("PaintScpBg · brume · micro-glitch", "LD.Caption", S(16), S(68), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#6E161C  ·  réutilisable UI", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	local classDCard = makeFactionCard(themeRow1, {
		paint = function(_, w, h)
			local r = S(6)
			draw.RoundedBox(r, 0, 0, w, h, C.classDBg)
			surface.SetDrawColor(C.classDSoft)
			surface.DrawRect(0, h - S(28), w, S(28))
			paintFactionChrome(w, h, C.classD, 50)
			draw.SimpleText("CLASSE D", "LD.Overline", S(16), S(14), C.classD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Orange", "LD.Headline", S(16), S(38), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Combinaison · low clearance", "LD.Caption", S(16), S(68), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#D26E24  ·  class-d", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	local fimCard = makeFactionCard(themeRow1, {
		paint = function(_, w, h)
			local r = S(6)
			draw.RoundedBox(r, 0, 0, w, h, C.fimBg)
			surface.SetMaterial(LD_UIShowcase.Mat.gradDown)
			surface.SetDrawColor(C.fimSoft)
			surface.DrawTexturedRect(1, 1, w - 2, S(36))
			paintFactionChrome(w, h, C.fim, 45)
			surface.SetDrawColor(C.fimBright.r, C.fimBright.g, C.fimBright.b, 30)
			surface.DrawRect(0, 0, w, 1)
			draw.SimpleText("FIM", "LD.Overline", S(16), S(14), C.fimBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Silver", "LD.Headline", S(16), S(38), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Métal froid · intervention", "LD.Caption", S(16), S(68), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#B0B0B8  ·  fim skin", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	themeRow1.PerformLayout = function(self, w)
		local gap = S(8)
		local side = math.floor((w - gap * 2) * 0.28)
		local scpW = w - gap * 2 - side * 2
		scpCard:SetWide(scpW)
		classDCard:SetWide(side)
		fimCard:SetWide(side)
	end

	-- Row 2: IC + O5 + Staff
	local themeRow2 = vgui.Create("DPanel", scroll)
	themeRow2:Dock(TOP)
	themeRow2:DockMargin(0, 0, S(8), S(16))
	themeRow2:SetTall(S(148))
	themeRow2.Paint = function() end

	local icCard = makeFactionCard(themeRow2, {
		paint = function(_, w, h)
			local r = S(6)
			draw.RoundedBox(r, 0, 0, w, h, C.icBg)
			surface.SetDrawColor(C.icSoft)
			surface.DrawRect(0, 0, w, S(2))
			paintFactionChrome(w, h, C.ic, 55)
			draw.SimpleText("IC", "LD.Overline", S(16), S(14), C.ic, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("IC", "LD.Headline", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Champagne · prestige partagé", "LD.Caption", S(16), S(64), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#C4A88C  ·  ic skin", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	local o5Card = makeFactionCard(themeRow2, {
		paint = function(_, w, h)
			local r = S(6)
			draw.RoundedBox(r, 0, 0, w, h, C.o5)
			draw.RoundedBox(r, S(1), S(1), w - S(2), h - S(2), C.o5Raised)
			surface.SetDrawColor(C.o5Border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			surface.SetDrawColor(C.o5Accent.r, C.o5Accent.g, C.o5Accent.b, 40)
			surface.DrawRect(0, S(8), S(2), h - S(16))
			surface.SetDrawColor(255, 255, 255, 14)
			surface.DrawRect(0, 0, w, 1)
			draw.SimpleText("O5", "LD.Overline", S(16), S(14), C.o5Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Noir opérationnel", "LD.Headline", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Commandement · zéro ornement", "LD.Caption", S(16), S(64), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#0A0A0A  ·  o5 ops", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	local staffCard = makeFactionCard(themeRow2, {
		paint = function(_, w, h)
			local r = S(6)
			draw.RoundedBox(r, 0, 0, w, h, C.staff)
			draw.RoundedBox(r, S(1), S(1), w - S(2), h - S(2), C.staffRaised)
			surface.SetDrawColor(C.staffBorder)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			surface.SetDrawColor(255, 255, 255, 20)
			surface.DrawRect(0, 0, w, 1)
			surface.SetDrawColor(C.staffAccent.r, C.staffAccent.g, C.staffAccent.b, 55)
			surface.DrawRect(0, S(8), S(2), h - S(16))
			draw.SimpleText("STAFF", "LD.Overline", S(16), S(14), C.staffAccent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Noir", "LD.Headline", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Chrome gris · pas de rouge", "LD.Caption", S(16), S(64), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("#080808  ·  staff skin", "LD.Mono", S(16), h - S(28), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end,
	})

	themeRow2.PerformLayout = function(self, w)
		local gap, n = S(8), 3
		local cw = math.floor((w - gap * (n - 1)) / n)
		icCard:SetWide(cw)
		o5Card:SetWide(cw)
		staffCard:SetWide(w - gap * (n - 1) - cw * (n - 1))
	end

	local typeCard = LD_UIShowcase.Card(scroll)
	typeCard:Dock(TOP)
	typeCard:DockMargin(0, 0, S(8), S(12))
	typeCard:SetTall(S(220))
	typeCard.PaintOver = function(_, w, h)
		local x, y = S(16), S(14)
		draw.SimpleText("TYPE SCALE", "LD.Overline", x, y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(22)
		draw.SimpleText("Display 32 — LOCKDOWN", "LD.Display", x, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(38)
		draw.SimpleText("Headline 22 — Site-19 Briefing", "LD.Headline", x, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(28)
		draw.SimpleText("Subhead 16 — Section Assets", "LD.Subhead", x, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(24)
		draw.SimpleText("Body 15 — Rapport opérationnel classifié, usage interne uniquement.", "LD.Body", x, y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(22)
		draw.SimpleText("Small 13 · Caption 11 · Mono: SCP-173-Δ", "LD.Small", x, y, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(18)
		draw.RoundedBox(S(4), x, y, S(210), S(20), C.redSoft)
		surface.SetDrawColor(C.redFocus)
		surface.DrawOutlinedRect(x, y, S(210), S(20), 1)
		draw.SimpleText("CLEARANCE // NIVEAU 3", "LD.Overline", x + S(10), y + S(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

--------------------------------------------------------------------
-- CONTRÔLES
--------------------------------------------------------------------
local function buildControls(host)
	local pad = vgui.Create("DPanel", host)
	pad:Dock(FILL)
	pad.Paint = function() end

	local left = vgui.Create("DScrollPanel", pad)
	left:Dock(LEFT)
	left:SetWide(S(340))
	left:DockMargin(0, 0, S(16), 0)
	LD_UIShowcase.StyleScroll(left)

	sectionLabel(left, "BUTTONS")

	local variants = {
		{"PRIMARY", "primary"},
		{"SECONDARY", "secondary"},
		{"GHOST", "ghost"},
		{"PRESTIGE", "gold"},
	}

	for _, v in ipairs(variants) do
		local b = LD_UIShowcase.Button(left, v[1], v[2], function()
			notify("Click · " .. v[1])
		end)
		b:Dock(TOP)
		b:DockMargin(0, 0, S(8), S(8))
		b:SetTall(S(40))
	end

	local dis = LD_UIShowcase.Button(left, "DISABLED", "primary")
	dis:Dock(TOP)
	dis:DockMargin(0, S(4), S(8), S(12))
	dis:SetTall(S(40))
	dis:SetEnabled(false)

	sectionLabel(left, "INPUTS")

	local input = LD_UIShowcase.Input(left, "Code d'accès…")
	input:Dock(TOP)
	input:DockMargin(0, 0, S(8), S(8))
	input:SetTall(S(40))

	local input2 = LD_UIShowcase.Input(left, "Référence dossier")
	input2:Dock(TOP)
	input2:DockMargin(0, 0, S(8), S(12))
	input2:SetTall(S(40))
	input2.Entry:SetValue("SCP-███")

	sectionLabel(left, "TOGGLES")

	local t1 = LD_UIShowcase.Toggle(left, "Verrouillage site", true, function(on)
		notify(on and "Site verrouillé" or "Site ouvert")
	end)
	t1:Dock(TOP)
	t1:DockMargin(0, 0, S(8), S(6))
	t1:SetTall(S(32))

	local t2 = LD_UIShowcase.Toggle(left, "Canal O5", false, function(on)
		notify(on and "Canal O5 actif" or "Canal O5 coupé")
	end)
	t2:Dock(TOP)
	t2:DockMargin(0, 0, S(8), S(12))
	t2:SetTall(S(32))

	sectionLabel(left, "SEGMENTED")

	local seg = LD_UIShowcase.Segmented(left, {"JOUR", "NUIT", "LOCK"}, function(_, name)
		notify("Mode · " .. name)
	end)
	seg:Dock(TOP)
	seg:DockMargin(0, 0, S(8), S(8))
	seg:SetTall(S(36))

	-- Right: list
	local right = LD_UIShowcase.Card(pad)
	right:Dock(FILL)

	local header = vgui.Create("DPanel", right)
	header:Dock(TOP)
	header:DockMargin(S(12), S(10), S(12), 0)
	header:SetTall(S(36))
	header.Paint = function()
		draw.SimpleText("LIST ROWS", "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Sélection · hover · barre 2px", "LD.Caption", 0, S(20), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local list = vgui.Create("DScrollPanel", right)
	list:Dock(FILL)
	list:DockMargin(S(4), S(4), S(8), S(8))
	LD_UIShowcase.StyleScroll(list)

	local items = {
		{"Agent ████", "Clearance 3 · MTF Epsilon-11"},
		{"Dr. Bright", "Recherche · Accès O5 restreint"},
		{"Garde C-12", "Sécurité · Poste B2"},
		{"Tech. Lira", "Logistique · Hangar 4"},
		{"Sujet D-9341", "Classe D · Quarantaine"},
		{"IA. Cascadia", "Système · Monitoring"},
		{"O5-█", "Conseil · canal prestige"},
		{"Interne Kline", "Médical · Aile C"},
	}

	local selected
	for _, it in ipairs(items) do
		local r = LD_UIShowcase.ListRow(list, it[1], it[2], function(row)
			if selected then selected._selected = false end
			row._selected = true
			selected = row
			notify("Sélection · " .. it[1])
		end)
		r:Dock(TOP)
		r:SetTall(S(48))
	end
end

--------------------------------------------------------------------
-- PANNEAUX
--------------------------------------------------------------------
local function buildPanels(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	sectionLabel(scroll, "PROGRESS")

	local p1 = LD_UIShowcase.Progress(scroll, "CONTENEMENT", 0.72)
	p1:Dock(TOP)
	p1:DockMargin(0, 0, S(8), S(10))
	p1:SetTall(S(36))

	local p2 = LD_UIShowcase.Progress(scroll, "RÉPARATION", 0.38)
	p2._fill = C.ok
	p2:Dock(TOP)
	p2:DockMargin(0, 0, S(8), S(10))
	p2:SetTall(S(36))

	local p3 = LD_UIShowcase.Progress(scroll, "ALERTE", 0.91)
	p3._fill = C.warn
	p3:Dock(TOP)
	p3:DockMargin(0, 0, S(8), S(16))
	p3:SetTall(S(36))

	local t = 0
	local driver = vgui.Create("DPanel", scroll)
	driver:SetTall(0)
	driver:Dock(TOP)
	driver.Think = function()
		if not host:IsVisible() then return end
		t = t + FrameTime()
		p1:SetValue(0.55 + math.sin(t * 0.7) * 0.2)
		p2:SetValue(0.4 + math.sin(t * 0.45 + 1) * 0.25)
		p3:SetValue(0.75 + math.sin(t * 1.1) * 0.15)
	end

	sectionLabel(scroll, "STEPPER")

	local step = LD_UIShowcase.Stepper(scroll, {"IDENTITÉ", "BRIEFING", "DÉPLOIEMENT", "RAPPORT"}, 2)
	step:Dock(TOP)
	step:DockMargin(0, 0, S(8), S(8))
	step:SetTall(S(48))

	local stepBtns = vgui.Create("DPanel", scroll)
	stepBtns:Dock(TOP)
	stepBtns:DockMargin(0, 0, S(8), S(16))
	stepBtns:SetTall(S(36))
	stepBtns.Paint = function() end

	local prev = LD_UIShowcase.Button(stepBtns, "PRÉC.", "secondary", function()
		step:SetActive(step._active - 1)
	end)
	prev:Dock(LEFT)
	prev:SetWide(S(100))
	prev:DockMargin(0, 0, S(8), 0)

	local nextb = LD_UIShowcase.Button(stepBtns, "SUIVANT", "primary", function()
		step:SetActive(step._active + 1)
	end)
	nextb:Dock(LEFT)
	nextb:SetWide(S(120))

	sectionLabel(scroll, "ACCORDÉON")

	local acc1 = LD_UIShowcase.Accordion(scroll, "Protocole Lockdown",
		"Activation manuelle du confinement sectoriel.\nClearance 3 requise. Notification automatique MTF.")
	acc1:Dock(TOP)
	acc1:DockMargin(0, 0, S(8), S(8))

	local acc2 = LD_UIShowcase.Accordion(scroll, "Canal prestige O5",
		"Réservé conseil. Teinte champagne — jamais jaune saturé.\nUsage rare, confirmation double.")
	acc2:Dock(TOP)
	acc2:DockMargin(0, 0, S(8), S(8))

	local acc3 = LD_UIShowcase.Accordion(scroll, "Règles de contraste",
		"Pas de rouge texte sur glass.\nBadges opaques · overlines en muted clair · primary hover lisible.")
	acc3:Dock(TOP)
	acc3:DockMargin(0, 0, S(8), S(16))

	sectionLabel(scroll, "ACTIONS RAPIDES")

	local actions = vgui.Create("DPanel", scroll)
	actions:Dock(TOP)
	actions:DockMargin(0, 0, S(8), S(12))
	actions:SetTall(S(44))
	actions.Paint = function() end

	local a1 = LD_UIShowcase.Button(actions, "VALIDER", "primary", function() notify("Validé") end)
	a1:Dock(LEFT)
	a1:SetWide(S(120))
	a1:DockMargin(0, 0, S(8), 0)

	local a2 = LD_UIShowcase.Button(actions, "ANNULER", "secondary", function() notify("Annulé") end)
	a2:Dock(LEFT)
	a2:SetWide(S(120))
	a2:DockMargin(0, 0, S(8), 0)

	local a3 = LD_UIShowcase.Button(actions, "O5", "gold", function() notify("Canal prestige") end)
	a3:Dock(LEFT)
	a3:SetWide(S(80))
end

--------------------------------------------------------------------
-- MOTION
--------------------------------------------------------------------
local function buildMotion(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	-- stop anim Think when tab hidden
	local function onTab(fn)
		return function(self)
			if not host:IsVisible() then return end
			fn(self)
		end
	end

	-- Pulse live
	local card = LD_UIShowcase.Card(scroll)
	card:Dock(TOP)
	card:SetTall(S(120))
	card:DockMargin(0, 0, S(8), S(10))
	card._pulse = 0
	card.Think = onTab(function(self)
		self._pulse = (self._pulse + FrameTime() * 1.2) % 1
	end)
	card.PaintOver = function(self, w, h)
		local a = 50 + math.floor(math.abs(math.sin(self._pulse * math.pi * 2)) * 140)
		draw.SimpleText("PULSE STATUT", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Indicateur live — alpha sinusoïdal", "LD.Subhead", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, a)
		surface.DrawRect(S(16), h - S(32), S(10), S(10))
		draw.SimpleText("LIVE CHANNEL", "LD.Caption", S(34), h - S(27), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	-- Sweep / scanline
	local sweep = LD_UIShowcase.Card(scroll)
	sweep:Dock(TOP)
	sweep:SetTall(S(128))
	sweep:DockMargin(0, 0, S(8), S(10))
	sweep._t = 0
	sweep._dir = 1
	sweep.Think = onTab(function(self)
		self._t = self._t + FrameTime() * 0.42 * self._dir
		if self._t >= 1 then
			self._t = 1
			self._dir = -1
		elseif self._t <= 0 then
			self._t = 0
			self._dir = 1
		end
	end)
	sweep.PaintOver = function(self, w, h)
		draw.SimpleText("SCAN SWEEP", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Balayage aller-retour · trail soft", "LD.Subhead", S(16), S(32), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local pad = S(16)
		local trackY = S(68)
		local trackH = S(36)
		local trackW = w - pad * 2
		local trackX = pad

		-- Track well
		draw.RoundedBox(S(4), trackX, trackY, trackW, trackH, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(trackX, trackY, trackW, trackH, 1)

		-- Tick marks
		surface.SetDrawColor(255, 248, 240, 22)
		for i = 0, 8 do
			local tx = trackX + trackW * (i / 8)
			local tall = (i % 4 == 0) and S(8) or S(4)
			surface.DrawRect(tx, trackY + trackH - tall - S(2), 1, tall)
		end

		-- Ease in-out for position
		local e = self._t * self._t * (3 - 2 * self._t)
		local headX = trackX + S(4) + (trackW - S(8)) * e
		local trailW = S(72)
		local trailX = headX - (self._dir > 0 and trailW or 0)
		if self._dir < 0 then
			trailX = headX
		end

		-- Soft trail (gradient, clipped to track)
		-- Opaque côté tête, fade vers l'arrière
		local mat = self._dir > 0 and LD_UIShowcase.Mat.gradRight or LD_UIShowcase.Mat.gradLeft
		surface.SetMaterial(mat)
		surface.SetDrawColor(194, 59, 59, 55)
		local clipL = math.max(trailX, trackX + 1)
		local clipR = math.min(trailX + trailW, trackX + trackW - 1)
		if clipR > clipL then
			surface.DrawTexturedRect(clipL, trackY + S(6), clipR - clipL, trackH - S(12))
		end

		-- Head beam
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, 200)
		surface.DrawRect(headX - S(1), trackY + S(4), S(2), trackH - S(8))
		-- Caps
		surface.SetDrawColor(255, 248, 240, 90)
		surface.DrawRect(headX - S(4), trackY + S(4), S(8), S(2))
		surface.DrawRect(headX - S(4), trackY + trackH - S(6), S(8), S(2))

		-- Readout
		local pct = math.floor(e * 100)
		draw.SimpleText(string.format("SCAN %03d%%", pct), "LD.Caption", trackX + trackW, trackY - S(4), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end

	-- Count-up
	local count = LD_UIShowcase.Card(scroll)
	count:Dock(TOP)
	count:SetTall(S(100))
	count:DockMargin(0, 0, S(8), S(10))
	count._v = 0
	count._target = 847
	count.Think = onTab(function(self)
		self._v = Lerp(FrameTime() * 2.2, self._v, self._target)
	end)
	count.PaintOver = function(self, w, h)
		draw.SimpleText("COUNT-UP", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(string.format("%04d", math.floor(self._v + 0.5)), "LD.Display", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Personnels actifs · site", "LD.Caption", S(16), h - S(22), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	--------------------------------------------------------------------
	-- Typewriter
	--------------------------------------------------------------------
	local typew = LD_UIShowcase.Card(scroll)
	typew:Dock(TOP)
	typew:SetTall(S(100))
	typew:DockMargin(0, 0, S(8), S(10))
	typew._full = "ACCES AUTORISE -- SECTEUR B2 -- CLEARANCE 3"
	typew._n = 0
	typew._timer = 0
	typew._hold = 0
	typew._blink = 0
	typew.Think = onTab(function(self)
		self._blink = (self._blink + FrameTime() * 2.5) % 1
		if self._hold > 0 then
			self._hold = self._hold - FrameTime()
			if self._hold <= 0 then
				self._n = 0
			end
			return
		end
		self._timer = self._timer + FrameTime()
		if self._timer > 0.045 then
			self._timer = 0
			self._n = math.min(#self._full, self._n + 1)
			if self._n >= #self._full then
				self._hold = 1.6
			end
		end
	end)
	typew.PaintOver = function(self, w, h)
		draw.SimpleText("TYPEWRITER", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local shown = string.sub(self._full, 1, self._n)
		local cursor = (self._blink < 0.55) and "▌" or " "
		draw.SimpleText(shown .. cursor, "LD.Mono", S(16), S(48), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	--------------------------------------------------------------------
	-- Stagger fade-in rows
	--------------------------------------------------------------------
	local stagger = LD_UIShowcase.Card(scroll)
	stagger:Dock(TOP)
	stagger:SetTall(S(150))
	stagger:DockMargin(0, 0, S(8), S(10))
	stagger._t = 0
	stagger._rows = {"MTF Epsilon-11 en route", "Quarantaine aile C active", "Drone Cascadia — online", "Canal O5 — veille"}
	stagger.Think = onTab(function(self)
		self._t = self._t + FrameTime()
		if self._t > 4.2 then self._t = 0 end
	end)
	stagger.PaintOver = function(self, w, h)
		draw.SimpleText("STAGGER FADE", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Entrée décalée des lignes", "LD.Caption", S(16), S(28), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		for i, line in ipairs(self._rows) do
			local localT = math.Clamp((self._t - (i - 1) * 0.22) / 0.45, 0, 1)
			local e = localT * localT * (3 - 2 * localT)
			local a = math.floor(e * 255)
			local xOff = math.floor((1 - e) * S(18))
			local y = S(52) + (i - 1) * S(22)
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor(a * 0.7))
			surface.DrawRect(S(16) + xOff, y + S(4), S(2), S(10))
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.text.r, C.text.g, C.text.b, a
			draw.SimpleText(line, "LD.Body", S(26) + xOff, y, SCRATCH, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	--------------------------------------------------------------------
	-- Dot loader
	--------------------------------------------------------------------
	local dots = LD_UIShowcase.Card(scroll)
	dots:Dock(TOP)
	dots:SetTall(S(88))
	dots:DockMargin(0, 0, S(8), S(10))
	dots._t = 0
	dots.Think = onTab(function(self)
		self._t = self._t + FrameTime()
	end)
	dots.PaintOver = function(self, w, h)
		draw.SimpleText("DOT LOADER", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Attente / sync", "LD.Subhead", S(16), S(34), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local baseX, baseY = w - S(80), h * 0.55
		for i = 0, 2 do
			local wave = math.sin(self._t * 4 + i * 0.7)
			local a = 80 + math.floor((wave * 0.5 + 0.5) * 160)
			local y = baseY + wave * S(4)
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, a)
			surface.DrawRect(baseX + i * S(14), y, S(8), S(8))
		end
	end

	--------------------------------------------------------------------
	-- Radar ping
	--------------------------------------------------------------------
	local radar = LD_UIShowcase.Card(scroll)
	radar:Dock(TOP)
	radar:SetTall(S(120))
	radar:DockMargin(0, 0, S(8), S(10))
	radar._t = 0
	radar.Think = onTab(function(self)
		self._t = (self._t + FrameTime() * 0.55) % 1
	end)
	radar.PaintOver = function(self, w, h)
		draw.SimpleText("RADAR PING", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Ondes concentriques — alerte soft", "LD.Caption", S(16), S(28), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local cx, cy = w - S(70), h * 0.58
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, 220)
		surface.DrawRect(cx - S(3), cy - S(3), S(6), S(6))

		for i = 0, 2 do
			local p = (self._t + i * 0.33) % 1
			local rad = S(10) + p * S(42)
			local a = math.floor((1 - p) * 110)
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, a)
			surface.DrawOutlinedRect(cx - rad, cy - rad, rad * 2, rad * 2, 1)
		end
	end

	--------------------------------------------------------------------
	-- Crossfade status
	--------------------------------------------------------------------
	local xf = LD_UIShowcase.Card(scroll)
	xf:Dock(TOP)
	xf:SetTall(S(96))
	xf:DockMargin(0, 0, S(8), S(10))
	xf._states = {
		{label = "NOMINAL", col = C.ok},
		{label = "ATTENTION", col = C.warn},
		{label = "CRITIQUE", col = C.err},
	}
	xf._i = 1
	xf._blend = 1
	xf._timer = 0
	xf.Think = onTab(function(self)
		self._timer = self._timer + FrameTime()
		if self._timer > 2.2 then
			self._timer = 0
			self._i = self._i % #self._states + 1
			self._blend = 0
		end
		self._blend = Lerp(FrameTime() * 5, self._blend, 1)
	end)
	xf.PaintOver = function(self, w, h)
		draw.SimpleText("CROSSFADE STATUS", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local st = self._states[self._i]
		local a = math.floor(self._blend * 255)
		SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = st.col.r, st.col.g, st.col.b, a
		draw.RoundedBox(S(4), S(16), S(48), S(12), S(12), SCRATCH)
		SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = C.text.r, C.text.g, C.text.b, a
		draw.SimpleText(st.label, "LD.Headline", S(38), S(44), SCRATCH, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	--------------------------------------------------------------------
	-- Slide-in strip
	--------------------------------------------------------------------
	local slide = LD_UIShowcase.Card(scroll)
	slide:Dock(TOP)
	slide:SetTall(S(100))
	slide:DockMargin(0, 0, S(8), S(10))
	slide._t = 0
	slide.Think = onTab(function(self)
		self._t = self._t + FrameTime()
		if self._t > 3.4 then self._t = 0 end
	end)
	slide.PaintOver = function(self, w, h)
		draw.SimpleText("SLIDE-IN STRIP", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local phase
		if self._t < 0.55 then
			phase = self._t / 0.55
		elseif self._t < 2.5 then
			phase = 1
		else
			phase = 1 - (self._t - 2.5) / 0.9
		end
		phase = math.Clamp(phase, 0, 1)
		local e = phase * phase * (3 - 2 * phase)
		local stripH = S(36)
		local y = h - stripH - S(12)
		local x = math.floor((-w + S(16)) * (1 - e) + S(16) * e)
		local sw = w - S(32)

		draw.RoundedBox(S(4), x, y, sw, stripH, C.void)
		surface.SetDrawColor(C.red)
		surface.DrawRect(x, y, S(3), stripH)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(x, y, sw, stripH, 1)
		draw.SimpleText("NOTIFICATION · BREACH CONTAINED", "LD.Caption", x + S(14), y + stripH * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	--------------------------------------------------------------------
	-- Shake (error)
	--------------------------------------------------------------------
	local shake = LD_UIShowcase.Card(scroll)
	shake:Dock(TOP)
	shake:SetTall(S(110))
	shake:DockMargin(0, 0, S(8), S(10))
	shake._shake = 0

	local shakeLbl = vgui.Create("DPanel", shake)
	shakeLbl:Dock(TOP)
	shakeLbl:SetTall(S(40))
	shakeLbl.Paint = function()
		draw.SimpleText("SHAKE ERROR", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Feedback refus / validation échouée", "LD.Caption", S(16), S(28), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local shakeRow = vgui.Create("DPanel", shake)
	shakeRow:Dock(FILL)
	shakeRow:DockMargin(S(16), 0, S(16), S(12))
	shakeRow.Paint = function() end
	shakeRow.Think = onTab(function()
		if shake._shake > 0 then
			shake._shake = math.max(0, shake._shake - FrameTime())
		end
	end)

	local shakeBtn = LD_UIShowcase.Button(shakeRow, "REFUSER", "secondary", function()
		shake._shake = 0.35
		surface.PlaySound("buttons/button10.wav")
		notify("Accès refusé")
	end)
	shakeBtn:Dock(LEFT)
	shakeBtn:SetWide(S(140))
	shakeBtn.PaintOver = function(self, w, h)
		if shake._shake <= 0 then return end
		local ox = math.sin(CurTime() * 55) * S(4) * (shake._shake / 0.35)
		-- redraw label offset illusion via red flash edge
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor(120 * (shake._shake / 0.35)))
		surface.DrawOutlinedRect(ox, 0, w, h, 2)
	end

	local fakeField = vgui.Create("DPanel", shakeRow)
	fakeField:Dock(FILL)
	fakeField:DockMargin(S(12), 0, 0, 0)
	fakeField.Paint = function(self, w, h)
		local ox = 0
		if shake._shake > 0 then
			ox = math.sin(CurTime() * 55) * S(5) * (shake._shake / 0.35)
		end
		draw.RoundedBox(S(4), ox, 0, w, h, C.void)
		surface.SetDrawColor(shake._shake > 0 and C.redFocus or C.border)
		surface.DrawOutlinedRect(ox, 0, w, h, 1)
		draw.SimpleText("code invalide", "LD.Body", ox + S(12), h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	--------------------------------------------------------------------
	-- Marquee
	--------------------------------------------------------------------
	local marq = LD_UIShowcase.Card(scroll)
	marq:Dock(TOP)
	marq:SetTall(S(88))
	marq:DockMargin(0, 0, S(8), S(10))
	marq._x = 0
	marq._text = "  ///  CLASSIFIED  ·  DO NOT DISTRIBUTE  ·  SITE-19 OPS  ·  LOCKDOWN PROTOCOL ACTIVE  ·  "
	marq.Think = onTab(function(self)
		if not self._tw then
			surface.SetFont("LD.Caption")
			self._tw = surface.GetTextSize(self._text)
		end
		self._x = self._x - FrameTime() * S(48)
		if self._x < -self._tw then self._x = 0 end
	end)
	marq.PaintOver = function(self, w, h)
		draw.SimpleText("MARQUEE", "LD.Overline", S(16), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local bandY = S(44)
		local bx, by = S(16), bandY
		local bw, bh = w - S(32), S(28)
		draw.RoundedBox(S(4), bx, by, bw, bh, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(bx, by, bw, bh, 1)

		local sx, sy = self:LocalToScreen(bx + 2, by + 2)
		local sx2, sy2 = self:LocalToScreen(bx + bw - 2, by + bh - 2)
		render.SetScissorRect(sx, sy, sx2, sy2, true)
		surface.SetFont("LD.Caption")
		local tw = surface.GetTextSize(self._text)
		draw.SimpleText(self._text, "LD.Caption", bx + 4 + self._x, by + bh * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self._text, "LD.Caption", bx + 4 + self._x + tw, by + bh * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		render.SetScissorRect(0, 0, 0, 0, false)
	end

	--------------------------------------------------------------------
	-- Press / scale buttons
	--------------------------------------------------------------------
	local pressCard = LD_UIShowcase.Card(scroll)
	pressCard:Dock(TOP)
	pressCard:SetTall(S(110))
	pressCard:DockMargin(0, 0, S(8), S(10))

	local pressLbl = vgui.Create("DPanel", pressCard)
	pressLbl:Dock(TOP)
	pressLbl:SetTall(S(40))
	pressLbl.Paint = function()
		draw.SimpleText("PRESS FEEDBACK", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("AlphaTo + son — feedback immédiat", "LD.Caption", S(16), S(28), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local pressRow = vgui.Create("DPanel", pressCard)
	pressRow:Dock(FILL)
	pressRow:DockMargin(S(16), 0, S(16), S(12))
	pressRow.Paint = function() end

	local pb = LD_UIShowcase.Button(pressRow, "PULSER", "primary", function(btn)
		btn:SetAlpha(120)
		btn:AlphaTo(255, 0.2, 0)
		notify("Pulse feedback")
	end)
	pb:Dock(LEFT)
	pb:SetWide(S(140))
	pb:DockMargin(0, 0, S(8), 0)

	local pb2 = LD_UIShowcase.Button(pressRow, "RELOAD COUNT", "secondary", function()
		count._v = 0
		count._target = math.random(200, 999)
		notify("Count reset → " .. count._target)
	end)
	pb2:Dock(LEFT)
	pb2:SetWide(S(160))
	pb2:DockMargin(0, 0, S(8), 0)

	local pb3 = LD_UIShowcase.Button(pressRow, "REPLAY STAGGER", "ghost", function()
		stagger._t = 0
		typew._n = 0
		typew._hold = 0
		notify("Replay motion")
	end)
	pb3:Dock(LEFT)
	pb3:SetWide(S(150))

	-- Tips
	local tips = LD_UIShowcase.Card(scroll)
	tips:Dock(TOP)
	tips:DockMargin(0, 0, S(8), S(8))
	tips:SetTall(S(260))
	tips.PaintOver = function(_, w, h)
		local lines = {
			"• Hover Lerp · tab underline slide",
			"• Pulse · scan sweep · count-up · typewriter",
			"• Stagger fade · dot loader · radar ping",
			"• Crossfade status · slide-in strip",
			"• Shake error · marquee · press AlphaTo",
			"• Progress shimmer · accordion height",
			"• Pas de glow néon — présence discrète",
		}
		draw.SimpleText("MOTION KIT", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local y = S(40)
		for _, line in ipairs(lines) do
			draw.SimpleText(line, "LD.Body", S(16), y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + S(26)
		end
	end
end

--------------------------------------------------------------------
-- MENUS (verticaux) — galerie d'exemples
--------------------------------------------------------------------
local function menuExampleHeader(parent, title, subtitle)
	local h = vgui.Create("DPanel", parent)
	h:Dock(TOP)
	h:DockMargin(0, 0, S(8), S(8))
	h:SetTall(S(44))
	h.Paint = function()
		draw.SimpleText(title, "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(subtitle, "LD.Subhead", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return h
end

local function buildMenus(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	menuExampleHeader(scroll, "VERTICAL MENUS", "Exemples prêts à réutiliser — sidebar, rail, métiers, icônes")

	--------------------------------------------------------------------
	-- Exemple 1 : App shell (sidebar + rail + détail)
	--------------------------------------------------------------------
	local ex1 = LD_UIShowcase.Card(scroll)
	ex1:Dock(TOP)
	ex1:DockMargin(0, 0, S(8), S(14))
	ex1:SetTall(S(380))

	local ex1head = vgui.Create("DPanel", ex1)
	ex1head:Dock(TOP)
	ex1head:SetTall(S(40))
	ex1head:DockMargin(S(12), S(8), S(12), 0)
	ex1head.Paint = function()
		draw.SimpleText("01  ·  APP SHELL", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Sidebar sections + rail icônes + panneau détail", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local ex1body = vgui.Create("DPanel", ex1)
	ex1body:Dock(FILL)
	ex1body:DockMargin(S(12), S(4), S(12), S(12))
	ex1body.Paint = function() end
	ex1body._label = "Tableau de bord"
	ex1body._id = "dashboard"

	local side = LD_UIShowcase.VerticalMenu(ex1body, {
		{section = "COMMAND"},
		{id = "dashboard", label = "Tableau de bord", hint = "Vue site", icon = "grid", default = true},
		{id = "personnel", label = "Personnel", hint = "Effectifs", icon = "user", badge = "12"},
		{id = "alerts", label = "Alertes", hint = "Prioritaire", icon = "alert", badge = "3"},
		{id = "search", label = "Recherche", hint = "Index", icon = "search"},
		{section = "SECTORS"},
		{id = "sec_b2", label = "Secteur B2", hint = "Confinement", icon = "shield"},
		{id = "sec_c", label = "Aile C", hint = "Quarantaine", icon = "lock"},
		{id = "hangar", label = "Hangar 4", hint = "Logistique", icon = "box"},
		{section = "SYSTEM"},
		{id = "logs", label = "Journaux", hint = "Audit", icon = "list"},
		{id = "settings", label = "Paramètres", hint = "Clearance 4+", icon = "gear"},
	}, function(id, label)
		ex1body._id = id
		ex1body._label = label
		notify("Shell · " .. label)
	end)
	side:Dock(LEFT)
	side:SetWide(S(220))
	side:DockMargin(0, 0, S(8), 0)

	local rail = LD_UIShowcase.VerticalRail(ex1body, {
		{id = "home", label = "Accueil", icon = "home", default = true},
		{id = "map", label = "Carte", icon = "map"},
		{id = "radio", label = "Radio", icon = "radio"},
		{id = "files", label = "Dossiers", icon = "file"},
		{id = "clock", label = "Horaires", icon = "clock"},
		{id = "admin", label = "Admin", icon = "gear"},
	}, function(_, label)
		notify("Rail · " .. label)
	end)
	rail:Dock(LEFT)
	rail:SetWide(S(48))
	rail:DockMargin(0, 0, S(8), 0)

	local detail = vgui.Create("DPanel", ex1body)
	detail:Dock(FILL)
	detail.Paint = function(_, w, h)
		-- Même fond inset que sidebar / rail
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)

		draw.SimpleText("CONTEXT", "LD.Overline", S(14), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(ex1body._label or "—", "LD.Headline", S(14), S(34), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("route · " .. (ex1body._id or "?"), "LD.Caption", S(14), S(60), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Clique un item à gauche pour changer le contexte.", "LD.Body", S(14), S(90), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	--------------------------------------------------------------------
	-- Exemple 2 + 3 : F4 métiers | Admin (côte à côte)
	--------------------------------------------------------------------
	local row2 = vgui.Create("DPanel", scroll)
	row2:Dock(TOP)
	row2:DockMargin(0, 0, S(8), S(14))
	row2:SetTall(S(320))
	row2.Paint = function() end

	local cardF4 = LD_UIShowcase.Card(row2)
	cardF4:Dock(LEFT)
	cardF4:DockMargin(0, 0, S(8), 0)
	local cardAdm = LD_UIShowcase.Card(row2)
	cardAdm:Dock(FILL)

	row2.PerformLayout = function(self, w)
		cardF4:SetWide(math.floor((w - S(8)) * 0.48))
	end

	local f4h = vgui.Create("DPanel", cardF4)
	f4h:Dock(TOP)
	f4h:SetTall(S(40))
	f4h:DockMargin(S(12), S(8), S(12), 0)
	f4h.Paint = function()
		draw.SimpleText("02  ·  F4 / MÉTIERS", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Catégories jobs DarkRP-like", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local f4menu = LD_UIShowcase.VerticalMenu(cardF4, {
		{section = "CIVILS"},
		{id = "cit", label = "Citoyen", hint = "Salaire bas", icon = "user", default = true},
		{id = "med", label = "Médecin", hint = "Soins", icon = "shield", badge = "VIP"},
		{id = "cook", label = "Cuisinier", hint = "Food", icon = "box"},
		{section = "GOUVERNEMENT"},
		{id = "cp", label = "Protection Civile", hint = "Unité", icon = "shield", badge = "4"},
		{id = "ow", label = "Overwatch", hint = "Elite", icon = "warn"},
		{section = "CRIME"},
		{id = "gang", label = "Gangster", hint = "Illégal", icon = "lock"},
		{id = "mob", label = "Mob Boss", hint = "Leader", icon = "user"},
	}, function(_, label)
		notify("Job · " .. label)
	end)
	f4menu:Dock(FILL)
	f4menu:DockMargin(S(10), S(4), S(10), S(10))

	local admh = vgui.Create("DPanel", cardAdm)
	admh:Dock(TOP)
	admh:SetTall(S(40))
	admh:DockMargin(S(12), S(8), S(12), 0)
	admh.Paint = function()
		draw.SimpleText("03  ·  ADMIN / MODÉRATION", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Outils staff · badges statut", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local admmenu = LD_UIShowcase.VerticalMenu(cardAdm, {
		{section = "JOUEURS"},
		{id = "plist", label = "Liste joueurs", hint = "24 connectés", icon = "user", badge = "24", default = true},
		{id = "warns", label = "Avertissements", hint = "File", icon = "warn", badge = "2"},
		{id = "bans", label = "Bans", hint = "Historique", icon = "lock"},
		{section = "SERVEUR"},
		{id = "cmds", label = "Commandes", hint = "SAM / ULX", icon = "list"},
		{id = "logs", label = "Logs", hint = "GAS / bLogs", icon = "file"},
		{id = "map", label = "Changer map", hint = "Vote / force", icon = "map"},
		{section = "URGENCE"},
		{id = "cleanup", label = "Cleanup props", hint = "Zone", icon = "power"},
		{id = "lockdown", label = "Lockdown RP", hint = "Global", icon = "alert", badge = "!"},
	}, function(_, label)
		notify("Admin · " .. label)
	end)
	admmenu:Dock(FILL)
	admmenu:DockMargin(S(10), S(4), S(10), S(10))

	--------------------------------------------------------------------
	-- Exemple 4 + 5 : Armurerie | Dossiers SCP
	--------------------------------------------------------------------
	local row3 = vgui.Create("DPanel", scroll)
	row3:Dock(TOP)
	row3:DockMargin(0, 0, S(8), S(14))
	row3:SetTall(S(300))
	row3.Paint = function() end

	local cardArm = LD_UIShowcase.Card(row3)
	cardArm:Dock(LEFT)
	cardArm:DockMargin(0, 0, S(8), 0)
	local cardScp = LD_UIShowcase.Card(row3)
	cardScp:Dock(FILL)

	row3.PerformLayout = function(self, w)
		cardArm:SetWide(math.floor((w - S(8)) * 0.48))
	end

	local armh = vgui.Create("DPanel", cardArm)
	armh:Dock(TOP)
	armh:SetTall(S(40))
	armh:DockMargin(S(12), S(8), S(12), 0)
	armh.Paint = function()
		draw.SimpleText("04  ·  ARMURERIE", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Catégories équipements", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local armmenu = LD_UIShowcase.VerticalMenu(cardArm, {
		{section = "ARMEMENT"},
		{id = "prim", label = "Primaires", hint = "Fusils / SMG", icon = "box", badge = "8", default = true},
		{id = "sec", label = "Secondaires", hint = "Pistolets", icon = "box", badge = "5"},
		{id = "melee", label = "Mêlée", hint = "Couteau / batte", icon = "list"},
		{section = "UTILITAIRE"},
		{id = "armor", label = "Armures", hint = "KEV / suits", icon = "shield"},
		{id = "ammo", label = "Munitions", hint = "Réappro", icon = "power"},
		{id = "radio", label = "Comms", hint = "Radio CP", icon = "radio"},
	}, function(_, label)
		notify("Armory · " .. label)
	end)
	armmenu:Dock(FILL)
	armmenu:DockMargin(S(10), S(4), S(10), S(10))

	local scph = vgui.Create("DPanel", cardScp)
	scph:Dock(TOP)
	scph:SetTall(S(40))
	scph:DockMargin(S(12), S(8), S(12), 0)
	scph.Paint = function()
		draw.SimpleText("05  ·  DOSSIERS SCP", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Classes / clearance", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local scpmenu = LD_UIShowcase.VerticalMenu(cardScp, {
		{section = "SAFE"},
		{id = "s1", label = "SCP-999", hint = "Safe", icon = "file", default = true},
		{id = "s2", label = "SCP-131", hint = "Safe", icon = "file"},
		{section = "EUCLID"},
		{id = "e1", label = "SCP-173", hint = "Euclid", icon = "warn", badge = "Δ"},
		{id = "e2", label = "SCP-096", hint = "Euclid", icon = "warn"},
		{section = "KETER"},
		{id = "k1", label = "SCP-682", hint = "Keter", icon = "alert", badge = "!"},
		{id = "k2", label = "SCP-106", hint = "Keter", icon = "lock"},
	}, function(_, label)
		notify("Dossier · " .. label)
	end)
	scpmenu:Dock(FILL)
	scpmenu:DockMargin(S(10), S(4), S(10), S(10))

	--------------------------------------------------------------------
	-- Exemple 6 : Protocoles + galerie icônes
	--------------------------------------------------------------------
	local row4 = vgui.Create("DPanel", scroll)
	row4:Dock(TOP)
	row4:DockMargin(0, 0, S(8), S(14))
	row4:SetTall(S(280))
	row4.Paint = function() end

	local cardProto = LD_UIShowcase.Card(row4)
	cardProto:Dock(LEFT)
	cardProto:DockMargin(0, 0, S(8), 0)
	local cardIco = LD_UIShowcase.Card(row4)
	cardIco:Dock(FILL)

	row4.PerformLayout = function(self, w)
		cardProto:SetWide(math.floor((w - S(8)) * 0.38))
	end

	local ph = vgui.Create("DPanel", cardProto)
	ph:Dock(TOP)
	ph:SetTall(S(40))
	ph:DockMargin(S(12), S(8), S(12), 0)
	ph.Paint = function()
		draw.SimpleText("06  ·  PROTOCOLES", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Actions urgentes", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local pmenu = LD_UIShowcase.VerticalMenu(cardProto, {
		{section = "ACTIVER"},
		{id = "p_lock", label = "Lockdown", hint = "Global", icon = "lock", badge = "GO"},
		{id = "p_evac", label = "Évacuation", hint = "Civils", icon = "warn"},
		{id = "p_mtf", label = "MTF Deploy", hint = "Epsilon-11", icon = "shield"},
		{id = "p_power", label = "Coupure", hint = "Énergie", icon = "power"},
		{id = "p_comms", label = "Silence radio", hint = "Blackout", icon = "radio"},
	}, function(_, label)
		notify("Protocole · " .. label)
	end)
	pmenu:Dock(FILL)
	pmenu:DockMargin(S(10), S(4), S(10), S(10))

	local ih = vgui.Create("DPanel", cardIco)
	ih:Dock(TOP)
	ih:SetTall(S(40))
	ih:DockMargin(S(12), S(8), S(12), 0)
	ih.Paint = function()
		draw.SimpleText("07  ·  ICON SET", "LD.Overline", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Clique une icône pour tester", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local gallery = LD_UIShowcase.IconGallery(cardIco, nil, function(kind)
		notify("Icon · " .. kind)
	end)
	gallery:Dock(FILL)
	gallery:DockMargin(S(10), S(4), S(10), S(10))

	--------------------------------------------------------------------
	-- Notes
	--------------------------------------------------------------------
	local notes = LD_UIShowcase.Card(scroll)
	notes:Dock(TOP)
	notes:DockMargin(0, 0, S(8), S(8))
	notes:SetTall(S(120))
	notes.PaintOver = function(_, w, h)
		draw.SimpleText("USAGE", "LD.Overline", S(16), S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local lines = {
			"LD_UIShowcase.VerticalMenu(parent, items, onSelect)",
			"LD_UIShowcase.VerticalRail(parent, items, onSelect)",
			"Items: section | id, label, hint, icon, badge, default",
			"Icônes: PaintMenuIcon — pas de PNG, contraste text/red",
		}
		local y = S(36)
		for _, line in ipairs(lines) do
			draw.SimpleText(line, "LD.Caption", S(16), y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + S(18)
		end
	end
end

--------------------------------------------------------------------
-- MISC — autres propositions UI
--------------------------------------------------------------------
local function buildMisc(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	local intro = vgui.Create("DPanel", scroll)
	intro:Dock(TOP)
	intro:DockMargin(0, 0, S(8), S(12))
	intro:SetTall(S(64))
	intro.Paint = function()
		draw.SimpleText("MISC / PROPOSITIONS", "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Composants bonus — toasts, modale, timeline, keybinds…", "LD.Headline", 0, S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- Toasts + modal
	local c1 = LD_UIShowcase.Card(scroll)
	c1:Dock(TOP)
	c1:DockMargin(0, 0, S(8), S(12))
	c1:SetTall(S(130))

	local c1h = vgui.Create("DPanel", c1)
	c1h:Dock(TOP)
	c1h:SetTall(S(40))
	c1h:DockMargin(S(14), S(10), S(14), 0)
	c1h.Paint = function()
		draw.SimpleText("TOASTS & MODALE", "LD.Overline", 0, S(2), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Feedback non bloquant · confirmation critique", "LD.Body", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local c1row = vgui.Create("DPanel", c1)
	c1row:Dock(FILL)
	c1row:DockMargin(S(14), S(4), S(14), S(12))
	c1row.Paint = function() end

	local bOk = LD_UIShowcase.Button(c1row, "TOAST OK", "secondary", function()
		LD_UIShowcase.Toast("Opération réussie", "ok")
	end)
	bOk:Dock(LEFT)
	bOk:SetWide(S(110))
	bOk:DockMargin(0, 0, S(8), 0)

	local bWarn = LD_UIShowcase.Button(c1row, "TOAST WARN", "secondary", function()
		LD_UIShowcase.Toast("Clearance insuffisante", "warn")
	end)
	bWarn:Dock(LEFT)
	bWarn:SetWide(S(120))
	bWarn:DockMargin(0, 0, S(8), 0)

	local bErr = LD_UIShowcase.Button(c1row, "TOAST ERR", "secondary", function()
		LD_UIShowcase.Toast("Accès refusé", "err")
	end)
	bErr:Dock(LEFT)
	bErr:SetWide(S(110))
	bErr:DockMargin(0, 0, S(8), 0)

	local bModal = LD_UIShowcase.Button(c1row, "MODALE", "primary", function()
		LD_UIShowcase.Confirm(FRAME or host, "Activer le lockdown ?", "Cette action notifie tout le site et verrouille les secteurs.", function()
			LD_UIShowcase.Toast("Lockdown activé", "ok")
		end)
	end)
	bModal:Dock(LEFT)
	bModal:SetWide(S(110))

	-- Checkboxes + stepper
	local c2 = LD_UIShowcase.Card(scroll)
	c2:Dock(TOP)
	c2:DockMargin(0, 0, S(8), S(12))
	c2:SetTall(S(160))

	local c2h = vgui.Create("DPanel", c2)
	c2h:Dock(TOP)
	c2h:SetTall(S(36))
	c2h:DockMargin(S(14), S(10), S(14), 0)
	c2h.Paint = function()
		draw.SimpleText("FORM CONTROLS", "LD.Overline", 0, S(8), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local chk1 = LD_UIShowcase.Checkbox(c2, "Notifications radio", true, function(on)
		notify(on and "Radio ON" or "Radio OFF")
	end)
	chk1:Dock(TOP)
	chk1:DockMargin(S(14), S(4), S(14), S(4))
	chk1:SetTall(S(28))

	local chk2 = LD_UIShowcase.Checkbox(c2, "Mode furtif HUD", false, function(on)
		notify(on and "HUD furtif" or "HUD normal")
	end)
	chk2:Dock(TOP)
	chk2:DockMargin(S(14), 0, S(14), S(8))
	chk2:SetTall(S(28))

	local step = LD_UIShowcase.NumberStepper(c2, "Escouade", 4, 1, 12, function(v)
		notify("Escouade · " .. v)
	end)
	step:Dock(TOP)
	step:DockMargin(S(14), 0, S(14), S(10))
	step:SetTall(S(36))

	-- Timeline
	local c3 = LD_UIShowcase.Card(scroll)
	c3:Dock(TOP)
	c3:DockMargin(0, 0, S(8), S(12))
	c3:SetTall(S(200))
	c3.PaintOver = function(_, w, h)
		draw.SimpleText("TIMELINE", "LD.Overline", S(16), S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Historique d'événements site", "LD.Subhead", S(16), S(32), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local events = {
			{t = "14:02", label = "Breach contained — Aile C", col = C.ok},
			{t = "13:51", label = "MTF E-11 déployée", col = C.info},
			{t = "13:44", label = "Alerte Euclid élevée", col = C.warn},
			{t = "13:30", label = "Lockdown partiel B2", col = C.err},
		}
		local x = S(28)
		local y0 = S(64)
		surface.SetDrawColor(C.border)
		surface.DrawRect(x, y0, 2, h - y0 - S(20))
		for i, ev in ipairs(events) do
			local y = y0 + (i - 1) * S(30)
			surface.SetDrawColor(ev.col)
			surface.DrawRect(x - S(3), y, S(8), S(8))
			draw.SimpleText(ev.t, "LD.Mono", x + S(16), y + S(3), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(ev.label, "LD.Body", x + S(70), y + S(3), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	-- Keybinds + breadcrumbs + empty/skeleton
	local row = vgui.Create("DPanel", scroll)
	row:Dock(TOP)
	row:DockMargin(0, 0, S(8), S(12))
	row:SetTall(S(200))
	row.Paint = function() end

	local c4 = LD_UIShowcase.Card(row)
	c4:Dock(LEFT)
	c4:DockMargin(0, 0, S(8), 0)
	local c5 = LD_UIShowcase.Card(row)
	c5:Dock(FILL)

	row.PerformLayout = function(self, w)
		c4:SetWide(math.floor((w - S(8)) * 0.48))
	end

	c4.PaintOver = function(_, w, h)
		draw.SimpleText("KEYBINDS", "LD.Overline", S(14), S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Hints clavier", "LD.Subhead", S(14), S(32), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local binds = {
			{"F4", "Menu métiers"},
			{"C", "Contexte / use"},
			{"TAB", "Scoreboard"},
			{"Y", "Radio équipe"},
		}
		local y = S(66)
		for _, b in ipairs(binds) do
			draw.RoundedBox(S(4), S(14), y, S(40), S(22), C.inset)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(S(14), y, S(40), S(22), 1)
			draw.SimpleText(b[1], "LD.Caption", S(34), y + S(11), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(b[2], "LD.Body", S(64), y + S(11), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			y = y + S(28)
		end
	end

	c5.PaintOver = function(_, w, h)
		draw.SimpleText("BREADCRUMB + EMPTY", "LD.Overline", S(14), S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		-- breadcrumb
		local crumbs = {"Site-19", "Aile C", "Lab 3", "Dossier"}
		local x = S(14)
		local y = S(40)
		for i, c in ipairs(crumbs) do
			local col = (i == #crumbs) and C.text or C.muted
			draw.SimpleText(c, "LD.Caption", x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			surface.SetFont("LD.Caption")
			local tw = surface.GetTextSize(c)
			x = x + tw + S(6)
			if i < #crumbs then
				draw.SimpleText("/", "LD.Caption", x, y, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				x = x + S(12)
			end
		end
		-- empty state
		draw.SimpleText("Aucun élément", "LD.Subhead", w * 0.5, h * 0.52, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Sélectionne un dossier ou lance une recherche.", "LD.Caption", w * 0.5, h * 0.52 + S(22), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		-- skeleton bars
		surface.SetDrawColor(255, 248, 240, 10)
		surface.DrawRect(S(14), h - S(56), w - S(28), S(10))
		surface.DrawRect(S(14), h - S(40), math.floor((w - S(28)) * 0.65), S(10))
		surface.DrawRect(S(14), h - S(24), math.floor((w - S(28)) * 0.4), S(10))
	end

	-- Player row + dept chips + code block
	local c6 = LD_UIShowcase.Card(scroll)
	c6:Dock(TOP)
	c6:DockMargin(0, 0, S(8), S(12))
	c6:SetTall(S(210))
	c6.PaintOver = function(_, w, h)
		draw.SimpleText("PLAYER ROW · DEPT · CODE", "LD.Overline", S(14), S(12), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- player rows
		local players = {
			{"Agent Cascade", "MTF E-11", C.dept.secu},
			{"Dr. Ilsa", "Recherche", C.dept.recherche},
			{"O5-█", "Conseil", C.gold},
		}
		local y = S(40)
		for _, p in ipairs(players) do
			draw.RoundedBox(S(4), S(14), y, w - S(28), S(36), C.inset)
			surface.SetDrawColor(p[3])
			surface.DrawRect(S(14), y + S(8), S(3), S(20))
			-- avatar block
			surface.SetDrawColor(C.raised)
			surface.DrawRect(S(28), y + S(6), S(24), S(24))
			draw.SimpleText(string.sub(p[1], 1, 1), "LD.Subhead", S(40), y + S(18), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(p[1], "LD.Body", S(62), y + S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(p[2], "LD.Caption", S(62), y + S(26), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + S(42)
		end
	end

	local c7 = LD_UIShowcase.Card(scroll)
	c7:Dock(TOP)
	c7:DockMargin(0, 0, S(8), S(8))
	c7:SetTall(S(140))
	c7.PaintOver = function(_, w, h)
		draw.SimpleText("CODE / MONO BLOCK", "LD.Overline", S(14), S(12), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.RoundedBox(S(4), S(14), S(36), w - S(28), h - S(50), C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(S(14), S(36), w - S(28), h - S(50), 1)
		local code = {
			"if clearance < 3 then return end",
			"TriggerLockdown(SECTOR_B2)",
			"-- channel: O5-RESTRICTED",
		}
		local y = S(48)
		for _, line in ipairs(code) do
			draw.SimpleText(line, "LD.Mono", S(28), y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + S(20)
		end
	end
end

--------------------------------------------------------------------
-- POLICES (packs)
--------------------------------------------------------------------
local function buildFonts(host)
	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	LD_UIShowcase.StyleScroll(scroll)

	local intro = vgui.Create("DPanel", scroll)
	intro:Dock(TOP)
	intro:DockMargin(0, 0, S(8), S(12))
	intro:SetTall(S(72))
	intro.Paint = function()
		draw.SimpleText("FONT PACKS", "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Présets titre · corps · mono", "LD.Headline", 0, S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Sélection applique LD.* à toute l'UI showcase", "LD.Small", 0, S(50), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local cards = {}
	local activeId = LD_UIShowcase.ActiveFontPack or "lockdown"

	for i, pack in ipairs(LD_UIShowcase.FontPacks) do
		local card = LD_UIShowcase.Card(scroll)
		card:Dock(TOP)
		card:DockMargin(0, 0, S(8), S(10))
		card:SetTall(S(118))
		card:SetCursor("hand")
		card._packId = pack.id
		card._idx = i
		cards[i] = card

		local btn = vgui.Create("DButton", card)
		btn:Dock(FILL)
		btn:SetText("")
		btn.Paint = function() return true end
		btn.DoClick = function()
			LD_UIShowcase.ApplyFontPack(pack.id)
			activeId = pack.id
			notify("Pack · " .. pack.name)
			surface.PlaySound("ui/buttonclick.wav")
		end

		card.PaintOver = function(self, w, h)
			local on = activeId == pack.id
			if on then
				surface.SetDrawColor(C.red)
				surface.DrawRect(0, S(8), S(3), h - S(16))
			end

			local x = S(18)
			draw.SimpleText(pack.tag, "LD.Overline", x, S(12), on and C.red or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(pack.name, "LD.Headline", x, S(28), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(pack.desc, "LD.Caption", x, S(54), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			local stack = pack.display .. "  /  " .. pack.body .. "  /  " .. pack.mono
			draw.SimpleText(stack, "LD.Overline", x, h - S(22), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			-- Live preview (pack fonts, pas LD.* pour comparer avant apply)
			local px = w - S(20)
			draw.SimpleText("LOCKDOWN", "LD.PackPrev.Display." .. i, px, S(28), C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			draw.SimpleText("Briefing Site-19 — corps", "LD.PackPrev.Body." .. i, px, S(54), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			draw.SimpleText("SCP-173-Δ", "LD.PackPrev.Mono." .. i, px, S(76), C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

			if on then
				draw.RoundedBox(S(4), w - S(96), S(10), S(80), S(18), C.redSoft)
				surface.SetDrawColor(C.redFocus)
				surface.DrawOutlinedRect(w - S(96), S(10), S(80), S(18), 1)
				draw.SimpleText("ACTIF", "LD.Overline", w - S(56), S(19), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
end

function LD_UIShowcase.Open()
	C = LD_UIShowcase.C
	local cfg = LD_UIShowcase.Config

	-- Kill any orphan shell (ancien EditablePanel brut sans _lduiFrame)
	if IsValid(FRAME) then
		if IsValid(FRAME._ldDragGrip) then FRAME._ldDragGrip:Remove() end
		FRAME:Remove()
		FRAME = nil
	end

	LD_UIShowcase.CreateFonts()

	local fr = LD_UIShowcase.Frame({
		title = cfg.Title or "LOCKDOWN // UI SHOWCASE",
		overline = cfg.Overline or "CLEARANCE // NIVEAU 3",
		dept = cfg.Dept or "admin",
		wFrac = 0.68,
		hFrac = 0.78,
		minW = 900,
		minH = 620,
		maxW = 1480,
		maxH = 1000,
		draggable = cfg.Draggable ~= false,
		footerH = 32,
		menuIdle = false,
		onRemove = function(self)
			hook.Remove("OnScreenSizeChanged", "LD_UIShowcase.Fonts")
			if FRAME == self then FRAME = nil end
		end,
	})
	FRAME = fr

	local content = fr._content
	local pages = {}

	local function showPage(idx)
		for i, p in ipairs(pages) do
			p:SetVisible(i == idx)
		end
	end

	local tabBar = LD_UIShowcase.TabBar(content, {"APERÇU", "CONTRÔLES", "PANNEAUX", "MOTION", "MENUS", "MISC", "POLICES"}, function(idx)
		showPage(idx)
	end)
	tabBar:Dock(TOP)
	tabBar:SetTall(S(36))
	tabBar:DockMargin(0, 0, 0, S(12))

	for i = 1, 7 do
		local page = vgui.Create("DPanel", content)
		page:Dock(FILL)
		page.Paint = function() end
		page:SetVisible(i == 1)
		pages[i] = page
	end

	buildOverview(pages[1])
	buildControls(pages[2])
	buildPanels(pages[3])
	buildMotion(pages[4])
	buildMenus(pages[5])
	buildMisc(pages[6])
	buildFonts(pages[7])

	if IsValid(fr._footer) then
		local footer = fr._footer
		footer.Paint = function(_, w, h)
			surface.SetDrawColor(C.border)
			surface.DrawRect(0, 0, w, 1)
			draw.SimpleText("console · " .. cfg.Command .. "  ·  scale " .. ScrW() .. "×" .. ScrH(), "LD.Caption", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local label = "LOCKDOWN UI"
			surface.SetFont("LD.Overline")
			local tw = surface.GetTextSize(label)
			local bw, bh = tw + S(18), S(18)
			local bx, by = w - S(16) - bw, math.floor((h - bh) * 0.5)
			draw.RoundedBox(S(4), bx, by, bw, bh, C.void)
			surface.SetDrawColor(C.red)
			surface.DrawRect(bx, by + S(4), S(2), bh - S(8))
			draw.SimpleText(label, "LD.Overline", bx + S(10), by + bh * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	-- Fonts only (LDUI.Frame already resizes itself)
	hook.Add("OnScreenSizeChanged", "LD_UIShowcase.Fonts", function()
		if not IsValid(fr) then
			hook.Remove("OnScreenSizeChanged", "LD_UIShowcase.Fonts")
			return
		end
		LD_UIShowcase.CreateFonts()
	end)
end

function LD_UIShowcase.Close()
	if IsValid(FRAME) then
		FRAME:Close()
	end
end

concommand.Add(LD_UIShowcase.Config.Command, function()
	LD_UIShowcase.Open()
end)

concommand.Add("ldui_close", function()
	LD_UIShowcase.Close()
end)

print("[LD_UIShowcase] '" .. LD_UIShowcase.Config.Command .. "'")

