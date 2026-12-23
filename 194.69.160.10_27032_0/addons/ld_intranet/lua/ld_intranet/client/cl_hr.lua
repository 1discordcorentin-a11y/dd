-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_hr.lua
-- LD Intranet · RH / fiches personnel IC (client)
-- Layout split : liste gauche + fiche droite (pas de boutons full-width)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.HrCache = LD_Intranet.HrCache or {
	recent = {}, roster = {}, file = nil, kinds = {},
	canManage = false, canReport = false, isSA = false,
	manageStems = {}, reportStems = {}, jobs = {},
}
local pendingHost
local focusSid = ""
local selKind = "note"
local sending = false

local function toneCol(tone)
	if tone == "ok" then return C.ok or Color(63, 158, 110) end
	if tone == "warn" then return C.warn or Color(212, 160, 23) end
	if tone == "danger" then return C.danger or Color(194, 59, 59) end
	if tone == "teal" then return C.teal or Color(72, 148, 148) end
	return C.muted or Color(140, 148, 160)
end

local function kindMeta(id)
	return LD_Intranet.GetHrKind and LD_Intranet.GetHrKind(id) or nil
end

local function fmtAt(ts)
	ts = tonumber(ts) or 0
	if ts <= 0 then return "—" end
	return os.date("%d/%m %H:%M", ts)
end

net.Receive(LD_Intranet.NET_HR, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len) or {}
	LD_Intranet.HrCache = {
		recent = tbl.recent or {},
		roster = tbl.roster or {},
		file = tbl.file,
		kinds = tbl.kinds or {},
		canManage = tbl.canManage == true,
		canReadFull = tbl.canReadFull == true,
		canReport = tbl.canReport == true or tbl.canWarn == true,
		isSA = tbl.isSA == true,
		manageStems = tbl.manageStems or {},
		reportStems = tbl.reportStems or {},
		jobs = tbl.jobs or {},
	}
	-- Aligne la selection locale sur le focus serveur (auto-open)
	local fs = tostring(tbl.focusSid or (tbl.file and tbl.file.steamid) or "")
	if fs ~= "" then focusSid = fs end
	sending = false
	if IsValid(pendingHost) and pendingHost._rebuildHr
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "hr") then
		pendingHost._rebuildHr()
	end
end)

function LD_Intranet.RequestHr(focus)
	if not LD_Intranet.IsModuleEnabled("hr") then return end
	net.Start(LD_Intranet.NET_HR)
	net.WriteString("get")
	net.WriteString(focus or "")
	net.SendToServer()
end

--[[
Ouvre une fiche (re-fetch si meme sid mais fiche absente / desynchro).
]]
local function openFocus(sid)
	sid = tostring(sid or "")
	if sid == "" then return end
	local file = LD_Intranet.HrCache and LD_Intranet.HrCache.file
	local same = sid == tostring(focusSid)
	local loaded = file and tostring(file.steamid or "") == sid
	if same and loaded then return end
	focusSid = sid
	LD_Intranet.RequestHr(focusSid)
end

--[[
Construit la liste unifiee (online + dossiers).
@return table
]]
local function buildPeopleList(cache)
	local seen = {}
	local list = {}
	for _, p in ipairs(cache.roster or {}) do
		local sid = tostring(p.steamid or "")
		if sid ~= "" and not seen[sid] then
			seen[sid] = true
			list[#list + 1] = {
				steamid = sid,
				name = p.name or sid,
				sub = (p.job ~= "" and p.job or p.jobCmd or "—"),
				online = true,
				count = nil,
			}
		end
	end
	for _, r in ipairs(cache.recent or {}) do
		local sid = tostring(r.steamid or "")
		if sid ~= "" then
			if seen[sid] then
				for _, item in ipairs(list) do
					if item.steamid == sid then
						item.count = tonumber(r.count) or 0
						break
					end
				end
			else
				seen[sid] = true
				list[#list + 1] = {
					steamid = sid,
					name = r.name or sid,
					sub = string.format("%d entree(s) · %s", tonumber(r.count) or 0, fmtAt(r.lastAt)),
					online = false,
					count = tonumber(r.count) or 0,
				}
			end
		end
	end
	return list
end

--[[
@param parent Panel
@param opts table
@param selectedId string
@param onPick function
]]
local function chipRow(parent, opts, selectedId, onPick)
	local row = LDNet.Row(parent, 28)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, Pad("tight"))
	for _, o in ipairs(opts or {}) do
		local active = tostring(o.id) == tostring(selectedId)
		local b = LDNet.Button(row, o.label or o.id, active and "primary" or "ghost", function()
			if onPick then onPick(o.id) end
		end)
		b:Dock(LEFT)
		b:SetWide(S(math.Clamp(#(o.label or o.id) * 7 + 20, 84, 150)))
		b:DockMargin(0, 0, Pad("tight"), 0)
	end
	return row
end

local function stemSet(list)
	local s = {}
	for _, v in ipairs(list or {}) do
		s[tostring(v)] = true
	end
	return s
end

--[[
Panneau SA : cocher jobs pour manage / report (persiste sv.db).
@param host Panel
]]
local function openHrRightsEditor(host)
	local cache = LD_Intranet.HrCache or {}
	if not cache.isSA then return end
	local root = (IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot) or host
	if not IsValid(root) then return end

	local manageOn = stemSet(cache.manageStems)
	local reportOn = stemSet(cache.reportStems)

	local scrim = vgui.Create("DPanel", root)
	scrim:Dock(FILL)
	scrim:SetZPos(220)
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(C.scrim or Color(6, 7, 9, 170))
		surface.DrawRect(0, 0, w, h)
	end

	local box = vgui.Create("DPanel", scrim)
	box:SetSize(S(520), S(480))
	box.PerformLayout = function(self)
		local pw, ph = scrim:GetSize()
		self:SetPos((pw - self:GetWide()) * 0.5, (ph - self:GetTall()) * 0.5)
	end
	box.Paint = function(_, w, h)
		LDNet.PaintCard(0, 0, w, h, S(16))
		surface.SetDrawColor(C.teal)
		surface.DrawRect(S(16), S(14), S(28), S(3))
		draw.SimpleText("Droits RH (jobs)", "LDN.Headline", S(20), S(28), C.text)
		draw.SimpleText("Gestion = fiches completes · Signalement = com. / signal.", "LDN.Small", S(20), S(52), C.muted)
	end

	local body = vgui.Create("DScrollPanel", box)
	body:Dock(FILL)
	body:DockMargin(S(16), S(72), S(16), S(56))
	if LDNet.StyleScroll then LDNet.StyleScroll(body) end

	local function sendToggle(which, cmd, enabled)
		net.Start(LD_Intranet.NET_HR)
		net.WriteString("set_stem")
		net.WriteString(which)
		net.WriteString(cmd)
		net.WriteBool(enabled)
		net.WriteString(focusSid or "")
		net.SendToServer()
	end

	local jobs = cache.jobs or {}
	if #jobs == 0 then
		local empty = vgui.Create("DLabel", body)
		empty:SetText("Aucun job DarkRP detecte (RPExtraTeams).")
		empty:SetTextColor(C.muted)
		empty:Dock(TOP)
	else
		for _, j in ipairs(jobs) do
			local cmd = tostring(j.cmd or "")
			local row = LDNet.Card(body)
			row:Dock(TOP)
			row:SetTall(S(44))
			row:DockMargin(0, 0, 0, Pad("tight"))
			row.PaintOver = function(_, w, h)
				draw.SimpleText(LDNet.Truncate(j.name or cmd, "LDN.Body", w - S(200)),
					"LDN.Body", S(12), S(6), C.text)
				draw.SimpleText(cmd, "LDN.Caption", S(12), S(26), C.dim)
			end
			local rep = LDNet.Button(row, "Signal.", reportOn[cmd] and "primary" or "ghost", function(btn)
				local nextOn = not reportOn[cmd]
				reportOn[cmd] = nextOn or nil
				if IsValid(btn) then btn._variant = nextOn and "primary" or "ghost" end
				sendToggle("report", cmd, nextOn == true)
			end)
			rep:Dock(RIGHT)
			rep:DockMargin(0, S(8), S(8), S(8))
			rep:SetWide(S(72))

			local man = LDNet.Button(row, "Gestion", manageOn[cmd] and "primary" or "ghost", function(btn)
				local nextOn = not manageOn[cmd]
				manageOn[cmd] = nextOn or nil
				if IsValid(btn) then btn._variant = nextOn and "primary" or "ghost" end
				sendToggle("manage", cmd, nextOn == true)
			end)
			man:Dock(RIGHT)
			man:DockMargin(0, S(8), S(4), S(8))
			man:SetWide(S(72))
		end
	end

	local actions = vgui.Create("DPanel", box)
	actions:Dock(BOTTOM)
	actions:SetTall(S(44))
	actions:DockMargin(S(16), 0, S(16), S(10))
	actions.Paint = function() end
	local close = LDNet.Button(actions, "Fermer", "secondary", function()
		if IsValid(scrim) then scrim:Remove() end
	end)
	close:Dock(RIGHT)
	close:SetWide(S(110))
end

--[[
Ligne compacte dans la liste gauche.
]]
local function peopleRow(parent, item, selected, onClick)
	local row = vgui.Create("DButton", parent)
	row:Dock(TOP)
	row:SetTall(S(48))
	row:DockMargin(0, 0, 0, Pad("tight"))
	row:SetText("")
	row.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.panel or Color(28, 33, 40))
		if selected then
			draw.RoundedBox(S(8), 0, 0, w, h, C.tealSoft or Color(72, 148, 148, 40))
			surface.SetDrawColor(C.teal or Color(72, 148, 148))
			surface.DrawRect(0, S(8), S(3), h - S(16))
		end
		local dot = item.online and (C.ok or Color(63, 158, 110)) or (C.dim or Color(100, 108, 120))
		surface.SetDrawColor(dot)
		draw.NoTexture()
		surface.DrawRect(S(12), S(12), S(6), S(6))
		draw.SimpleText(LDNet.Truncate(item.name or "?", "LDN.Body", w - S(28)),
			"LDN.Body", S(24), S(8), C.text)
		local sub = item.sub or ""
		if item.online and item.count then
			sub = sub .. " · " .. tostring(item.count) .. " ent."
		end
		draw.SimpleText(LDNet.Truncate(sub, "LDN.Caption", w - S(28)),
			"LDN.Caption", S(24), S(28), C.muted)
	end
	row.DoClick = onClick
	return row
end

function LD_Intranet.BuildHrTab(host)
	local LDNet = _G.LDNet
	if not LD_Intranet.IsModuleEnabled("hr") then return end
	pendingHost = host
	host:Clear()
	LD_Intranet.RequestHr(focusSid)

	local root = vgui.Create("DPanel", host)
	root:Dock(FILL)
	root:DockMargin(Pad("page"), Pad("page"), Pad("page"), Pad("page"))
	root.Paint = function() end

	local head = vgui.Create("DPanel", root)
	head:Dock(TOP)
	head:SetTall(S(48))
	head:DockMargin(0, 0, 0, Pad("tight"))
	head.Paint = function(_, w, h)
		draw.SimpleText("Ressources humaines", "LDN.Headline", 0, S(2), C.text)
		draw.SimpleText("Fiches IC · commentaires & signalements", "LDN.Small", 0, S(28), C.muted)
	end

	-- Bouton SA recree a chaque rebuild via _rebuildHr : place apres sync
	local rightsBtnHost = head

	local split = vgui.Create("DPanel", root)
	split:Dock(FILL)
	split.Paint = function() end

	local left = vgui.Create("DScrollPanel", split)
	left:Dock(LEFT)
	left:SetWide(S(260))
	left:DockMargin(0, 0, Pad("gap"), 0)
	if LDNet.StyleScroll then LDNet.StyleScroll(left) end

	local right = vgui.Create("DScrollPanel", split)
	right:Dock(FILL)
	if LDNet.StyleScroll then LDNet.StyleScroll(right) end

	local function rebuildList()
		if not IsValid(left) then return end
		left:Clear()
		local cache = LD_Intranet.HrCache or {}
		local canWrite = cache.canReport == true or cache.canManage == true
		if not canWrite and not cache.canReadFull then
			local empty = vgui.Create("DLabel", left)
			empty:SetText("Accès restreint")
			empty:SetTextColor(C.muted)
			empty:Dock(TOP)
			return
		end

		LDNet.Section(left, "PERSONNEL")
		local people = buildPeopleList(cache)
		if #people == 0 then
			local empty = LDNet.Card(left)
			empty:Dock(TOP)
			empty:SetTall(S(44))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Personne en ligne / dossier.", "LDN.Small", S(12), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return
		end

		-- Si focus invalide / fiche manquante : premier de la liste
		local found = false
		for _, item in ipairs(people) do
			if tostring(item.steamid) == tostring(focusSid) then
				found = true
				break
			end
		end
		local file = cache.file
		local fileOk = file and tostring(file.steamid or "") == tostring(focusSid)
		if (not found or not fileOk) and people[1] then
			openFocus(people[1].steamid)
		end

		for _, item in ipairs(people) do
			local sel = tostring(item.steamid) == tostring(focusSid)
			peopleRow(left, item, sel, function()
				openFocus(item.steamid)
			end)
		end
	end

	local function rebuildDetail()
		if not IsValid(right) then return end
		right:Clear()
		local cache = LD_Intranet.HrCache or {}
		local canWrite = cache.canReport == true or cache.canManage == true
		local file = cache.file

		if not file then
			local hint = LDNet.Card(right)
			hint:Dock(TOP)
			hint:SetTall(S(72))
			hint.PaintOver = function(_, w, h)
				draw.SimpleText("Selectionne quelqu'un a gauche", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return
		end

		-- En-tete fiche + recap compteurs
		local online = file.online == true
		local counts = file.counts or {}
		local nRep = tonumber(counts.report) or 0
		local nCom = tonumber(counts.commend) or 0
		local nRepri = tonumber(counts.reprimand) or 0
		local headCard = LDNet.Card(right)
		headCard:Dock(TOP)
		headCard:SetTall(S(88))
		headCard:DockMargin(0, 0, 0, Pad("tight"))
		headCard.PaintOver = function(_, w, h)
			local col = online and (C.ok or Color(63, 158, 110)) or (C.muted or Color(140, 148, 160))
			surface.SetDrawColor(col.r, col.g, col.b, 220)
			surface.DrawRect(0, 0, S(3), h)
			draw.SimpleText(tostring(file.name or "?"), "LDN.Body", S(14), S(8), C.text)
			draw.SimpleText(
				(file.job ~= "" and file.job or file.jobCmd or "Poste inconnu")
					.. (online and " · en ligne" or " · hors ligne"),
				"LDN.Small", S(14), S(28), C.muted
			)
			draw.SimpleText(tostring(file.steamid or ""), "LDN.Caption", w - S(14), S(10), C.dim, TEXT_ALIGN_RIGHT)

			local y = S(52)
			local x = S(14)
			local items = {
				{ label = "Signalements", n = nRep, col = toneCol("warn") },
				{ label = "Felicitations", n = nCom, col = toneCol("ok") },
				{ label = "Remarques disc.", n = nRepri, col = toneCol("danger") },
			}
			for _, it in ipairs(items) do
				local txt = string.format("%d %s", it.n, it.label)
				surface.SetFont("LDN.CaptionB")
				local tw = select(1, surface.GetTextSize(txt))
				draw.RoundedBox(S(3), x, y, tw + S(14), S(20), Color(it.col.r, it.col.g, it.col.b, 28))
				draw.SimpleText(txt, "LDN.CaptionB", x + S(7), y + S(10), it.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				x = x + tw + S(22)
			end
		end

		-- Synthese (input + bouton cote a cote)
		if file.canEditNotes then
			LDNet.Section(right, "SYNTHÈSE")
			local synRow = LDNet.Row(right, 36)
			synRow:Dock(TOP)
			synRow:DockMargin(0, 0, 0, Pad("gap"))
			local notesIn = LDNet.Input(synRow, "Grade, affectation, remarques…")
			notesIn:Dock(FILL)
			notesIn:DockMargin(0, 0, Pad("tight"), 0)
			notesIn.Entry:SetText(tostring(file.notes or ""))
			local saveNotes = LDNet.Button(synRow, "Sauver", "secondary", function(btn)
				if sending then return end
				sending = true
				if IsValid(btn) then btn:SetEnabled(false) end
				net.Start(LD_Intranet.NET_HR)
				net.WriteString("set_notes")
				net.WriteString(file.steamid or focusSid)
				net.WriteString(notesIn.Entry:GetText() or "")
				net.SendToServer()
				timer.Simple(1.5, function() sending = false end)
				LDNet.Toast("Synthèse enregistrée", "ok")
			end)
			saveNotes:Dock(RIGHT)
			saveNotes:SetWide(S(88))
		elseif file.canReadFull then
			LDNet.Section(right, "SYNTHÈSE")
			local syn = LDNet.Card(right)
			syn:Dock(TOP)
			syn:SetTall(S(48))
			syn:DockMargin(0, 0, 0, Pad("gap"))
			local txt = (file.notes and file.notes ~= "") and file.notes or "Aucune synthèse."
			syn.PaintOver = function(_, w, h)
				draw.SimpleText(LDNet.Truncate(txt, "LDN.Body", w - S(28)), "LDN.Body", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		-- Nouvelle entree (chips + ligne input/bouton)
		if canWrite then
			LDNet.Section(right, "AJOUTER")
			local kinds = cache.kinds or {}
			if #kinds == 0 then
				kinds = {
					{ id = "note", label = "Commentaire" },
					{ id = "report", label = "Signalement" },
				}
			end
			local validSel = false
			for _, k in ipairs(kinds) do
				if k.id == selKind then validSel = true break end
			end
			if not validSel then selKind = kinds[1] and kinds[1].id or "note" end

			chipRow(right, kinds, selKind, function(id)
				selKind = id
				rebuildDetail()
			end)

			local addRow = LDNet.Row(right, 36)
			addRow:Dock(TOP)
			addRow:DockMargin(0, 0, 0, Pad("gap"))
			local textIn = LDNet.Input(addRow, "Faits, contexte, suite…")
			textIn:Dock(FILL)
			textIn:DockMargin(0, 0, Pad("tight"), 0)
			local add = LDNet.Button(addRow, "Ajouter", "primary", function(btn)
				if sending then return end
				local text = string.Trim(textIn.Entry:GetText() or "")
				if text == "" then
					LDNet.Toast("Texte requis", "err")
					return
				end
				sending = true
				if IsValid(btn) then btn:SetEnabled(false) end
				net.Start(LD_Intranet.NET_HR)
				net.WriteString("add")
				net.WriteString(file.steamid or focusSid)
				net.WriteString(selKind or "note")
				net.WriteString(text)
				net.WriteString("")
				net.SendToServer()
				timer.Simple(1.5, function() sending = false end)
				LDNet.Toast("Entree ajoutee", "ok")
			end)
			add:Dock(RIGHT)
			add:SetWide(S(96))
		end

		-- Historique
		LDNet.Section(right, file.canReadFull and "HISTORIQUE" or "MES SIGNALEMENTS ET NOTES")
		local entries = file.entries or {}
		local mySid = IsValid(LocalPlayer()) and (LocalPlayer():SteamID64() or "") or ""
		local canManage = cache.canManage == true and file.canReadFull == true
		local confirmRoot = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host

		if #entries == 0 then
			local emptyE = LDNet.Card(right)
			emptyE:Dock(TOP)
			emptyE:SetTall(S(40))
			emptyE.PaintOver = function(_, w, h)
				draw.SimpleText("Aucune entree.", "LDN.Small", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			for _, e in ipairs(entries) do
				local meta = kindMeta(e.kind)
				local col = toneCol(meta and meta.tone)
				local label = (meta and meta.label) or tostring(e.kind or "")
				local canDel = canManage or (tostring(e.issuer or "") == mySid)
				local card = LDNet.Card(right)
				card:Dock(TOP)
				card:SetTall(S(56))
				card:DockMargin(0, 0, 0, Pad("tight"))
				local jobSnap = tostring(e.subjectJob or e.subjectJobCmd or "")
				card.PaintOver = function(_, w, h)
					surface.SetDrawColor(col.r, col.g, col.b, 220)
					surface.DrawRect(0, 0, S(3), h)
					local rightPad = canDel and S(52) or S(12)
					draw.SimpleText(label, "LDN.CaptionB", S(12), S(6), col)
					draw.SimpleText(fmtAt(e.createdAt), "LDN.Caption", w - rightPad, S(6), C.dim, TEXT_ALIGN_RIGHT)
					draw.SimpleText(LDNet.Truncate(e.text or "", "LDN.Body", w - S(24) - (canDel and S(40) or 0)),
						"LDN.Body", S(12), S(22), C.text)
					local meta = (e.issuerName ~= "" and e.issuerName or "—")
					if jobSnap ~= "" then
						meta = meta .. " · poste : " .. jobSnap
					end
					draw.SimpleText(LDNet.Truncate(meta, "LDN.Caption", w - S(24) - (canDel and S(40) or 0)),
						"LDN.Caption", S(12), S(40), C.dim)
				end
				if canDel then
					local del = LDNet.Button(card, "X", "secondary", function()
						if sending then return end
						LDNet.Confirm(confirmRoot, "Supprimer cette entree ?",
							LDNet.Truncate(e.text or "", "LDN.Body", S(320)),
							function()
								if sending then return end
								sending = true
								net.Start(LD_Intranet.NET_HR)
								net.WriteString("del_entry")
								net.WriteUInt(tonumber(e.id) or 0, 16)
								net.WriteString(file.steamid or focusSid)
								net.SendToServer()
								timer.Simple(1.5, function() sending = false end)
								LDNet.Toast("Entree supprimee", "ok")
							end
						)
					end)
					del:Dock(RIGHT)
					del:DockMargin(0, S(12), S(10), S(12))
					del:SetWide(S(36))
				end
			end
		end
	end

	local rightsBtn
	host._rebuildHr = function()
		rebuildList()
		rebuildDetail()
		if IsValid(rightsBtn) then rightsBtn:Remove() end
		local cache = LD_Intranet.HrCache or {}
		if cache.isSA and IsValid(rightsBtnHost) then
			rightsBtn = LDNet.Button(rightsBtnHost, "Droits jobs", "secondary", function()
				openHrRightsEditor(host)
			end)
			rightsBtn:Dock(RIGHT)
			rightsBtn:SetWide(S(110))
			rightsBtn:DockMargin(0, S(8), 0, S(8))
		end
	end
	host._rebuildHr()
end

