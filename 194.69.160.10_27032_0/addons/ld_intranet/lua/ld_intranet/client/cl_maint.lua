-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_maint.lua
-- LD Intranet · tickets maintenance (client)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.MaintCache = LD_Intranet.MaintCache or { tickets = {}, canCreate = false, canAssign = false }
local pendingHost
local sending = false

net.Receive(LD_Intranet.NET_MAINT, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len)
	LD_Intranet.MaintCache = {
		tickets = tbl.tickets or {},
		canCreate = tbl.canCreate == true,
		canAssign = tbl.canAssign == true,
	}
	sending = false
	timer.Remove("LD_Intranet.MaintCreateUnlock")
	if IsValid(pendingHost) and pendingHost._rebuildMaint
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "maint") then
		pendingHost._rebuildMaint()
	end
end)

function LD_Intranet.RequestMaint()
	if not LD_Intranet.IsModuleEnabled("maint") then return end
	net.Start(LD_Intranet.NET_MAINT)
	net.WriteString("get")
	net.SendToServer()
end

function LD_Intranet.BuildMaintTab(host)
	if not LD_Intranet.IsModuleEnabled("maint") then return end
	pendingHost = host
	LD_Intranet.RequestMaint()

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Maintenance",
			subtitle = "Tickets techniques et interventions",
		})
		local cache = LD_Intranet.MaintCache or {}

		if cache.canCreate then
			LDNet.Section(page, "NOUVEAU TICKET")
			local createRow = LDNet.Row(page, 44)
			local titleIn = LDNet.Input(createRow, "Titre")
			titleIn:Dock(FILL)
			titleIn:DockMargin(0, 0, Pad("tight"), 0)
			local zoneIn = LDNet.Input(createRow, "Zone")
			zoneIn:Dock(RIGHT)
			zoneIn:SetWide(S(120))
			zoneIn:DockMargin(0, 0, Pad("tight"), 0)
			local addBtn = LDNet.Button(createRow, "Creer", "primary", function(btn)
				if sending then return end
				local title = string.Trim(titleIn.Entry:GetText() or "")
				if title == "" then
					LDNet.Toast("Titre requis", "err")
					return
				end
				sending = true
				if IsValid(btn) then btn:SetEnabled(false) end
				net.Start(LD_Intranet.NET_MAINT)
				net.WriteString("create")
				net.WriteString(title)
				net.WriteString(string.Trim(zoneIn.Entry:GetText() or ""))
				net.WriteUInt(2, 3)
				net.SendToServer()
				titleIn.Entry:SetText("")
				zoneIn.Entry:SetText("")
				LDNet.Toast("Ticket créé", "ok")
				timer.Create("LD_Intranet.MaintCreateUnlock", 1.5, 1, function()
					sending = false
				end)
			end)
			addBtn:Dock(RIGHT)
			addBtn:SetWide(S(96))
			if sending then addBtn:SetEnabled(false) end
		end

		LDNet.Section(page, "TICKETS")
		local tickets = cache.tickets or {}
		if #tickets == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(56))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucun ticket.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			for _, t in ipairs(tickets) do
				local stLabel = select(1, LD_Intranet.GetMaintStatusInfo(t.status))
				local sub = stLabel
				if t.zone and t.zone ~= "" then sub = sub .. " · " .. t.zone end
				if t.assigneeName and t.assigneeName ~= "" then sub = sub .. " · " .. t.assigneeName end
				local row = LDNet.ListRow(page, t.title or "?", sub, function() end)
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, Pad("tight"))
				row:SetTall(S(52))
				if cache.canAssign and (t.status == "open" or t.status == "assigned") then
					local actions = LDNet.Row(page, 32)
					actions:Dock(TOP)
					actions:DockMargin(0, 0, 0, Pad("tight"))
					if t.status == "open" then
						local a = LDNet.Button(actions, "M'assigner", "secondary", function()
							net.Start(LD_Intranet.NET_MAINT)
							net.WriteString("assign")
							net.WriteUInt(t.id or 0, 16)
							net.WriteString("")
							net.WriteString("")
							net.SendToServer()
						end)
						a:Dock(LEFT)
						a:SetWide(S(110))
					end
					local d = LDNet.Button(actions, "Terminer", "primary", function()
						net.Start(LD_Intranet.NET_MAINT)
						net.WriteString("set_status")
						net.WriteUInt(t.id or 0, 16)
						net.WriteString("done")
						net.SendToServer()
					end)
					d:Dock(LEFT)
					d:SetWide(S(100))
					d:DockMargin(Pad("tight"), 0, 0, 0)
				end
			end
		end
	end

	host._rebuildMaint = rebuild
	rebuild()
end

