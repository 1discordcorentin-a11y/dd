-- oink.industries
-- lua source: lua/zph/cl_app_calendar.lua
-- Календар iPhone: місяць, події вибраного дня, нагадування в час події. Дані на ПК гравця.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local Store = ZPH.Store

local MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
local WEEK = { "M", "T", "W", "T", "F", "S", "S" }

local function Events()
	if not ZPH.CalendarEvents then ZPH.CalendarEvents = Store.Load("calendar", {}) end
	return ZPH.CalendarEvents
end

local function SaveEvents() Store.Save("calendar", Events()) end

local function DaysIn(y, m)
	return tonumber(os.date("%d", os.time({ year = y, month = m + 1, day = 0, hour = 12 })))
end

-- 0 = понеділок
local function FirstWeekday(y, m)
	local wday = tonumber(os.date("%w", os.time({ year = y, month = m, day = 1, hour = 12 })))
	return (wday + 6) % 7
end

local function DayEvents(y, m, d)
	local out = {}
	for _, e in ipairs(Events()) do
		if e.y == y and e.m == m and e.d == d then out[#out + 1] = e end
	end
	table.sort(out, function(a, b)
		local ta, tb = a.allDay and -1 or a.h * 60 + a.mi, b.allDay and -1 or b.h * 60 + b.mi
		return ta < tb
	end)
	return out
end

local function EventModal(root, y, m, d, ev)
	local isNew = ev == nil
	local now = os.date("*t")
	local e = ev or { y = y, m = m, d = d, h = math.min(now.hour + 1, 23), mi = 0, title = "", allDay = false }
	local h, mi, allDay = e.h, e.mi, e.allDay
	local modal = UI.Modal(ZPH.Screen, isNew and "New Event" or "Edit Event", S(450))
	local b = modal.Body

	local title = UI.Entry(b, "Title")
	title:Dock(TOP)
	title:SetTall(S(44))
	title:DockMargin(0, 0, 0, S(10))
	title:SetText(e.title or "")

	local date = vgui.Create("DPanel", b)
	date:Dock(TOP)
	date:SetTall(S(26))
	date:DockMargin(S(4), 0, 0, S(6))
	date.Paint = function(s, w, hh)
		draw.SimpleText(e.d .. " " .. MONTHS[e.m] .. " " .. e.y, "ZPH.sm", 0, hh / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local group = UI.Group(b)
	group:DockMargin(0, 0, 0, S(10))
	group.Paint = function(s, w, hh) draw.RoundedBox(S(14), 0, 0, w, hh, C.card2) end

	local wheels
	UI.Row(group, { label = "All-day", toggle = allDay, onToggle = function(on)
		allDay = on
		if IsValid(wheels) then wheels:SetVisible(not on) end
	end })

	wheels = UI.WheelRow(b, {
		{ UI.NumberItems(0, 23, true), h + 1, function(i) h = i - 1 end },
		{ UI.NumberItems(0, 59, true), mi + 1, function(i) mi = i - 1 end },
	})
	wheels:Dock(TOP)
	wheels:SetTall(S(170))
	wheels:SetVisible(not allDay)

	local row = vgui.Create("DPanel", b)
	row:Dock(BOTTOM)
	row:SetTall(S(50))
	row.Paint = UI.Nop
	local save = UI.Button(row, isNew and "Add" or "Save", function()
		local text = string.Trim(title:GetText() or "")
		if text == "" then ZPH.Notify("Enter a title", "", "err") return end
		e.title, e.h, e.mi, e.allDay, e.done = text, h, mi, allDay, nil
		if isNew then table.insert(Events(), e) end
		SaveEvents()
		modal:Close()
		root:Refresh()
	end, C.red)
	local del
	if not isNew then
		del = UI.Button(row, "Delete", function()
			table.RemoveByValue(Events(), e)
			SaveEvents()
			modal:Close()
			root:Refresh()
		end, C.fill)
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

ZPH.RegisterApp("calendar", {
	name = "Calendar", icon = "calendar", asset = "zph/apps/ic_calendar.png",
	c1 = Color(255, 255, 255), c2 = Color(245, 245, 247),
	iconOverlay = function(x, y, size)
		local t = os.date("*t")
		local names = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
		draw.SimpleText(names[t.wday], "ZPH.cap", x + size / 2, y + size * 0.2, Color(255, 59, 48), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(t.day), "ZPH.large", x + size / 2, y + size * 0.6, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
	build = function(root)
		local now = os.date("*t")
		root.CalY, root.CalM, root.CalD = now.year, now.month, now.day

		local top = vgui.Create("DPanel", root)
		top:Dock(TOP)
		top:SetTall(S(64))
		top.Paint = function(s, w, h)
			draw.SimpleText(MONTHS[root.CalM], "ZPH.large", S(18), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetFont("ZPH.large")
			local tw = surface.GetTextSize(MONTHS[root.CalM])
			draw.SimpleText(tostring(root.CalY), "ZPH.large", S(26) + tw, h / 2, C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local function Btn(icon, i, fn)
			local b = vgui.Create("DButton", top)
			b:SetText("")
			b:SetSize(S(36), S(44))
			b.ZPH_Label = icon
			b.PerformLayout = function(s) s:SetPos(top:GetWide() - i * S(36) - S(6), S(10)) end
			b.Paint = function(s, w, h)
				UI.Icon(icon, w / 2, h / 2, S(26), s:IsDown() and C.sub or C.red, S(3))
			end
			b.DoClick = function()
				UI.Click()
				fn()
			end
		end

		function root:Move(dir)
			self.CalM = self.CalM + dir
			if self.CalM > 12 then self.CalM, self.CalY = 1, self.CalY + 1 end
			if self.CalM < 1 then self.CalM, self.CalY = 12, self.CalY - 1 end
			local t = os.date("*t")
			self.CalD = (self.CalY == t.year and self.CalM == t.month) and t.day or 1
			self:Refresh()
		end

		Btn("plus", 1, function() EventModal(root, root.CalY, root.CalM, root.CalD) end)
		Btn("forward", 2, function() root:Move(1) end)
		Btn("back", 3, function() root:Move(-1) end)

		-- ===== Сітка місяця =====
		local wide = root:GetWide() > S(800)
		local gridHost, dayHost = root, root
		if wide then
			gridHost = vgui.Create("DPanel", root)
			gridHost:Dock(LEFT)
			gridHost:SetWide(math.floor(root:GetWide() * 0.58))
			gridHost.Paint = UI.Nop
			dayHost = vgui.Create("DPanel", root)
			dayHost:Dock(FILL)
			dayHost.Paint = UI.Nop
		end
		local grid = vgui.Create("DButton", gridHost)
		grid:SetText("")
		if wide then grid:Dock(FILL) else
			grid:Dock(TOP)
			grid:SetTall(S(344))
		end
		grid:DockMargin(S(8), 0, S(8), S(4))
		grid.ZPH_Label = "CalendarGrid"
		grid.Paint = function(s, w, h)
			local head = S(26)
			local cw = w / 7
			for i, name in ipairs(WEEK) do
				draw.SimpleText(name, "ZPH.xs", (i - 0.5) * cw, head / 2, i >= 6 and C.sub or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, head, w, 1)
			local first = FirstWeekday(root.CalY, root.CalM)
			local days = DaysIn(root.CalY, root.CalM)
			local rowH = (h - head - S(6)) / 6
			local t = os.date("*t")
			for d = 1, days do
				local pos = first + d - 1
				local cx = (pos % 7 + 0.5) * cw
				local cy = head + S(6) + (math.floor(pos / 7) + 0.42) * rowH
				local today = root.CalY == t.year and root.CalM == t.month and d == t.day
				local selected = d == root.CalD
				local r = S(21)
				local col = (pos % 7 >= 5) and C.sub or C.text
				if today then
					UI.Circle(cx, cy, r, C.red, 32)
					col = color_white
				elseif selected then
					UI.Circle(cx, cy, r, C.text, 32)
					col = C.bg
				end
				draw.SimpleText(tostring(d), today and "ZPH.mdb" or "ZPH.md", cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if #DayEvents(root.CalY, root.CalM, d) > 0 then
					UI.Circle(cx, cy + r + S(5), S(3), C.sub, 10)
				end
			end
		end
		grid.DoClick = function(s)
			local mx, my = s:CursorPos()
			local head = S(26)
			if my < head + S(6) then return end
			local rowH = (s:GetTall() - head - S(6)) / 6
			local col = math.floor(mx / (s:GetWide() / 7))
			local row = math.floor((my - head - S(6)) / rowH)
			local d = row * 7 + col - FirstWeekday(root.CalY, root.CalM) + 1
			if d >= 1 and d <= DaysIn(root.CalY, root.CalM) then
				UI.Click()
				root.CalD = d
				root:Refresh()
			end
		end

		-- ===== Події дня =====
		local dayTitle = vgui.Create("DPanel", dayHost)
		dayTitle:Dock(TOP)
		dayTitle:SetTall(S(34))
		dayTitle:DockMargin(S(18), S(4), S(18), S(2))
		dayTitle.Paint = function(s, w, h)
			local names = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
			local wd = tonumber(os.date("%w", os.time({ year = root.CalY, month = root.CalM, day = root.CalD, hour = 12 }))) + 1
			draw.SimpleText(names[wd] .. ", " .. root.CalD .. " " .. MONTHS[root.CalM], "ZPH.mdb", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local list = UI.Scroll(dayHost)
		list:Dock(FILL)
		list:DockMargin(S(16), 0, S(16), S(4))

		function root:Refresh()
			list:Clear()
			local evs = DayEvents(self.CalY, self.CalM, self.CalD)
			if #evs == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(80))
				e.Paint = function(s, w, h)
					draw.SimpleText("No Events", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end
			local group = UI.Group(list)
			for _, ev in ipairs(evs) do
				local e = ev
				UI.Row(group, {
					label = e.title,
					sub = e.allDay and "All-day" or string.format("%02d:%02d", e.h, e.mi),
					reserve = S(40), chevron = true,
					onClick = function() EventModal(root, e.y, e.m, e.d, e) end,
				})
			end
		end

		function root:OnSwipe(dir)
			UI.Click()
			if dir == "left" then self:Move(1) return true end
			-- вправо: попередній місяць, а якщо це поточний - додому, як і в інших застосунках
			local t = os.date("*t")
			if self.CalY == t.year and self.CalM == t.month then return false end
			self:Move(-1)
			return true
		end

		root:Refresh()
	end,
})

-- нагадування в час події, поки гравець у грі
timer.Create("ZPH_CalendarTick", 15, 0, function()
	local t = os.date("*t")
	local changed = false
	for _, e in ipairs(Events()) do
		if not e.allDay and not e.done and e.y == t.year and e.m == t.month and e.d == t.day and e.h == t.hour and e.mi == t.min then
			e.done = true
			changed = true
			ZPH.Notify(e.title, "Calendar, now", "info")
		end
	end
	if changed then SaveEvents() end
end)

