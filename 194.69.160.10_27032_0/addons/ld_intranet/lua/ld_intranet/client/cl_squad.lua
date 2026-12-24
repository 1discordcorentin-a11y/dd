-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_squad.lua
-- LD Intranet · module escouades (Securite) · .cursor/DESIGN_NET.md
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.SquadCache = LD_Intranet.SquadCache or {
	canManage = false,
	squads = {},
	pool = {},
	selectedId = nil,
}

local pendingHost

--[[
Demande snapshot escouades.
]]
function LD_Intranet.RequestSquads()
	net.Start(LD_Intranet.NET_SQUAD)
	net.WriteString("list")
	net.SendToServer()
end

net.Receive(LD_Intranet.NET_SQUAD, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end

	local cache = {
		canManage = net.ReadBool(),
		squads = {},
		pool = {},
		selectedId = LD_Intranet.SquadCache and LD_Intranet.SquadCache.selectedId or nil,
	}

	local nSq = net.ReadUInt(5)
	for _ = 1, nSq do
		local s = {
			id = net.ReadUInt(16),
			name = net.ReadString() or "",
			callsign = net.ReadString() or "",
			status = net.ReadString() or "ready",
			note = net.ReadString() or "",
			updatedAt = net.ReadUInt(32),
			members = {},
		}
		local nMem = net.ReadUInt(5)
		for __ = 1, nMem do
			s.members[#s.members + 1] = {
				steamid = net.ReadString() or "",
				name = net.ReadString() or "",
				role = net.ReadBool() and "leader" or "member",
				online = net.ReadBool(),
			}
		end
		cache.squads[#cache.squads + 1] = s
	end

	local nPool = net.ReadUInt(6)
	for _ = 1, nPool do
		cache.pool[#cache.pool + 1] = {
			steamid = net.ReadString() or "",
			name = net.ReadString() or "",
			job = net.ReadString() or "",
			squadId = net.ReadUInt(16),
		}
	end

	-- Garde la selection si toujours presente
	if cache.selectedId then
		local found = false
		for _, s in ipairs(cache.squads) do
			if s.id == cache.selectedId then found = true break end
		end
		if not found then cache.selectedId = nil end
	end
	if not cache.selectedId and cache.squads[1] then
		cache.selectedId = cache.squads[1].id
	end

	LD_Intranet.SquadCache = cache
	LD_Intranet._squadCreating = nil
	timer.Remove("LD_Intranet.SquadCreateUnlock")
	if IsValid(pendingHost) and pendingHost._rebuildSquads
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "squads") then
		pendingHost._rebuildSquads()
	end
end)

--[[
Envoie une mutation escouade.
@param op string
@param writeFn function|nil
]]
local function sendSquad(op, writeFn)
	net.Start(LD_Intranet.NET_SQUAD)
	net.WriteString(op)
	if writeFn then writeFn() end
	net.SendToServer()
end

-- Stand-by : violet (distinct de teal/info et du warn)
local COL_STANDBY = Color(148, 120, 196)

--[[
Couleur tone statut → Color LDNet.
@param tone string
@return Color
]]
local function toneColor(tone)
	if tone == "ok" then return C.ok end
	if tone == "warn" then return C.warn end
	if tone == "err" then return C.err end
	if tone == "teal" then return C.tealBright or C.teal end
	if tone == "standby" then return COL_STANDBY end
	if tone == "info" then return C.info or C.teal end
	return C.muted
end

--[[
Escouade selectionnee dans le cache.
@return table|nil
]]
local function selectedSquad()
	local cache = LD_Intranet.SquadCache
	if not cache or not cache.selectedId then return nil end
	for _, s in ipairs(cache.squads or {}) do
		if s.id == cache.selectedId then return s end
	end
	return nil
end

--[[
Page gestion / consultation des escouades.
@param host Panel
]]
function LD_Intranet.BuildSquadsTab(host)
	pendingHost = host

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Escouades",
			subtitle = "Composition et statut des unités sécurité",
		})
		local cache = LD_Intranet.SquadCache or {}
		local canManage = cache.canManage == true
		local confirmRoot = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host

		-- Creation (managers) — garde sending (anti double-clic / listen roundtrip)
		if canManage then
			LDNet.Section(page, "NOUVELLE ESCOUADE")
			local createRow = LDNet.Row(page, 44)
			local nameIn = LDNet.Input(createRow, "Nom (ex. Delta)")
			nameIn:Dock(FILL)
			nameIn:DockMargin(0, 0, Pad("tight"), 0)
			local csIn = LDNet.Input(createRow, "Indicatif")
			csIn:Dock(RIGHT)
			csIn:SetWide(S(110))
			csIn:DockMargin(0, 0, Pad("tight"), 0)
			local sending = false
			local addBtn = LDNet.Button(createRow, "Créer", "primary", function(btn)
				if sending or LD_Intranet._squadCreating then return end
				local name = string.Trim(nameIn.Entry:GetText() or "")
				local cs = string.Trim(csIn.Entry:GetText() or "")
				if name == "" then
					LDNet.Toast("Nom requis", "err")
					return
				end
				sending = true
				LD_Intranet._squadCreating = true
				if IsValid(btn) then btn:SetEnabled(false) end
				sendSquad("create", function()
					net.WriteString(name)
					net.WriteString(cs)
				end)
				nameIn.Entry:SetText("")
				csIn.Entry:SetText("")
				LDNet.Toast("Escouade créée", "ok")
				-- Relache apres sync ou timeout (rebuild detruit le bouton)
				timer.Create("LD_Intranet.SquadCreateUnlock", 1.5, 1, function()
					LD_Intranet._squadCreating = nil
				end)
			end)
			addBtn:Dock(RIGHT)
			addBtn:SetWide(S(96))
			if LD_Intranet._squadCreating then
				addBtn:SetEnabled(false)
			end
		end

		-- Liste escouades
		LDNet.Section(page, "UNITÉS")
		local squads = cache.squads or {}
		if #squads == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(56))
			empty:DockMargin(0, 0, 0, Pad("tight"))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucune escouade.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			for _, s in ipairs(squads) do
				local selected = cache.selectedId == s.id
				local label, tone = LD_Intranet.GetSquadStatusInfo(s.status)
				local col = toneColor(tone)
				local nOnline = 0
				for _, m in ipairs(s.members or {}) do
					if m.online then nOnline = nOnline + 1 end
				end
				local nTot = #(s.members or {})
				local sub = label .. " · " .. tostring(nOnline) .. "/" .. tostring(nTot) .. " en ligne"
				if s.callsign and s.callsign ~= "" then
					sub = s.callsign .. " · " .. sub
				end
				if s.note and s.note ~= "" then
					sub = sub .. " · " .. s.note
				end

				local row = LDNet.ListRow(page, s.name, sub, function()
					LD_Intranet.SquadCache.selectedId = s.id
					rebuild()
				end)
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, Pad("tight"))
				row:SetTall(S(LDNet.Space.listRow or 52))
				row._selected = selected

				-- Bande statut
				local oldPaint = row.Paint
				row.Paint = function(self, w, h)
					if oldPaint then oldPaint(self, w, h) end
					surface.SetDrawColor(col.r, col.g, col.b, 255)
					surface.DrawRect(0, S(8), S(3), h - S(16))
				end
			end
		end

		local sq = selectedSquad()
		if not sq then
			LDNet.Spacer(page, 8)
			return
		end

		-- Detail
		LDNet.Section(page, "DÉTAIL · " .. string.upper(sq.name or ""))
		local head = LDNet.Card(page)
		head:Dock(TOP)
		head:SetTall(S(canManage and 72 or 56))
		head:DockMargin(0, 0, 0, Pad("tight"))
		local stLabel, stTone = LD_Intranet.GetSquadStatusInfo(sq.status)
		local stCol = toneColor(stTone)
		head.PaintOver = function(_, w, h)
			surface.SetDrawColor(stCol.r, stCol.g, stCol.b, 255)
			surface.DrawRect(0, 0, S(4), h)
			draw.SimpleText(sq.name or "", "LDN.Subhead", S(16), S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local meta = stLabel
			if sq.callsign and sq.callsign ~= "" then
				meta = sq.callsign .. " · " .. meta
			end
			draw.SimpleText(
				LDNet.Truncate(meta, "LDN.Caption", w - S(120)),
				"LDN.Caption", S(16), S(36), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
			)
		end

		if canManage then
			local del = LDNet.Button(head, "Suppr.", "danger", function()
				LDNet.Confirm(confirmRoot, "Supprimer « " .. (sq.name or "") .. " » ?",
					"Les membres seront retirés de l'escouade.", function()
						sendSquad("delete", function()
							net.WriteUInt(sq.id, 16)
						end)
						LD_Intranet.SquadCache.selectedId = nil
						LDNet.Toast("Escouade supprimée", "ok")
					end)
			end)
			del:Dock(RIGHT)
			del:SetWide(S(88))
			del:DockMargin(0, S(16), S(12), S(16))
		end

		-- Statuts
		if canManage then
			LDNet.Section(page, "STATUT")
			local stRow = LDNet.Row(page, 40)
			local statuses = LD_Intranet.GetSquadStatuses()
			local gap = Pad("tight")
			stRow.PerformLayout = function(self, w)
				local n = math.max(#statuses, 1)
				local tw = math.floor((w - gap * (n - 1)) / n)
				for _, child in ipairs(self:GetChildren()) do
					child:SetWide(math.max(S(56), tw))
				end
			end
			for _, st in ipairs(statuses) do
				local active = sq.status == st.id
				local b = LDNet.Button(stRow, st.label or st.id, active and "primary" or "ghost", function()
					sendSquad("set_status", function()
						net.WriteUInt(sq.id, 16)
						net.WriteString(st.id)
					end)
					LDNet.Toast(st.label or st.id, "info")
				end)
				b:Dock(LEFT)
				b:DockMargin(0, 0, gap, 0)
			end
		end

		-- Mission / commentaire en cours
		LDNet.Section(page, "MISSION")
		if canManage then
			local noteSending = false
			local noteRow = LDNet.Row(page, 44)
			local noteIn = LDNet.Input(noteRow, "Commentaire mission (secteur, consigne…)")
			noteIn:Dock(FILL)
			noteIn:DockMargin(0, 0, Pad("tight"), 0)
			if sq.note and sq.note ~= "" then
				noteIn.Entry:SetText(sq.note)
			end
			local saveNote = LDNet.Button(noteRow, "Enregistrer", "primary", function(btn)
				if noteSending then return end
				local note = string.Trim(noteIn.Entry:GetText() or "")
				if #note > 200 then
					LDNet.Toast("Max 200 caractères", "err")
					return
				end
				noteSending = true
				if IsValid(btn) then btn:SetEnabled(false) end
				sendSquad("set_note", function()
					net.WriteUInt(sq.id, 16)
					net.WriteString(note)
				end)
				LDNet.Toast(note == "" and "Mission effacée" or "Mission enregistrée", "ok")
				timer.Simple(1.2, function()
					noteSending = false
				end)
			end)
			saveNote:Dock(RIGHT)
			saveNote:SetWide(S(120))
			local clearNote = LDNet.Button(page, "Effacer la mission", "ghost", function()
				if noteSending then return end
				LDNet.Confirm(confirmRoot, "Effacer la mission ?",
					"Le commentaire sera vidé pour cette escouade.", function()
						noteSending = true
						sendSquad("set_note", function()
							net.WriteUInt(sq.id, 16)
							net.WriteString("")
						end)
						LDNet.Toast("Mission effacée", "ok")
					end)
			end)
			clearNote:Dock(TOP)
			clearNote:DockMargin(0, 0, 0, Pad("tight"))
			clearNote:SetTall(S(36))
			clearNote:SetVisible(sq.note ~= nil and sq.note ~= "")
		else
			local mission = LDNet.Card(page)
			mission:Dock(TOP)
			mission:SetTall(S(64))
			mission:DockMargin(0, 0, 0, Pad("tight"))
			local noteTxt = (sq.note and sq.note ~= "") and sq.note or "Aucune mission renseignée."
			local noteCol = (sq.note and sq.note ~= "") and C.text or C.muted
			mission.PaintOver = function(_, w, h)
				draw.SimpleText("En cours", "LDN.CaptionB", S(16), S(12), stCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(
					LDNet.Truncate(noteTxt, "LDN.Body", w - S(32)),
					"LDN.Body", S(16), S(34), noteCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
				)
			end
		end

		-- Membres
		LDNet.Section(page, "EFFECTIF")
		local members = sq.members or {}
		if #members == 0 then
			local emptyM = LDNet.Card(page)
			emptyM:Dock(TOP)
			emptyM:SetTall(S(48))
			emptyM:DockMargin(0, 0, 0, Pad("tight"))
			emptyM.PaintOver = function(_, w, h)
				draw.SimpleText("Aucun agent assigné.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			for _, m in ipairs(members) do
				local roleTag = m.role == "leader" and "Chef" or "Agent"
				local onlineTag = m.online and "En ligne" or "Hors ligne"
				local card = LDNet.Card(page)
				card:Dock(TOP)
				card:SetTall(S(52))
				card:DockMargin(0, 0, 0, Pad("tight"))
				local oc = m.online and C.ok or C.dim
				card.PaintOver = function(_, w, h)
					surface.SetDrawColor(oc.r, oc.g, oc.b, 220)
					surface.DrawRect(0, 0, S(4), h)
					draw.SimpleText(m.name or "?", "LDN.Body", S(16), S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					draw.SimpleText(roleTag .. " · " .. onlineTag, "LDN.Caption", S(16), S(32), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				end

				if canManage then
					local acts = vgui.Create("DPanel", card)
					acts:Dock(RIGHT)
					acts:SetWide(S(m.role == "leader" and 100 or 168))
					acts:DockMargin(0, S(8), S(8), S(8))
					acts.Paint = function() end

					if m.role ~= "leader" then
						local lead = LDNet.Button(acts, "Chef", "ghost", function()
							sendSquad("set_leader", function()
								net.WriteUInt(sq.id, 16)
								net.WriteString(m.steamid or "")
							end)
							LDNet.Toast("Chef désigné", "ok")
						end)
						lead:Dock(LEFT)
						lead:SetWide(S(64))
						lead:DockMargin(0, 0, Pad("tight"), 0)
					end

					local rm = LDNet.Button(acts, "Retirer", "secondary", function()
						LDNet.Confirm(confirmRoot, "Retirer " .. (m.name or "") .. " ?",
							"L'agent quittera l'escouade " .. (sq.name or "") .. ".", function()
								sendSquad("unassign", function()
									net.WriteString(m.steamid or "")
								end)
								LDNet.Toast("Agent retiré", "ok")
							end)
					end)
					rm:Dock(RIGHT)
					rm:SetWide(S(88))
				end
			end
		end

		-- Affectation (pool en ligne hors escouade ou autre)
		if canManage then
			LDNet.Section(page, "AFFECTER")
			local available = {}
			for _, p in ipairs(cache.pool or {}) do
				if (tonumber(p.squadId) or 0) ~= sq.id then
					available[#available + 1] = p
				end
			end
			if #available == 0 then
				local none = LDNet.Card(page)
				none:Dock(TOP)
				none:SetTall(S(48))
				none.PaintOver = function(_, w, h)
					draw.SimpleText("Aucun agent Sécurité disponible.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			else
				for _, p in ipairs(available) do
					local elsewhere = (tonumber(p.squadId) or 0) > 0
					local sub = p.job or ""
					if elsewhere then sub = sub .. " · déjà assigné" end
					local row = LDNet.ListRow(page, p.name, sub, function()
						local msg = elsewhere
							and ("Déplacer " .. (p.name or "") .. " vers " .. (sq.name or "") .. " ?")
							or ("Affecter " .. (p.name or "") .. " à " .. (sq.name or "") .. " ?")
						LDNet.Confirm(confirmRoot, "Affectation", msg, function()
							sendSquad("assign", function()
								net.WriteUInt(sq.id, 16)
								net.WriteString(p.steamid or "")
								net.WriteBool(false)
							end)
							LDNet.Toast("Agent affecté", "ok")
						end)
					end)
					row:Dock(TOP)
					row:DockMargin(0, 0, 0, Pad("tight"))
					row:SetTall(S(LDNet.Space.listRow or 52))
				end
			end
		end

		LDNet.Spacer(page, 12)
	end

	host._rebuildSquads = rebuild
	rebuild()
	LD_Intranet.RequestSquads()
end

