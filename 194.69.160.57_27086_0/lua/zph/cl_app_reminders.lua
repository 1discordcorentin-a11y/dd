-- oink.industries
-- lua source: lua/zph/cl_app_reminders.lua
-- Нагадування iPhone: розумні списки, власні списки, кружок-галочка, час. Лежать на ПК гравця.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local Store = ZPH.Store

local COLORS = { Color(0, 122, 255), Color(255, 59, 48), Color(255, 149, 0), Color(52, 199, 89), Color(175, 82, 222), Color(255, 45, 85) }

local function Data()
	if not ZPH.RemindersData then
		ZPH.RemindersData = Store.Load("reminders", nil) or { lists = { { id = 1, name = "Reminders", color = 1 } }, items = {} }
	end
	return ZPH.RemindersData
end

local function Save() Store.Save("reminders", Data()) end

local function ListById(id)
	for _, l in ipairs(Data().lists) do
		if l.id == id then return l end
	end
	return Data().lists[1]
end

local function DayKey(t) return os.date("%Y%m%d", t) end

-- Умови розумних списків
local SMART = {
	today = { name = "Today", icon = "calendar", col = COLORS[1], test = function(it) return not it.done and it.due and DayKey(it.due) <= DayKey(os.time()) end },
	scheduled = { name = "Scheduled", icon = "calendar", col = COLORS[2], test = function(it) return not it.done and it.due ~= nil end },
	all = { name = "All", icon = "tray", col = Color(99, 99, 102), test = function(it) return not it.done end },
	completed = { name = "Completed", icon = "check", col = Color(142, 142, 147), test = function(it) return it.done end },
}

local function Count(test)
	local n = 0
	for _, it in ipairs(Data().items) do
		if test(it) then n = n + 1 end
	end
	return n
end

local function DueText(due)
	if not due then return nil end
	local today = DayKey(os.time())
	local key = DayKey(due)
	local day = key == today and "Today" or (key == DayKey(os.time() + 86400) and "Tomorrow" or os.date("%d.%m.%Y", due))
	return day .. ", " .. os.date("%H:%M", due)
end

-- ===== Нове і редагування =====
local function ItemModal(root, item, defaultList)
	local isNew = item == nil
	local it = item or { title = "", list = defaultList or Data().lists[1].id }
	local now = os.date("*t")
	local dueMode = 1
	if it.due then
		local key = DayKey(it.due)
		if key == DayKey(os.time()) then dueMode = 2
		elseif key == DayKey(os.time() + 86400) then dueMode = 3
		else dueMode = 4 end
	end
	local base = it.due and os.date("*t", it.due) or now
	local h, mi = base.hour, base.min
	local modal = UI.Modal(ZPH.Screen, isNew and "New Reminder" or "Details", S(420))
	local b = modal.Body

	local title = UI.Entry(b, "Title")
	title:Dock(TOP)
	title:SetTall(S(44))
	title:DockMargin(0, 0, 0, S(12))
	title:SetText(it.title or "")

	local wheels
	local opts = { "None", "Today", "Tomorrow" }
	if dueMode == 4 then opts[4] = os.date("%d.%m", it.due) end
	local seg = UI.Segment(b, opts, dueMode, function(i)
		dueMode = i
		if IsValid(wheels) then wheels:SetVisible(i ~= 1) end
	end)
	seg:Dock(TOP)
	seg:SetTall(S(38))
	seg:DockMargin(0, 0, 0, S(10))

	wheels = UI.WheelRow(b, {
		{ UI.NumberItems(0, 23, true), h + 1, function(i) h = i - 1 end },
		{ UI.NumberItems(0, 59, true), mi + 1, function(i) mi = i - 1 end },
	})
	wheels:Dock(TOP)
	wheels:SetTall(S(170))
	wheels:SetVisible(dueMode ~= 1)

	local row = vgui.Create("DPanel", b)
	row:Dock(BOTTOM)
	row:SetTall(S(50))
	row.Paint = UI.Nop
	local save = UI.Button(row, isNew and "Add" or "Save", function()
		local text = string.Trim(title:GetText() or "")
		if text == "" then ZPH.Notify("Enter a title", "", "err") return end
		it.title = text
		if dueMode == 1 then
			it.due = nil
		else
			local day = dueMode == 3 and os.date("*t", os.time() + 86400) or (dueMode == 4 and os.date("*t", it.due) or os.date("*t"))
			it.due = os.time({ year = day.year, month = day.month, day = day.day, hour = h, min = mi, sec = 0 })
			it.notified = nil
		end
		if isNew then
			it.id = Store.NextId(Data().items)
			table.insert(Data().items, it)
		end
		Save()
		modal:Close()
		root:Refresh()
	end, C.accent)
	local del
	if not isNew then
		del = UI.Button(row, "Delete", function()
			table.RemoveByValue(Data().items, it)
			Save()
			modal:Close()
			root:Refresh()
		end, C.red)
	end
	row.PerformLayout = function(s, w, hh)
		if del then
			del:SetPos(0, 0)
			del:SetSize(w * 0.38, hh)
			save:SetPos(w * 0.38 + S(8), 0)
			save:SetSize(w * 0.62 - S(8), hh)
		else
			save:SetPos(0, 0)
			save:SetSize(w, hh)
		end
	end
end

local function ListModal(root)
	local color = 1
	local modal = UI.Modal(ZPH.Screen, "New List", S(300))
	local b = modal.Body
	local name = UI.Entry(b, "List Name")
	name:Dock(TOP)
	name:SetTall(S(44))
	name:DockMargin(0, 0, 0, S(12))
	local pal = vgui.Create("DPanel", b)
	pal:Dock(TOP)
	pal:SetTall(S(48))
	pal.Paint = UI.Nop
	for i, col in ipairs(COLORS) do
		local dot = vgui.Create("DButton", pal)
		dot:SetText("")
		dot.PerformLayout = function(s)
			local cw = pal:GetWide() / #COLORS
			s:SetPos((i - 1) * cw, 0)
			s:SetSize(cw, pal:GetTall())
		end
		dot.Paint = function(s, w, h)
			if color == i then UI.Circle(w / 2, h / 2, S(21), C.sub, 24) UI.Circle(w / 2, h / 2, S(18), C.card, 24) end
			UI.Circle(w / 2, h / 2, S(15), col, 24)
		end
		dot.DoClick = function() UI.Click() color = i end
	end
	local go = UI.Button(b, "Done", function()
		local text = string.Trim(name:GetText() or "")
		if text == "" then ZPH.Notify("Enter a name", "", "err") return end
		table.insert(Data().lists, { id = Store.NextId(Data().lists), name = text, color = color })
		Save()
		modal:Close()
		root:Refresh()
	end, C.accent)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
end

-- ===== Застосунок =====
ZPH.RegisterApp("reminders", {
	name = "Reminders", icon = "list", asset = "zph/apps/ic_reminders.png",
	c1 = Color(255, 255, 255), c2 = Color(240, 240, 245),
	build = function(root)
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		local function BottomBar(parent, defaultList, withAddList)
			local bar = vgui.Create("DPanel", parent)
			bar:Dock(BOTTOM)
			bar:SetTall(S(48))
			bar.Paint = UI.Nop
			local add = vgui.Create("DButton", bar)
			add:SetText("")
			add:SetPos(S(14), 0)
			add:SetSize(S(210), S(48))
			add.ZPH_Label = "NewReminder"
			add.Paint = function(s, w, h)
				UI.Circle(S(14), h / 2, S(13), C.accent, 22)
				UI.Icon("plus", S(14), h / 2, S(18), color_white, S(2.5))
				draw.SimpleText("New Reminder", "ZPH.mdb", S(36), h / 2, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			add.DoClick = function()
				UI.Click()
				ItemModal(root, nil, defaultList)
			end
			if withAddList then
				local more = vgui.Create("DButton", bar)
				more:SetText("")
				more:SetSize(S(110), S(48))
				more.ZPH_Label = "AddList"
				more.PerformLayout = function(s) s:SetPos(bar:GetWide() - S(120), 0) end
				more.Paint = function(s, w, h)
					draw.SimpleText("Add List", "ZPH.md", w, h / 2, C.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end
				more.DoClick = function()
					UI.Click()
					ListModal(root)
				end
			end
		end

		function root:ShowMain()
			self.View = nil
			body:Clear()
			BottomBar(body, nil, true)
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), S(4), S(16), 0)

			-- розумні списки, чотири плитки
			local keys = { "today", "scheduled", "all", "completed" }
			local grid = vgui.Create("DPanel", scroll)
			grid:Dock(TOP)
			grid:SetTall(S(190))
			grid:DockMargin(0, 0, 0, S(18))
			grid.Paint = UI.Nop
			for i, key in ipairs(keys) do
				local sm = SMART[key]
				local tile = vgui.Create("DButton", grid)
				tile:SetText("")
				tile.ZPH_Label = "smart_" .. key
				tile.PerformLayout = function(s)
					local cw = (grid:GetWide() - S(12)) / 2
					s:SetPos(((i - 1) % 2) * (cw + S(12)), math.floor((i - 1) / 2) * S(100))
					s:SetSize(cw, S(90))
				end
				tile.Paint = function(s, w, h)
					draw.RoundedBox(S(14), 0, 0, w, h, s:IsDown() and C.card2 or C.card)
					UI.Circle(S(26), S(26), S(16), sm.col, 24)
					UI.Icon(sm.icon, S(26), S(26), S(20), color_white, S(2.5))
					if key ~= "completed" then
						draw.SimpleText(tostring(Count(sm.test)), "ZPH.xl", w - S(14), S(26), C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					end
					draw.SimpleText(sm.name, "ZPH.mdb", S(14), h - S(22), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				tile.DoClick = function()
					UI.Click()
					root:ShowList({ smart = key })
				end
			end

			local caption = UI.Label(scroll, "My Lists", "ZPH.lg", C.text)
			caption:Dock(TOP)
			caption:SetTall(S(36))
			caption:DockMargin(S(4), 0, 0, S(6))

			local group = UI.Group(scroll)
			for _, list in ipairs(Data().lists) do
				local l = list
				UI.Row(group, {
					label = l.name, icon = "list", iconCol = COLORS[l.color] or COLORS[1], chevron = true,
					value = function()
						return tostring(Count(function(it) return not it.done and it.list == l.id end))
					end,
					onClick = function() root:ShowList({ list = l.id }) end,
				})
			end
			self:InvalidateLayout(true)
		end

		function root:ShowList(view)
			self.View = view
			body:Clear()
			local name, col, test
			if view.smart then
				local sm = SMART[view.smart]
				name, col, test = sm.name, sm.col, sm.test
			else
				local l = ListById(view.list)
				name, col = l.name, COLORS[l.color] or COLORS[1]
				test = function(it) return not it.done and it.list == l.id end
			end

			local header = UI.Header(body, "", function() ZPH.AppBack() end)
			header.BackText = "Lists"

			-- видалити власний список, крім першого
			if view.list and view.list ~= Data().lists[1].id then
				local del = vgui.Create("DButton", header)
				del:SetText("")
				del:SetSize(S(44), S(44))
				del.ZPH_Label = "DeleteList"
				del.PerformLayout = function(s) s:SetPos(header:GetWide() - S(54), S(3)) end
				del.Paint = function(s, w, h) UI.Icon("trash", w / 2, h / 2, S(24), s:IsDown() and C.sub or C.accent, S(2.5)) end
				del.DoClick = function()
					UI.Click()
					local id = view.list
					local items = Data().items
					for i = #items, 1, -1 do
						if items[i].list == id then table.remove(items, i) end
					end
					table.RemoveByValue(Data().lists, ListById(id))
					Save()
					root:ShowMain()
				end
			end

			local title = vgui.Create("DPanel", body)
			title:Dock(TOP)
			title:SetTall(S(52))
			title.Paint = function(s, w, h)
				draw.SimpleText(UI.Trunc(name, "ZPH.large", w - S(36)), "ZPH.large", S(18), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			if view.smart ~= "completed" then BottomBar(body, view.list) end

			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(18), S(4), S(16), 0)

			local items = {}
			for _, it in ipairs(Data().items) do
				if test(it) then items[#items + 1] = it end
			end
			table.sort(items, function(a, b)
				if a.due and b.due then return a.due < b.due end
				if a.due or b.due then return a.due ~= nil end
				return a.id < b.id
			end)
			if #items == 0 then
				local e = vgui.Create("DPanel", scroll)
				e:Dock(TOP)
				e:SetTall(S(200))
				e.Paint = function(s, w, h)
					draw.SimpleText(view.smart == "completed" and "No Completed Reminders" or "No Reminders", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			for _, item in ipairs(items) do
				local it = item
				local row = vgui.Create("DButton", scroll)
				row:SetText("")
				row:Dock(TOP)
				row:SetTall(it.due and S(64) or S(52))
				row.ZPH_Label = it.title
				row.Paint = function(s, w, h)
					local sub = DueText(it.due)
					draw.SimpleText(UI.Trunc(it.title, "ZPH.md", w - S(50)), "ZPH.md", S(40), sub and h / 2 - S(11) or h / 2, it.done and C.sub or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if sub then
						local late = not it.done and it.due < os.time()
						draw.SimpleText(sub, "ZPH.xs", S(40), h / 2 + S(12), late and C.red or C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
					surface.SetDrawColor(C.line)
					surface.DrawRect(S(40), h - 1, w - S(40), 1)
				end
				row.DoClick = function()
					UI.Click()
					ItemModal(root, it)
				end
				local check = vgui.Create("DButton", row)
				check:SetText("")
				check:SetSize(S(36), S(44))
				check.ZPH_Label = "check_" .. it.title
				check.PerformLayout = function(s) s:SetPos(-S(2), (row:GetTall() - s:GetTall()) / 2) end
				check.Paint = function(s, w, h)
					local r = S(12)
					if it.done or s.Pending then
						UI.Circle(w / 2, h / 2, r, col, 24)
						UI.Icon("check", w / 2, h / 2, S(15), color_white, S(2.5))
					else
						UI.Ring(w / 2, h / 2, r, S(1.6), C.sub, 0, 360, 32)
					end
				end
				check.DoClick = function(s)
					UI.Click()
					-- як на iPhone: галочка видна ще мить перед тим, як рядок зникне
					s.Pending = not it.done
					local want = not it.done
					it.doneAt = want and os.time() or nil
					timer.Simple(0.45, function()
						it.done = want
						Save()
						if IsValid(root) and root.View == view then root:ShowList(view) end
					end)
				end
			end
			scroll:InvalidateLayout(true)
			self:InvalidateLayout(true)
		end

		function root:Refresh()
			if self.View then self:ShowList(self.View) else self:ShowMain() end
		end

		function root:OnBack()
			if self.View then
				self:ShowMain()
				return true
			end
		end

		function root:OnSwipe(dir)
			if dir == "right" and self.View then
				UI.Click()
				self:ShowMain()
				return true
			end
		end

		root:ShowMain()
	end,
})

-- сповіщення у вказаний час, поки гравець у грі
timer.Create("ZPH_RemindersTick", 15, 0, function()
	local now = os.time()
	local changed = false
	for _, it in ipairs(Data().items) do
		if it.due and not it.done and not it.notified and it.due <= now then
			it.notified = true
			changed = true
			if now - it.due < 600 then ZPH.Notify(it.title, "Reminder", "info") end
		end
	end
	if changed then Save() end
end)

