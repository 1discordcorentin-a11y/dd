-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_detention.lua
-- LD Intranet · casiers / isolement (client)
-- Qui occupe quelle cellule. Pas le recrutement XP (onglet separe).
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.DetentionCache = LD_Intranet.DetentionCache or {
	cells = {}, roster = {}, canManage = false,
}
local pendingHost
local selSid = ""
local selCell = 0
local sending = false

net.Receive(LD_Intranet.NET_DETENTION, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len) or {}
	LD_Intranet.DetentionCache = {
		cells = tbl.cells or {},
		roster = tbl.roster or {},
		canManage = tbl.canManage == true,
	}
	sending = false
	if IsValid(pendingHost) and pendingHost._rebuildDetention
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "detention") then
		pendingHost._rebuildDetention()
	end
end)

function LD_Intranet.RequestDetention()
	if not LD_Intranet.IsModuleEnabled("detention") then return end
	net.Start(LD_Intranet.NET_DETENTION)
	net.WriteString("get")
	net.SendToServer()
end

--[[
Tableau d'occupation des cellules (isolement IC).
@param host Panel
]]
function LD_Intranet.BuildDetentionTab(host)
	if not LD_Intranet.IsModuleEnabled("detention") then return end
	pendingHost = host
	LD_Intranet.RequestDetention()

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Casiers",
			subtitle = "Qui est en cellule / isolement — occupation du site",
		})
		local cache = LD_Intranet.DetentionCache or {}
		local canManage = cache.canManage == true
		local cells = cache.cells or {}
		local roster = cache.roster or {}

		-- Occupancy summary
		local occupied, capacity = 0, 0
		for _, c in ipairs(cells) do
			capacity = capacity + (tonumber(c.capacity) or 1)
			occupied = occupied + #(c.occupants or {})
		end
		local head = LDNet.Card(page)
		head:Dock(TOP)
		head:SetTall(S(56))
		head:DockMargin(0, 0, 0, Pad("gap"))
		head.PaintOver = function(_, w, h)
			draw.SimpleText("OCCUPATION", "LDN.Caption", S(14), S(10), C.dim)
			draw.SimpleText(
				string.format("%d / %d places · %d cellule(s)", occupied, capacity, #cells),
				"LDN.Body", S(14), S(28), C.text
			)
		end

		if canManage then
			LDNet.Section(page, "PLACER EN CELLULE")
			if #roster == 0 then
				local emptyR = LDNet.Card(page)
				emptyR:Dock(TOP)
				emptyR:SetTall(S(40))
				emptyR:DockMargin(0, 0, 0, Pad("tight"))
				emptyR.PaintOver = function(_, w, h)
					draw.SimpleText("Aucun Classe-D en ligne (ou deja place).", "LDN.Small", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			else
				if selSid == "" and roster[1] then selSid = roster[1].steamid or "" end
				local dOpts = {}
				for _, d in ipairs(roster) do
					dOpts[#dOpts + 1] = {
						id = d.steamid,
						label = (d.matricule ~= "" and d.matricule or d.name) or "D",
					}
				end
				local dRow = LDNet.Row(page, 32)
				dRow:Dock(TOP)
				dRow:DockMargin(0, 0, 0, Pad("tight"))
				for _, o in ipairs(dOpts) do
					local active = tostring(o.id) == tostring(selSid)
					local b = LDNet.Button(dRow, o.label, active and "primary" or "ghost", function()
						selSid = o.id
						rebuild()
					end)
					b:Dock(LEFT)
					b:SetWide(S(math.max(72, #o.label * 8 + 24)))
					b:DockMargin(0, 0, Pad("tight"), 0)
				end

				local freeCells = {}
				for _, c in ipairs(cells) do
					local n = #(c.occupants or {})
					local cap = tonumber(c.capacity) or 1
					if n < cap then
						freeCells[#freeCells + 1] = c
					end
				end
				if selCell == 0 and freeCells[1] then selCell = freeCells[1].id or 0 end
				local cRow = LDNet.Row(page, 32)
				cRow:Dock(TOP)
				cRow:DockMargin(0, 0, 0, Pad("tight"))
				for _, c in ipairs(freeCells) do
					local active = tonumber(c.id) == tonumber(selCell)
					local label = tostring(c.label or "?")
					local b = LDNet.Button(cRow, label, active and "primary" or "ghost", function()
						selCell = c.id
						rebuild()
					end)
					b:Dock(LEFT)
					b:SetWide(S(math.max(64, #label * 8 + 24)))
					b:DockMargin(0, 0, Pad("tight"), 0)
				end

				local reasonIn = LDNet.Input(page, "Motif IC (isolement, attente XP, sanction…)")
				reasonIn:Dock(TOP)
				reasonIn:SetTall(S(36))
				reasonIn:DockMargin(0, 0, 0, Pad("tight"))

				local place = LDNet.Button(page, "Placer", "primary", function(btn)
					if sending then return end
					if selSid == "" or (tonumber(selCell) or 0) <= 0 then
						LDNet.Toast("Choisis un Classe-D et une cellule", "warn")
						return
					end
					sending = true
					if IsValid(btn) then btn:SetEnabled(false) end
					net.Start(LD_Intranet.NET_DETENTION)
					net.WriteString("checkin")
					net.WriteUInt(tonumber(selCell) or 0, 16)
					net.WriteString(selSid)
					net.WriteString(string.Trim(reasonIn.Entry:GetText() or ""))
					net.SendToServer()
					timer.Simple(1.5, function() sending = false end)
					LDNet.Toast("Place en cellule", "ok")
				end)
				place:Dock(TOP)
				place:SetTall(S(36))
				place:DockMargin(0, 0, 0, Pad("gap"))
				if #freeCells == 0 then
					place:SetEnabled(false)
				end
			end
		end

		LDNet.Section(page, "CELLULES")
		if #cells == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(48))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucune cellule configuree.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return
		end

		for _, c in ipairs(cells) do
			local occ = c.occupants or {}
			local cap = tonumber(c.capacity) or 1
			local full = #occ >= cap
			local card = LDNet.Card(page)
			card:Dock(TOP)
			card:SetTall(S(52 + math.max(#occ, 1) * 26 + (canManage and #occ > 0 and 36 or 0)))
			card:DockMargin(0, 0, 0, Pad("tight"))
			card.PaintOver = function(_, w, h)
				local col = full and (C.warn or Color(212, 160, 23)) or (C.ok or Color(63, 158, 110))
				if #occ == 0 then col = C.muted end
				surface.SetDrawColor(col.r, col.g, col.b, 220)
				surface.DrawRect(0, 0, S(3), h)
				draw.SimpleText(tostring(c.label or "?"), "LDN.CaptionB", S(14), S(8), C.text)
				draw.SimpleText(
					string.format("%s · %d/%d", tostring(c.wing or ""), #occ, cap),
					"LDN.Caption", S(14), S(28), C.muted
				)
				local y = S(50)
				if #occ == 0 then
					draw.SimpleText("Libre", "LDN.Small", S(14), y, C.dim)
				else
					for _, o in ipairs(occ) do
						local name = (o.matricule ~= "" and o.matricule or o.steamid) or "?"
						local line = name .. (o.reason ~= "" and (" — " .. o.reason) or "")
						draw.SimpleText(LDNet.Truncate(line, "LDN.Small", w - S(28)), "LDN.Small", S(14), y, C.text)
						y = y + S(22)
					end
				end
			end
			if canManage and #occ > 0 then
				local actions = LDNet.Row(card, 32)
				actions:Dock(BOTTOM)
				actions:DockMargin(S(10), 0, S(10), S(8))
				for _, o in ipairs(occ) do
					local label = "Liberer " .. ((o.matricule ~= "" and o.matricule) or "D")
					local b = LDNet.Button(actions, label, "secondary", function()
						if sending then return end
						sending = true
						net.Start(LD_Intranet.NET_DETENTION)
						net.WriteString("release")
						net.WriteUInt(o.id or 0, 16)
						net.SendToServer()
						timer.Simple(1.5, function() sending = false end)
					end)
					b:Dock(LEFT)
					b:SetWide(S(math.max(100, #label * 7 + 24)))
					b:DockMargin(0, 0, Pad("tight"), 0)
				end
			end
		end
	end

	host._rebuildDetention = rebuild
	rebuild()
end

