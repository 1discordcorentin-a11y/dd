-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_experience.lua
-- LD Intranet · experiences (client hub Recherche)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.ExpCache = LD_Intranet.ExpCache or {
	canCreate = false,
	canValidate = false,
	canManageSquads = false,
	canStaffD = false,
	isClassD = false,
	isSA = false,
	experiences = {},
	levels = {},
	catalog = {},
	waitlist = {},
	warnDuration = 600,
	minDuration = 120,
	selectedId = nil,
}

LD_Intranet.ExpBoardCache = LD_Intranet.ExpBoardCache or { experiences = {}, waitlist = {} }

local pendingHost
local sending = false
local assigning = false
local guardEnrollmentPending = false
local archiveRequestId = 0
local receiveArchive
local receiveCatalogResult
local endOptionsPending

--[[
Dedup liste XP (id + titre/lead dans fenetre 5 s).
@param list table
@return table
]]
local function dedupeExperienceList(list)
	local out = {}
	local byId = {}
	local byKey = {}
	for _, e in ipairs(istable(list) and list or {}) do
		local id = tonumber(e and e.id)
		if id and not byId[id] then
			local key = tostring(e.title or "") .. "\0" .. tostring(e.leadSteamid or e.createdBy or "")
			local created = tonumber(e.createdAt) or 0
			local prev = byKey[key]
			local prevCreated = prev and (tonumber(prev.createdAt) or 0) or 0
			if prev and math.abs(created - prevCreated) <= 5 then
				-- jumeau recent: garder le plus petit id (deja dans out)
			else
				byId[id] = true
				byKey[key] = e
				out[#out + 1] = e
			end
		end
	end
	return out
end

--[[
Demande sync experiences.
]]
function LD_Intranet.RequestExperiences()
	net.Start(LD_Intranet.NET_EXP)
	net.WriteString("list")
	net.SendToServer()
end

--[[
Envoi net experiences. Create: garde anti double-clic / listen roundtrip.
@param op string
@param writeFn function|nil
@return boolean envoye
]]
local function sendExp(op, writeFn)
	if op == "create" then
		if sending or LD_Intranet._expCreating then return false end
		sending = true
		LD_Intranet._expCreating = true
		timer.Create("LD_Intranet.ExpCreateUnlock", 1.5, 1, function()
			sending = false
			LD_Intranet._expCreating = nil
		end)
	end
	net.Start(LD_Intranet.NET_EXP)
	net.WriteString(op)
	if writeFn then writeFn() end
	net.SendToServer()
	return true
end

--[[
Empreinte sync pour eviter rebuild UI inutile (anti-flicker).
@param exps table
@param wait table
@param flags table
@return string
]]
local function expSyncFingerprint(exps, wait, flags)
	local parts = {
		flags.canCreate and "1" or "0",
		flags.safeSubjects and "1" or "0",
		flags.canValidate and "1" or "0",
		flags.canStaffD and "1" or "0",
		flags.canManageSquads and "1" or "0",
		flags.isClassD and "1" or "0",
		flags.isSA and "1" or "0",
		tostring(#(wait or {})),
	}
	for _, e in ipairs(exps or {}) do
		parts[#parts + 1] = string.format("%s:%s:%s:%s:%s",
			tostring(e.id), tostring(e.status), tostring(e.updatedAt or 0), tostring(e.title or ""),
			e.canCancel and "1" or "0")
		for _, m in ipairs(e.members or {}) do
			parts[#parts + 1] = string.format("%s.%s.%s.%s",
				tostring(m.steamid), tostring(m.role), tostring(m.state), m.online and "1" or "0")
		end
	end
	for _, w in ipairs(wait or {}) do
		parts[#parts + 1] = "w:" .. tostring(w.steamid or "")
	end
	-- La liste des joueurs affectables évolue également quand un métier change.
	local candidates = {}
	for _, ply in ipairs(player.GetAll()) do
		local role = LD_Intranet.GetExperienceParticipantRole(ply)
		if role then
			candidates[#candidates + 1] = tostring(ply:SteamID64()) .. ":" .. role .. ":" .. ply:Nick()
		end
	end
	table.sort(candidates)
	parts[#parts + 1] = table.concat(candidates, "|")
	return table.concat(parts, "|")
end

-- Propose le rapport lorsque le serveur confirme la fin de l'expérience.
-- @param exp table
local function promptExperienceReport(exp)
	local papers = _G.LD_Papers
	if not istable(exp) or not papers or not papers.CanWriteExperienceReport
		or not papers.CanWriteExperienceReport() then return end
	local frame = LD_Intranet._frame
	if not IsValid(frame) or not IsValid(frame._screenRoot) then return end
	_G.LDNet.Confirm(frame._screenRoot, "Expérience terminée",
		"Vous pouvez rédiger un rapport maintenant\nou le faire plus tard depuis la fiche.",
		function()
			papers.OpenExperienceReport(exp.id, exp.title, exp.clearance)
		end, nil, "Rédiger")
end

-- Présente les durées individuelles de Classe E avant la clôture.
-- @param id number
-- @param survivors table
local function openExperienceEnd(id, survivors)
	local frame = LD_Intranet._frame
	if not IsValid(frame) or not IsValid(frame._screenRoot) then return end
	if #survivors == 0 then
		sendExp("end", function()
			net.WriteUInt(id, 16)
			net.WriteString("")
		end)
		return
	end

	local ui = _G.LDNet
	table.sort(survivors, function(a, b) return a.name < b.name end)
	local scrim = vgui.Create("DPanel", frame._screenRoot)
	scrim:Dock(FILL)
	scrim:SetZPos(200)
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(C.scrim)
		surface.DrawRect(0, 0, w, h)
	end
	ui.PlaySfx("appear", 0.32)

	local card = ui.Card(scrim)
	scrim.PerformLayout = function(_, w, h)
		local margin = 2 * Pad("page")
		local width = math.Clamp(w - margin, 1, S(560))
		local height = math.Clamp(h - margin, 1, S(188 + 44 * #survivors))
		card:SetSize(width, height)
		card:SetPos((w - width) / 2, (h - height) / 2)
	end

	local actions = vgui.Create("DPanel", card)
	actions:Dock(BOTTOM)
	actions:DockMargin(Pad("page"), 0, Pad("page"), Pad("page"))
	actions:SetTall(S(36))
	actions.Paint = function() end

	local maxMinutes = LD_Intranet.ExperienceClassEMaxMinutes
	local page = ui.Page(card, {
		title = "Terminer l’expérience",
		subtitle = string.format("Classe E (1 à %d min) · Vide ou 0 pour rester Classe D", maxMinutes),
	})
	local inputs = {}
	for _, survivor in ipairs(survivors) do
		local row = vgui.Create("DPanel", page)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, Pad("tight"))
		row:SetTall(S(36))
		row.Paint = function() end

		local input = ui.Input(row, "0 min")
		input:Dock(RIGHT)
		input:SetWide(S(100))
		input.Entry:SetNumeric(true)
		inputs[#inputs + 1] = { sid = survivor.sid, entry = input.Entry }

		local name = vgui.Create("DLabel", row)
		name:Dock(FILL)
		name:DockMargin(0, 0, Pad("gap"), 0)
		name:SetFont("LDN.Body")
		name:SetTextColor(C.text)
		name:SetText(survivor.name)
	end

	local cancel = ui.Button(actions, "Annuler", "secondary", function() scrim:Remove() end)
	cancel:Dock(RIGHT)
	cancel:SetWide(S(110))

	local closing = false
	local finish = ui.Button(actions, "Terminer", "primary", function()
		if closing then return end
		local choices = {}
		for _, input in ipairs(inputs) do
			local value = string.Trim(input.entry:GetValue())
			local minutes = value == "" and 0 or tonumber(value)
			if not minutes or minutes < 0 or minutes > maxMinutes or minutes ~= math.floor(minutes) then
				ui.Toast(string.format("Saisissez un nombre entier de 0 à %d minutes.", maxMinutes), "warn")
				input.entry:RequestFocus()
				return
			end
			if minutes > 0 then choices[#choices + 1] = { sid = input.sid, minutes = minutes } end
		end
		closing = true
		scrim:Remove()
		sendExp("end_class_e", function()
			net.WriteUInt(id, 16)
			net.WriteString("")
			net.WriteUInt(#choices, 8)
			for _, choice in ipairs(choices) do
				net.WriteString(choice.sid)
				net.WriteUInt(choice.minutes, 16)
			end
		end)
	end)
	finish:Dock(RIGHT)
	finish:DockMargin(0, 0, Pad("tight"), 0)
	finish:SetWide(S(120))
end

net.Receive(LD_Intranet.NET_EXP, function()
	local op = net.ReadString() or ""
	if op == "end_options" then
		local id = net.ReadUInt(16)
		if not endOptionsPending or endOptionsPending.id ~= id then return end
		endOptionsPending = nil
		if not net.ReadBool() then return end
		local survivors = {}
		for i = 1, net.ReadUInt(8) do
			survivors[i] = { sid = net.ReadString(), name = net.ReadString() }
		end
		openExperienceEnd(id, survivors)
		return
	end
	if op == "archive" then
		local requestId = net.ReadUInt(32)
		if requestId ~= archiveRequestId or not receiveArchive then return end
		local raw = net.ReadData(net.ReadUInt(16))
		receiveArchive(util.JSONToTable(util.Decompress(raw) or "") or { failed = true })
		return
	end
	if op ~= "sync" then return end
	local n = net.ReadUInt(16)
	local raw = net.ReadData(n)
	local json = util.Decompress(raw)
	local data = util.JSONToTable(json or "") or {}
	local prev = LD_Intranet.ExpCache and LD_Intranet.ExpCache.selectedId
	local exps = dedupeExperienceList(data.experiences)
	local wait = istable(data.waitlist) and data.waitlist or {}
	local flags = {
		canCreate = data.canCreate == true,
		safeSubjects = istable(data.safeSubjects) and data.safeSubjects or nil,
		canValidate = data.canValidate == true,
		canStaffD = data.canStaffD == true,
		canManageSquads = data.canManageSquads == true,
		isClassD = data.isClassD == true,
		isSA = data.isSA == true,
	}
	local fp = expSyncFingerprint(exps, wait, flags)
	local unchanged = (fp == LD_Intranet._expSyncFp)

	LD_Intranet.ExpCache = {
		canCreate = flags.canCreate,
		safeSubjects = flags.safeSubjects,
		canValidate = flags.canValidate,
		canManageSquads = flags.canManageSquads,
		canStaffD = flags.canStaffD,
		isClassD = flags.isClassD,
		isSA = flags.isSA,
		experiences = exps,
		levels = istable(data.levels) and data.levels or {},
		catalog = istable(data.catalog) and data.catalog or {},
		waitlist = wait,
		warnDuration = tonumber(data.warnDuration) or 600,
		minDuration = tonumber(data.minDuration) or 120,
		selectedId = prev,
	}
	sending = false
	LD_Intranet._expCreating = nil
	promptExperienceReport(data.finishedExperience)
	if data.catalogResult ~= nil and receiveCatalogResult then
		receiveCatalogResult(data.catalogResult)
	end

	if unchanged then return end
	LD_Intranet._expSyncFp = fp
	if IsValid(pendingHost) and pendingHost._rebuildExp
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "experiences") then
		pendingHost._rebuildExp()
	end
	local staffHost = LD_Intranet._expStaffPendingHost
	if IsValid(staffHost) and staffHost._rebuildExpStaff
		and (staffHost._hubPage == nil or staffHost._hubPage == "exp_staff") then
		staffHost._rebuildExpStaff()
	end
end)

net.Receive(LD_Intranet.NET_EXP_BOARD, function()
	local n = net.ReadUInt(16)
	local data = LD_Intranet.NetUnpack(net.ReadData(n), n)
	if not istable(data.experiences) or not istable(data.waitlist) then return end
	LD_Intranet.ExpBoardCache = {
		experiences = data.experiences,
		waitlist = data.waitlist,
	}
	LD_Intranet.ExpBoardSynced = true
	timer.Remove("LD_Intranet.BoardPoll.exp")
end)

local function toneColor(tone)
	if tone == "ok" then return C.ok or Color(63, 158, 110) end
	if tone == "warn" then return C.warn or Color(212, 160, 23) end
	if tone == "danger" then return C.danger or Color(194, 59, 59) end
	if tone == "teal" then return C.teal or Color(72, 148, 148) end
	return C.muted or Color(140, 148, 160)
end

--[[
Fond soft pour pastille de statut.
@param tone string
@return Color
]]
local function toneSoft(tone)
	local c = toneColor(tone)
	return Color(c.r, c.g, c.b, 45)
end

--[[
Libelle pastille: "3 · Recrutement" ou juste le label.
@param label string
@param step number
@return string
]]
local function statusBadgeText(label, step)
	step = tonumber(step) or 0
	if step > 0 then
		return tostring(step) .. " · " .. tostring(label or "")
	end
	return tostring(label or "")
end

local approvalRequired = (LD_Intranet.Config or {}).ExperienceRequireProtocolApproval ~= false
local EXP_PIPELINE_LEN = approvalRequired and 5 or 4

--[[
Resolve l'index stepper et si le parcours est termine.
@param status string
@param step number
@return number cur, boolean done
]]
local function pipelineCursor(status, step)
	status = tostring(status or "")
	step = tonumber(step) or 0
	if status == "closed" then return EXP_PIPELINE_LEN, true end
	if status == "cancelled" then return 0, false end
	if status == "needs_amend" then return 1, false end
	if step < 1 then return 0, false end
	return math.Clamp(step, 1, EXP_PIPELINE_LEN), false
end

--[[
Barre de progression segmentee — sobre, sans pastilles numerotees.
@param x number
@param y number
@param w number
@param cur number 0-5
@param done boolean
@param tone string
@param danger boolean
]]
local function paintExpStepper(x, y, w, cur, done, tone, danger)
	local n = EXP_PIPELINE_LEN
	local gap = S(3)
	local usable = math.max(S(60), w)
	local segW = math.floor((usable - gap * (n - 1)) / n)
	local h = S(3)
	local activeCol = danger and toneColor("danger") or toneColor(tone)
	local doneCol = toneColor("ok")
	local idle = C.dim or Color(90, 98, 110)
	local track = Color(idle.r, idle.g, idle.b, 70)

	for i = 1, n do
		local sx = x + (i - 1) * (segW + gap)
		local filled = done or (cur >= i)
		local isCur = (not done) and (cur == i)
		local col = track
		if done or (cur > i) then
			col = Color(doneCol.r, doneCol.g, doneCol.b, 200)
		elseif isCur then
			col = Color(activeCol.r, activeCol.g, activeCol.b, 230)
		end
		local hh = isCur and S(5) or h
		local yy = isCur and (y - S(1)) or y
		draw.RoundedBox(S(2), sx, yy, segW, hh, col)
	end
end

--[[
Compte les Classes D d'une XP selon etat.
@param members table
@param state string|nil
@return number
]]
local function countClassD(members, state)
	local n = 0
	for _, m in ipairs(members or {}) do
		if m.role == "class_d" and (not state or m.state == state) then
			n = n + 1
		end
	end
	return n
end

--[[
Stepper numerique theme LDNet (+ / -).
@param parent Panel
@param label string
@param value number
@param minV number
@param maxV number
@return Panel wrap, function getValue
]]
local function makeStepper(parent, label, value, minV, maxV)
	value = math.Clamp(math.floor(tonumber(value) or 0), minV, maxV)
	local row = LDNet.Row(parent, 36)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, Pad("tight"))

	local lab = vgui.Create("DLabel", row)
	lab:Dock(LEFT)
	lab:SetWide(S(130))
	lab:SetFont("LDN.Body")
	lab:SetTextColor(C.text)
	lab:SetContentAlignment(4)
	lab:SetText(label)

	local valLab = vgui.Create("DLabel", row)
	valLab:Dock(RIGHT)
	valLab:SetWide(S(48))
	valLab:SetFont("LDN.Body")
	valLab:SetTextColor(C.tealBright or C.teal or C.text)
	valLab:SetContentAlignment(5)
	valLab:SetText(tostring(value))

	local function refresh()
		if IsValid(valLab) then valLab:SetText(tostring(value)) end
	end

	local plus = LDNet.Button(row, "+", "ghost", function()
		value = math.min(maxV, value + 1)
		refresh()
	end)
	plus:Dock(RIGHT)
	plus:SetWide(S(36))
	plus:DockMargin(Pad("tight"), 0, 0, 0)

	local minus = LDNet.Button(row, "-", "ghost", function()
		value = math.max(minV, value - 1)
		refresh()
	end)
	minus:Dock(RIGHT)
	minus:SetWide(S(36))

	return row, function() return value end, function(v)
		value = math.Clamp(math.floor(tonumber(v) or 0), minV, maxV)
		refresh()
	end
end

--[[
Range de boutons exclusifs (theme A.R.O.S.).
@param parent Panel
@param options table { {id, label}, ... }
@param selectedId string
@param onChange function(id)
@return table state { id = string }
]]
local function makeChoiceRow(parent, options, selectedId, onChange)
	local state = { id = selectedId }
	local btns = {}
	local row = LDNet.Row(parent, 36)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, Pad("tight"))

	local function paintActive()
		for id, b in pairs(btns) do
			if IsValid(b) then
				b._active = (id == state.id)
				if not b._domainColor then
					b._variant = b._active and "primary" or "ghost"
				end
			end
		end
	end

	for _, opt in ipairs(options) do
		local b = LDNet.Button(row, opt.label, opt.id == state.id and "primary" or "ghost", function()
			state.id = opt.id
			paintActive()
			if onChange then onChange(opt.id) end
		end)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(opt.width or 100))
		b._active = (opt.id == state.id)
		if opt.color then
			local col = opt.color
			b._domainColor = col
			b.Paint = function(self, w, h)
				local hv = self._hover or 0
				local active = self._active
				local r = S(12)
				local edge = Color(col.r, col.g, col.b, active and 255 or 130)
				-- Selection: fond domaine opaque + texte clair (contraste)
				local fill = active and Color(col.r, col.g, col.b, 220)
					or (hv > 0.5 and (C.hover or Color(220, 230, 240, 10)) or (C.panel or Color(28, 33, 40)))
				local fg = active and Color(255, 255, 255)
					or Color(col.r, col.g, col.b)
				draw.RoundedBox(r, 0, 0, w, h, edge)
				if w > 4 and h > 4 then
					draw.RoundedBox(math.max(1, r - 1), 1, 1, w - 2, h - 2, fill)
				end
				draw.SimpleText(self._label, self._font or "LDN.Subhead",
					w * 0.5, h * 0.5, fg,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return true
			end
		end
		btns[opt.id] = b
	end
	return state, row, paintActive
end

--[[
Zone texte multiligne sombre (protocole), hauteur auto selon le contenu.
@param parent Panel
@return DTextEntry
]]
local function makeProtoBox(parent)
	local minH = S(160)
	local maxH = S(420)
	local pad = S(16)

	local card = LDNet.Card(parent)
	card:Dock(TOP)
	card:SetTall(minH)
	card:DockMargin(0, 0, 0, Pad("tight"))

	local proto = vgui.Create("DTextEntry", card)
	proto:Dock(FILL)
	proto:DockMargin(S(8), S(8), S(8), S(8))
	proto:SetMultiline(true)
	proto:SetFont("LDN.Small")
	proto:SetTextColor(C.text)
	proto:SetCursorColor(C.tealBright or C.teal)
	proto:SetHighlightColor(C.tealSoft or Color(72, 148, 148, 40))
	proto:SetPlaceholderText("Hypothèse, méthode, étapes…")
	proto:SetPlaceholderColor(C.dim or C.muted)
	proto:SetDrawBackground(false)
	if proto.SetPaintBackground then proto:SetPaintBackground(false) end
	proto:SetDrawLanguageID(false)
	proto.OpenMenu = function() end
	proto.DoRightClick = function() end

	local function resizeToText()
		if not IsValid(card) or not IsValid(proto) then return end
		local text = proto:GetText() or ""
		surface.SetFont("LDN.Small")
		local _, lineH = surface.GetTextSize("Ay")
		lineH = math.max(lineH, S(14))
		local innerW = math.max(40, card:GetWide() - pad * 2)
		local lines = 0
		for chunk in string.gmatch(text .. "\n", "([^\n]*)\n") do
			local tw = select(1, surface.GetTextSize(chunk ~= "" and chunk or " "))
			lines = lines + math.max(1, math.ceil(math.max(tw, 1) / innerW))
		end
		lines = math.max(lines, 3)
		local needed = math.Clamp(lines * lineH + pad * 2, minH, maxH)
		if math.abs(card:GetTall() - needed) > 2 then
			card:SetTall(needed)
			local host = card:GetParent()
			if IsValid(host) and host.InvalidateLayout then host:InvalidateLayout(true) end
		end
	end

	proto.OnValueChange = resizeToText
	proto.OnChange = resizeToText
	proto._resizeToText = resizeToText

	return proto
end

--[[
Formulaire creation / edition (page tablette, widgets LDNet uniquement).
@param host Panel
@param existing table|nil
]]
local function openCreateForm(host, existing)
	if not IsValid(host) then return end
	local safeSubjects = LD_Intranet.ExpCache.safeSubjects
	host:Clear()
	local page = LDNet.Page(host, {
		title = existing and "Modifier expérience" or "Nouvelle expérience",
		subtitle = safeSubjects and "Choisissez un SCP de classe Safe." or "Protocole, sujet et effectifs",
	})

	local titleIn = LDNet.Input(page, "Titre…")
	titleIn:Dock(TOP)
	titleIn:SetTall(S(40))
	titleIn:DockMargin(0, 0, 0, Pad("tight"))
	if existing then titleIn.Entry:SetText(existing.title or "") end

	LDNet.Section(page, "DOMAINE")
	local domainOpts = {}
	for _, d in ipairs(LD_Intranet.ResearchDomains) do
		local col = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(d.id)
			or Color(d.color.r, d.color.g, d.color.b)
		domainOpts[#domainOpts + 1] = {
			id = d.id,
			label = d.label,
			width = 96,
			color = col,
		}
	end
	local domainState = makeChoiceRow(page, domainOpts,
		(existing and existing.domain) or (domainOpts[1] and domainOpts[1].id) or "bio")

	LDNet.Section(page, "TYPE DE SUJET")
	local pickHost
	local subRef
	local function rebuildPicks(st)
		if not IsValid(pickHost) or not subRef then return end
		pickHost:Clear()
		st = st or "free"
		if st == "free" then
			pickHost:SetTall(S(4))
			return
		end
		pickHost:SetTall(S(140))
		local scroll = vgui.Create("DScrollPanel", pickHost)
		scroll:Dock(FILL)
		if LDNet.StyleScroll then LDNet.StyleScroll(scroll) end
		local rowH = S(LDNet.Space and LDNet.Space.listRow or 48)
		local hasChoices = false

		if st == "scp_player" and RPExtraTeams then
			local seen = {}
			local jobs = {}
			for teamId, job in pairs(RPExtraTeams) do
				if istable(job) and tostring(job.category) == "SCP" then
					local cmd = tostring(job.command or "")
					if cmd ~= "" and not seen[cmd] and (not safeSubjects or safeSubjects[st .. ":" .. cmd]) then
						seen[cmd] = true
						local online = false
						for _, p in ipairs(player.GetAll()) do
							if IsValid(p) and p:Team() == teamId then online = true break end
						end
						jobs[#jobs + 1] = {
							teamId = teamId,
							job = job,
							cmd = cmd,
							online = online,
						}
					end
				end
			end
			table.sort(jobs, function(a, b)
				if a.online ~= b.online then return a.online end
				return tostring(a.job.name or a.cmd) < tostring(b.job.name or b.cmd)
			end)
			local colOk = C.ok or Color(63, 158, 110)
			local colOff = C.danger or Color(194, 59, 59)
			for _, item in ipairs(jobs) do
				hasChoices = true
				local title = tostring(item.job.name or item.cmd)
				local row = LDNet.ListRow(scroll, title,
					(item.online and "En ligne" or "Hors ligne") .. " · " .. item.cmd,
					function()
						subRef.Entry:SetText(item.cmd)
					end)
				row:SetText("")
				row:Dock(TOP)
				row:SetTall(rowH)
				row:DockMargin(0, 0, 0, Pad("tight"))
				local online = item.online
				local cmd = item.cmd
				row.Paint = function(self, w, h)
					local rr = S(10)
					if self._selected then
						draw.RoundedBox(rr, 0, 0, w, h, C.tealSoft or Color(72, 148, 148, 40))
						surface.SetDrawColor(C.teal or Color(72, 148, 148))
						surface.DrawRect(S(4), S(8), S(3), h - S(16))
					elseif (self._hover or 0) > 0.01 then
						draw.RoundedBox(rr, 0, 0, w, h, C.hover or Color(220, 230, 240, 10))
					end
					local pad = S(16) + (self._selected and S(4) or 0)
					draw.SimpleText(title, "LDN.Body", pad, h * 0.38, C.text,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					local status = online and "En ligne" or "Hors ligne"
					local scol = online and colOk or colOff
					draw.SimpleText(status, "LDN.Caption", pad, h * 0.68, scol,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					surface.SetFont("LDN.Caption")
					local sw = select(1, surface.GetTextSize(status))
					draw.SimpleText(" · " .. cmd, "LDN.Caption", pad + sw, h * 0.68, C.muted,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					return true
				end
			end
		elseif st == "scp_object" then
			local seen = {}
			for _, c in ipairs(LD_Intranet.ExpCache.catalog or {}) do
				if c.kind == "object" and c.active ~= false then
					local code = tostring(c.code or "")
					if code ~= "" and not seen[code] and (not safeSubjects or safeSubjects[st .. ":" .. code]) then
						hasChoices = true
						seen[code] = true
						local row = LDNet.ListRow(scroll,
							tostring(c.label or c.code),
							"ACC." .. tostring(c.minClearance or 3) .. " · " .. code,
							function()
								subRef.Entry:SetText(code)
							end)
						row:SetText("")
						row:Dock(TOP)
						row:SetTall(rowH)
						row:DockMargin(0, 0, 0, Pad("tight"))
					end
				end
			end
		end
		if safeSubjects and not hasChoices then
			local empty = vgui.Create("DLabel", scroll)
			empty:Dock(TOP)
			empty:SetFont("LDN.Small")
			empty:SetTextColor(C.muted)
			empty:SetText("Aucun SCP Safe disponible dans cette liste.")
		end
	end

	local subjectOpts = {
		{ id = "scp_player", label = "SCP joueur", width = 110 },
		{ id = "scp_object", label = "SCP objet", width = 110 },
	}
	if not safeSubjects then
		table.insert(subjectOpts, 1, { id = "free", label = "Libre", width = 88 })
	end
	local selectedType = (existing and existing.subjectType) or (safeSubjects and "scp_player" or "free")
	local subjectState = makeChoiceRow(page, subjectOpts, selectedType, function(st)
		if safeSubjects and st ~= selectedType then subRef.Entry:SetText("") end
		selectedType = st
		rebuildPicks(st)
	end)

	subRef = LDNet.Input(page, safeSubjects and "Sélectionnez un SCP ci-dessous" or "Sujet (ref / titre / code)")
	subRef:Dock(TOP)
	subRef:SetTall(S(40))
	subRef:DockMargin(0, 0, 0, Pad("tight"))
	if existing then subRef.Entry:SetText(existing.subjectRef or "") end
	if safeSubjects then subRef.Entry:SetEditable(false) end

	pickHost = vgui.Create("DPanel", page)
	pickHost:Dock(TOP)
	pickHost:SetTall(S(4))
	pickHost:DockMargin(0, 0, 0, Pad("tight"))
	pickHost.Paint = function() end
	rebuildPicks(subjectState.id)

	LDNet.Section(page, "PARAMÈTRES")
	local _, getClearance = makeStepper(page, "Accréditation", existing and existing.clearance or 0, 0, 5)
	local _, getDNeed = makeStepper(page, "Classes D", existing and existing.dNeeded or 0, 0, 8)
	local _, getGNeed = makeStepper(page, "Gardes", existing and existing.guardsNeeded or 0, 0, 8)

	-- Equipe scientifique (creation)
	local selectedSci = {}
	if not existing then
		LDNet.Section(page, "ÉQUIPE SCIENTIFIQUE")
		local sciHost = vgui.Create("DPanel", page)
		sciHost:Dock(TOP)
		sciHost:SetTall(S(120))
		sciHost:DockMargin(0, 0, 0, Pad("tight"))
		sciHost.Paint = function(_, w, h)
			draw.RoundedBox(S(8), 0, 0, w, h, C.panel or Color(28, 33, 40))
		end
		local sciScroll = vgui.Create("DScrollPanel", sciHost)
		sciScroll:Dock(FILL)
		sciScroll:DockMargin(S(6), S(6), S(6), S(6))
		if LDNet.StyleScroll then LDNet.StyleScroll(sciScroll) end
		local meSid = LocalPlayer():SteamID64() or ""
		local anySci = false
		for _, p in ipairs(player.GetAll()) do
			if IsValid(p) and LD_Intranet.CanJoinExperienceScience and LD_Intranet.CanJoinExperienceScience(p) then
				local sid = p:SteamID64() or ""
				if sid ~= "" and sid ~= meSid then
					anySci = true
					local nick = p:Nick() or sid
					local row = LDNet.ListRow(sciScroll, nick, "Scientifique / assistant", function(btn)
						if selectedSci[sid] then
							selectedSci[sid] = nil
							btn._selected = false
						else
							local n = 0
							for _ in pairs(selectedSci) do n = n + 1 end
							if n >= 8 then
								if LDNet.Toast then LDNet.Toast("Maximum 8 coéquipiers", "warn") end
								return
							end
							selectedSci[sid] = nick
							btn._selected = true
						end
					end)
					row:SetText("")
					row:Dock(TOP)
					row:SetTall(S(40))
					row:DockMargin(0, 0, 0, Pad("tight"))
				end
			end
		end
		if not anySci then
			local empty = vgui.Create("DLabel", sciScroll)
			empty:Dock(TOP)
			empty:SetText("Aucun autre scientifique / assistant en ligne.")
			empty:SetFont("LDN.Small")
			empty:SetTextColor(C.muted)
		end
	end

	LDNet.Section(page, "PROTOCOLE")
	local protoHint = vgui.Create("DLabel", page)
	protoHint:Dock(TOP)
	protoHint:DockMargin(0, 0, 0, Pad("tight"))
	protoHint:SetText(approvalRequired and "Protocole généré — à relire et ajuster avant soumission."
		or "Protocole généré — à relire et ajuster avant publication.")
	protoHint:SetFont("LDN.Caption")
	protoHint:SetTextColor(C.muted)
	protoHint:SetWrap(true)
	protoHint:SetAutoStretchVertical(true)

	local proto = makeProtoBox(page)
	if existing then proto:SetText(existing.protocol or "") end
	if proto._resizeToText then timer.Simple(0, proto._resizeToText) end

	local function goBack()
		if LD_Intranet.BuildExperiencesTab then
			LD_Intranet.BuildExperiencesTab(host)
		end
	end

	local actions = LDNet.Row(page, 40)
	local cancel = LDNet.Button(actions, "Annuler", "ghost", goBack)
	cancel:Dock(LEFT)
	cancel:SetWide(S(110))
	cancel:DockMargin(0, 0, Pad("tight"), 0)

	local gen = LDNet.Button(actions, "Générer", "secondary", function()
		proto:SetText(LD_Intranet.GenerateExperienceProtocol(
			domainState.id or "bio",
			subjectState.id or "free",
			subRef.Entry:GetText() or "",
			getClearance()
		))
		if proto._resizeToText then proto._resizeToText() end
	end)
	gen:Dock(LEFT)
	gen:SetWide(S(120))
	gen:DockMargin(0, 0, Pad("tight"), 0)

	local save = LDNet.Button(actions, existing and "Enregistrer" or "Créer", "primary", function(btn)
		if not existing and (sending or LD_Intranet._expCreating) then return end
		local starts = os.time() + 600
		local titleTxt = string.Trim(titleIn.Entry:GetText() or "")
		local refTxt = string.Trim(subRef.Entry:GetText() or "")
		local protoTxt = proto:GetText() or ""
		local dom = domainState.id or "bio"
		local st = subjectState.id or "free"
		local sameSubject = existing and st == existing.subjectType and refTxt == existing.subjectRef
		local errorText
		if safeSubjects and not sameSubject and not safeSubjects[st .. ":" .. refTxt] then
			errorText = "Choisissez un SCP de classe Safe."
		elseif not existing and titleTxt == "" then
			errorText = "Titre requis"
		end
		if errorText then
			if LDNet.Toast then LDNet.Toast(errorText, "err") end
			return
		end
		if existing then
			sendExp("update", function()
				net.WriteUInt(tonumber(existing.id) or 0, 16)
				net.WriteString(titleTxt)
				net.WriteString(dom)
				net.WriteString(st)
				net.WriteString(refTxt)
				net.WriteUInt(getClearance(), 3)
				net.WriteString(protoTxt)
				net.WriteUInt(getDNeed(), 5)
				net.WriteUInt(getGNeed(), 5)
				net.WriteUInt(tonumber(existing.startsAt) or starts, 32)
				net.WriteUInt(tonumber(existing.endsAt) or 0, 32)
				net.WriteString("")
				net.WriteString("")
			end)
			timer.Simple(0.35, goBack)
			return
		end

		if IsValid(btn) then btn:SetEnabled(false) end
		local sciList = {}
		for sid, _ in pairs(selectedSci) do
			sciList[#sciList + 1] = sid
		end
		local sent = sendExp("create", function()
			net.WriteString(titleTxt)
			net.WriteString(dom)
			net.WriteString(st)
			net.WriteString(refTxt)
			net.WriteUInt(getClearance(), 3)
			net.WriteString(protoTxt)
			net.WriteUInt(getDNeed(), 5)
			net.WriteUInt(getGNeed(), 5)
			net.WriteUInt(starts, 32)
			net.WriteUInt(0, 32)
			net.WriteUInt(math.min(#sciList, 8), 4)
			for i = 1, math.min(#sciList, 8) do
				net.WriteString(sciList[i])
			end
		end)
		if sent then
			timer.Simple(0.35, goBack)
		elseif IsValid(btn) then
			btn:SetEnabled(true)
		end
	end)
	save:Dock(RIGHT)
	save:SetWide(S(140))
end

--[[
Catalogue SCP objets (SuperAdmin) en page tablette.
@param host Panel
]]
local function openCatalogForm(host)
	if not IsValid(host) then return end
	host:Clear()
	local ui = _G.LDNet
	local page = ui.Page(host, {
		title = "Catalogue SCP",
		subtitle = "Objets non-joueurs",
		noScroll = true,
	})

	local actions = ui.Row(page, 40)
	local back = ui.Button(actions, "Retour", "ghost", function()
		LD_Intranet.BuildExperiencesTab(host)
	end)
	back:Dock(LEFT)
	back:SetWide(S(104))
	back:DockMargin(0, 0, Pad("tight"), 0)

	local codeIn
	local rebuild

	-- Attend le résultat serveur avant de remettre la liste à jour.
	local function mutate(button, op, write, successMessage)
		if receiveCatalogResult then return end
		button:SetEnabled(false)
		local function receive(ok)
			receiveCatalogResult = nil
			if not IsValid(page) then return end
			if IsValid(button) then button:SetEnabled(true) end
			if ok then
				if op == "catalog_upsert" then codeIn.Entry:SetText("") end
				rebuild()
				ui.Toast(successMessage, "ok")
			else
				ui.Toast("La modification du catalogue a échoué.", "err")
			end
		end
		receiveCatalogResult = receive
		sendExp(op, write)
		timer.Simple(2, function()
			if receiveCatalogResult == receive then receive(false) end
		end)
	end

	local add = ui.Button(actions, "Ajouter un objet", "primary", function(button)
		local code = string.Trim(codeIn.Entry:GetText() or "")
		if code == "" then
			ui.Toast("Code requis", "err")
			return
		end
		mutate(button, "catalog_upsert", function()
			net.WriteUInt(0, 16)
			net.WriteString("object")
			net.WriteString(code)
			net.WriteString("SCP-" .. code)
			net.WriteString("")
			net.WriteUInt(3, 3)
			net.WriteString("")
			net.WriteBool(true)
		end, "Objet ajouté au catalogue.")
	end)
	add:Dock(RIGHT)
	add:SetWide(S(154))
	add:DockMargin(Pad("tight"), 0, 0, 0)

	codeIn = ui.Input(actions, "Code SCP (ex. 914)")
	codeIn:Dock(FILL)

	local list = vgui.Create("DScrollPanel", page)
	list:Dock(FILL)
	ui.StyleScroll(list)

	rebuild = function()
		local offset = list:GetVBar():GetScroll()
		list:Clear()
		for _, c in ipairs(LD_Intranet.ExpCache.catalog or {}) do
			if c.kind == "object" then
				local row = ui.Row(list, 52)
				local label = c.label ~= "" and c.label or c.code
				local remove = ui.Button(row, "Supprimer", "danger", function(button)
					if receiveCatalogResult then return end
					local frame = LD_Intranet._frame
					local screen = IsValid(frame) and frame._screenRoot or page
					ui.Confirm(screen, "Retirer cet objet ?", "Il ne sera plus proposé dans le catalogue.",
						function()
							if not IsValid(button) then return end
							mutate(button, "catalog_delete", function()
								net.WriteUInt(c.id, 16)
							end, "Objet retiré du catalogue.")
						end)
				end)
				remove:Dock(RIGHT)
				remove:SetWide(S(112))
				remove:DockMargin(Pad("tight"), Pad("tight"), Pad("tight"), Pad("tight"))

				local entry = ui.ListRow(row, label,
					string.format("Code %s · ACC.%d", c.code, c.minClearance or 3))
				entry:Dock(FILL)
				entry:SetMouseInputEnabled(false)
				entry.OnSizeChanged = function(self, wide)
					self._title = ui.Truncate(label, "LDN.Body", math.max(0, wide - S(32)))
				end
			end
		end
		if #list:GetCanvas():GetChildren() == 0 then
			local empty = vgui.Create("DLabel", list)
			empty:Dock(TOP)
			empty:SetTall(S(32))
			empty:SetFont("LDN.Small")
			empty:SetTextColor(C.muted)
			empty:SetText("Aucun objet dans le catalogue.")
		end
		list:InvalidateLayout(true)
		list:GetVBar():SetScroll(offset)
	end
	rebuild()
end

local ROLE_FR = {
	lead = "Responsable",
	scientist = "Scientifique",
	guard = "Garde",
	class_d = "Classe-D",
}

local STATE_FR = {
	proposed = "Proposé",
	called = "Appelé",
	validated = "Validé",
	no_show = "Absent",
	present = "Présent",
	released = "Libéré",
}

--[[
Libelle FR d'un role membre.
@param role string
@return string
]]
local function memberRoleFr(role)
	return ROLE_FR[tostring(role or "")] or tostring(role or "?")
end

--[[
Libelle FR d'un etat membre.
@param state string
@return string
]]
local function memberStateFr(state)
	return STATE_FR[tostring(state or "")] or tostring(state or "?")
end

--[[
Couleur d'etat membre.
@param state string
@return Color
]]
local function memberStateCol(state)
	state = tostring(state or "")
	if state == "validated" or state == "present" then return toneColor("ok") end
	if state == "called" then return toneColor("warn") end
	if state == "no_show" then return toneColor("danger") end
	return C.muted
end

local function buildDetail(parent, exp)
	local rosterOffset = 0
	if exp and parent._expDetailId == exp.id and IsValid(parent._expRosterScroll) then
		rosterOffset = parent._expRosterScroll:GetVBar():GetScroll()
	end
	parent:Clear()
	parent._expDetailId = exp and exp.id
	if not exp then
		local empty = vgui.Create("DLabel", parent)
		empty:Dock(FILL)
		empty:SetText("Sélectionnez une expérience.")
		empty:SetFont("LDN.Body")
		empty:SetTextColor(C.muted)
		return
	end

	local label, tone, hint, step = LD_Intranet.GetExperienceStatusInfo(exp.status)
	if exp.status == "closed" and not exp.xpAwarded then hint = "Clôturée sans XP" end
	local domInfo = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(exp.domain)
	local domLabel = (domInfo and domInfo.label) or tostring(exp.domain or "")
	local domCol = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(exp.domain)
		or Color(140, 148, 160)
	local badge = statusBadgeText(label, step)
	local stCol = toneColor(tone)
	local cur, done = pipelineCursor(exp.status, step)
	local isAmend = tostring(exp.status) == "needs_amend"

	local head = vgui.Create("DPanel", parent)
	head:Dock(TOP)
	head:SetTall(S(78))
	head.Paint = function(_, w, h)
		draw.SimpleText(exp.title or "?", "LDN.Headline", 0, 0, C.text)
		surface.SetFont("LDN.Caption")
		local bw = select(1, surface.GetTextSize(badge)) + S(16)
		local bh = S(18)
		local by = S(30)
		draw.RoundedBox(S(4), 0, by, bw, bh, toneSoft(tone))
		surface.SetDrawColor(stCol.r, stCol.g, stCol.b, 180)
		surface.DrawOutlinedRect(0, by, bw, bh, 1)
		draw.SimpleText(badge, "LDN.Caption", S(8), by + bh * 0.5, stCol,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(domLabel .. " · ACC." .. tostring(exp.clearance), "LDN.Small",
			bw + S(10), by + bh * 0.5, domCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		paintExpStepper(0, S(58), math.min(w * 0.55, S(280)), cur, done, tone, isAmend)
		if hint and hint ~= "" then
			draw.SimpleText(hint, "LDN.Small", math.min(w * 0.55, S(280)) + S(12), S(54), C.muted)
		end
	end

	if exp.rejectReason and exp.rejectReason ~= "" and exp.status == "draft" then
		local rej = vgui.Create("DLabel", parent)
		rej:Dock(TOP)
		rej:SetTall(S(28))
		rej:SetText("Refus : " .. exp.rejectReason)
		rej:SetTextColor(toneColor("danger"))
		rej:SetWrap(true)
	end
	if exp.amendReason and exp.amendReason ~= "" and exp.status == "needs_amend" then
		local am = vgui.Create("DLabel", parent)
		am:Dock(TOP)
		am:SetTall(S(28))
		am:SetText("Amendement : " .. exp.amendReason)
		am:SetTextColor(toneColor("warn"))
		am:SetWrap(true)
	end

	local actions = vgui.Create("DPanel", parent)
	actions:Dock(BOTTOM)
	actions:SetTall(S(44))
	actions.Paint = function() end

	local body = vgui.Create("DPanel", parent)
	body:Dock(FILL)
	body.Paint = function() end

	-- Colonne effectifs a droite
	local side = vgui.Create("DPanel", body)
	side:Dock(RIGHT)
	side:SetWide(S(220))
	side:DockMargin(Pad("gap"), 0, 0, 0)
	side.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.panel or Color(28, 33, 40))
	end

	local dNeed = tonumber(exp.dNeeded) or 0
	local gNeed = tonumber(exp.guardsNeeded) or 0
	local dHave = countClassD(exp.members, "validated")
	local gHave = 0
	for _, m in ipairs(exp.members or {}) do
		if m.role == "guard" and m.state == "validated" then gHave = gHave + 1 end
	end

	local sideHead = vgui.Create("DPanel", side)
	sideHead:Dock(TOP)
	sideHead:SetTall(S(64))
	sideHead:DockMargin(S(10), S(10), S(10), 0)
	sideHead.Paint = function(_, w, h)
		draw.SimpleText("Effectif", "LDN.Body", 0, 0, C.text)
		draw.SimpleText(
			string.format("Classe-D  %d / %d", dHave, dNeed),
			"LDN.Small", 0, S(22),
			(dNeed > 0 and dHave >= dNeed) and toneColor("ok") or C.muted
		)
		draw.SimpleText(
			string.format("Gardes  %d / %d", gHave, gNeed),
			"LDN.Small", 0, S(40),
			(gNeed > 0 and gHave >= gNeed) and toneColor("ok") or C.muted
		)
	end

	local sideScroll = vgui.Create("DScrollPanel", side)
	parent._expRosterScroll = sideScroll
	sideScroll:Dock(FILL)
	sideScroll:DockMargin(S(8), S(4), S(8), S(8))
	if LDNet.StyleScroll then LDNet.StyleScroll(sideScroll) end

	local cache = LD_Intranet.ExpCache
	local me = LocalPlayer():SteamID64() or ""
	local canEditRoster = (exp.leadSteamid == me) or cache.isSA == true
	local archived = exp.status == "closed" or exp.status == "cancelled"
	local statusOk = not archived and exp.status ~= "paused"

	local members = exp.members or {}
	if #members == 0 then
		local emptyM = vgui.Create("DLabel", sideScroll)
		emptyM:Dock(TOP)
		emptyM:SetText("Aucun membre.")
		emptyM:SetFont("LDN.Small")
		emptyM:SetTextColor(C.dim or C.muted)
	else
		for _, m in ipairs(members) do
			local row = vgui.Create("DPanel", sideScroll)
			row:Dock(TOP)
			local canRemove = canEditRoster and statusOk
				and m.role ~= "lead" and tostring(m.steamid) ~= tostring(exp.leadSteamid)
			row:SetTall(S(canRemove and 52 or 36))
			row:DockMargin(0, 0, 0, Pad("tight"))
			local name = tostring(m.name or "?")
			local roleFr = memberRoleFr(m.role)
			local stateFr = memberStateFr(m.state)
			local scol = memberStateCol(m.state)
			local online = m.online == true
			row.Paint = function(_, w, h)
				draw.RoundedBox(S(4), 0, 0, w, h, Color(0, 0, 0, 40))
				draw.SimpleText(name, "LDN.Small", S(8), S(4), C.text)
				local sub = roleFr .. " · " .. stateFr
				if not archived and not online then sub = sub .. " · hors ligne" end
				draw.SimpleText(sub, "LDN.Caption", S(8), S(18),
					(archived or online) and scol or (C.dim or C.muted))
			end
			if canRemove then
				local rm = LDNet.Button(row, "Retirer", "ghost", function()
					sendExp("unassign", function()
						net.WriteUInt(tonumber(exp.id) or 0, 16)
						net.WriteString(tostring(m.steamid or ""))
					end)
				end)
				rm:Dock(BOTTOM)
				rm:DockMargin(S(4), 0, S(4), S(4))
				rm:SetTall(S(22))
			end
		end
	end

	if canEditRoster and statusOk then
		local fieldRoster = exp.status == "staffing" or exp.status == "live"
		local addTitle = vgui.Create("DLabel", sideScroll)
		addTitle:Dock(TOP)
		addTitle:DockMargin(0, Pad("gap"), 0, Pad("tight"))
		addTitle:SetText(fieldRoster and "Affecter un participant" or "Ajouter un scientifique")
		addTitle:SetFont("LDN.Caption")
		addTitle:SetTextColor(C.muted)

		local already = {}
		for _, m in ipairs(members) do
			already[tostring(m.steamid or "")] = m
		end
		local anyAdd = false
		for _, p in ipairs(player.GetAll()) do
			local role = LD_Intranet.GetExperienceParticipantRole(p)
			if role and (fieldRoster or role == "scientist") then
				local sid = p:SteamID64() or ""
				local member = already[sid]
				local assigned = member and member.role == role
					and (member.state == "validated" or member.state == "present")
				if sid ~= "" and sid ~= exp.leadSteamid and not assigned then
					anyAdd = true
					local nick = p:Nick() or sid
					local addRow = vgui.Create("DPanel", sideScroll)
					addRow:Dock(TOP)
					addRow:SetTall(S(36))
					addRow:DockMargin(0, 0, 0, Pad("tight"))
					addRow.Paint = function(_, w, h)
						local label = _G.LDNet.Truncate(nick, "LDN.Small", w - S(64))
						draw.SimpleText(label, "LDN.Small", 0, S(2), C.text)
						draw.SimpleText(memberRoleFr(role), "LDN.Caption", 0, S(18), C.muted)
					end
					local ab = LDNet.Button(addRow, "+", "secondary", function(btn)
						if assigning then return end
						assigning = true
						btn:SetEnabled(false)
						timer.Simple(1.5, function()
							assigning = false
							if IsValid(btn) then btn:SetEnabled(true) end
						end)
						sendExp("assign", function()
							net.WriteUInt(tonumber(exp.id) or 0, 16)
							net.WriteString(sid)
							net.WriteString(role)
							net.WriteString(nick)
						end)
					end)
					ab:Dock(RIGHT)
					ab:SetWide(S(52))
					ab:SetTooltip("Affecter " .. nick .. " · " .. memberRoleFr(role))
				end
			end
		end
		if not anyAdd then
			local noAdd = vgui.Create("DLabel", sideScroll)
			noAdd:Dock(TOP)
			noAdd:SetText("Aucun joueur disponible.")
			noAdd:SetFont("LDN.Caption")
			noAdd:SetTextColor(C.dim or C.muted)
		end
	end

	if exp.status == "staffing" and dNeed > 0 then
		local note = vgui.Create("DLabel", sideScroll)
		note:Dock(TOP)
		note:DockMargin(0, Pad("tight"), 0, 0)
		note:SetText("La sécurité peut aussi recruter (Escouades).")
		note:SetFont("LDN.Caption")
		note:SetTextColor(toneColor("teal"))
		note:SetWrap(true)
		note:SetAutoStretchVertical(true)
	end
	if rosterOffset > 0 then
		timer.Simple(0, function()
			if not IsValid(sideScroll) then return end
			sideScroll:InvalidateLayout(true)
			sideScroll:GetVBar():SetScroll(rosterOffset)
		end)
	end

	-- Protocole (colonne principale)
	local scroll = vgui.Create("DScrollPanel", body)
	scroll:Dock(FILL)
	if LDNet.StyleScroll then LDNet.StyleScroll(scroll) end

	local papers = _G.LD_Papers
	if (exp.status == "awaiting_xp" or exp.status == "needs_amend" or exp.status == "closed")
		and papers and papers.CanWriteExperienceReport and papers.CanWriteExperienceReport() then
		local participated = exp.leadSteamid == me and me ~= ""
		for _, member in ipairs(members) do
			if member.steamid == me and member.role == "scientist" then
				participated = true
				break
			end
		end
		if participated then
			local report = _G.LDNet.Button(scroll, "Rédiger un rapport", "primary", function()
				papers.OpenExperienceReport(exp.id, exp.title, exp.clearance)
			end)
			report:Dock(TOP)
			report:SetTall(S(34))
			report:DockMargin(0, 0, 0, Pad("gap"))
		end
	end

	local protoCard = vgui.Create("DPanel", scroll)
	protoCard:Dock(TOP)
	protoCard:DockMargin(0, 0, 0, S(28))
	protoCard.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.panel or Color(28, 33, 40))
	end

	local protoTitle = vgui.Create("DLabel", protoCard)
	protoTitle:Dock(TOP)
	protoTitle:DockMargin(S(12), S(10), S(12), 0)
	protoTitle:SetText("Protocole")
	protoTitle:SetFont("LDN.Body")
	protoTitle:SetTextColor(C.text)

	local proto = vgui.Create("DLabel", protoCard)
	proto:Dock(TOP)
	proto:DockMargin(S(12), S(8), S(12), S(16))
	proto:SetText((exp.protocol and exp.protocol ~= "") and exp.protocol or "— aucun protocole —")
	proto:SetFont("LDN.Small")
	proto:SetTextColor(C.muted)
	proto:SetWrap(true)
	proto:SetAutoStretchVertical(true)
	proto.PerformLayout = function(self)
		local pw = math.max(50, (IsValid(scroll) and scroll:GetWide() or 200) - S(40))
		self:SetWide(pw)
		self:SizeToContentsY()
		if IsValid(protoCard) then
			protoCard:SetTall(S(36) + self:GetTall() + S(20))
		end
	end
	timer.Simple(0, function()
		if IsValid(proto) then proto:InvalidateLayout(true) end
	end)

	local duration = tonumber(exp.durationSec) or 0
	local shortForXP = duration < (cache.minDuration or 120)
	if exp.status == "awaiting_xp" or exp.status == "closed" or exp.status == "paused" then
		local info = vgui.Create("DLabel", scroll)
		info:Dock(TOP)
		info:DockMargin(0, Pad("gap"), 0, 0)
		local warn = duration < (cache.warnDuration or 600)
		if exp.status == "paused" then
			info:SetText(string.format("Temps sur le terrain sauvegardé : %ds", exp.durationSec or 0))
		else
			info:SetText(string.format("Durée : %ds%s · note : %s",
				duration,
				shortForXP and not exp.xpAwarded and " (sans XP)" or (warn and " (courte)" or ""),
				exp.closeNote ~= "" and exp.closeNote or "—"))
		end
		info:SetFont("LDN.Small")
		info:SetTextColor(exp.status == "awaiting_xp" and warn and toneColor("warn") or C.muted)
		info:SetWrap(true)
		info:SetAutoStretchVertical(true)
	end

	local function addBtn(text, style, fn)
		local b = LDNet.Button(actions, text, style or "secondary", fn)
		b:Dock(LEFT)
		b:DockMargin(0, 0, Pad("tight"), 0)
		b:SetWide(S(110))
		return b
	end

	if exp.status == "draft" and (exp.leadSteamid == me or cache.canCreate) then
		addBtn("Modifier", "secondary", function()
			openCreateForm(IsValid(pendingHost) and pendingHost or parent, exp)
		end)
	end
	if (exp.status == "draft" or (not approvalRequired and exp.status == "review"))
		and (exp.leadSteamid == me or LocalPlayer():IsSuperAdmin()) then
		addBtn(approvalRequired and "Soumettre" or "Publier", "primary", function()
			sendExp("submit", function() net.WriteUInt(exp.id, 16) end)
		end)
	end
	if exp.status == "needs_amend" and exp.leadSteamid == me then
		addBtn("Resoumettre", "primary", function()
			sendExp("submit", function() net.WriteUInt(exp.id, 16) end)
		end)
	end
	if approvalRequired and exp.status == "review" and cache.canValidate then
		addBtn("Approuver", "primary", function()
			sendExp("review", function()
				net.WriteUInt(exp.id, 16)
				net.WriteBool(true)
				net.WriteString("")
			end)
		end)
		addBtn("Refuser", "danger", function()
			sendExp("review", function()
				net.WriteUInt(exp.id, 16)
				net.WriteBool(false)
				net.WriteString("À retravailler")
			end)
		end)
	end
	if exp.status == "staffing" and exp.leadSteamid == me then
		local incomplete = dHave < dNeed or gHave < gNeed
		local start = addBtn(incomplete and "Passer le recrutement" or "Démarrer", "primary", function()
			sendExp(incomplete and "skip_recruitment" or "go_live", function() net.WriteUInt(exp.id, 16) end)
		end)
		if incomplete then start:SetWide(S(190)) end
	end
	if exp.status == "paused" and exp.leadSteamid == me then
		addBtn("Reprendre", "primary", function()
			sendExp("resume", function() net.WriteUInt(exp.id, 16) end)
		end)
	end
	-- L'affectation manuelle reste disponible pendant l'experience.
	if exp.status == "live" and exp.leadSteamid == me then
		addBtn("Terminer", "primary", function()
			if endOptionsPending then return end
			local request = { id = exp.id }
			endOptionsPending = request
			timer.Simple(3, function()
				if endOptionsPending == request then endOptionsPending = nil end
			end)
			sendExp("end_options", function()
				net.WriteUInt(exp.id, 16)
			end)
		end)
	end
	if exp.status == "awaiting_xp" and cache.canValidate then
		local award = addBtn(shortForXP and "Clôturer sans XP" or "Accorder XP", "primary", function()
			sendExp("award", function()
				net.WriteUInt(exp.id, 16)
				net.WriteBool(true)
				net.WriteString("")
			end)
		end)
		if shortForXP then award:SetWide(S(152)) end
		local amend = addBtn("À corriger", "danger", function()
			sendExp("award", function()
				net.WriteUInt(exp.id, 16)
				net.WriteBool(false)
				net.WriteString("Corriger la fiche / rapport")
			end)
		end)
		amend:SetWide(S(120))
	end
	if not archived and exp.canCancel then
		addBtn("Annuler", "danger", function()
			local frame = LD_Intranet._frame
			local screen = IsValid(frame) and frame._screenRoot or nil
			local confirmRoot = IsValid(screen) and screen or (IsValid(pendingHost) and pendingHost or parent)
			_G.LDNet.Confirm(confirmRoot, "Annuler cette expérience ?",
				"Le dossier sera déplacé dans les archives.", function()
					sendExp("cancel", function() net.WriteUInt(exp.id, 16) end)
				end)
		end)
	end
end

--[[
Onglet hub Recherche — experiences.
@param main Panel
]]
function LD_Intranet.BuildExperiencesTab(main)
	main:Clear()
	pendingHost = main
	local ui = _G.LDNet

	local root = vgui.Create("DPanel", main)
	root:Dock(FILL)
	root.Paint = function() end

	local top = vgui.Create("DPanel", root)
	top:Dock(TOP)
	top:SetTall(S(72))
	top.Paint = function(_, w, h)
		draw.SimpleText("Expériences", "LDN.Headline", 0, 0, C.text)
		local lv = LD_Intranet.ExpCache.levels or {}
		local x = 0
		for _, d in ipairs(LD_Intranet.ResearchDomains) do
			local e = lv[d.id]
			local col = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(d.id)
				or Color(140, 148, 160)
			local txt = d.label .. " G" .. tostring(e and e.level or 0)
			draw.SimpleText(txt, "LDN.Small", x, S(30), col)
			surface.SetFont("LDN.Small")
			x = x + surface.GetTextSize(txt) + S(14)
		end
	end

	local btns = vgui.Create("DPanel", top)
	btns:Dock(RIGHT)
	btns:SetWide(S(280))
	btns.Paint = function() end

	local cr = ui.Button(btns, "Nouvelle XP", "primary", function()
		openCreateForm(main, nil)
	end)
	cr:Dock(TOP)
	cr:SetTall(S(32))

	local cat = ui.Button(btns, "Catalogue SCP", "secondary", function()
		openCatalogForm(main)
	end)
	cat:Dock(TOP)
	cat:DockMargin(0, Pad("tight"), 0, 0)
	cat:SetTall(S(28))

	local scope = 1
	local archivePage = 1
	local archiveSelected
	local archiveData = {}
	local archiveLoading = false
	local archiveStatus = 1
	local statusIds = { "", "closed", "cancelled" }
	local statusLabels = { "Tous les statuts", "Terminées", "Annulées" }
	local requestArchive
	local rebuild

	local tabs = ui.TabBar(root, { "Suivi", "Mes archives", "Toutes les archives" }, function(index)
		if scope == index then return end
		scope = index
		if scope == 1 then
			receiveArchive = nil
			rebuild()
			LD_Intranet.RequestExperiences()
		else
			requestArchive(1)
		end
	end)
	tabs:Dock(TOP)
	tabs:SetTall(S(36))
	tabs:DockMargin(0, 0, 0, Pad("tight"))

	local filters = vgui.Create("DPanel", root)
	filters:Dock(TOP)
	filters:SetTall(S(32))
	filters:DockMargin(0, 0, 0, Pad("tight"))
	filters.Paint = function() end

	local statusFilter = ui.Button(filters, statusLabels[archiveStatus], "secondary", function(button)
		archiveStatus = archiveStatus % #statusIds + 1
		button._label = statusLabels[archiveStatus]
		requestArchive(1)
	end)
	statusFilter:Dock(RIGHT)
	statusFilter:SetWide(S(152))
	statusFilter:DockMargin(Pad("tight"), 0, 0, 0)

	local search = ui.Input(filters, "Rechercher par titre ou sujet…")
	search:Dock(FILL)
	search.Entry:SetUpdateOnType(true)
	search.Entry.OnValueChange = function() requestArchive(1) end
	search.Entry.OnEnter = function() requestArchive(1) end

	local pagination = vgui.Create("DPanel", root)
	pagination:Dock(BOTTOM)
	pagination:SetTall(S(32))
	pagination:DockMargin(0, Pad("tight"), 0, 0)
	pagination.Paint = function() end
	local prevPage = ui.Button(pagination, "Précédente", "secondary", function()
		requestArchive(archivePage - 1)
	end)
	prevPage:Dock(LEFT)
	prevPage:SetWide(S(112))
	local nextPage = ui.Button(pagination, "Suivante", "secondary", function()
		requestArchive(archivePage + 1)
	end)
	nextPage:Dock(LEFT)
	nextPage:SetWide(S(112))
	nextPage:DockMargin(Pad("tight"), 0, 0, 0)
	local pageLabel = vgui.Create("DLabel", pagination)
	pageLabel:Dock(FILL)
	pageLabel:DockMargin(Pad("tight"), 0, 0, 0)
	pageLabel:SetFont("LDN.Small")
	pageLabel:SetTextColor(C.muted)

	local split = vgui.Create("DPanel", root)
	split:Dock(FILL)
	split.Paint = function() end

	local left = vgui.Create("DScrollPanel", split)
	left:Dock(LEFT)
	left:SetWide(S(320))
	left:DockMargin(0, 0, Pad("gap"), 0)
	if ui.StyleScroll then ui.StyleScroll(left) end

	local right = vgui.Create("DPanel", split)
	right:Dock(FILL)
	right.Paint = function() end

	rebuild = function()
		if not IsValid(root) then return end
		local archive = scope ~= 1
		filters:SetVisible(archive)
		pagination:SetVisible(archive)
		root:InvalidateLayout()
		prevPage:SetEnabled(archive and not archiveLoading and archivePage > 1)
		nextPage:SetEnabled(archive and not archiveLoading and archiveData.hasNext == true and archivePage < 65535)
		pageLabel:SetText("Page " .. archivePage)
		cr:SetVisible(LD_Intranet.ExpCache.canCreate or LD_Intranet.ExpCache.safeSubjects ~= nil)
		cat:SetVisible(LD_Intranet.ExpCache.isSA)
		btns:InvalidateLayout()
		left:Clear()
		local list = archive and (archiveData.experiences or {}) or LD_Intranet.ExpCache.experiences
		local selectedId = archive and archiveSelected or LD_Intranet.ExpCache.selectedId
		local selected = list[1]
		for _, e in ipairs(list) do
			if e.id == selectedId then selected = e break end
		end
		if archive then
			archiveSelected = selected and selected.id
		else
			LD_Intranet.ExpCache.selectedId = selected and selected.id
		end
		if not selected then
			local empty = vgui.Create("DLabel", left)
			empty:Dock(TOP)
			empty:SetFont("LDN.Small")
			empty:SetTextColor(C.muted)
			empty:SetWrap(true)
			empty:SetAutoStretchVertical(true)
			if archive and archiveLoading then
				empty:SetText("Chargement des archives…")
			elseif archive and archiveData.failed then
				empty:SetText("Archives indisponibles. Relancez la recherche avec Entrée.")
			elseif archive then
				empty:SetText("Aucune archive ne correspond à la recherche.")
			else
				empty:SetText("Aucune expérience à suivre.")
			end
		end
		for _, e in ipairs(list) do
			local stLabel, tone, hint, step = LD_Intranet.GetExperienceStatusInfo(e.status)
			local dInfo = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(e.domain)
			local dLabel = (dInfo and dInfo.label) or tostring(e.domain or "")
			local dCol = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(e.domain)
				or Color(140, 148, 160)
			local badge = statusBadgeText(stLabel, step)
			local stCol = toneColor(tone)
			local cur, done = pipelineCursor(e.status, step)
			local isAmend = tostring(e.status) == "needs_amend"
			local dNeed = tonumber(e.dNeeded) or 0
			local dHave = countClassD(e.members, "validated")
			local endedDate
			if archive then
				local date = tonumber(e.endedAt) or 0
				if date <= 0 then date = tonumber(e.updatedAt) or 0 end
				if date > 0 then endedDate = os.date("%d/%m/%Y", date) end
			end
			local row = vgui.Create("DButton", left)
			row:Dock(TOP)
			row:SetTall(S(72))
			row:DockMargin(0, 0, 0, Pad("tight"))
			row:SetText("")
			row.Paint = function(self, w, h)
				local sel = selected == e
				draw.RoundedBox(S(8), 0, 0, w, h, C.panel or Color(28, 33, 40))
				if sel then
					draw.RoundedBox(S(8), 0, 0, w, h, C.tealSoft or Color(72, 148, 148, 40))
				end
				surface.SetDrawColor(dCol.r, dCol.g, dCol.b, 220)
				surface.DrawRect(S(4), S(8), S(3), h - S(16))
				draw.SimpleText(e.title or "?", "LDN.Body", S(14), S(6), C.text)

				surface.SetFont("LDN.Caption")
				local bw = select(1, surface.GetTextSize(badge)) + S(14)
				local bh = S(16)
				local bx, by = S(12), S(26)
				draw.RoundedBox(S(3), bx, by, math.min(bw, w - S(24)), bh, toneSoft(tone))
				draw.SimpleText(badge, "LDN.Caption", bx + S(7), by + bh * 0.5, stCol,
					TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				local meta = dLabel .. " · ACC." .. tostring(e.clearance or 0)
				draw.SimpleText(meta, "LDN.Small", bx + math.min(bw, w - S(24)) + S(8),
					by + bh * 0.5, dCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				if not archive then
					paintExpStepper(S(12), S(52), w - S(24), cur, done, tone, isAmend)
				end

				if archive then
					draw.SimpleText(endedDate or "", "LDN.Caption", S(14), S(48), C.muted)
				elseif dNeed > 0 then
					local dTxt = string.format("Classe-D %d/%d", dHave, dNeed)
					draw.SimpleText(dTxt, "LDN.Caption", w - S(10), S(8),
						dHave >= dNeed and toneColor("ok") or C.muted,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
				elseif hint and hint ~= "" then
					draw.SimpleText(hint, "LDN.Caption", w - S(10), S(8), C.dim or C.muted,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
				end
			end
			row.DoClick = function()
				if selected == e then return end
				selected = e
				if archive then
					archiveSelected = e.id
				else
					LD_Intranet.ExpCache.selectedId = e.id
				end
				buildDetail(right, e)
			end
		end
		buildDetail(right, selected)
	end

	requestArchive = function(page)
		if scope == 1 then return end
		archiveRequestId = (archiveRequestId + 1) % 4294967296
		local requestId = archiveRequestId
		archivePage = page
		archiveData = {}
		archiveSelected = nil
		archiveLoading = true
		rebuild()
		receiveArchive = function(data)
			if not IsValid(root) or scope == 1 then return end
			receiveArchive = nil
			archiveLoading = false
			data.experiences = dedupeExperienceList(data.experiences)
			archiveData = data
			rebuild()
		end
		-- Attend la fin de la saisie et espace les requêtes d'archives.
		timer.Simple(0.45, function()
			if not IsValid(root) or scope == 1 or requestId ~= archiveRequestId then return end
			sendExp("archive", function()
				net.WriteUInt(requestId, 32)
				net.WriteBool(scope == 2)
				net.WriteString(statusIds[archiveStatus])
				net.WriteString(string.sub(search.Entry:GetValue(), 1, 120))
				net.WriteUInt(page, 16)
			end)
			timer.Simple(5, function()
				if IsValid(root) and requestId == archiveRequestId and receiveArchive then
					receiveArchive({ failed = true })
				end
			end)
		end)
	end

	local function rebuildActive()
		if scope == 1 then rebuild() end
	end
	main._rebuildExp = rebuildActive
	-- Affiche le cache local ; le sync ne rebuild que si les donnees ont change
	rebuild()
	LD_Intranet._expSyncFp = expSyncFingerprint(
		LD_Intranet.ExpCache.experiences,
		LD_Intranet.ExpCache.waitlist,
		LD_Intranet.ExpCache
	)
	LD_Intranet.RequestExperiences()
	timer.Create("LD_Intranet.ExpTabRefresh", 12, 0, function()
		if not IsValid(root) or main._rebuildExp ~= rebuildActive then
			timer.Remove("LD_Intranet.ExpTabRefresh")
			return
		end
		if scope == 1 then LD_Intranet.RequestExperiences() end
	end)
end

--[[
Page de recrutement des gardes et Classes-D (Sécurité).
@param host Panel
]]
function LD_Intranet.BuildExpStaffTab(host)
	if not LD_Intranet.IsModuleEnabled("experience") then return end
	LD_Intranet._expStaffPendingHost = host

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Recrutement Exp.",
			subtitle = "Inscription des gardes et placement des Classes-D",
		})
		if LD_Intranet.BuildExperienceMissionsBlock then
			LD_Intranet.BuildExperienceMissionsBlock(page)
		end
	end
	host._rebuildExpStaff = rebuild
	rebuild()
	LD_Intranet.RequestExperiences()
	timer.Create("LD_Intranet.ExpStaffRefresh", 8, 0, function()
		if not IsValid(host) or host._rebuildExpStaff ~= rebuild then
			timer.Remove("LD_Intranet.ExpStaffRefresh")
			return
		end
		LD_Intranet.RequestExperiences()
	end)
end

--[[
Inscription des gardes et placement des Classes-D.
@param parent Panel
]]
function LD_Intranet.BuildExperienceMissionsBlock(parent)
	local ui = _G.LDNet
	local cache = LD_Intranet.ExpCache
	local canStaff = cache.canStaffD == true or cache.canManageSquads == true
	local box = vgui.Create("DPanel", parent)
	box:Dock(TOP)
	box:SetTall(S(canStaff and 280 or 120))
	box:DockMargin(0, 0, 0, Pad("gap"))
	box.Paint = function(_, w, h)
		surface.SetDrawColor(C.tealSoft or Color(72, 148, 148, 30))
		surface.DrawRect(0, 0, w, h)
		draw.SimpleText(canStaff and "Expériences à pourvoir" or "Réservé à la sécurité",
			"LDN.Body", S(10), S(8), C.text)
	end
	local sp = vgui.Create("DScrollPanel", box)
	sp:Dock(FILL)
	sp:DockMargin(S(8), S(34), S(8), S(8))
	if ui.StyleScroll then ui.StyleScroll(sp) end

	if not canStaff then
		local empty = vgui.Create("DLabel", sp)
		empty:SetText("Le personnel de sécurité peut s’inscrire et placer les Classes-D.")
		empty:SetTextColor(C.muted)
		empty:Dock(TOP)
		return box
	end

	local wait = cache.waitlist or {}
	local waitHead = wait[1] and tostring(wait[1].name or "?") or "file vide"
	local waitInfo = vgui.Create("DLabel", sp)
	waitInfo:Dock(TOP)
	waitInfo:SetTall(S(22))
	waitInfo:DockMargin(0, 0, 0, Pad("gap"))
	waitInfo:SetText(string.format("File Classes-D : %d — prochain : %s", #wait, waitHead))
	waitInfo:SetFont("LDN.Small")
	waitInfo:SetTextColor(C.muted)

	local cardInset = Pad("gap")
	local headerHeight = S(44) + Pad("tight")
	local actionHeight = S(32)
	local placementHeight = S(30)
	local placementGap = Pad("tight")
	local me = LocalPlayer():SteamID64() or ""
	local eligibleGuard = LD_Intranet.IsSquadEligible(LocalPlayer())
	local any = false
	for _, e in ipairs(cache.experiences or {}) do
		local need = tonumber(e.dNeeded) or 0
		local guardNeed = tonumber(e.guardsNeeded) or 0
		if e.status == "staffing" and (need > 0 or guardNeed > 0) then
			any = true
			local have = countClassD(e.members, "validated")
			local calledN = countClassD(e.members, "called")
			local guardHave = 0
			local myMember
			for _, m in ipairs(e.members or {}) do
				if m.role == "guard" and m.state == "validated" then guardHave = guardHave + 1 end
				if m.steamid == me then myMember = m end
			end
			local joined = myMember and myMember.role == "guard" and myMember.state == "validated"
			local canJoinGuard = eligibleGuard and me ~= "" and e.leadSteamid ~= me
				and guardHave < guardNeed and (not myMember or myMember.role == "guard")
			local dInfo = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(e.domain)
			local dLabel = (dInfo and dInfo.label) or tostring(e.domain or "")

			local card = vgui.Create("DPanel", sp)
			card:Dock(TOP)
			card:DockMargin(0, 0, 0, Pad("gap"))
			card:DockPadding(cardInset, headerHeight, cardInset, cardInset)
			card:SetTall(headerHeight + actionHeight + calledN * (placementGap + placementHeight) + cardInset)
			card.Paint = function(_, w, h)
				draw.RoundedBox(S(6), 0, 0, w, h, C.panel or Color(28, 33, 40))
				draw.SimpleText(tostring(e.title or "?"), "LDN.Body", cardInset, S(8), C.text)
				draw.SimpleText(
					string.format("%s · Gardes %d/%d · Classes-D %d/%d%s",
						dLabel, guardHave, guardNeed, have, need,
						calledN > 0 and string.format(" · %d appelé(s)", calledN) or ""),
					"LDN.Small", cardInset, S(26), C.muted
				)
			end

			local actions = vgui.Create("DPanel", card)
			actions:Dock(TOP)
			actions:SetTall(actionHeight)
			actions.Paint = function() end

			if guardNeed > 0 or joined then
				local enroll = ui.Button(actions, joined and "Se retirer" or "Rejoindre comme garde",
					joined and "secondary" or "primary", function(button)
						if guardEnrollmentPending then return end
						guardEnrollmentPending = true
						button:SetEnabled(false)
						sendExp("guard_enrollment", function()
							net.WriteUInt(e.id, 16)
							net.WriteBool(not joined)
						end)
						timer.Simple(1.5, function()
							guardEnrollmentPending = false
							if IsValid(button) then button:SetEnabled(true) end
						end)
					end)
				enroll:Dock(LEFT)
				enroll:DockMargin(0, 0, cardInset, 0)
				enroll:SetWide(S(195))
				enroll:SetEnabled(joined or canJoinGuard or false)
			end

			if need > 0 then
				local canCall = (have + calledN) < need and #wait > 0
				local call = ui.Button(actions, "Appeler prochain", canCall and "primary" or "ghost", function()
					if not canCall then return end
					sendExp("call_d", function()
						net.WriteUInt(e.id, 16)
						net.WriteBool(false)
					end)
				end)
				call:Dock(LEFT)
				call:DockMargin(0, 0, cardInset, 0)
				call:SetWide(S(150))
				call:SetEnabled(canCall)
			end

			if cache.canManageSquads then
				local link = ui.Button(actions, "Lier escouade", "secondary", function()
					local sq = LD_Intranet.SquadCache and LD_Intranet.SquadCache.selectedId or 0
					sendExp("link_squad", function()
						net.WriteUInt(e.id, 16)
						net.WriteUInt(tonumber(sq) or 0, 16)
					end)
				end)
				link:Dock(LEFT)
				link:SetWide(S(120))
			end

			for _, m in ipairs(e.members or {}) do
				if m.role == "class_d" and m.state == "called" then
					local line = vgui.Create("DPanel", card)
					line:Dock(TOP)
					line:DockMargin(0, placementGap, 0, 0)
					line:SetTall(placementHeight)
					local mName = tostring(m.name or m.steamid or "?")
					local mSid = tostring(m.steamid or "")
					line.Paint = function(_, w, h)
						draw.SimpleText("Appelé : " .. mName, "LDN.Small", 0, h * 0.5,
							toneColor("warn"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
					local val = ui.Button(line, "Valider placement", "primary", function()
						sendExp("validate_d", function()
							net.WriteUInt(e.id, 16)
							net.WriteString(mSid)
						end)
					end)
					val:Dock(RIGHT)
					val:SetWide(S(150))
				end
			end
		end
	end

	if not any then
		local empty = vgui.Create("DLabel", sp)
		empty:SetText("Aucune expérience en recrutement.")
		empty:SetTextColor(C.muted)
		empty:Dock(TOP)
	end

	return box
end

