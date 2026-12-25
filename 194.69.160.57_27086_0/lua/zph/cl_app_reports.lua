-- oink.industries
-- lua source: lua/zph/cl_app_reports.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local ST_NAME = { [0] = "New", [1] = "In Progress", [2] = "Closed" }
local ST_COL = { [0] = C.orange, [1] = C.accent2, [2] = C.green }

local function TargetsText(t)
	local n = {}
	for _, x in ipairs(t) do n[#n + 1] = x.name end
	return table.concat(n, ", ")
end

local function ReportCard(list, r, staff, filter, rootW)
	local lines = UI.Wrap(r.body, "ZPH.sm", rootW - S(28) - S(28))
	local tl = UI.Wrap("Target(s): " .. TargetsText(r.targets), "ZPH.sm", rootW - S(28) - S(28))
	local h = S(76) + (#lines + #tl) * S(18) + (staff and S(44) or S(26))
	local card = UI.Card(list, h)
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(8))
	card.Paint = function(s, w, hh)
		draw.RoundedBox(S(18), 0, 0, w, hh, C.card)
		draw.SimpleText("#" .. r.id .. " · " .. r.reason, "ZPH.mdb", S(14), S(12), C.text)
		draw.SimpleText(ST_NAME[r.status], "ZPH.xs", w - S(14), S(14), ST_COL[r.status], TEXT_ALIGN_RIGHT)
		local y = S(38)
		for _, ln in ipairs(tl) do draw.SimpleText(ln, "ZPH.sm", S(14), y, C.accent2) y = y + S(18) end
		for _, ln in ipairs(lines) do draw.SimpleText(ln, "ZPH.sm", S(14), y, C.text) y = y + S(18) end
		local meta = os.date("%d.%m %H:%M", r.time)
		if staff then meta = meta .. " · by " .. r.author end
		if r.takenBy ~= "" then meta = meta .. " · handled by " .. r.takenBy end
		draw.SimpleText(UI.Trunc(meta, "ZPH.xs", w - S(28)), "ZPH.xs", S(14), y + S(4), C.sub)
	end
	if staff and r.status < 2 then
		local take = UI.Button(card, "Take", function() ZPH.Send("report_take", { id = r.id, filter = filter }) end, C.accent, "ZPH.sm")
		take.PerformLayout = function(s) s:SetSize(S(100), S(30)) s:SetPos(S(14), card:GetTall() - S(40)) end
		local close = UI.Button(card, "Close", function() ZPH.Send("report_close", { id = r.id, filter = filter }) end, C.green, "ZPH.sm")
		close.PerformLayout = function(s) s:SetSize(S(100), S(30)) s:SetPos(S(122), card:GetTall() - S(40)) end
	end
end

ZPH.RegisterApp("reports", {
	name = "Reports", icon = "flag", asset = "zph/apps/ios_notes.png", c1 = Color(255, 205, 70), c2 = Color(220, 140, 20),
	badge = function()
		local d = ZPH.Data.reports_all
		local n = 0
		if d and ZPH.Level(LocalPlayer()) > 0 then
			for _, r in ipairs(d.list) do
				if r.status == 0 then n = n + 1 end
			end
		end
		return n
	end,
	build = function(root)
		root.Tab = 1
		root.Filter = 0
		UI.Header(root, "Reports", ZPH.Home)

		local staff = ZPH.Level(LocalPlayer()) > 0
		local tabs = staff and { "New", "Mine", "All Reports" } or { "New", "Mine" }
		local seg = UI.Segment(root, tabs, 1, function(i)
			root.Tab = i
			root:Rebuild()
		end)
		seg:Dock(TOP)
		seg:SetTall(S(36))
		seg:DockMargin(S(16), 0, S(16), S(10))

		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		function root:Rebuild()
			body:Clear()
			if self.Tab == 1 then self:BuildNew()
			elseif self.Tab == 2 then self:BuildMine()
			else self:BuildAll() end
		end

		function root:BuildNew()
			local pad = S(16)
			local pl = UI.PlayerList(body, true, true)
			pl:Dock(TOP)
			pl:SetTall(S(230))
			pl:DockMargin(pad, 0, pad, S(8))

			local ridx = 1
			local cyc = UI.Cycle(body, ZPH.Cfg.ReportReasons, 1, function(i) ridx = i end)
			cyc:Dock(TOP)
			cyc:SetTall(S(40))
			cyc:DockMargin(pad, 0, pad, S(8))

			local txt = UI.Entry(body, "Describe what happened…")
			txt:SetMultiline(true)
			txt:Dock(TOP)
			txt:SetTall(S(96))
			txt:DockMargin(pad, 0, pad, S(8))

			local info = vgui.Create("DPanel", body)
			info:Dock(TOP)
			info:SetTall(S(20))
			info:DockMargin(pad, 0, pad, 0)
			info.Paint = function(s, w, h)
				local n = table.Count(pl:GetSelected())
				draw.SimpleText("Selected players: " .. n .. " / " .. ZPH.Cfg.ReportMaxTargets, "ZPH.xs", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			local send = UI.Button(body, "Submit Report", function()
				local t = {}
				for sid in pairs(pl:GetSelected()) do t[#t + 1] = sid end
				ZPH.Send("report_send", { targets = t, reason = ZPH.Cfg.ReportReasons[ridx], body = txt:GetText() })
				txt:SetText("")
				pl.Sel = {}
				pl:Fill()
			end, C.red)
			send:Dock(BOTTOM)
			send:SetTall(S(46))
			send:DockMargin(pad, S(6), pad, S(6))
		end

		function root:BuildMine()
			local list = UI.Scroll(body)
			list:Dock(FILL)
			list:DockMargin(S(14), 0, S(14), S(4))
			local d = ZPH.Data.reports_mine
			if not d or #d.list == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(120))
				e.Paint = function(s, w, h) draw.SimpleText("You have not submitted any reports yet", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
				return
			end
			for _, r in ipairs(d.list) do ReportCard(list, r, false, -1, root:GetWide()) end
		end

		function root:BuildAll()
			local f = UI.Segment(body, { "New", "In Progress", "Closed", "All" }, self.Filter == -1 and 4 or (self.Filter + 1), function(i)
				self.Filter = (i == 4) and -1 or (i - 1)
				ZPH.Send("reports_all", { status = self.Filter })
			end)
			f:Dock(TOP)
			f:SetTall(S(32))
			f:DockMargin(S(16), 0, S(16), S(8))
			local list = UI.Scroll(body)
			list:Dock(FILL)
			list:DockMargin(S(14), 0, S(14), S(4))
			local d = ZPH.Data.reports_all
			if not d or #d.list == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(120))
				e:SetTall(S(260))
				e.Paint = function(s, w, h) UI.DrawEmpty(w, h, "flag", "No Reports", "Nothing here yet.", C.red) end
				return
			end
			for _, r in ipairs(d.list) do ReportCard(list, r, true, self.Filter, root:GetWide()) end
		end

		function root:OnData(action)
			if action == "reports_mine" and self.Tab == 2 then
				self:Rebuild()
			elseif action == "reports_all" and self.Tab == 3 then
				self:Rebuild()
			elseif action == "refresh" and self.Tab == 3 then
				ZPH.Send("reports_all", { status = self.Filter })
			end
		end

		ZPH.Send("reports_mine")
		if staff then ZPH.Send("reports_all", { status = 0 }) end
		root:Rebuild()
	end,
})

