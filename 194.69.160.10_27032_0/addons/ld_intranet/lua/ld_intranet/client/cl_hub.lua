-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_hub.lua
-- LD Intranet · hub departement (alertes / news / agenda) · .cursor/DESIGN_NET.md
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

-- Cache hub (partage entre departements)
LD_Intranet.HubCache = LD_Intranet.HubCache or {
	agendaDept = "all",
	current = nil,
	alerts = {},
	news = {},
	agenda = {},
	canCreate = false,
	canManageAlerts = false,
}

local pendingHost -- panel a rafraichir a la reception net
local pendingAlertUntil = 0

--[[
Demande snapshot hub au serveur.
@param agendaDept string?
]]
function LD_Intranet.RequestHub(agendaDept)
	agendaDept = agendaDept or (LD_Intranet.HubCache.agendaDept or "all")
	net.Start(LD_Intranet.NET_HUB)
	net.WriteString(agendaDept)
	net.SendToServer()
end

net.Receive(LD_Intranet.NET_HUB, function()
	local cache = {
		agendaDept = net.ReadString() or "all",
		current = nil,
		alerts = {},
		news = {},
		agenda = {},
		canCreate = false,
		canManageAlerts = false,
	}

	if net.ReadBool() then
		cache.current = {
			id = net.ReadUInt(32),
			text = net.ReadString(),
			severity = net.ReadUInt(2),
			color = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)),
			startedAt = net.ReadUInt(32),
			issuerName = net.ReadString() or "",
			presetId = net.ReadString(),
			active = true,
		}
		if cache.current.id == 0 then cache.current.id = nil end
	end

	local seenHist = {}
	local nAlert = net.ReadUInt(8)
	for _ = 1, nAlert do
		local a = {
			id = net.ReadUInt(32),
			text = net.ReadString(),
			severity = net.ReadUInt(2),
			color = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)),
			startedAt = net.ReadUInt(32),
			endedAt = nil,
			active = false,
			issuerName = "",
		}
		if net.ReadBool() then
			a.endedAt = net.ReadUInt(32)
		end
		a.active = net.ReadBool()
		a.issuerName = net.ReadString() or ""
		-- Ne jamais garder l'alerte courante / doublons dans l'historique
		local cur = cache.current
		local key = (a.text or "") .. "\0" .. tostring(a.startedAt or 0)
		local dup = seenHist[key] or (cur and (
			(cur.id and a.id == cur.id)
			or a.active
			or (
				tonumber(a.startedAt) == tonumber(cur.startedAt)
				and (a.text or "") == (cur.text or "")
			)
		))
		if not dup then
			seenHist[key] = true
			cache.alerts[#cache.alerts + 1] = a
		end
	end

	local nNews = net.ReadUInt(8)
	for _ = 1, nNews do
		cache.news[#cache.news + 1] = {
			id = net.ReadUInt(32),
			title = net.ReadString(),
			body = net.ReadString(),
			dept = net.ReadString(),
			authorName = net.ReadString(),
			createdAt = net.ReadUInt(32),
		}
	end

	local seenAgId = {}
	local seenAgKey = {}
	local nAg = net.ReadUInt(8)
	for _ = 1, nAg do
		local ev = {
			id = net.ReadUInt(32),
			title = net.ReadString(),
			body = net.ReadString(),
			dept = net.ReadString(),
			startsAt = net.ReadUInt(32),
			endsAt = nil,
			source = "",
			createdBy = "",
		}
		if net.ReadBool() then
			ev.endsAt = net.ReadUInt(32)
		end
		ev.source = net.ReadString()
		ev.createdBy = net.ReadString()
		local key = tostring(ev.title or "")
			.. "\0" .. tostring(ev.startsAt or 0)
			.. "\0" .. tostring(ev.dept or "")
		if ev.id and ev.id > 0 and not seenAgId[ev.id] and not seenAgKey[key] then
			seenAgId[ev.id] = true
			seenAgKey[key] = true
			cache.agenda[#cache.agenda + 1] = ev
		end
	end

	cache.canCreate = net.ReadBool()
	cache.canManageAlerts = net.ReadBool()
	LD_Intranet.HubCache = cache
	pendingAlertUntil = 0

	if IsValid(pendingHost) and pendingHost._rebuildHub then
		pendingHost._rebuildHub()
	end
end)

--[[
Envoie une commande alarme et bloque les reclics jusqu'au snapshot ou au timeout.
@param op string
@param a string|number|nil  text, preset id ou identifiant de l'alerte active
@param b string|nil  colorKey
@param severity number|nil
@param button Panel? bouton a desactiver
]]
local function sendAlertCtrl(op, a, b, severity, button)
	if RealTime() < pendingAlertUntil then return end
	pendingAlertUntil = RealTime() + 1.5
	if IsValid(button) then
		button:SetEnabled(false)
		timer.Simple(1.5, function()
			if IsValid(button) then button:SetEnabled(true) end
		end)
	end
	net.Start(LD_Intranet.NET_ALERT_CTRL)
	net.WriteString(op)
	if op == "preset" then
		net.WriteString(tostring(a or ""))
	elseif op == "level" then
		net.WriteUInt(a, 32)
		net.WriteUInt(severity, 2)
	elseif op == "set" then
		net.WriteString(tostring(a or ""))
		net.WriteString(tostring(b or "warn"))
		net.WriteUInt(math.Clamp(tonumber(severity) or 1, 0, 3), 2)
	end
	net.SendToServer()
end

--------------------------------------------------------------------
-- Builders
--------------------------------------------------------------------

--[[
Libelle gravite numerique 0-3.
@param sev number
@return string
]]
local function sevLabel(sev)
	return "Niveau " .. tostring(math.Clamp(tonumber(sev) or 0, 0, 3))
end

--[[
@param parent Panel
@param a table
@param isCurrent boolean
]]
local function paintAlertCard(parent, a, isCurrent)
	local card = LDNet.Card(parent)
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, Pad("tight"))
	-- Plus haut pour separer description et horodatage
	card:SetTall(S(isCurrent and 92 or 84))
	local tone = a.color or C.warn
	local sev = sevLabel(a.severity)
	card.PaintOver = function(_, w, h)
		surface.SetDrawColor(tone.r, tone.g, tone.b, 255)
		surface.DrawRect(0, 0, S(4), h)
		local tag = isCurrent and ("EN COURS · " .. sev) or sev
		draw.SimpleText(tag, "LDN.CaptionB", S(16), S(12), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(
			LDNet.Truncate(a.text or "", "LDN.Body", w - S(32)),
			"LDN.Body", S(16), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)
		local meta = LD_Intranet.FormatAgendaStamp(a.startedAt)
		if a.endedAt then
			meta = meta .. " → " .. LD_Intranet.FormatAgendaTime(a.endedAt)
		end
		if a.issuerName and a.issuerName ~= "" then
			meta = meta .. " · " .. a.issuerName
		end
		draw.SimpleText(meta, "LDN.Caption", S(16), h - S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
	return card
end

--[[
Onglet Alertes.
@param host Panel
]]
local function buildAlertsTab(host)
	local page = LDNet.Page(host, {
		title = "Alertes",
		subtitle = "Statut site · en cours et historique",
	})
	local cache = LD_Intranet.HubCache

	if cache.current then
		LDNet.Section(page, "EN COURS")
		paintAlertCard(page, cache.current, true)
	else
		local ok = LDNet.Card(page)
		ok:Dock(TOP)
		ok:DockMargin(0, 0, 0, Pad("gap"))
		ok:SetTall(S(52))
		ok.PaintOver = function(_, w, h)
			surface.SetDrawColor(C.ok)
			surface.DrawRect(0, 0, S(4), h)
			draw.SimpleText("Nominal", "LDN.Subhead", S(16), S(10), C.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Aucune alerte site active", "LDN.Caption", S(16), S(34), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	-- Posture entre alerte courante et historique
	if LD_Intranet.IsModuleEnabled and LD_Intranet.IsModuleEnabled("posture")
		and LD_Intranet.BuildPostureSection then
		LD_Intranet.BuildPostureSection(page)
	end

	LDNet.Section(page, "HISTORIQUE")
	local hist = cache.alerts or {}
	if #hist == 0 then
		local empty = LDNet.Card(page)
		empty:Dock(TOP)
		empty:SetTall(S(48))
		empty.PaintOver = function(_, w, h)
			draw.SimpleText("Aucun historique pour le moment.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	else
		for _, a in ipairs(hist) do
			paintAlertCard(page, a, false)
		end
	end

	LDNet.Spacer(page, 16)
end

--[[
canCreateSiteNews — jobs NewsCreatorJobs (ld_papers) ou IsEditor.
@return boolean
]]
local function canCreateSiteNews()
	if LD_Papers and LD_Papers.EnsureRegistered then
		LD_Papers.EnsureRegistered()
	end
	local Docs = rawget(_G, "LD_Docs")
	if not Docs or not Docs.GetKind then return false end
	local kind = Docs.GetKind("site_news")
	if not kind or not kind.canCreate then return false end
	return kind.canCreate(LocalPlayer()) and true or false
end

--[[
docPreviewText — extrait un apercu texte depuis les blocs.
@param doc table
@return string
]]
local function docPreviewText(doc)
	for _, b in ipairs((doc and doc.blocks) or {}) do
		local t = b.text or ""
		if t ~= "" and (b.type == "paragraph" or b.type == "heading" or b.type == "callout") then
			return t
		end
	end
	return ""
end

--[[
openNewSiteNews — editeur embarque dans le panneau News (meme tablette).
@param host Panel zone principale du hub
]]
local function openNewSiteNews(host)
	if LD_Papers and LD_Papers.EnsureRegistered then
		LD_Papers.EnsureRegistered()
	end
	local Docs = rawget(_G, "LD_Docs")
	if not Docs or not Docs.Create or not Docs.OpenEditor then
		LDNet.Toast("Module documents indisponible", "err")
		return
	end
	if not canCreateSiteNews() then
		LDNet.Toast("Creation non autorisee", "err")
		return
	end
	if not IsValid(host) then return end

	local doc = Docs.Create("site_news", "Nouvelle actualite")
	Docs.OpenEditor(doc, {
		title = "Nouvelle actualite",
		host = host,
		allowSubmit = true,
		onClose = function()
			if IsValid(pendingHost) and pendingHost._rebuildHub then
				pendingHost._activePage = "news"
				pendingHost._rebuildHub()
			end
		end,
		onSave = function(d)
			return Docs.Save(d)
		end,
		onSubmit = function(d)
			Docs.Save(d)
			timer.Simple(0.4, function()
				Docs.Submit(d.id)
				timer.Simple(0.25, function()
					if Docs.RequestList then Docs.RequestList("site_news") end
				end)
			end)
		end,
	})
end

--[[
Onglet News — fil publie (LD_Docs site_news) + creation si job autorise.
@param host Panel
]]
local function buildNewsTab(host)
	local page = LDNet.Page(host, {
		title = "News",
		subtitle = "Actualites et communiques internes",
	})

	if LD_Papers and LD_Papers.EnsureRegistered then
		LD_Papers.EnsureRegistered()
	end
	local Docs = rawget(_G, "LD_Docs")
	if Docs and Docs.RequestList then
		Docs.RequestList("site_news")
	end

	if canCreateSiteNews() then
		local toolbar = LDNet.Row(page, 36)
		local create = LDNet.Button(toolbar, "+ Article", "primary", function()
			openNewSiteNews(host)
		end)
		create:Dock(RIGHT)
		create:SetWide(S(120))
	end

	local published = {}
	if Docs and Docs.List then
		for _, d in ipairs(Docs.List("site_news") or {}) do
			if d.status == "approved" then
				published[#published + 1] = d
			end
		end
	end

	-- Stub hub historique (si encore peuplé)
	local hubNews = LD_Intranet.HubCache.news or {}

	if #published < 1 and #hubNews < 1 then
		local card = LDNet.Card(page)
		card:Dock(TOP)
		card:SetTall(S(110))
		card.PaintOver = function(_, w, h)
			draw.SimpleText("Aucune actualite publiee", "LDN.Subhead", S(20), S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local tip = canCreateSiteNews()
				and "Creez un article avec + Article, puis soumettez-le pour validation."
				or "Les actualites sont redigees par les metiers autorises."
			draw.SimpleText(tip, "LDN.Body", S(20), S(56), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	else
		for _, d in ipairs(published) do
			local card = LDNet.Card(page)
			card:Dock(TOP)
			card:DockMargin(0, 0, 0, Pad("gap"))
			card:SetTall(S(96))
			local preview = docPreviewText(d)
			local when = d.publishedAt or d.updatedAt or 0
			local who = d.author or d.updatedBy or ""
			card.PaintOver = function(_, w, h)
				draw.SimpleText(d.title or "", "LDN.Subhead", S(18), S(14), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(
					LDNet.Truncate(preview, "LDN.Small", w - S(36)),
					"LDN.Small", S(18), S(42), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
				local meta = ""
				if when > 0 and LD_Intranet.FormatAgendaStamp then
					meta = LD_Intranet.FormatAgendaStamp(when)
				elseif when > 0 then
					meta = os.date("%d/%m/%Y %H:%M", when)
				end
				if who ~= "" then
					meta = meta .. (meta ~= "" and " · " or "") .. who
				end
				draw.SimpleText(meta, "LDN.Caption", S(18), h - S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end
		end

		for _, n in ipairs(hubNews) do
			local card = LDNet.Card(page)
			card:Dock(TOP)
			card:DockMargin(0, 0, 0, Pad("gap"))
			card:SetTall(S(96))
			local dept = LD_Intranet.GetDept(n.dept)
			card.PaintOver = function(_, w, h)
				draw.SimpleText(n.title or "", "LDN.Subhead", S(18), S(14), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(
					LDNet.Truncate(n.body or "", "LDN.Small", w - S(36)),
					"LDN.Small", S(18), S(42), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
				local who = (n.authorName ~= "" and n.authorName) or "A.R.O.S."
				local meta = LD_Intranet.FormatAgendaStamp(n.createdAt) .. " · " .. who
				if n.dept and n.dept ~= "" then
					meta = meta .. " · " .. (dept.short or n.dept)
				end
				draw.SimpleText(meta, "LDN.Caption", S(18), h - S(14), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end
		end
	end

	local hookId = "LD_Intranet.NewsDocs." .. tostring(host)
	hook.Add("LD_Docs.ListSynced", hookId, function(kind)
		if kind ~= "site_news" then return end
		if not IsValid(host) then
			hook.Remove("LD_Docs.ListSynced", hookId)
			return
		end
		if IsValid(pendingHost) and pendingHost._activePage == "news" and pendingHost._rebuildHub then
			pendingHost._rebuildHub()
		end
	end)
	host.OnRemove = function()
		hook.Remove("LD_Docs.ListSynced", hookId)
	end

	LDNet.Spacer(page, 16)
end

--[[
Ecrit date/heure dans deux champs.
@param dateEntry Panel
@param timeEntry Panel
@param ts number
]]
local function fillDateTime(dateEntry, timeEntry, ts)
	if IsValid(dateEntry) then dateEntry:SetText(os.date("%d/%m/%Y", ts)) end
	if IsValid(timeEntry) then timeEntry:SetText(os.date("%H:%M", ts)) end
end

--[[
Formulaire de création ou modification d'un événement.
@param host Panel
@param defaultDept string
@param onDone function
@param event table? événement à modifier
]]
local function openAgendaForm(host, defaultDept, onDone, event)
	local LDNet = _G.LDNet
	host:Clear()
	local page = LDNet.Page(host, {
		title = event and "Modifier l’événement" or "Nouvel événement",
		subtitle = "Début et fin · heure réelle",
	})

	local cfg = LD_Intranet.Config or {}
	local defaultDur = (tonumber(cfg.AgendaDefaultDurationMin) or 60) * 60
	local now = os.time()
	-- Prochaine quinzaine (ex. 00:05 → 00:15)
	local step = 15 * 60
	local startTs = now - (now % step) + step
	if startTs <= now then
		startTs = startTs + step
	end
	local endTs = startTs + defaultDur
	if event then
		startTs = event.startsAt
		endTs = event.endsAt
	end

	local titleIn = LDNet.Input(page, "Titre…")
	titleIn:Dock(TOP)
	titleIn:DockMargin(0, 0, 0, Pad("tight"))
	titleIn:SetTall(S(40))

	local bodyIn = LDNet.Input(page, "Détails (optionnel)…")
	bodyIn:Dock(TOP)
	bodyIn:DockMargin(0, 0, 0, Pad("gap"))
	bodyIn:SetTall(S(40))
	if event then
		titleIn.Entry:SetText(event.title or "")
		bodyIn.Entry:SetText(event.body or "")
	end

	LDNet.Section(page, "DEPARTEMENT")
	local deptPick = defaultDept
	if not LD_Intranet.IsDept(deptPick) then deptPick = "ops" end
	local deptRow = LDNet.Row(page, 36)
	local deptBtns = {}
	local agendaDepts = LD_Intranet.GetAgendaDeptOrder and LD_Intranet.GetAgendaDeptOrder()
		or LD_Intranet.DeptOrder
	for _, id in ipairs(agendaDepts) do
		local info = LD_Intranet.Departments[id]
		if info then
			local b = LDNet.Button(deptRow, info.short, id == deptPick and "primary" or "ghost", function()
				deptPick = id
				for did, btn in pairs(deptBtns) do
					if IsValid(btn) then
						btn._variant = (did == deptPick) and "primary" or "ghost"
					end
				end
			end)
			b:Dock(LEFT)
			b:DockMargin(0, 0, Pad("tight"), 0)
			b:SetWide(S(78))
			deptBtns[id] = b
		end
	end

	LDNet.Section(page, "DEBUT")
	local startDate = LDNet.Input(page, "JJ/MM/AAAA")
	startDate:Dock(TOP)
	startDate:DockMargin(0, 0, 0, Pad("tight"))
	startDate:SetTall(S(36))
	local startTime = LDNet.Input(page, "HH:MM")
	startTime:Dock(TOP)
	startTime:DockMargin(0, 0, 0, Pad("gap"))
	startTime:SetTall(S(36))
	fillDateTime(startDate.Entry, startTime.Entry, startTs)

	LDNet.Section(page, "FIN")
	local endDate = LDNet.Input(page, "JJ/MM/AAAA")
	endDate:Dock(TOP)
	endDate:DockMargin(0, 0, 0, Pad("tight"))
	endDate:SetTall(S(36))
	local endTime = LDNet.Input(page, "HH:MM")
	endTime:Dock(TOP)
	endTime:DockMargin(0, 0, 0, Pad("gap"))
	endTime:SetTall(S(36))
	if endTs then fillDateTime(endDate.Entry, endTime.Entry, endTs) end

	LDNet.Section(page, "DUREE")
	local quick = LDNet.Row(page, 36)
	local function syncFromStart(durSec)
		local s = LD_Intranet.ParseAgendaDateTime(startDate.Entry:GetText(), startTime.Entry:GetText())
		if not s then s = startTs end
		fillDateTime(endDate.Entry, endTime.Entry, s + durSec)
	end
	for _, q in ipairs({
		{"15 min", 15 * 60},
		{"30 min", 30 * 60},
		{"45 min", 45 * 60},
		{"1 h", 60 * 60},
	}) do
		local b = LDNet.Button(quick, q[1], "secondary", function()
			syncFromStart(q[2])
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(88))
	end

	local actions = LDNet.Row(page, 40)
	local cancel = LDNet.Button(actions, "Annuler", "ghost", function()
		if onDone then onDone() end
	end)
	cancel:Dock(LEFT)
	cancel:SetWide(S(110))
	cancel:DockMargin(0, 0, Pad("tight"), 0)

	local sending = false
	local save = LDNet.Button(actions, event and "Enregistrer" or "Créer", "primary", function(btn)
		if sending then return end
		sending = true
		if IsValid(btn) then btn:SetEnabled(false) end

		local title = string.Trim(titleIn.Entry:GetText() or "")
		local body = string.Trim(bodyIn.Entry:GetText() or "")
		local startsAt = LD_Intranet.ParseAgendaDateTime(
			startDate.Entry:GetText(),
			startTime.Entry:GetText()
		)
		local endsAt = LD_Intranet.ParseAgendaDateTime(
			endDate.Entry:GetText(),
			endTime.Entry:GetText()
		)
		if title == "" then
			sending = false
			if IsValid(btn) then btn:SetEnabled(true) end
			LDNet.Toast("Titre requis", "err")
			return
		end
		if not startsAt then
			sending = false
			if IsValid(btn) then btn:SetEnabled(true) end
			LDNet.Toast("Début invalide", "err")
			return
		end
		if not endsAt and not event then
			endsAt = startsAt + defaultDur
		end
		if event and not endsAt and (endDate.Entry:GetText() ~= "" or endTime.Entry:GetText() ~= "") then
			sending = false
			btn:SetEnabled(true)
			LDNet.Toast("Fin invalide", "err")
			return
		end
		if endsAt and endsAt <= startsAt then
			sending = false
			if IsValid(btn) then btn:SetEnabled(true) end
			LDNet.Toast("La fin doit être après le début", "err")
			return
		end
		net.Start(LD_Intranet.NET_AGENDA)
		net.WriteString(event and "update" or "create")
		if event then net.WriteUInt(event.id, 32) end
		net.WriteString(title)
		net.WriteString(body)
		net.WriteString(deptPick)
		net.WriteUInt(startsAt, 32)
		net.WriteBool(endsAt ~= nil)
		if endsAt then net.WriteUInt(endsAt, 32) end
		net.SendToServer()
		LDNet.Toast("Événement envoyé", "ok")
		if IsValid(pendingHost) then
			pendingHost._activePage = "agenda"
		end
	end)
	save:Dock(LEFT)
	save:SetWide(S(120))

	LDNet.Spacer(page, 16)
end

--[[
Affiche le texte integral d'un evenement dans une page defilante.
@param host Panel
@param ev table
@param onBack function retour a l'agenda
]]
local function openAgendaDetails(host, ev, onBack)
	local LDNet = _G.LDNet
	host:Clear()
	host._agendaDetailId = ev.id
	local page = LDNet.Page(host, { title = "Détails de l'événement" })
	local actions = LDNet.Row(page, 36)
	local back = LDNet.Button(actions, "Retour à l'agenda", "secondary", onBack)
	back:Dock(LEFT)
	back:SetWide(S(170))
	if LD_Intranet.CanEditAgenda(LocalPlayer(), ev) then
		local edit = LDNet.Button(actions, "Modifier", "primary", function()
			openAgendaForm(host, ev.dept, function() openAgendaDetails(host, ev, onBack) end, ev)
		end)
		edit:Dock(LEFT)
		edit:DockMargin(Pad("tight"), 0, 0, 0)
		edit:SetWide(S(120))
	end
	if LD_Intranet.CanDeleteAgenda(LocalPlayer(), ev) then
		local remove = LDNet.Button(actions, "Supprimer", "danger", function()
			local root = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host
			LDNet.Confirm(root, "Supprimer cet événement ?", ev.title or "", function()
				net.Start(LD_Intranet.NET_AGENDA)
				net.WriteString("delete")
				net.WriteUInt(ev.id or 0, 32)
				net.SendToServer()
			end)
		end)
		remove:Dock(RIGHT)
		remove:SetWide(S(120))
	end
	-- Texte avec retour a la ligne, sans troncature, adapte a la largeur de la page.
	local function text(value, font)
		local label = vgui.Create("DLabel", page)
		label:Dock(TOP)
		label:DockMargin(0, Pad("gap"), 0, 0)
		label:SetFont(font or "LDN.Body")
		label:SetTextColor(C.text)
		label:SetWrap(true)
		label:SetAutoStretchVertical(true)
		label:SetText(value)
		return label
	end
	text(ev.title or "", "LDN.Headline")
	local dept = LD_Intranet.GetDept(ev.dept)
	text((dept.title or ev.dept or "") .. "\nDébut : " .. LD_Intranet.FormatAgendaStamp(ev.startsAt)
		.. (ev.endsAt and ("\nFin : " .. LD_Intranet.FormatAgendaStamp(ev.endsAt)) or ""))
	text(ev.body and ev.body ~= "" and ev.body or "Aucun détail renseigné.")
end

--[[
Onglet Agenda — timeline (-6h / +24h) + ligne heure actuelle.
@param host Panel
@param contextDept string
@param rebuildAll function
]]
local function buildAgendaTab(host, contextDept, rebuildAll)
	host._agendaDetailId = nil
	local cfg = LD_Intranet.Config or {}
	local pastH = tonumber(cfg.AgendaPastHours) or 6
	local futureH = tonumber(cfg.AgendaFutureHours) or 24
	local page = LDNet.Page(host, {
		title = "Agenda",
		subtitle = string.format("Timeline site · %d h passées → %d h à venir", pastH, futureH),
		noScroll = true,
	})
	local cache = LD_Intranet.HubCache
	local filter = cache.agendaDept or "all"

	local toolbar = LDNet.Row(page, 36)
	local function filterBtn(label, id)
		local active = filter == id
		local b = LDNet.Button(toolbar, label, active and "primary" or "ghost", function()
			if IsValid(pendingHost) then
				pendingHost._activePage = "agenda"
			end
			LD_Intranet.RequestHub(id)
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(3), 0)
		b:SetWide(S(62))
	end
	filterBtn("Tous", "all")
	local agendaDepts = LD_Intranet.GetAgendaDeptOrder and LD_Intranet.GetAgendaDeptOrder()
		or LD_Intranet.DeptOrder
	for _, id in ipairs(agendaDepts) do
		local info = LD_Intranet.Departments[id]
		if info then
			filterBtn(info.short, id)
		end
	end
	if cache.canCreate then
		local create = LDNet.Button(toolbar, "+ Événement", "primary", function()
			openAgendaForm(host, contextDept or "ops", rebuildAll)
		end)
		create:Dock(RIGHT)
		create:SetWide(S(120))
	end

	local now = os.time()
	local winFrom = now - pastH * 3600
	winFrom = winFrom - (winFrom % 3600)
	local winTo = now + futureH * 3600
	local rem = winTo % 3600
	if rem ~= 0 then winTo = winTo + (3600 - rem) end

	local hourH = S(52)
	local labelW = S(52)
	local hours = math.max(1, math.floor((winTo - winFrom) / 3600))
	local totalH = hours * hourH

	local scroll = vgui.Create("DScrollPanel", page)
	scroll:Dock(FILL)
	scroll:DockMargin(0, Pad("tight"), 0, 0)
	LDNet.StyleScroll(scroll)

	local canvas = vgui.Create("DPanel", scroll)
	canvas:Dock(TOP)
	canvas:SetTall(totalH)
	canvas:DockMargin(0, 0, S(4), 0)

	local function yAt(ts)
		return ((ts - winFrom) / 3600) * hourH
	end

	canvas.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(8))
		for i = 0, hours do
			local y = math.floor(i * hourH)
			local ts = winFrom + i * 3600
			surface.SetDrawColor(C.sep.r, C.sep.g, C.sep.b, 120)
			surface.DrawRect(labelW, y, w - labelW, 1)
			draw.SimpleText(
				os.date("%H:%M", ts),
				"LDN.Mono",
				labelW - S(6), y + S(2),
				C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP
			)
		end
		-- Ligne rouge = maintenant
		local ny = yAt(os.time())
		if ny >= 0 and ny <= h then
			surface.SetDrawColor(C.danger.r, C.danger.g, C.danger.b, 220)
			surface.DrawRect(labelW, math.floor(ny), w - labelW, 2)
			draw.SimpleText("●", "LDN.Caption", labelW + S(2), math.floor(ny) - S(1), C.danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	-- Collecte + colonnes cote a cote pour chevauchements
	local items = {}
	local seenItem = {}
	for _, ev in ipairs(cache.agenda or {}) do
		local ends = ev.endsAt or (ev.startsAt + 1800)
		-- Cle contenu (pas id) : deux INSERT = meme carte une seule fois
		local ik = tostring(ev.title or "")
			.. "\0" .. tostring(ev.startsAt or 0)
			.. "\0" .. tostring(ev.dept or "")
		if ev.startsAt < winTo and ends > winFrom and not seenItem[ik] then
			seenItem[ik] = true
			items[#items + 1] = {
				ev = ev,
				starts = ev.startsAt,
				ends = ends,
				col = 0,
				colCount = 1,
			}
		end
	end
	table.sort(items, function(a, b)
		if a.starts ~= b.starts then return a.starts < b.starts end
		return a.ends < b.ends
	end)

	-- Clusters de chevauchement, puis attribution de colonnes
	local i = 1
	while i <= #items do
		local cluster = { items[i] }
		local clusterEnd = items[i].ends
		local j = i + 1
		while j <= #items and items[j].starts < clusterEnd do
			cluster[#cluster + 1] = items[j]
			if items[j].ends > clusterEnd then
				clusterEnd = items[j].ends
			end
			j = j + 1
		end

		local colEnds = {}
		local maxCol = 0
		for _, it in ipairs(cluster) do
			local col = nil
			for c = 1, #colEnds do
				if colEnds[c] <= it.starts then
					col = c
					break
				end
			end
			if not col then
				colEnds[#colEnds + 1] = it.ends
				col = #colEnds
			else
				colEnds[col] = it.ends
			end
			it.col = col - 1
			if col > maxCol then maxCol = col end
		end
		for _, it in ipairs(cluster) do
			it.colCount = math.max(1, maxCol)
		end
		i = j
	end

	local gap = S(4)
	local padL = labelW + S(6)

	local function layoutBlock(block, it)
		if not IsValid(block) or not IsValid(canvas) then return end
		local pw = canvas:GetWide()
		local avail = math.max(S(80), pw - padL - S(8))
		local colW = (avail - gap * (it.colCount - 1)) / it.colCount
		local x = padL + it.col * (colW + gap)
		local y = math.max(0, yAt(it.starts))
		local y2 = math.min(totalH, yAt(it.ends))
		-- Minimum lisible (15 min ~ 1/4 h) sans trop empieter
		local bh = math.max(S(22), y2 - y)
		block:SetPos(math.floor(x), math.floor(y) + 1)
		block:SetSize(math.floor(colW), math.floor(bh) - 2)
	end

	for _, it in ipairs(items) do
		local ev = it.ev
		local ends = it.ends
		local col = LD_Intranet.GetDeptColor(ev.dept)

		local block = vgui.Create("DButton", canvas)
		block:SetText("")
		block._ev = ev
		block._col = col
		block._soft = Color(col.r, col.g, col.b, 110)
		block._softHi = Color(col.r, col.g, col.b, 150)
		block._hover = 0
		block._layout = it
		layoutBlock(block, it)

		block.Think = function(self)
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, self:IsHovered() and 1 or 0)
			layoutBlock(self, self._layout)
		end
		block.Paint = function(self, w, h)
			local c = self._col
			draw.RoundedBox(S(6), 0, 0, w, h, (self._hover or 0) > 0.3 and self._softHi or self._soft)
			surface.SetDrawColor(c.r, c.g, c.b, 255)
			surface.DrawRect(0, 0, S(4), h)
			surface.SetDrawColor(c.r, c.g, c.b, 55)
			surface.DrawRect(S(4), 0, w - S(4), math.min(S(3), h))

			local dept = LD_Intranet.GetDept(ev.dept)
			local padX = S(8)
			local maxW = w - padX - S(4)
			-- Blocs courts (15 min) : une seule ligne centree, pas de double ligne tronquee
			if h < S(36) then
				local line = LD_Intranet.FormatAgendaTime(ev.startsAt)
					.. "  "
					.. (dept.short or "")
					.. " · "
					.. (ev.title or "")
				draw.SimpleText(
					LDNet.Truncate(line, "LDN.CaptionB", maxW),
					"LDN.CaptionB", padX, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
				)
			else
				local span = LD_Intranet.FormatAgendaTime(ev.startsAt)
					.. " – "
					.. LD_Intranet.FormatAgendaTime(ends)
				draw.SimpleText(span, "LDN.Mono", padX, S(4), c, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(
					LDNet.Truncate((dept.short or "") .. " · " .. (ev.title or ""), "LDN.CaptionB", maxW),
					"LDN.CaptionB", padX, S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
				if h >= S(48) and ev.body and ev.body ~= "" then
					draw.SimpleText(
						LDNet.Truncate(ev.body, "LDN.Caption", maxW),
						"LDN.Caption", padX, S(34), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
					)
				end
			end
			return true
		end
		block.DoClick = function()
			openAgendaDetails(host, ev, rebuildAll)
		end
	end

	if #items == 0 then
		local empty = vgui.Create("DPanel", canvas)
		empty:SetPos(labelW + S(8), S(24))
		empty:SetSize(S(320), S(40))
		empty.Paint = function(_, w, h)
			draw.SimpleText("Aucun événement sur cette fenêtre.", "LDN.Body", 0, 0, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	-- Scroll vers l'heure actuelle
	timer.Simple(0, function()
		if not IsValid(scroll) then return end
		local bar = scroll:GetVBar()
		if not IsValid(bar) then return end
		local ny = yAt(os.time()) - S(80)
		bar:SetScroll(math.max(0, ny))
	end)
end

--------------------------------------------------------------------
-- Module Administration : gestion alarmes
--------------------------------------------------------------------

--[[
Page controle alarmes compacte (sans scroll si possible).
@param host Panel
]]
local function buildAlarmsManage(host)
	local LDNet = _G.LDNet
	local page = LDNet.Page(host, {
		title = "Alarmes",
		subtitle = "Alertes et annonces du site",
	})
	local cache = LD_Intranet.HubCache

	if not LD_Intranet.CanManageAlerts(LocalPlayer()) then
		local deny = LDNet.Card(page)
		deny:Dock(TOP)
		deny:SetTall(S(64))
		deny.PaintOver = function(_, w, h)
			draw.SimpleText("Accès refusé", "LDN.Subhead", S(16), S(14), C.err, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Poste non habilité à gérer les alarmes.", "LDN.Caption", S(16), S(40), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
		return
	end

	local cur = cache.current
	local confirmRoot = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host

	-- Statut compact + stop
	local status = LDNet.Card(page)
	status:Dock(TOP)
	status:DockMargin(0, 0, 0, Pad("tight"))
	status:SetTall(S(56))
	status.PaintOver = function(_, w, h)
		if cur then
			local tone = cur.color or C.warn
			surface.SetDrawColor(tone.r, tone.g, tone.b, 255)
			surface.DrawRect(0, 0, S(4), h)
			local who = (cur.issuerName and cur.issuerName ~= "") and (" · " .. cur.issuerName) or ""
			draw.SimpleText("ACTIVE · " .. sevLabel(cur.severity) .. who, "LDN.CaptionB", S(14), S(10), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(
				LDNet.Truncate(cur.text or "", "LDN.Body", w - S(210)),
				"LDN.Body", S(14), S(30), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
			)
		else
			surface.SetDrawColor(C.ok)
			surface.DrawRect(0, 0, S(4), h)
			draw.SimpleText("Nominal", "LDN.Subhead", S(14), h * 0.5, C.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	local stopTop = LDNet.Button(status, "Arrêt de l’alarme", cur and "danger" or "ghost", function(button)
		LDNet.Confirm(confirmRoot, "Arrêter l’alarme ?", "Retour à la normale sur toutes les tablettes.", function()
			sendAlertCtrl("clear", nil, nil, nil, button)
		end)
	end)
	stopTop:Dock(RIGHT)
	stopTop:SetWide(S(168))
	stopTop:DockMargin(0, S(10), S(10), S(10))
	stopTop:SetEnabled(cur ~= nil)

	if cur and cur.id then
		LDNet.Section(page, "MODIFIER LE NIVEAU DE L’ALERTE ACTIVE")
		local levels = LDNet.Row(page, 40)
		for sev = 0, 3 do
			local button = LDNet.Button(levels, sevLabel(sev), sev == cur.severity and "primary" or "secondary", function(self)
				LDNet.Confirm(confirmRoot, "Passer au niveau " .. sev .. " ?",
					"L’alerte en cours sera mise à jour sur toutes les tablettes.", function()
						sendAlertCtrl("level", cur.id, nil, sev, self)
					end)
			end)
			button:Dock(LEFT)
			button:DockMargin(0, 0, Pad("tight"), 0)
			button:SetWide(S(112))
			button:SetEnabled(sev ~= cur.severity)
		end
	end

	-- Presets : une seule ligne
	LDNet.Section(page, "RAPIDES")
	local presets, protocols = {}, {}
	for _, preset in ipairs((LD_Intranet.Config and LD_Intranet.Config.AlertPresets) or {}) do
		local group = preset.protocol and protocols or presets
		group[#group + 1] = preset
	end
	local presetRow = LDNet.Row(page, 52)
	local nPreset = math.max(#presets, 1)
	presetRow.PerformLayout = function(self, w)
		local gap = Pad("tight")
		local tw = math.floor((w - gap * (nPreset - 1)) / nPreset)
		for _, child in ipairs(self:GetChildren()) do
			child:SetWide(math.max(S(64), tw))
		end
	end
	for _, p in ipairs(presets) do
		local tile = LDNet.Card(presetRow)
		tile:Dock(LEFT)
		tile:DockMargin(0, 0, Pad("tight"), 0)
		tile:SetWide(S(100))
		tile:SetCursor("hand")
		tile._hover = 0
		tile.Think = function(self)
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, self:IsHovered() and 1 or 0)
		end
		tile.OnMousePressed = function()
			if RealTime() < pendingAlertUntil then return end
			LDNet.Confirm(confirmRoot, "Activer « " .. (p.label or "") .. " » ?", p.text or "", function()
				sendAlertCtrl("preset", p.id, nil, nil, tile)
			end)
		end
		tile.PaintOver = function(self, w, h)
			if (self._hover or 0) > 0.2 then
				draw.RoundedBox(S(8), 0, 0, w, h, C.tealSoft)
			end
			local mat = LDNet.IconMat(p.icon or "bell")
			local iz = S(20)
			local ix = S(8)
			if mat then
				surface.SetMaterial(mat)
				surface.SetDrawColor(C.tealBright.r, C.tealBright.g, C.tealBright.b, 230)
				surface.DrawTexturedRect(ix, math.floor((h - iz) * 0.5), iz, iz)
			end
			local tx = ix + iz + S(6)
			draw.SimpleText(p.label or "?", "LDN.CaptionB", tx, h * 0.38, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(tostring(p.severity or 0), "LDN.Mono", tx, h * 0.68, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	LDNet.Section(page, "PROTOCOLES")
	local protocolRow = LDNet.Row(page, 40)
	for _, preset in ipairs(protocols) do
		local button = LDNet.Button(protocolRow, preset.label, "secondary", function(self)
			LDNet.Confirm(confirmRoot, "Activer « " .. preset.label .. " » ?", preset.text, function()
				sendAlertCtrl("preset", preset.id, nil, nil, self)
			end)
		end)
		button:Dock(LEFT)
		button:DockMargin(0, 0, Pad("tight"), 0)
		button:SetWide(S(preset.id == "evac" and 260 or 132))
	end
	local endQuarantine = LDNet.Button(protocolRow, "Fin de quarantaine", "secondary", function(button)
		LDNet.Confirm(confirmRoot, "Lever la quarantaine ?", "Annonce de fin de quarantaine sur le site.", function()
			sendAlertCtrl("end_quarantine", nil, nil, nil, button)
		end)
	end)
	endQuarantine:Dock(LEFT)
	endQuarantine:SetWide(S(164))
	endQuarantine:SetEnabled(cur ~= nil and cur.presetId == "lockdown")

	-- Personnalisee : message + gravite + couleurs FR
	LDNet.Section(page, "PERSONNALISEE")
	local msgIn = LDNet.Input(page, "Message diffusé sur les tablettes…")
	msgIn:Dock(TOP)
	msgIn:DockMargin(0, 0, 0, Pad("gap"))
	msgIn:SetTall(S(44))

	local sevPick = 2
	local colorPick = "jaune"

	LDNet.Section(page, "GRAVITE")
	local sevRow = LDNet.Row(page, 40)
	local sevBtns = {}
	for sev = 0, 3 do
		local b = LDNet.Button(sevRow, tostring(sev), sev == sevPick and "primary" or "ghost", function()
			sevPick = sev
			for s, btn in pairs(sevBtns) do
				if IsValid(btn) then btn._variant = (s == sevPick) and "primary" or "ghost" end
			end
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(56))
		sevBtns[sev] = b
	end

	LDNet.Section(page, "COULEUR")
	local colorRow = LDNet.Row(page, 40)
	local colorBtns = {}
	local choices = LD_Intranet.AlertColorChoices or {
		{ "rouge", "Rouge" },
		{ "jaune", "Jaune" },
		{ "bleu", "Bleu" },
	}
	for _, c in ipairs(choices) do
		local b = LDNet.Button(colorRow, c[2], c[1] == colorPick and "primary" or "ghost", function()
			colorPick = c[1]
			for id, btn in pairs(colorBtns) do
				if IsValid(btn) then btn._variant = (id == colorPick) and "primary" or "ghost" end
			end
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(4), 0)
		b:SetWide(S(78))
		colorBtns[c[1]] = b
	end

	local act = LDNet.Row(page, 40)
	local launch = LDNet.Button(act, "Diffuser", "danger", function(button)
		local text = string.Trim(msgIn.Entry:GetText() or "")
		if text == "" then
			LDNet.Toast("Message requis", "err")
			return
		end
		LDNet.Confirm(confirmRoot, "Diffuser cette alarme ?", text, function()
			sendAlertCtrl("set", text, colorPick, sevPick, button)
		end)
	end)
	launch:Dock(LEFT)
	launch:SetWide(S(140))
end

--------------------------------------------------------------------
-- Page hub (tous departements)
--------------------------------------------------------------------

--[[
Hub commun : rail gauche (Alarmes accessibles aux joueurs habilités dans chaque département).
@param host Panel
@param deptId string
@param goHome function
]]
function LD_Intranet.OpenDeptHub(host, deptId, goHome)
	host:Clear()
	local info = LD_Intranet.GetDept(deptId)
	local isAdminDept = deptId == "admin"
	local isSecuDept = deptId == "secu"
	local isRechDept = deptId == "rech"
	local isOpsDept = deptId == "ops"
	local isSiteAI = TEAM_IA ~= nil and LocalPlayer():Team() == TEAM_IA
	local mod = function(id)
		return LD_Intranet.IsModuleEnabled and LD_Intranet.IsModuleEnabled(id)
	end

	local root = vgui.Create("DPanel", host)
	root:Dock(FILL)
	root.Paint = function() end
	root._activePage = "alerts"
	pendingHost = root

	local pad = Pad("screen")

	local foot = vgui.Create("DPanel", root)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(pad, 0, pad, pad)
	foot.Paint = function() end
	local back = LDNet.Button(foot, "Retour", "secondary", function()
		pendingHost = nil
		if goHome then goHome() end
	end)
	back:Dock(LEFT)
	back:SetWide(S(120))

	local head = vgui.Create("DPanel", root)
	head:Dock(TOP)
	head:SetTall(S(48))
	head:DockMargin(pad, pad, pad, 0)
	head.Paint = function(_, w, h)
		draw.SimpleText(info.title, "LDN.Headline", 0, S(2), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(info.blurb or "Département A.R.O.S.", "LDN.Small", 0, S(28), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local nav = {
		{ section = "SITE" },
		{ id = "alerts", label = "Alertes", hint = "Statut / histo", default = true },
		{ id = "news", label = "News", hint = "Rapports" },
		{ id = "agenda", label = "Agenda", hint = "Planning" },
		{ id = "budget", label = "Budget", hint = "Global / parts" },
	}
	if isSiteAI or not isAdminDept then
		table.insert(nav, 3, { id = "alarms", label = "Alarmes", hint = "Contrôle site" })
	end
	if mod("map") then
		nav[#nav + 1] = { id = "map", label = "Carte", hint = "Lieux / ralliements" }
	end
	if mod("wellness") then
		nav[#nav + 1] = { id = "wellness", label = "Excellence", hint = "Dev. personnel" }
	end
	local gestionAdded = false
	local function ensureGestion()
		if gestionAdded then return end
		nav[#nav + 1] = { section = "GESTION" }
		gestionAdded = true
	end

	if isAdminDept then
		ensureGestion()
		if not isSiteAI then
			nav[#nav + 1] = { id = "alarms", label = "Alarmes", hint = "Contrôle site" }
		end
		nav[#nav + 1] = { id = "budget_mgr", label = "Gestion budget", hint = "Répartition" }
		if mod("hr") then
			nav[#nav + 1] = { id = "hr", label = "RH", hint = "Fiches personnel" }
		end
	end
	if isSecuDept then
		ensureGestion()
		nav[#nav + 1] = { id = "squads", label = "Escouades", hint = "Unités / roster" }
		if mod("security_careers") then
			nav[#nav + 1] = { id = "security_careers", label = "Carrières", hint = "Accès aux grades AIT" }
		end
		if mod("dprogram") then
			nav[#nav + 1] = { id = "dprogram", label = "Pénitencier", hint = "Emploi du temps" }
		end
		if mod("armory_ledger") then
			nav[#nav + 1] = { id = "armory", label = "Armurerie", hint = "Check-outs" }
		end
		if mod("experience") then
			nav[#nav + 1] = { id = "exp_staff", label = "Recrutement Exp.", hint = "Gardes et Classes-D" }
		end
		if mod("scp_fiche") then
			nav[#nav + 1] = { id = "scp_fiche", label = "Fiches SCP", hint = "Wiki" }
		end
		-- RH IC : commentaires / signalements (CS, MTF…) — pas les warns staff OOC
		if mod("hr") then
			nav[#nav + 1] = { id = "hr", label = "RH", hint = "Fiches / signalements" }
		end
	end
	if isRechDept then
		ensureGestion()
		nav[#nav + 1] = { id = "experiences", label = "Expériences", hint = "Protocoles / XP" }
		if LD_Papers and LD_Papers.BuildReportsTab then
			nav[#nav + 1] = { id = "reports", label = "Rapports", hint = "Rapports d’expérience" }
		end
		if mod("scp_fiche") then
			nav[#nav + 1] = { id = "scp_fiche", label = "Fiches SCP", hint = "Wiki" }
		end
		if mod("research_board") then
			nav[#nav + 1] = { id = "research_board", label = "Domaines", hint = "Specialites" }
		end
	end
	if isOpsDept then
		ensureGestion()
		if mod("maint") then
			nav[#nav + 1] = { id = "maint", label = "Maintenance", hint = "Tickets" }
		end
		if mod("dprogram") then
			nav[#nav + 1] = { id = "dprogram", label = "Pénitencier", hint = "Corvées / cycle" }
		end
	end

	-- Les pages de gestion suivent les memes permissions que leurs actions serveur.
	local pagePermissions = {
		alarms = LD_Intranet.CanManageAlerts,
		budget_mgr = LD_Intranet.CanManageBudget,
		hr = LD_Intranet.CanAccessHr,
		squads = LD_Intranet.IsSquadEligible,
		security_careers = LD_Intranet.CanOpenSecurityCareers,
		armory = LD_Intranet.IsSquadEligible,
		exp_staff = LD_Intranet.CanStaffExperienceD,
	}
	-- Verifie l'acces courant ; id (string), retourne boolean.
	local function canOpenPage(id)
		local permission = pagePermissions[id]
		return permission == nil or permission(LocalPlayer()) == true
	end
	for i = #nav, 1, -1 do
		if nav[i].id and not canOpenPage(nav[i].id) then
			table.remove(nav, i)
		end
	end
	for i = #nav, 1, -1 do
		if nav[i].section and (not nav[i + 1] or nav[i + 1].section) then
			table.remove(nav, i)
		end
	end

	local main = vgui.Create("DPanel", root)
	main:Dock(FILL)
	main:DockMargin(Pad("gap"), Pad("tight"), pad, Pad("tight"))
	main.Paint = function() end

	--[[
	Les onglets partagent `main`. Sans reset, un sync net tardif
	(budget, wellness…) rejoue _rebuild* et ecrase l'onglet courant.
	]]
	local function clearPageHooks(pnl)
		if not IsValid(pnl) then return end
		pnl._rebuildBudget = nil
		pnl._rebuildBudgetManage = nil
		pnl._rebuildWellness = nil
		pnl._rebuildHr = nil
		pnl._rebuildSquads = nil
		pnl._rebuildExp = nil
		pnl._rebuildExpStaff = nil
		pnl._rebuildMaint = nil
		pnl._rebuildDProgram = nil
		pnl._rebuildArmory = nil
		pnl._rebuildScpFiche = nil
		pnl._rebuildResearchBoard = nil
		pnl._rebuildDetention = nil
		pnl._rebuildStock = nil
	end

	local function showPage(id)
		id = id or "alerts"
		if not canOpenPage(id) then id = "alerts" end
		root._activePage = id
		if not IsValid(main) then return end
		main:Clear()
		clearPageHooks(main)
		main._hubPage = id
		if id == "news" then
			buildNewsTab(main)
		elseif id == "agenda" then
			buildAgendaTab(main, deptId, function()
				showPage("agenda")
			end)
		elseif id == "alarms" then
			buildAlarmsManage(main)
		elseif id == "budget" then
			if LD_Intranet.BuildBudgetTab then LD_Intranet.BuildBudgetTab(main) end
		elseif id == "budget_mgr" then
			if LD_Intranet.BuildBudgetManage then LD_Intranet.BuildBudgetManage(main) end
		elseif id == "map" then
			LD_Intranet.BuildMapTab(main, isSecuDept)
		elseif id == "squads" then
			if LD_Intranet.BuildSquadsTab then LD_Intranet.BuildSquadsTab(main) end
		elseif id == "security_careers" then
			LD_Intranet.BuildSecurityCareersTab(main)
		elseif id == "experiences" then
			if LD_Intranet.BuildExperiencesTab then LD_Intranet.BuildExperiencesTab(main) end
		elseif id == "reports" then
			if LD_Papers and LD_Papers.BuildReportsTab then LD_Papers.BuildReportsTab(main) end
		elseif id == "maint" then
			if LD_Intranet.BuildMaintTab then LD_Intranet.BuildMaintTab(main) end
		elseif id == "dprogram" then
			if LD_Intranet.BuildDProgramTab then
				LD_Intranet.BuildDProgramTab(main, isOpsDept and "chore" or "manage")
			end
		elseif id == "armory" then
			if LD_Intranet.BuildArmoryLedgerTab then LD_Intranet.BuildArmoryLedgerTab(main) end
		elseif id == "exp_staff" then
			if LD_Intranet.BuildExpStaffTab then LD_Intranet.BuildExpStaffTab(main) end
		elseif id == "hr" then
			if LD_Intranet.BuildHrTab then LD_Intranet.BuildHrTab(main) end
		elseif id == "wellness" then
			if LD_Intranet.BuildWellnessTab then LD_Intranet.BuildWellnessTab(main) end
		elseif id == "scp_fiche" then
			if LD_Intranet.BuildScpFicheTab then LD_Intranet.BuildScpFicheTab(main) end
		elseif id == "research_board" then
			if LD_Intranet.BuildResearchBoardTab then LD_Intranet.BuildResearchBoardTab(main) end
		else
			buildAlertsTab(main)
		end
	end

	root._rebuildHub = function()
		local detailId = main._agendaDetailId
		if root._activePage == "agenda" and detailId then
			for _, ev in ipairs(LD_Intranet.HubCache.agenda or {}) do
				if ev.id == detailId then
					openAgendaDetails(main, ev, function() showPage("agenda") end)
					return
				end
			end
		end
		showPage(root._activePage or "alerts")
	end

	hook.Add("LD_Intranet.AlertChanged", root, function()
		timer.Simple(0.45, function()
			if not IsValid(root) or pendingHost ~= root then return end
			if root._activePage == "alerts" or root._activePage == "alarms" then
				LD_Intranet.RequestHub()
			end
		end)
	end)

	local rail = LDNet.Rail(root, nav, function(id)
		showPage(id)
		if id == "alerts" or id == "alarms" or id == "agenda" then
			-- L'ouverture du hub peut encore etre dans le rate-limit serveur (0.4 s).
			-- Le delai regroupe aussi les retours rapides sur l'onglet.
			local requestAt = SysTime()
			root._hubRequestAt = requestAt
			timer.Simple(0.45, function()
				if not IsValid(root) or pendingHost ~= root then return end
				if root._activePage ~= id or root._hubRequestAt ~= requestAt then return end
				LD_Intranet.RequestHub(LD_Intranet.HubCache.agendaDept or "all")
			end)
		end
	end)
	rail:Dock(LEFT)
	rail:SetWide(S(LDNet.Space.railW or 216))
	rail:DockMargin(pad, Pad("tight"), 0, Pad("tight"))
	root._rail = rail

	showPage("alerts")
	LD_Intranet.RequestHub(LD_Intranet.HubCache.agendaDept or "all")
end


