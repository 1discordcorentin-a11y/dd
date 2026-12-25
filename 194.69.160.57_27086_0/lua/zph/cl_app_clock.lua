-- oink.industries
-- lua source: lua/zph/cl_app_clock.lua
-- Годинник iPhone: Світовий час, Будильники, Секундомір, Таймер. Дані на ПК гравця, дзвонить лише в грі.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local Store = ZPH.Store

local ORANGE = Color(255, 159, 10)
local DAY_NAMES = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }
local DAY_ORDER = { 2, 3, 4, 5, 6, 7, 1 } -- тиждень з понеділка

ZPH.ClockData = ZPH.ClockData or { tab = 2 }
local D = ZPH.ClockData
D.stopwatch = D.stopwatch or { running = false, base = 0, started = 0, laps = {} }
D.timer = D.timer or { state = "idle", h = 0, m = 5, s = 0, left = 0, total = 0, endAt = 0 }
local SW, TM = D.stopwatch, D.timer

local function Alarms()
	if not D.alarms then D.alarms = Store.Load("alarms", {}) end
	return D.alarms
end

local function SaveAlarms() Store.Save("alarms", Alarms()) end

-- ===== Часові пояси з переходом на літній час =====
local function DaysFromCivil(y, m, d)
	if m <= 2 then y = y - 1 end
	local era = math.floor(y / 400)
	local yoe = y - era * 400
	local doy = math.floor((153 * (m + (m > 2 and -3 or 9)) + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

-- n-та неділя місяця (n = -1: остання), у секундах від 1970 о hour:00 UTC
local function SundayUTC(y, m, n, hour)
	local day
	if n > 0 then
		local w = (DaysFromCivil(y, m, 1) + 4) % 7
		day = 1 + (7 - w) % 7 + (n - 1) * 7
	else
		local nextY, nextM = y, m + 1
		if nextM > 12 then nextY, nextM = y + 1, 1 end
		local last = DaysFromCivil(nextY, nextM, 1) - 1
		day = last - (last + 4) % 7 - DaysFromCivil(y, m, 1) + 1
	end
	return (DaysFromCivil(y, m, day)) * 86400 + hour * 3600
end

local function Offset(zone, now)
	local y = tonumber(os.date("!%Y", now))
	local base = zone.utc * 3600
	if zone.dst == "eu" then
		if now >= SundayUTC(y, 3, -1, 1) and now < SundayUTC(y, 10, -1, 1) then return base + 3600 end
	elseif zone.dst == "us" then
		if now >= SundayUTC(y, 3, 2, 2) - base and now < SundayUTC(y, 11, 1, 2) - base - 3600 then return base + 3600 end
	elseif zone.dst == "au" then
		if now >= SundayUTC(y, 10, 1, 2) - base or now < SundayUTC(y, 4, 1, 3) - base - 3600 then return base + 3600 end
	end
	return base
end

local function LocalOffset(now)
	local l, u = os.date("*t", now), os.date("!*t", now)
	l.isdst, u.isdst = false, false
	return os.difftime(os.time(l), os.time(u))
end

local CITIES = {
	{ "Cupertino", -8, "us" }, { "New York", -5, "us" }, { "Chicago", -6, "us" }, { "Toronto", -5, "us" }, { "Sao Paulo", -3 },
	{ "London", 0, "eu" }, { "Paris", 1, "eu" }, { "Berlin", 1, "eu" }, { "Warsaw", 1, "eu" }, { "Kyiv", 2, "eu" }, { "Istanbul", 3 },
	{ "Dubai", 4 }, { "Delhi", 5.5 }, { "Bangkok", 7 }, { "Beijing", 8 }, { "Seoul", 9 }, { "Tokyo", 9 }, { "Sydney", 10, "au" },
}
local ZONES = {}
for _, c in ipairs(CITIES) do ZONES[c[1]] = { utc = c[2], dst = c[3] } end

local function WorldList()
	if not D.world then D.world = Store.Load("world", { "Cupertino", "Kyiv", "New York", "Tokyo" }) end
	return D.world
end

-- ===== Круглі кнопки: темне кільце навколо, як на iPhone =====
local function RoundBtn(parent, get, fn)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(92), S(92))
	b.Paint = function(s, w, h)
		local label, bg, fg, off = get()
		s.ZPH_Label = label
		UI.Circle(w / 2, h / 2, w / 2, bg, 48)
		UI.Circle(w / 2, h / 2, w / 2 - S(3), color_black, 48)
		UI.Circle(w / 2, h / 2, w / 2 - S(6), bg, 48)
		if s:IsDown() and not off then UI.Circle(w / 2, h / 2, w / 2 - S(6), Color(255, 255, 255, 25), 48) end
		draw.SimpleText(label, "ZPH.md", w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		local _, _, _, off = get()
		if off then return end
		UI.Click()
		fn()
	end
	return b
end

local GRAY = Color(51, 51, 53)
local GREEN_BG, GREEN_FG = Color(10, 52, 26), Color(48, 209, 88)
local RED_BG, RED_FG = Color(60, 18, 16), Color(255, 69, 58)
local ORANGE_BG = Color(60, 38, 8)

local Views = {}

-- ===== Світовий час =====
local function AddCityModal(root)
	local m = UI.Modal(ZPH.Screen, "Choose a City", S(640))
	local list = UI.Scroll(m.Body)
	list:Dock(FILL)
	local g = UI.Group(list)
	for _, c in ipairs(CITIES) do
		if not table.HasValue(WorldList(), c[1]) then
			UI.Row(g, { label = c[1], onClick = function()
				table.insert(WorldList(), c[1])
				Store.Save("world", WorldList())
				m:Close()
				root:Show()
			end })
		end
	end
end

function Views.world(root, body)
	UI.TopBar(body, "World Clock", { { "plus", function() AddCityModal(root) end } }, ORANGE)
	local scroll = UI.Scroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(S(16), 0, S(16), 0)
	for _, name in ipairs(WorldList()) do
		local zone = ZONES[name]
		if zone then
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(88))
			row.ZPH_Label = name
			row.Paint = function(s, w, h)
				local now = os.time()
				local off = Offset(zone, now)
				local diff = (off - LocalOffset(now)) / 3600
				local cityDay = tonumber(os.date("!%j", now + off))
				local here = tonumber(os.date("%j", now))
				local dayText = cityDay == here and "Today" or ((cityDay > here or cityDay == 1) and here ~= 1 and "Tomorrow" or "Yesterday")
				local diffText = (diff >= 0 and "+" or "") .. (diff == math.floor(diff) and string.format("%d", diff) or string.format("%.1f", diff)) .. "HRS"
				draw.SimpleText(dayText .. ", " .. diffText, "ZPH.xs", 0, S(20), C.sub)
				draw.SimpleText(UI.Trunc(name, "ZPH.disp", w * 0.56), "ZPH.disp", 0, S(40), C.text)
				draw.SimpleText(os.date("!%H:%M", now + off), "ZPH.lnum2", w, h / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(0, h - 1, w, 1)
			end
			row.DoClick = function()
				UI.Click()
				local m = UI.Modal(ZPH.Screen, name, S(190))
				local del = UI.Button(m.Body, "Remove City", function()
					table.RemoveByValue(WorldList(), name)
					Store.Save("world", WorldList())
					m:Close()
					root:Show()
				end, C.red)
				del:Dock(TOP)
				del:SetTall(S(50))
			end
		end
	end
end

-- ===== Будильники =====
local function RepeatText(a)
	local n = 0
	for i = 1, 7 do if a.days[i] == 1 then n = n + 1 end end
	if n == 0 then return "" end
	if n == 7 then return ", every day" end
	if n == 5 and a.days[1] == 0 and a.days[7] == 0 then return ", weekdays" end
	if n == 2 and a.days[1] == 1 and a.days[7] == 1 then return ", weekends" end
	local parts = {}
	for _, d in ipairs(DAY_ORDER) do
		if a.days[d] == 1 then parts[#parts + 1] = DAY_NAMES[d] end
	end
	return ", " .. table.concat(parts, " ")
end

local function AlarmModal(root, alarm)
	local isNew = alarm == nil
	local now = os.date("*t")
	local a = alarm or { h = now.hour, m = now.min, label = "Alarm", on = true, days = { 0, 0, 0, 0, 0, 0, 0 } }
	local h, m2 = a.h, a.m
	local days = table.Copy(a.days)
	local modal = UI.Modal(ZPH.Screen, isNew and "Add Alarm" or "Edit Alarm", S(450))
	local b = modal.Body

	local wheels = UI.WheelRow(b, {
		{ UI.NumberItems(0, 23, true), h + 1, function(i) h = i - 1 end },
		{ UI.NumberItems(0, 59, true), m2 + 1, function(i) m2 = i - 1 end },
	})
	wheels:Dock(TOP)
	wheels:SetTall(S(190))
	wheels:DockMargin(0, 0, 0, S(12))

	local label = UI.Entry(b, "Label")
	label:Dock(TOP)
	label:SetTall(S(42))
	label:DockMargin(0, 0, 0, S(12))
	label:SetText(a.label or "Alarm")

	local rep = vgui.Create("DPanel", b)
	rep:Dock(TOP)
	rep:SetTall(S(50))
	rep:DockMargin(0, 0, 0, S(14))
	rep.Paint = UI.Nop
	for i, d in ipairs(DAY_ORDER) do
		local chip = vgui.Create("DButton", rep)
		chip:SetText("")
		chip.ZPH_Label = DAY_NAMES[d]
		chip.PerformLayout = function(s)
			local cw = rep:GetWide() / 7
			s:SetPos((i - 1) * cw, 0)
			s:SetSize(cw, rep:GetTall())
		end
		chip.Paint = function(s, w, hh)
			local on = days[d] == 1
			UI.Circle(w / 2, hh / 2, math.min(w, hh) / 2 - S(2), on and ORANGE or C.fill, 28)
			draw.SimpleText(string.sub(DAY_NAMES[d], 1, 1), "ZPH.md", w / 2, hh / 2, on and color_black or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		chip.DoClick = function()
			UI.Click()
			days[d] = days[d] == 1 and 0 or 1
		end
	end

	local row = vgui.Create("DPanel", b)
	row:Dock(BOTTOM)
	row:SetTall(S(50))
	row.Paint = UI.Nop
	local save = UI.Button(row, "Save", function()
		a.h, a.m, a.days = h, m2, days
		a.label = string.Trim(label:GetText() or "")
		if a.label == "" then a.label = "Alarm" end
		a.on = true
		a.fired = nil
		if isNew then table.insert(Alarms(), a) end
		table.sort(Alarms(), function(x, y) return x.h * 60 + x.m < y.h * 60 + y.m end)
		SaveAlarms()
		modal:Close()
		root:Show()
	end, ORANGE)
	local del
	if not isNew then
		del = UI.Button(row, "Delete", function()
			table.RemoveByValue(Alarms(), a)
			SaveAlarms()
			modal:Close()
			root:Show()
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

function Views.alarms(root, body)
	UI.TopBar(body, "Alarms", { { "plus", function() AlarmModal(root) end } }, ORANGE)
	local scroll = UI.Scroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(S(16), 0, S(16), 0)
	local list = Alarms()
	if #list == 0 then
		local e = vgui.Create("DPanel", scroll)
		e:Dock(TOP)
		e:SetTall(S(300))
		e.Paint = function(s, w, h)
			UI.DrawEmpty(w, h, "alarm", "No Alarms", "Tap + to set your first alarm.", C.orange)
		end
	end
	for _, alarm in ipairs(list) do
		local a = alarm
		local row = vgui.Create("DButton", scroll)
		row:SetText("")
		row:Dock(TOP)
		row:SetTall(S(98))
		row.ZPH_Label = "alarm_" .. a.h .. "_" .. a.m
		row.Paint = function(s, w, h)
			local col = a.on and C.text or C.sub
			draw.SimpleText(string.format("%02d:%02d", a.h, a.m), "ZPH.lnum2", 0, S(10), col)
			draw.SimpleText(UI.Trunc((a.label or "Alarm") .. RepeatText(a), "ZPH.xs", w - S(90)), "ZPH.xs", 0, S(70), col)
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, h - 1, w, 1)
		end
		row.DoClick = function()
			UI.Click()
			AlarmModal(root, a)
		end
		local t = UI.Toggle(row, a.on, function(on)
			a.on = on
			a.fired = nil
			SaveAlarms()
		end)
		t.PerformLayout = function(s) s:SetPos(row:GetWide() - s:GetWide() - S(2), (row:GetTall() - s:GetTall()) / 2) end
	end
end

-- ===== Секундомір =====
local function Elapsed()
	return SW.base + (SW.running and (RealTime() - SW.started) or 0)
end

local function FmtStop(t)
	local cs = math.floor(t * 100)
	return string.format("%02d:%02d.%02d", math.floor(cs / 6000), math.floor(cs / 100) % 60, cs % 100)
end

function Views.stopwatch(root, body)
	local top = vgui.Create("DPanel", body)
	top:Dock(TOP)
	top:SetTall(S(230))
	top.Paint = function(s, w, h)
		UI.MonoText(FmtStop(Elapsed()), "ZPH.thin", w / 2, h * 0.56, C.text)
	end

	local btns = vgui.Create("DPanel", body)
	btns:Dock(TOP)
	btns:SetTall(S(104))
	btns.Paint = UI.Nop

	local list = UI.Scroll(body)
	list:Dock(FILL)
	list:DockMargin(S(16), S(6), S(16), 0)

	local function FillLaps()
		list:Clear()
		local best, worst
		if #SW.laps >= 2 then
			best, worst = math.huge, -math.huge
			for _, l in ipairs(SW.laps) do
				best = math.min(best, l)
				worst = math.max(worst, l)
			end
		end
		-- поточне коло зверху
		if SW.base > 0 or SW.running then
			local cur = vgui.Create("DPanel", list)
			cur:Dock(TOP)
			cur:SetTall(S(46))
			cur.Paint = function(s, w, h)
				local done = 0
				for _, l in ipairs(SW.laps) do done = done + l end
				draw.SimpleText("Lap " .. (#SW.laps + 1), "ZPH.md", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(FmtStop(Elapsed() - done), "ZPH.md", w, h / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(0, h - 1, w, 1)
			end
		end
		for i = #SW.laps, 1, -1 do
			local lap = SW.laps[i]
			local col = (lap == best and C.green) or (lap == worst and C.red) or nil
			local row = vgui.Create("DPanel", list)
			row:Dock(TOP)
			row:SetTall(S(46))
			row.Paint = function(s, w, h)
				local c = col or C.text
				draw.SimpleText("Lap " .. i, "ZPH.md", 0, h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(FmtStop(lap), "ZPH.md", w, h / 2, c, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(0, h - 1, w, 1)
			end
		end
		list:InvalidateLayout(true)
	end

	local left = RoundBtn(btns, function()
		if SW.running then return "Lap", GRAY, color_white end
		if SW.base > 0 then return "Reset", GRAY, color_white end
		return "Lap", Color(38, 38, 40), Color(120, 120, 125), true
	end, function()
		if SW.running then
			local done = 0
			for _, l in ipairs(SW.laps) do done = done + l end
			SW.laps[#SW.laps + 1] = Elapsed() - done
		else
			SW.base = 0
			SW.laps = {}
		end
		FillLaps()
	end)
	local right = RoundBtn(btns, function()
		if SW.running then return "Stop", RED_BG, RED_FG end
		return "Start", GREEN_BG, GREEN_FG
	end, function()
		if SW.running then
			SW.base = Elapsed()
			SW.running = false
		else
			SW.started = RealTime()
			SW.running = true
		end
		FillLaps()
	end)
	btns.PerformLayout = function(s, w, h)
		left:SetPos(S(22), S(6))
		right:SetPos(w - right:GetWide() - S(22), S(6))
	end
	FillLaps()
end

-- ===== Таймер =====
local function TimerLeft()
	if TM.state == "run" then return math.max(0, TM.endAt - RealTime()) end
	return TM.left
end

function Views.timers(root, body)
	local holder = vgui.Create("DPanel", body)
	holder:Dock(TOP)
	holder:SetTall(S(340))
	holder.Paint = UI.Nop

	if TM.state == "idle" then
		local wheels = UI.WheelRow(holder, {
			{ UI.NumberItems(0, 23), TM.h + 1, function(i) TM.h = i - 1 end, "hours" },
			{ UI.NumberItems(0, 59), TM.m + 1, function(i) TM.m = i - 1 end, "min" },
			{ UI.NumberItems(0, 59), TM.s + 1, function(i) TM.s = i - 1 end, "sec" },
		})
		wheels:Dock(FILL)
		wheels:DockMargin(S(10), S(70), S(10), S(30))
	else
		holder.Paint = function(s, w, h)
			local left = TimerLeft()
			local k = TM.total > 0 and left / TM.total or 0
			local r = math.min(w, h) / 2 - S(26)
			local cx, cy = w / 2, h / 2 + S(6)
			UI.Ring(cx, cy, r, S(8), Color(70, 70, 74), 0, 360, 80)
			if k > 0 then UI.Ring(cx, cy, r, S(8), ORANGE, -90, -90 + 360 * k, math.max(8, math.floor(80 * k))) end
			local sec = math.ceil(left)
			local text = sec >= 3600 and string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60) or string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
			UI.MonoText(text, sec >= 3600 and "ZPH.lnum2" or "ZPH.thin", cx, cy - S(4), C.text)
			local endAt = TM.state == "run" and (os.time() + left) or nil
			if endAt then
				UI.Icon("bell", cx - S(32), cy + S(50), S(16), C.sub, S(2))
				draw.SimpleText(os.date("%H:%M", endAt), "ZPH.sm", cx - S(18), cy + S(50), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	local btns = vgui.Create("DPanel", body)
	btns:Dock(TOP)
	btns:SetTall(S(104))
	btns.Paint = UI.Nop
	local cancel = RoundBtn(btns, function()
		if TM.state == "idle" then return "Cancel", Color(38, 38, 40), Color(120, 120, 125), true end
		return "Cancel", GRAY, color_white
	end, function()
		TM.state = "idle"
		root:Show()
	end)
	local main = RoundBtn(btns, function()
		if TM.state == "run" then return "Pause", ORANGE_BG, ORANGE end
		if TM.state == "pause" then return "Resume", GREEN_BG, GREEN_FG end
		local empty = TM.h + TM.m + TM.s == 0
		return "Start", GREEN_BG, empty and Color(30, 90, 50) or GREEN_FG, empty
	end, function()
		if TM.state == "idle" then
			TM.total = TM.h * 3600 + TM.m * 60 + TM.s
			TM.endAt = RealTime() + TM.total
			TM.state = "run"
			root:Show()
		elseif TM.state == "run" then
			TM.left = TimerLeft()
			TM.state = "pause"
		else
			TM.endAt = RealTime() + TM.left
			TM.state = "run"
		end
	end)
	btns.PerformLayout = function(s, w, h)
		cancel:SetPos(S(22), S(6))
		main:SetPos(w - main:GetWide() - S(22), S(6))
	end
end

-- ===== Дзвінок =====
local function DayMatches(a, t)
	local any = false
	for i = 1, 7 do if a.days[i] == 1 then any = true end end
	return not any or a.days[t.wday] == 1, any
end

timer.Create("ZPH_ClockTick", 0.25, 0, function()
	if TM.state == "run" and RealTime() >= TM.endAt then
		TM.state = "idle"
		ZPH.Ring("Timer", "Time's up")
		if IsValid(ZPH.App) and ZPH.App.AppId == "clock" and ZPH.App.Show then ZPH.App:Show() end
	end
	if D.snoozeAt and os.time() >= D.snoozeAt then
		D.snoozeAt = nil
		ZPH.Ring(D.snoozeLabel or "Alarm", "Snoozed", function()
			D.snoozeAt = os.time() + 540
		end)
	end
	local t = os.date("*t")
	local key = os.date("%Y%m%d%H%M")
	for _, a in ipairs(Alarms()) do
		if a.on and a.h == t.hour and a.m == t.min and a.fired ~= key then
			local match, repeats = DayMatches(a, t)
			if match then
				a.fired = key
				if not repeats then a.on = false end
				SaveAlarms()
				local label = a.label or "Alarm"
				ZPH.Ring(label, string.format("%02d:%02d", a.h, a.m), function()
					D.snoozeAt = os.time() + 540
					D.snoozeLabel = label
				end)
				if IsValid(ZPH.App) and ZPH.App.AppId == "clock" and ZPH.App.Show then ZPH.App:Show() end
				break
			end
		end
	end
end)

-- ===== Застосунок =====
local TABS = { "world", "alarms", "stopwatch", "timers" }

ZPH.RegisterApp("clock", {
	name = "Clock", icon = "clock", asset = "zph/apps/ic_clock.png",
	c1 = Color(30, 30, 32), c2 = Color(0, 0, 0),
	iconOverlay = function(x, y, size)
		local t = os.date("*t")
		local cx, cy = x + size / 2, y + size / 2
		local function Hand(angle, len, th, col)
			local a = math.rad(angle)
			UI.Line(cx - math.sin(a) * size * 0.05, cy + math.cos(a) * size * 0.05, cx + math.sin(a) * len, cy - math.cos(a) * len, th, col)
		end
		Hand((t.hour % 12 + t.min / 60) * 30, size * 0.21, math.max(2, size * 0.035), color_black)
		Hand((t.min + t.sec / 60) * 6, size * 0.31, math.max(2, size * 0.028), color_black)
		Hand(t.sec * 6, size * 0.34, math.max(1, size * 0.012), Color(255, 149, 0))
		UI.Circle(cx, cy, size * 0.03, Color(255, 149, 0), 12)
	end,
	build = function(root)
		local bar = UI.TabBar(root, { { "World Clock", "globe" }, { "Alarms", "alarm" }, { "Stopwatch", "stopwatch" }, { "Timers", "timer" } }, D.tab, function(i)
			D.tab = i
			root:Show()
		end)
		bar:Dock(BOTTOM)
		bar.ActiveCol = ORANGE
		root.TabBarPanel = bar

		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		function root:Show()
			body:Clear()
			Views[TABS[D.tab]](self, body)
			self:InvalidateLayout(true)
			body:InvalidateLayout(true)
		end
		root:Show()
	end,
})

