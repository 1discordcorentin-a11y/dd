-- oink.industries
-- lua source: addons/ld_netui_demo/lua/ld_netui_demo/client/cl_pages.lua
-- LDNet demo · pages catalogue + modules · .cursor/DESIGN_NET.md
LD_NetDemo = LD_NetDemo or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end
local floor = math.floor

--------------------------------------------------------------------
-- Helpers locaux (demo only — pas dans le kit)
--------------------------------------------------------------------

--[[
Carte metrique (dashboard).
@param parent Panel
@param title string
@param value string
@param hint string?
@param tone string? ok|warn|err|teal
@return Panel
]]
local function metricCard(parent, title, value, hint, tone)
	local col = C.tealBright
	if tone == "ok" then col = C.ok
	elseif tone == "warn" then col = C.warn
	elseif tone == "err" then col = C.err
	end

	local card = LDNet.Card(parent)
	card:Dock(LEFT)
	card:DockMargin(0, 0, Pad("tight"), 0)
	card:SetWide(S(168))
	card.PaintOver = function(_, w, h)
		draw.SimpleText(title or "", "LDN.Caption", S(14), S(12), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(value or "—", "LDN.Display", S(14), S(30), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if hint and hint ~= "" then
			draw.SimpleText(hint, "LDN.Caption", S(14), h - S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end
	return card
end

--[[
Ligne action avec chips a droite.
@param parent Panel
@param title string
@param subtitle string
@param chips table? { {text, col, bgKey}, ... }
@param onClick function?
@return Panel
]]
local function actionRow(parent, title, subtitle, chips, onClick)
	local row = LDNet.ListRow(parent, title, subtitle, onClick)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, Pad("tight"))
	row:SetTall(S(LDNet.Space.listRow))

	if chips and #chips > 0 then
		local wrap = vgui.Create("DPanel", row)
		wrap:Dock(RIGHT)
		wrap:SetWide(S(28 + #chips * 52))
		wrap:DockMargin(0, S(12), S(12), S(12))
		wrap.Paint = function() end
		for i = #chips, 1, -1 do
			local ch = chips[i]
			local chip = LDNet.Chip(wrap, ch[1], ch[2], ch[3])
			chip:Dock(RIGHT)
			chip:DockMargin(Pad("tight"), 0, 0, 0)
			chip:SetWide(S(48))
		end
	end
	return row
end

--[[
Bouton retour standard.
@param parent Panel
@param label string?
@param onClick function
]]
local function backRow(parent, label, onClick)
	local row = LDNet.Row(parent, 40)
	local b = LDNet.Button(row, label or "Retour", "secondary", onClick)
	b:Dock(LEFT)
	b:SetWide(S(120))
	return row
end

--------------------------------------------------------------------
-- KIT
--------------------------------------------------------------------

function LD_NetDemo.BuildTokens(host)
	local page = LDNet.Page(host, {
		title = "Tokens",
		subtitle = "Chassis Space Gray · stack screen / panel / card / inset · accent teal",
	})

	local swatches = {
		{"device", C.device},
		{"face", C.deviceFace},
		{"screen", C.screen},
		{"panel", C.panel},
		{"card", C.card},
		{"inset", C.inset},
		{"teal", C.teal},
		{"text", C.text},
		{"danger", C.danger},
		{"ok", C.ok},
		{"warn", C.warn},
	}

	local row = LDNet.Row(page, 88)
	for _, sw in ipairs(swatches) do
		local card = vgui.Create("DPanel", row)
		card:Dock(LEFT)
		card:DockMargin(0, 0, Pad("tight"), 0)
		card:SetWide(S(68))
		card.Paint = function(_, w, h)
			draw.RoundedBox(S(10), 0, 0, w, h - S(22), sw[2])
			draw.SimpleText(sw[1], "LDN.Caption", w * 0.5, h - S(6), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		end
	end

	LDNet.Section(page, "MARQUE")
	local brand = LDNet.Card(page)
	brand:Dock(TOP)
	brand:DockMargin(0, 0, 0, Pad("gap"))
	brand:SetTall(S(76))
	brand.PaintOver = function(_, w, h)
		draw.SimpleText(LDNet.Brand.wordmark, "LDN.Display", S(20), S(16), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(LDNet.Brand.baseline, "LDN.Small", S(20), S(48), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	LDNet.Section(page, "DEPARTEMENTS (accents discrets)")
	local deptRow = LDNet.Row(page, 56)
	for _, d in ipairs({
		{"A", "Admin", C.arosA},
		{"R", "Recherche", C.arosR},
		{"O", "Ops", C.arosO},
		{"S", "Sécurité", C.arosS},
	}) do
		local card = LDNet.Card(deptRow)
		card:Dock(LEFT)
		card:DockMargin(0, 0, Pad("tight"), 0)
		card:SetWide(S(120))
		card.PaintOver = function(_, w, h)
			surface.SetDrawColor(d[3])
			surface.DrawRect(0, 0, S(4), h)
			draw.SimpleText(d[1], "LDN.Headline", S(16), h * 0.38, d[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(d[2], "LDN.Caption", S(16), h * 0.68, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildTypography(host)
	local page = LDNet.Page(host, {
		title = "Typographie",
		subtitle = "Packs LDN.* — bascule live pour juger le ton",
	})

	LDNet.Section(page, "PACK ACTIF")
	local packRow = LDNet.Row(page, 40)
	for _, p in ipairs(LDNet.FontPacks or {}) do
		local active = (LDNet.ActiveFontPack or "aros") == p.id
		local b = LDNet.Button(packRow, p.name, active and "primary" or "ghost", function()
			LDNet.ApplyFontPack(p.id)
			LDNet.Toast("Pack " .. p.name, "ok")
			if LD_NetDemo._showCatalogPage then
				LD_NetDemo._showCatalogPage("typo")
			end
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(140))
	end

	local cur = nil
	for _, p in ipairs(LDNet.FontPacks or {}) do
		if p.id == (LDNet.ActiveFontPack or "aros") then cur = p break end
	end
	if cur then
		local info = LDNet.Card(page)
		info:Dock(TOP)
		info:DockMargin(0, 0, 0, Pad("gap"))
		info:SetTall(S(64))
		info.PaintOver = function(_, w, h)
			draw.SimpleText(cur.tag or "", "LDN.CaptionB", S(20), S(14), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(cur.desc or "", "LDN.Small", S(20), S(34), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	LDNet.Section(page, "ECHELLE")
	for _, t in ipairs({
		{"LDN.BrandHero", "BrandHero — A.R.O.S."},
		{"LDN.Display", "Display — titre fort"},
		{"LDN.Headline", "Headline — page"},
		{"LDN.Subhead", "Subhead — carte"},
		{"LDN.Body", "Body — lecture / édition"},
		{"LDN.Small", "Small — meta"},
		{"LDN.Caption", "Caption — labels"},
		{"LDN.Mono", "Mono — DOC-1042 · L3"},
	}) do
		local line = vgui.Create("DPanel", page)
		line:Dock(TOP)
		line:DockMargin(0, 0, 0, Pad("tight"))
		line:SetTall(S(28))
		line.Paint = function()
			draw.SimpleText(t[2], t[1], 0, S(2), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildControls(host)
	local page = LDNet.Page(host, {
		title = "Contrôles",
		subtitle = "Boutons, champs, bascules et feedback",
	})

	LDNet.Section(page, "BOUTONS")
	local btnRow = LDNet.Row(page, 40)
	for _, v in ipairs({
		{"Primaire", "primary"},
		{"Secondaire", "secondary"},
		{"Ghost", "ghost"},
		{"Danger", "danger"},
	}) do
		local b = LDNet.Button(btnRow, v[1], v[2], function()
			LDNet.Toast(v[1], "ok")
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(112))
	end

	LDNet.Section(page, "SAISIE")
	local input = LDNet.Input(page, "Identifiant document…")
	input:Dock(TOP)
	input:DockMargin(0, 0, 0, Pad("gap"))
	input:SetTall(S(42))

	LDNet.Section(page, "ETAT")
	local tog = LDNet.Toggle(page, "Notifications site", true, function(on)
		LDNet.Toast(on and "Activé" or "Désactivé", "info")
	end)
	tog:Dock(TOP)
	tog:DockMargin(0, 0, 0, Pad("gap"))
	tog:SetTall(S(32))

	local prog = LDNet.Progress(page, "Synchronisation", 0.62)
	prog:Dock(TOP)
	prog:DockMargin(0, 0, 0, Pad("section"))
	prog:SetTall(S(36))

	LDNet.Section(page, "FEEDBACK")
	local act = LDNet.Row(page, 40)
	local toastBtn = LDNet.Button(act, "Toast", "secondary", function()
		LDNet.Toast("Message système A.R.O.S.", "info")
	end)
	toastBtn:Dock(LEFT)
	toastBtn:SetWide(S(100))
	toastBtn:DockMargin(0, 0, Pad("tight"), 0)

	local confBtn = LDNet.Button(act, "Confirmer…", "primary", function()
		local parent = IsValid(LD_NetDemo._frame) and LD_NetDemo._frame._screenRoot or host
		LDNet.Confirm(parent, "Publier le document ?", "Visible selon la clearance du lecteur.", function()
			LDNet.Toast("Publié", "ok")
		end)
	end)
	confBtn:Dock(LEFT)
	confBtn:SetWide(S(130))

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildDensity(host)
	local page = LDNet.Page(host, {
		title = "Densité",
		subtitle = "Confortable vs compact — même données, rythme différent",
	})

	LDNet.Section(page, "CONFORTABLE (listRow 52)")
	for _, r in ipairs({
		{"Procédure LCZ-04", "DOC-1042 · mis à jour hier"},
		{"Briefing sécurité", "DOC-0881 · clearance L3"},
	}) do
		local row = LDNet.ListRow(page, r[1], r[2])
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, Pad("tight"))
		row:SetTall(S(52))
	end

	LDNet.Section(page, "COMPACT (listRow 40 · caption only)")
	for _, r in ipairs({
		{"Procédure LCZ-04", "DOC-1042"},
		{"Briefing sécurité", "DOC-0881"},
		{"Rapport incident 17", "DOC-2109"},
		{"Annuaire Site-13", "REF"},
	}) do
		local row = LDNet.ListRow(page, r[1], r[2])
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, S(4))
		row:SetTall(S(40))
	end

	LDNet.Section(page, "CARTES LARGES")
	local big = LDNet.Card(page)
	big:Dock(TOP)
	big:DockMargin(0, 0, 0, Pad("gap"))
	big:SetTall(S(100))
	big.PaintOver = function(_, w, h)
		draw.SimpleText("Bloc éditorial", "LDN.Subhead", S(20), S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(
			"Utile pour un briefing ou une alerte longue. Moins de lignes, plus de respiration.",
			"LDN.Body", S(20), S(48), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)
	end

	LDNet.Spacer(page, 24)
end

--------------------------------------------------------------------
-- NAV PATTERNS
--------------------------------------------------------------------

function LD_NetDemo.BuildNavCompare(host)
	local page = LDNet.Page(host, {
		title = "Navigation",
		subtitle = "Quatre patterns à comparer pour l'intranet tablette",
	})

	local patterns = {
		{
			"Hub radial",
			"Accueil émotionnel · 4 départements · deep-link ensuite.",
			"Recommandé comme porte d'entrée produit.",
		},
		{
			"Rail gauche",
			"Catalogue dense · sections · toujours visible.",
			"Idéal kit / admin / beaucoup de modules.",
		},
		{
			"Onglets",
			"2–5 vues soeurs · contexte unique.",
			"Briefing, fiche agent, éditeur.",
		},
		{
			"Master–détail",
			"Liste + preview · lecture rapide.",
			"Documents, tickets, messagerie.",
		},
		{
			"Grille apps",
			"Tuiles icônes · launcher secondaire.",
			"Si beaucoup de modules peu hiérarchisés.",
		},
	}

	for _, p in ipairs(patterns) do
		local card = LDNet.Card(page)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, Pad("gap"))
		card:SetTall(S(92))
		card.PaintOver = function(_, w, h)
			draw.SimpleText(p[1], "LDN.Subhead", S(20), S(14), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(p[2], "LDN.Body", S(20), S(40), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(p[3], "LDN.Caption", S(20), S(68), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildShellTabs(host)
	local page = LDNet.Page(host, {
		title = "Shell · onglets",
		subtitle = "Variante TabBar — à comparer avec le rail",
		noScroll = true,
	})

	local body = vgui.Create("DPanel", page)
	body:Dock(FILL)
	body.Paint = function() end

	local labels = { "Administration", "Recherche", "Opérations", "Sécurité" }
	local function show(i)
		body:Clear()
		local panel = vgui.Create("DPanel", body)
		panel:Dock(FILL)
		panel.Paint = function(_, w, h)
			LDNet.PaintInset(0, 0, w, h, S(12))
			draw.SimpleText(labels[i], "LDN.Headline", S(20), S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Contenu exemple — slot TabBar (vues soeurs).", "LDN.Body", S(20), S(52), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	local tabs = LDNet.TabBar(page, labels, function(i)
		show(i)
	end)
	tabs:Dock(TOP)
	tabs:SetTall(S(40))
	tabs:DockMargin(0, 0, 0, Pad("gap"))

	show(1)
end

function LD_NetDemo.BuildShellRail(host)
	local page = LDNet.Page(host, {
		title = "Shell · rail imbriqué",
		subtitle = "Rail secondaire dans une page (en plus du catalogue)",
		noScroll = true,
	})

	local split = vgui.Create("DPanel", page)
	split:Dock(FILL)
	split.Paint = function() end

	local body = vgui.Create("DPanel", split)
	body:Dock(FILL)
	body:DockMargin(Pad("gap"), 0, 0, 0)
	body.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(12))
		draw.SimpleText("Contenu", "LDN.Headline", S(20), S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Sélectionnez une entrée du rail.", "LDN.Body", S(20), S(52), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local rail = LDNet.Rail(split, {
		{ section = "A.R.O.S." },
		{ id = "a", label = "Administration", hint = "A", default = true },
		{ id = "r", label = "Recherche", hint = "R" },
		{ id = "o", label = "Opérations", hint = "O" },
		{ id = "s", label = "Sécurité", hint = "S" },
	}, function(id, label)
		body.Paint = function(_, w, h)
			LDNet.PaintInset(0, 0, w, h, S(12))
			draw.SimpleText(label, "LDN.Headline", S(20), S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Section " .. tostring(id), "LDN.Mono", S(20), S(52), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end)
	rail:Dock(LEFT)
	rail:SetWide(S(200))
end

function LD_NetDemo.BuildShellMaster(host)
	local page = LDNet.Page(host, {
		title = "Shell · master–détail",
		subtitle = "Liste + preview — pattern documents / tickets",
		noScroll = true,
	})

	local split = vgui.Create("DPanel", page)
	split:Dock(FILL)
	split.Paint = function() end

	local detail = vgui.Create("DPanel", split)
	detail:Dock(FILL)
	detail:DockMargin(Pad("gap"), 0, 0, 0)
	detail._title = "Sélectionnez un document"
	detail._body = "Le panneau droit accueille la lecture sans quitter la liste."
	detail.Paint = function(self, w, h)
		LDNet.PaintInset(0, 0, w, h, S(12))
		draw.SimpleText(self._title, "LDN.Headline", S(20), S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(self._body, "LDN.Body", S(20), S(56), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("L2 · lecture seule", "LDN.Mono", S(20), S(88), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local list = vgui.Create("DScrollPanel", split)
	list:Dock(LEFT)
	list:SetWide(S(280))
	LDNet.StyleScroll(list)

	local selected
	local docs = {
		{"Procédure LCZ-04", "Checklist confinement secteur.", "DOC-1042"},
		{"Briefing sécurité", "Consignes quart de nuit.", "DOC-0881"},
		{"Rapport incident 17", "Brouillon — validation pending.", "DOC-2109"},
		{"Annuaire Site-13", "Contacts et rattachements.", "REF-001"},
	}
	for _, d in ipairs(docs) do
		local row = LDNet.ListRow(list, d[1], d[3], function(self)
			if IsValid(selected) then selected._selected = false end
			self._selected = true
			selected = self
			detail._title = d[1]
			detail._body = d[2]
		end)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, Pad("tight"))
		row:SetTall(S(52))
	end
end

function LD_NetDemo.BuildShellGrid(host)
	local page = LDNet.Page(host, {
		title = "Shell · grille apps",
		subtitle = "Launcher secondaire — modules en tuiles",
	})

	local apps = {
		{"Situation", "signal-bars", "Vue site"},
		{"Personnel", "suitcase", "Annuaire"},
		{"Documents", "view", "Dossiers"},
		{"Alertes", "bell", "Protocoles"},
		{"Comms", "cellphone", "Messagerie"},
		{"Accès", "lock", "Zones"},
		{"Recherche", "atomic-nuclear-radiation", "Projets"},
		{"Réglages", "setting", "Agent"},
	}

	local row
	for i, app in ipairs(apps) do
		if (i - 1) % 4 == 0 then
			row = LDNet.Row(page, 110)
		end
		local tile = LDNet.Card(row)
		tile:Dock(LEFT)
		tile:DockMargin(0, 0, Pad("gap"), 0)
		tile:SetWide(S(140))
		tile:SetCursor("hand")
		tile._hover = 0
		tile.Think = function(self)
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, self:IsHovered() and 1 or 0)
		end
		tile.OnMousePressed = function()
			LDNet.PlaySfx("click")
			LDNet.Toast(app[1], "info")
		end
		tile.PaintOver = function(self, w, h)
			if (self._hover or 0) > 0.2 then
				draw.RoundedBox(S(10), 0, 0, w, h, C.tealSoft)
			end
			local mat = LDNet.IconMat(app[2])
			local iz = S(36)
			if mat then
				surface.SetMaterial(mat)
				surface.SetDrawColor(C.tealBright.r, C.tealBright.g, C.tealBright.b, 230)
				surface.DrawTexturedRect(floor((w - iz) * 0.5), S(18), iz, iz)
			end
			draw.SimpleText(app[1], "LDN.Body", w * 0.5, S(64), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(app[3], "LDN.Caption", w * 0.5, S(84), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end

	LDNet.Spacer(page, 24)
end

--------------------------------------------------------------------
-- MODULES METIER (propositions)
--------------------------------------------------------------------

function LD_NetDemo.BuildSituation(host)
	local page = LDNet.Page(host, {
		title = "Situation site",
		subtitle = "Tableau de bord — premier écran après le hub",
	})

	-- Bandeau alerte mock
	local alert = vgui.Create("DPanel", page)
	alert:Dock(TOP)
	alert:DockMargin(0, 0, 0, Pad("gap"))
	alert:SetTall(S(40))
	alert.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.dangerSoft)
		surface.SetDrawColor(C.danger)
		surface.DrawRect(0, 0, S(4), h)
		draw.SimpleText("ALERTE · Code Jaune — LCZ secteur B", "LDN.CaptionB", S(16), h * 0.5, C.danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("ACTIF", "LDN.Mono", w - S(16), h * 0.5, C.warn, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local metrics = LDNet.Row(page, 100)
	metricCard(metrics, "Effectif", "47", "connectés", "teal")
	metricCard(metrics, "Clearance med.", "L2", "site", "ok")
	metricCard(metrics, "Incidents J", "3", "ouverts", "warn")
	metricCard(metrics, "Portes", "12", "verrouillées", "err")

	LDNet.Section(page, "ACTIVITE RECENTE")
	actionRow(page, "Briefing quart transmis", "Ops · il y a 12 min", {{"OK", C.ok, "ok"}})
	actionRow(page, "Demande accès HCZ", "M. Durand · en attente", {{"WAIT", C.warn, "warn"}}, function()
		LDNet.Toast("Ouvrir la demande", "info")
	end)
	actionRow(page, "Document scellé consulté", "DOC-2109 · L4", {{"L4", C.err, "err"}})

	LDNet.Section(page, "ACTIONS RAPIDES")
	local acts = LDNet.Row(page, 40)
	for _, a in ipairs({
		{"Briefing", "primary"},
		{"Annuaire", "secondary"},
		{"Documents", "ghost"},
	}) do
		local b = LDNet.Button(acts, a[1], a[2], function()
			LDNet.Toast(a[1], "info")
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(120))
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildPersonnel(host)
	local page = LDNet.Page(host, {
		title = "Personnel",
		subtitle = "Annuaire — recherche + clearance + rattachement",
	})

	local search = LDNet.Input(page, "Rechercher un agent…")
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, Pad("gap"))
	search:SetTall(S(42))

	LDNet.Section(page, "FILTRES")
	local filters = LDNet.Row(page, 28)
	for _, f in ipairs({
		{"TOUS", C.teal, "teal"},
		{"ADMIN", C.arosA, "muted"},
		{"RECH", C.arosR, "teal"},
		{"OPS", C.arosO, "info"},
		{"SECU", C.arosS, "muted"},
	}) do
		local chip = LDNet.Chip(filters, f[1], f[2], f[3])
		chip:Dock(LEFT)
		chip:DockMargin(0, 0, Pad("tight"), 0)
		chip:SetWide(S(64))
	end

	LDNet.Section(page, "AGENTS")
	local people = {
		{"Dr. Élise Moreau", "Recherche · Clearance L3", {{"L3", C.tealBright, "teal"}}},
		{"Cpt. Noah Berger", "Sécurité · Clearance L4", {{"L4", C.warn, "warn"}}},
		{"Agent Lea Park", "Opérations · Clearance L2", {{"L2", C.ok, "ok"}}},
		{"Admin. R. Vance", "Administration · Clearance L5", {{"L5", C.err, "err"}}},
		{"Tech. Sam Ortega", "Maintenance · Clearance L1", {{"L1", C.muted, "muted"}}},
	}
	for _, p in ipairs(people) do
		actionRow(page, p[1], p[2], p[3], function()
			LDNet.Toast(p[1], "info")
		end)
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildDocuments(host)
	LD_NetDemo.BuildShellMaster(host)
end

function LD_NetDemo.BuildAlerts(host)
	local page = LDNet.Page(host, {
		title = "Alertes & protocoles",
		subtitle = "Sévérité · diffusion · actions d'urgence",
	})

	local sev = {
		{3, "CODE ROUGE", "Confinement total — HCZ", "err"},
		{2, "CODE JAUNE", "Restriction LCZ secteur B", "warn"},
		{1, "AVIS", "Maintenance générateurs 02:00", "teal"},
		{0, "INFO", "Briefing matinal disponible", "ok"},
	}

	for _, s in ipairs(sev) do
		local card = LDNet.Card(page)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, Pad("gap"))
		card:SetTall(S(84))
		local tone = C.teal
		if s[4] == "err" then tone = C.err
		elseif s[4] == "warn" then tone = C.warn
		elseif s[4] == "ok" then tone = C.ok
		end
		card.PaintOver = function(_, w, h)
			surface.SetDrawColor(tone)
			surface.DrawRect(0, 0, S(4), h)
			draw.SimpleText(s[2], "LDN.CaptionB", S(18), S(14), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(s[3], "LDN.Subhead", S(18), S(34), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Sévérité " .. tostring(s[1]) .. " · tap pour diffuser (demo)", "LDN.Caption", S(18), S(60), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
		card:SetCursor("hand")
		card.OnMousePressed = function()
			LDNet.PlaySfx("click")
			local parent = IsValid(LD_NetDemo._frame) and LD_NetDemo._frame._screenRoot or host
			LDNet.Confirm(parent, "Diffuser " .. s[2] .. " ?", "Notification tablette + HUD (simulation).", function()
				LDNet.Toast("Diffusion simulée", "warn")
			end)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildBriefing(host)
	local page = LDNet.Page(host, {
		title = "Briefing",
		subtitle = "Quart en cours — onglets thématiques",
		noScroll = true,
	})

	local body = vgui.Create("DPanel", page)
	body:Dock(FILL)
	body.Paint = function() end

	local tabsData = {
		{
			"Ops",
			"Priorités terrain",
			"1. Escorte chercheur → HCZ\n2. Rotation MTF Epsilon\n3. Vérif. caméras LCZ-B",
		},
		{
			"Sécurité",
			"Consignes",
			"Portes HCZ en double auth.\nClearance L3 min. pour secteur B.\nRapport incident 17 en revue.",
		},
		{
			"Recherche",
			"Agenda labo",
			"Expérience 447 — salle 12\nAnalyse échantillons 09:30\nRevue protocole containment",
		},
	}

	local function show(i)
		body:Clear()
		local t = tabsData[i]
		local scroll = vgui.Create("DScrollPanel", body)
		scroll:Dock(FILL)
		LDNet.StyleScroll(scroll)
		local card = LDNet.Card(scroll)
		card:Dock(TOP)
		card:SetTall(S(200))
		card.PaintOver = function(_, w, h)
			draw.SimpleText(t[2], "LDN.Subhead", S(20), S(18), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local y = S(52)
			for line in string.gmatch(t[3], "[^\n]+") do
				draw.SimpleText(line, "LDN.Body", S(20), y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				y = y + S(24)
			end
		end
	end

	local labels = {}
	for _, t in ipairs(tabsData) do labels[#labels + 1] = t[1] end
	local tabs = LDNet.TabBar(page, labels, show)
	tabs:Dock(TOP)
	tabs:SetTall(S(40))
	tabs:DockMargin(0, 0, 0, Pad("gap"))
	show(1)
end

function LD_NetDemo.BuildComms(host)
	local page = LDNet.Page(host, {
		title = "Messagerie",
		subtitle = "Canaux internes — proposition module Comms",
	})

	local channels = {
		{"#ops-site", "Berger : rotation confirmée", "2m", true},
		{"#recherche", "Moreau : résultats 447", "18m", false},
		{"#securite", "Système : porte HCZ-2", "1h", true},
		{"DM · Park", "Tu as le briefing ?", "3h", false},
	}

	for _, ch in ipairs(channels) do
		local row = LDNet.ListRow(page, ch[1], ch[2], function()
			LDNet.Toast(ch[1], "info")
		end)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, Pad("tight"))
		row:SetTall(S(56))
		row.PaintOver = function(_, w, h)
			draw.SimpleText(ch[3], "LDN.Caption", w - S(16), h * 0.35, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if ch[4] then
				draw.RoundedBox(S(4), w - S(20), h * 0.62, S(8), S(8), C.teal)
			end
		end
	end

	LDNet.Spacer(page, 12)
	local compose = LDNet.Input(page, "Écrire un message…")
	compose:Dock(TOP)
	compose:SetTall(S(42))

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildTickets(host)
	local page = LDNet.Page(host, {
		title = "Demandes",
		subtitle = "File d'attente — approbation clearance / matériel",
	})

	local tickets = {
		{"Accès HCZ temporaire", "Park · L2 → L3 · 4h", "warn"},
		{"Kit médical urgence", "Ortega · bay 4", "ok"},
		{"Publication DOC-2109", "Moreau · revue L4", "err"},
		{"Véhicule site", "Vance · parking B", "teal"},
	}

	for _, t in ipairs(tickets) do
		local card = LDNet.Card(page)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, Pad("gap"))
		card:SetTall(S(88))

		local tone = C.teal
		if t[3] == "warn" then tone = C.warn
		elseif t[3] == "ok" then tone = C.ok
		elseif t[3] == "err" then tone = C.err
		end

		local row = vgui.Create("DPanel", card)
		row:Dock(FILL)
		row:DockMargin(S(16), S(12), S(12), S(12))
		row.Paint = function(_, w, h)
			draw.SimpleText(t[1], "LDN.Subhead", 0, S(4), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(t[2], "LDN.Caption", 0, S(32), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		local deny = LDNet.Button(row, "Refuser", "danger", function()
			LDNet.Toast("Refusé", "err")
		end)
		deny:Dock(RIGHT)
		deny:SetWide(S(100))
		deny:DockMargin(Pad("tight"), S(8), 0, S(8))

		local ok = LDNet.Button(row, "Approuver", "primary", function()
			LDNet.Toast("Approuvé", "ok")
		end)
		ok:Dock(RIGHT)
		ok:SetWide(S(110))
		ok:DockMargin(0, S(8), 0, S(8))

		card.PaintOver = function(_, w, h)
			surface.SetDrawColor(tone)
			surface.DrawRect(0, 0, S(4), h)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildIdentity(host)
	local page = LDNet.Page(host, {
		title = "Identité agent",
		subtitle = "Badge numérique — ce que la tablette sait de toi",
	})

	local ply = LocalPlayer()
	local name = IsValid(ply) and ply:Nick() or "Agent"
	local clr = 0
	if LD_Docs and LD_Docs.GetPlayerClearance then
		clr = LD_Docs.GetPlayerClearance(ply) or 0
	end

	local badge = LDNet.Card(page)
	badge:Dock(TOP)
	badge:DockMargin(0, 0, 0, Pad("gap"))
	badge:SetTall(S(160))
	badge.PaintOver = function(_, w, h)
		draw.SimpleText("A.R.O.S. · SITE-13", "LDN.CaptionB", S(24), S(20), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(name, "LDN.Display", S(24), S(48), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(LDNet.ClearanceLabel(clr), "LDN.Subhead", S(24), S(96), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("ID · " .. (IsValid(ply) and ply:SteamID64() or "—"), "LDN.Mono", S(24), S(126), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local mat = LDNet.IconMat("aros")
		if mat then
			local iz = S(72)
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 40)
			surface.DrawTexturedRect(w - iz - S(24), S(44), iz, iz)
		end
	end

	LDNet.Section(page, "PREFERENCES DEMO")
	local tog = LDNet.Toggle(page, "Sons UI", true, function(on)
		LDNet.Toast(on and "Sons on" or "Sons off", "info")
	end)
	tog:Dock(TOP)
	tog:DockMargin(0, 0, 0, Pad("gap"))
	tog:SetTall(S(32))

	local tilt = LDNet.Toggle(page, "Tilt chassis", LDNet.IsTiltEnabled and LDNet.IsTiltEnabled() or false, function(on)
		if LDNet.SetTiltPref then LDNet.SetTiltPref(on) end
		LDNet.Toast(on and "Tilt on" or "Tilt off", "info")
	end)
	tilt:Dock(TOP)
	tilt:DockMargin(0, 0, 0, Pad("gap"))
	tilt:SetTall(S(32))

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildAccess(host)
	local page = LDNet.Page(host, {
		title = "Accès & zones",
		subtitle = "Carte conceptuelle clearance → secteurs",
	})

	local zones = {
		{"LCZ", "Low Containment", 1, "ok"},
		{"HCZ", "Heavy Containment", 3, "warn"},
		{"EZ", "Entrance", 0, "teal"},
		{"Surface", "Administration", 2, "teal"},
		{"Omni", "Accès total", 6, "err"},
	}

	for _, z in ipairs(zones) do
		local card = LDNet.Card(page)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, Pad("gap"))
		card:SetTall(S(72))
		local tone = C.teal
		if z[4] == "ok" then tone = C.ok
		elseif z[4] == "warn" then tone = C.warn
		elseif z[4] == "err" then tone = C.err
		end
		card.PaintOver = function(_, w, h)
			draw.SimpleText(z[1], "LDN.Headline", S(20), S(14), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(z[2], "LDN.Small", S(20), S(42), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Requis " .. LDNet.ClearanceLabel(z[3]), "LDN.Mono", w - S(20), h * 0.5, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	LDNet.Spacer(page, 24)
end

function LD_NetDemo.BuildEmpty(host)
	local page = LDNet.Page(host, {
		title = "Empty state",
		subtitle = "Quand un module n'a rien à montrer",
		noScroll = true,
	})
	LDNet.EmptyState(page, "Aucun document", "Les dossiers publiés apparaîtront ici.")
end

--------------------------------------------------------------------
-- Dept stubs (hub radial)
--------------------------------------------------------------------

LD_NetDemo.DeptModules = {
	admin = {
		title = "Administration",
		blurb = "Personnel, demandes, identité agent.",
		links = {
			{"Personnel", "personnel"},
			{"Demandes", "tickets"},
			{"Identité", "identity"},
		},
	},
	secu = {
		title = "Sécurité",
		blurb = "Alertes, accès zones, situation.",
		links = {
			{"Situation", "situation"},
			{"Alertes", "alerts"},
			{"Accès", "access"},
		},
	},
	rech = {
		title = "Recherche",
		blurb = "Documents, briefing scientifique.",
		links = {
			{"Documents", "documents"},
			{"Briefing", "briefing"},
		},
	},
	ops = {
		title = "Opérations",
		blurb = "Briefing terrain, messagerie, tickets.",
		links = {
			{"Briefing", "briefing"},
			{"Messagerie", "comms"},
			{"Demandes", "tickets"},
		},
	},
}

--[[
Page departement depuis le hub (liens vers modules demo).
@param host Panel
@param deptId string
@param goBack function
@param openModule function(id)
]]
function LD_NetDemo.BuildDept(host, deptId, goBack, openModule)
	local info = LD_NetDemo.DeptModules[deptId] or {
		title = deptId or "?",
		blurb = "",
		links = {},
	}

	local page = LDNet.Page(host, {
		title = info.title,
		subtitle = info.blurb,
	})

	LDNet.Section(page, "MODULES PROPOSES")
	for _, link in ipairs(info.links) do
		actionRow(page, link[1], "Ouvrir le mock « " .. link[1] .. " »", {{"GO", C.tealBright, "teal"}}, function()
			if openModule then openModule(link[2]) end
		end)
	end

	backRow(page, "Retour hub", goBack)
	LDNet.Spacer(page, 24)
end

