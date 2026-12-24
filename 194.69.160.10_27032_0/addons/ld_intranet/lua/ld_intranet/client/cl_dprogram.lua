-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_dprogram.lua
-- LD Intranet · programme penitencier (client)
-- Boucle longue + blocs plafonnes + exceptions (UI LDNet)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.DProgramCache = LD_Intranet.DProgramCache or {
	cycle = {}, exceptions = {}, roster = {},
	canManage = false, canChore = false, day = "", nowMin = 0, periodMin = 120, blockMaxMin = 20,
}
local pendingHost
local sending = false
local selExcSid = ""
local selExcKind = "medical"

net.Receive(LD_Intranet.NET_DPROGRAM, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len) or {}
	LD_Intranet.DProgramCache = {
		cycle = tbl.cycle or {},
		exceptions = tbl.exceptions or {},
		roster = tbl.roster or {},
		canManage = tbl.canManage == true,
		canChore = tbl.canChore == true,
		day = tbl.day or "",
		periodMin = tonumber(tbl.periodMin) or 120,
		blockMaxMin = tonumber(tbl.blockMaxMin) or 20,
		nowMin = tonumber(tbl.nowMin) or 0,
		wallClock = tbl.wallClock or "",
		current = tbl.current,
		next = tbl.next,
	}
	sending = false
	if IsValid(pendingHost) and pendingHost._rebuildDProgram
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "dprogram") then
		pendingHost._rebuildDProgram()
	end
end)

function LD_Intranet.RequestDProgram()
	if not LD_Intranet.IsModuleEnabled("dprogram") then return end
	net.Start(LD_Intranet.NET_DPROGRAM)
	net.WriteString("get")
	net.SendToServer()
end

local function period()
	return tonumber((LD_Intranet.DProgramCache or {}).periodMin)
		or (LD_Intranet.DProgramCyclePeriod and LD_Intranet.DProgramCyclePeriod())
		or 120
end

local function blockMax()
	return tonumber((LD_Intranet.DProgramCache or {}).blockMaxMin)
		or (LD_Intranet.DProgramBlockMax and LD_Intranet.DProgramBlockMax())
		or 20
end

local function fmtMin(m)
	return LD_Intranet.DProgramFormatMin and LD_Intranet.DProgramFormatMin(m, period())
		or ("+" .. tostring(m) .. "m")
end

local function kindLabel(id, isExc)
	return LD_Intranet.GetDProgramKindLabel and LD_Intranet.GetDProgramKindLabel(id, isExc) or tostring(id or "—")
end

local function kindColor(id, isExc)
	return LD_Intranet.GetDProgramKindColor and LD_Intranet.GetDProgramKindColor(id, isExc)
		or Color(140, 148, 160)
end

--[[
Rangee de chips LDNet (selection exclusive).
@param parent Panel
@param opts table { {id, label}, ... }
@param selectedId string
@param onPick function(id)
@return Panel
]]
local function chipRow(parent, opts, selectedId, onPick)
	local row = LDNet.Row(parent, 32)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, Pad("tight"))
	for _, o in ipairs(opts or {}) do
		local active = tostring(o.id) == tostring(selectedId)
		local b = LDNet.Button(row, o.label or o.id, active and "primary" or "ghost", function()
			if onPick then onPick(o.id) end
		end)
		b:Dock(LEFT)
		b:SetWide(S(math.max(72, #(o.label or o.id) * 8 + 24)))
		b:DockMargin(0, 0, Pad("tight"), 0)
		if o.color and not active then
			local col = o.color
			b.PaintOver = function(_, w, h)
				surface.SetDrawColor(col.r, col.g, col.b, 180)
				surface.DrawRect(S(4), h - S(3), w - S(8), S(2))
			end
		end
	end
	return row
end

--[[
Dialogue ajout / edition bloc cycle (overlay LDNet, pas Frame/Entry).
@param host Panel
@param existing table|nil
@param choreOnly boolean
]]
local function openCycleEditor(host, existing, choreOnly)
	local per = period()
	local bMax = blockMax()
	local root = (IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot) or host
	if not IsValid(root) then return end

	local scrim = vgui.Create("DPanel", root)
	scrim:Dock(FILL)
	scrim:SetZPos(200)
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(C.scrim or Color(6, 7, 9, 170))
		surface.DrawRect(0, 0, w, h)
	end
	if LDNet.PlaySfx then LDNet.PlaySfx("appear", 0.32) end

	local box = vgui.Create("DPanel", scrim)
	box:SetSize(S(440), S(420))
	box.PerformLayout = function(self)
		local pw, ph = scrim:GetSize()
		self:SetPos((pw - self:GetWide()) * 0.5, (ph - self:GetTall()) * 0.5)
	end
	box.Paint = function(_, w, h)
		LDNet.PaintCard(0, 0, w, h, S(16))
		surface.SetDrawColor(C.teal)
		surface.DrawRect(S(16), S(14), S(28), S(3))
		draw.SimpleText(
			existing and "Modifier bloc" or "Nouveau bloc",
			"LDN.Headline", S(20), S(28), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)
	end

	local body = vgui.Create("DScrollPanel", box)
	body:Dock(FILL)
	body:DockMargin(S(16), S(56), S(16), S(8))
	if LDNet.StyleScroll then LDNet.StyleScroll(body) end

	local kinds = {}
	for _, k in ipairs(LD_Intranet.DProgramCycleKinds or {}) do
		if not choreOnly or k.id == "chore" then
			kinds[#kinds + 1] = {
				id = k.id,
				label = k.label,
				color = kindColor(k.id, false),
			}
		end
	end
	local selKind = existing and existing.kind or (kinds[1] and kinds[1].id) or "free"
	local kindHost = vgui.Create("DPanel", body)
	kindHost:Dock(TOP)
	kindHost:SetTall(S(40))
	kindHost:DockMargin(0, 0, 0, Pad("tight"))
	kindHost.Paint = function() end
	local function rebuildKinds()
		kindHost:Clear()
		chipRow(kindHost, kinds, selKind, function(id)
			selKind = id
			rebuildKinds()
		end)
	end
	rebuildKinds()

	local labelIn = LDNet.Input(body, "Libelle (optionnel)")
	labelIn:Dock(TOP)
	labelIn:SetTall(S(36))
	labelIn:DockMargin(0, 0, 0, Pad("tight"))
	if existing and existing.label then
		labelIn.Entry:SetText(tostring(existing.label))
	end

	local hint = vgui.Create("DLabel", body)
	hint:Dock(TOP)
	hint:SetTall(S(36))
	hint:SetText("Offsets 0-" .. tostring(per) .. " min (boucle). Chaque action <= " .. tostring(bMax) .. " min.")
	hint:SetFont("LDN.Small")
	hint:SetTextColor(C.muted)
	hint:SetWrap(true)
	hint:DockMargin(0, 0, 0, Pad("tight"))

	local startIn = LDNet.Input(body, "Début (min cycle)")
	startIn:Dock(TOP)
	startIn:SetTall(S(36))
	startIn:DockMargin(0, 0, 0, Pad("tight"))
	startIn.Entry:SetText(tostring(existing and existing.startMin or 0))

	local endIn = LDNet.Input(body, "Fin (min cycle, max +" .. tostring(bMax) .. ")")
	endIn:Dock(TOP)
	endIn:SetTall(S(36))
	endIn:DockMargin(0, 0, 0, Pad("tight"))
	endIn.Entry:SetText(tostring(existing and existing.endMin or math.min(bMax, per)))

	local actions = vgui.Create("DPanel", box)
	actions:Dock(BOTTOM)
	actions:SetTall(S(48))
	actions:DockMargin(S(16), 0, S(16), S(12))
	actions.Paint = function() end

	local cancel = LDNet.Button(actions, "Annuler", "secondary", function()
		if IsValid(scrim) then scrim:Remove() end
	end)
	cancel:Dock(RIGHT)
	cancel:SetWide(S(110))

	local save = LDNet.Button(actions, existing and "Enregistrer" or "Ajouter", "primary", function()
		if sending then return end
		local sm = math.Clamp(math.floor(tonumber(startIn.Entry:GetText()) or 0), 0, per - 1)
		local em = math.Clamp(math.floor(tonumber(endIn.Entry:GetText()) or 0), 0, per)
		if em == 0 then em = per end
		local dur = em > sm and (em - sm) or (per - sm + em)
		if dur > bMax then
			em = math.min(sm + bMax, per)
			LDNet.Toast("Duree plafonnee a " .. tostring(bMax) .. " min", "warn")
		end
		sending = true
		net.Start(LD_Intranet.NET_DPROGRAM)
		net.WriteString("cycle_upsert")
		net.WriteUInt(existing and existing.id or 0, 16)
		net.WriteString(selKind)
		net.WriteString(string.Trim(labelIn.Entry:GetText() or ""))
		net.WriteUInt(sm, 11)
		net.WriteUInt(em, 11)
		net.WriteUInt(sm, 11)
		net.SendToServer()
		timer.Simple(1.5, function() sending = false end)
		LDNet.Toast("Bloc enregistre", "ok")
		if IsValid(scrim) then scrim:Remove() end
	end)
	save:Dock(RIGHT)
	save:SetWide(S(130))
	save:DockMargin(0, 0, S(8), 0)
end

--[[
@param host Panel
@param mode string "manage"|"chore"
]]
function LD_Intranet.BuildDProgramTab(host, mode)
	if not LD_Intranet.IsModuleEnabled("dprogram") then return end
	mode = mode or "manage"
	pendingHost = host
	LD_Intranet.RequestDProgram()

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local cache = LD_Intranet.DProgramCache or {}
		local canManage = cache.canManage == true
		local canChore = cache.canChore == true
		local canEditCycle = (mode == "manage" and canManage) or (mode == "chore" and (canManage or canChore))
		local choreOnly = mode == "chore" and not canManage
		local per = tonumber(cache.periodMin) or period()

		local bMax = tonumber(cache.blockMaxMin) or blockMax()
		local page = LDNet.Page(host, {
			title = "Programme pénitencier",
			subtitle = string.format(
				"Actions ≤ %d min · boucle %d min · %s · jour %s",
				bMax,
				per,
				tostring(cache.wallClock ~= "" and cache.wallClock or os.date("%H:%M")),
				tostring(cache.day or "")
			),
		})

		local cur = cache.current
		local nxt = cache.next
		local head = LDNet.Card(page)
		head:Dock(TOP)
		head:SetTall(S(72))
		head:DockMargin(0, 0, 0, Pad("tight"))
		local curCol = cur and kindColor(cur.kind, false) or C.muted
		head.PaintOver = function(_, w, h)
			surface.SetDrawColor(curCol.r, curCol.g, curCol.b, 220)
			surface.DrawRect(0, 0, S(3), h)
			local nowStr = string.format("%d / %d min", tonumber(cache.nowMin) or 0, per)
			draw.SimpleText("EN COURS · " .. nowStr, "LDN.Caption", S(14), S(10), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			if cur then
				draw.SimpleText(tostring(cur.label ~= "" and cur.label or kindLabel(cur.kind)), "LDN.Body", S(14), S(28), curCol)
				draw.SimpleText(fmtMin(cur.startMin) .. " → " .. fmtMin(cur.endMin), "LDN.Small", S(14), S(48), C.muted)
			else
				draw.SimpleText("Aucun bloc (trou dans le cycle)", "LDN.Body", S(14), S(28), C.muted)
			end
			if nxt then
				draw.SimpleText("Ensuite: " .. tostring(nxt.label ~= "" and nxt.label or kindLabel(nxt.kind)),
					"LDN.Small", w - S(14), S(28), C.dim, TEXT_ALIGN_RIGHT)
			end
		end

		LDNet.Section(page, "CYCLE (boucle " .. tostring(per) .. " min)")
		if canEditCycle then
			local addRow = LDNet.Row(page, 36)
			addRow:Dock(TOP)
			addRow:DockMargin(0, 0, 0, Pad("tight"))
			local add = LDNet.Button(addRow, "+ Bloc", "primary", function()
				openCycleEditor(host, nil, choreOnly)
			end)
			add:Dock(LEFT)
			add:SetWide(S(100))
		end

		local cycle = cache.cycle or {}
		if #cycle == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(48))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucun bloc configure.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			local curId = cur and cur.id or 0
			for _, b in ipairs(cycle) do
				local col = kindColor(b.kind, false)
				local active = b.id == curId
				local card = LDNet.Card(page)
				card:Dock(TOP)
				card:SetTall(S(active and 64 or 52))
				card:DockMargin(0, 0, 0, Pad("tight"))
				local title = tostring(b.label ~= "" and b.label or kindLabel(b.kind))
				local sub = fmtMin(b.startMin) .. " → " .. fmtMin(b.endMin) .. " · " .. kindLabel(b.kind)
				card.PaintOver = function(_, w, h)
					surface.SetDrawColor(col.r, col.g, col.b, active and 255 or 180)
					surface.DrawRect(0, 0, S(3), h)
					if active then
						surface.SetDrawColor(col.r, col.g, col.b, 28)
						surface.DrawRect(0, 0, w, h)
					end
					draw.SimpleText(title, "LDN.Body", S(14), S(10), C.text)
					draw.SimpleText(sub, "LDN.Small", S(14), S(30), col)
					if active then
						draw.SimpleText("● EN COURS", "LDN.Caption", w - S(14), S(12), col, TEXT_ALIGN_RIGHT)
					end
				end
				if canEditCycle and (not choreOnly or b.kind == "chore") then
					local edit = LDNet.Button(card, "Edit", "ghost", function()
						openCycleEditor(host, b, choreOnly)
					end)
					edit:Dock(RIGHT)
					edit:DockMargin(0, S(10), S(8), S(10))
					edit:SetWide(S(52))
					if canManage then
						local del = LDNet.Button(card, "X", "secondary", function()
							if sending then return end
							sending = true
							net.Start(LD_Intranet.NET_DPROGRAM)
							net.WriteString("cycle_delete")
							net.WriteUInt(b.id or 0, 16)
							net.SendToServer()
							timer.Simple(1.5, function() sending = false end)
						end)
						del:Dock(RIGHT)
						del:DockMargin(0, S(10), S(4), S(10))
						del:SetWide(S(36))
					end
				end
			end
		end

		if mode == "manage" then
			LDNet.Section(page, "EXCEPTIONS DU JOUR")
			if canManage then
				local roster = cache.roster or {}
				if selExcSid == "" and roster[1] then
					selExcSid = roster[1].steamid or ""
				end
				if #roster == 0 then
					local emptyR = LDNet.Card(page)
					emptyR:Dock(TOP)
					emptyR:SetTall(S(40))
					emptyR:DockMargin(0, 0, 0, Pad("tight"))
					emptyR.PaintOver = function(_, w, h)
						draw.SimpleText("Aucun Classe-D en ligne pour une exception.", "LDN.Small", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
				else
					local dOpts = {}
					for _, d in ipairs(roster) do
						dOpts[#dOpts + 1] = {
							id = d.steamid,
							label = (d.matricule ~= "" and d.matricule or d.rpname) or "D",
						}
					end
					chipRow(page, dOpts, selExcSid, function(id)
						selExcSid = id
						rebuild()
					end)

					local kOpts = {}
					for _, k in ipairs(LD_Intranet.DProgramExceptionKinds or {}) do
						if not k.auto then
							kOpts[#kOpts + 1] = {
								id = k.id,
								label = k.label,
								color = kindColor(k.id, true),
							}
						end
					end
					if selExcKind == "experience" then selExcKind = "medical" end
					chipRow(page, kOpts, selExcKind, function(id)
						selExcKind = id
						rebuild()
					end)

					local addRow = LDNet.Row(page, 36)
					addRow:Dock(TOP)
					addRow:DockMargin(0, 0, 0, Pad("gap"))
					local addExc = LDNet.Button(addRow, "Ajouter exception", "primary", function()
						if sending then return end
						if selExcSid == "" then
							LDNet.Toast("Choisis un Classe-D", "warn")
							return
						end
						if selExcKind == "experience" then
							LDNet.Toast("Experience = auto (module XP)", "warn")
							return
						end
						sending = true
						if IsValid(addExc) then addExc:SetEnabled(false) end
						net.Start(LD_Intranet.NET_DPROGRAM)
						net.WriteString("exc_add")
						net.WriteString(selExcSid)
						net.WriteString(selExcKind or "medical")
						net.WriteString("")
						net.SendToServer()
						timer.Simple(1.5, function() sending = false end)
						LDNet.Toast("Exception ajoutee", "ok")
					end)
					addExc:Dock(LEFT)
					addExc:SetWide(S(160))
				end
			end

			local excs = cache.exceptions or {}
			local shown = {}
			local list = {}
			for _, e in ipairs(excs) do
				local key = tostring(e.steamid or "") .. "|" .. tostring(e.kind or "")
				if not shown[key] then
					shown[key] = true
					list[#list + 1] = e
				end
			end
			if #list == 0 then
				local empty = LDNet.Card(page)
				empty:Dock(TOP)
				empty:SetTall(S(44))
				empty.PaintOver = function(_, w, h)
					draw.SimpleText("Aucune exception (medical, isolement…).", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			else
				for _, e in ipairs(list) do
					local col = kindColor(e.kind, true)
					local card = LDNet.Card(page)
					card:Dock(TOP)
					card:SetTall(S(52))
					card:DockMargin(0, 0, 0, Pad("tight"))
					card.PaintOver = function(_, w, h)
						surface.SetDrawColor(col.r, col.g, col.b, 220)
						surface.DrawRect(0, 0, S(3), h)
						draw.SimpleText(tostring(e.name or "?"), "LDN.Body", S(14), S(8), C.text)
						draw.SimpleText(kindLabel(e.kind, true) .. (e.note ~= "" and (" — " .. e.note) or ""),
							"LDN.Small", S(14), S(28), col)
					end
					if canManage and e.kind ~= "experience" then
						local rel = LDNet.Button(card, "Lever", "secondary", function()
							if sending then return end
							sending = true
							net.Start(LD_Intranet.NET_DPROGRAM)
							net.WriteString("exc_release")
							net.WriteUInt(e.id or 0, 16)
							net.SendToServer()
							timer.Simple(1.5, function() sending = false end)
						end)
						rel:Dock(RIGHT)
						rel:DockMargin(0, S(10), S(12), S(10))
						rel:SetWide(S(72))
					end
				end
			end
		end
	end

	host._rebuildDProgram = rebuild
	rebuild()
end

