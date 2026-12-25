-- oink.industries
-- lua source: lua/zph/cl_ios_kit.lua
-- Спільне для застосунків iPhone: дані на ПК гравця, колесо вибору, багаторядкове поле, дзвінок будильника
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- ===== Дані лежать на ПК гравця (garrysmod/data/zph/local) =====
ZPH.Store = ZPH.Store or {}
local DIR = "zph/local"

function ZPH.Store.Load(name, default)
	local raw = file.Read(DIR .. "/" .. name .. ".json", "DATA")
	local t = raw and util.JSONToTable(raw)
	if istable(t) then return t end
	return default
end

function ZPH.Store.Save(name, t)
	file.CreateDir("zph")
	file.CreateDir(DIR)
	file.Write(DIR .. "/" .. name .. ".json", util.TableToJSON(t))
end

-- Наступний вільний номер запису
function ZPH.Store.NextId(list)
	local top = 0
	for _, e in ipairs(list) do top = math.max(top, tonumber(e.id) or 0) end
	return top + 1
end

-- ===== Цифри однакової ширини: таймер не смикається, коли міняється цифра =====
function UI.MonoText(text, font, cx, cy, col)
	surface.SetFont(font)
	local cell = surface.GetTextSize("0")
	local total = 0
	local widths = {}
	for i = 1, #text do
		local ch = string.sub(text, i, i)
		widths[i] = (ch >= "0" and ch <= "9") and cell or surface.GetTextSize(ch)
		total = total + widths[i]
	end
	local x = cx - total / 2
	for i = 1, #text do
		draw.SimpleText(string.sub(text, i, i), font, x + widths[i] / 2, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		x = x + widths[i]
	end
end

-- ===== Колесо вибору iOS: тягнути, крутити колесом миші або натиснути на сусідній рядок =====
function UI.Wheel(parent, items, cur, fn)
	local p = vgui.Create("DPanel", parent)
	p.ZPH_NoSwipe = true
	p.Items = items
	p.Cur = cur or 1
	p.Pos = p.Cur
	local n = #items

	function p:Value() return items[self.Cur] end

	local function Set(s, v)
		v = ((v - 1) % n) + 1
		if v ~= s.Cur then
			s.Cur = v
			if fn then fn(v, items[v]) end
		end
	end

	p.Paint = function(s, w, h)
		local rowH = S(38)
		local target = s.Raw and (((s.Raw - 1) % n) + 1) or s.Cur
		local diff = target - s.Pos
		if diff > n / 2 then diff = diff - n elseif diff < -n / 2 then diff = diff + n end
		s.Pos = s.Raw and target or (s.Pos + diff * math.min(1, FrameTime() * 16))
		if s.Pos < 1 then s.Pos = s.Pos + n elseif s.Pos >= n + 1 then s.Pos = s.Pos - n end
		local first = math.floor(s.Pos)
		for i = first - 4, first + 5 do
			local y = h / 2 + (i - s.Pos) * rowH
			if y > -rowH and y < h + rowH then
				local dist = math.abs(i - s.Pos)
				local a = math.Clamp(1 - dist * 0.32, 0.12, 1)
				draw.SimpleText(items[((i - 1) % n) + 1], dist < 0.5 and "ZPH.disp" or "ZPH.md", w / 2, y, Color(C.text.r, C.text.g, C.text.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	local function Finish(s)
		if not s.Drag then return end
		s.Drag = false
		s.Raw = nil
		local _, my = s:CursorPos()
		-- без руху це натискання: стаємо на той рядок, куди натиснули
		if math.abs(my - s.DragY) < S(5) then
			Set(s, s.Cur + math.Round((my - s:GetTall() / 2) / S(38)))
			UI.Click()
		end
	end

	p.OnMousePressed = function(s)
		local _, my = s:CursorPos()
		s.Drag = true
		s.DragY = my
		s.DragStart = s.Cur
	end
	p.OnMouseReleased = Finish
	p.Think = function(s)
		if not s.Drag then return end
		if not input.IsMouseDown(MOUSE_LEFT) then Finish(s) return end
		local _, my = s:CursorPos()
		if math.abs(my - s.DragY) < S(5) then return end
		s.Raw = s.DragStart - (my - s.DragY) / S(38)
		Set(s, math.Round(s.Raw))
	end
	p.OnZPHWheel = function(s, dir)
		Set(s, s.Cur + dir)
		return true
	end
	function p:SetCur(v) self.Cur = v self.Pos = v end
	return p
end

-- Числа для колеса: 00, 01, 02...
function UI.NumberItems(from, to, pad)
	local out = {}
	for i = from, to do out[#out + 1] = pad and string.format("%02d", i) or tostring(i) end
	return out
end

-- Кілька коліс в один ряд зі спільною смугою посередині.
-- cols = { { items, cur, fn, label }, ... }
function UI.WheelRow(parent, cols)
	local p = vgui.Create("DPanel", parent)
	p.ZPH_NoSwipe = true
	p.Paint = function(s, w, h)
		draw.RoundedBox(S(9), S(6), h / 2 - S(19), w - S(12), S(38), C.fill)
	end
	p.Wheels = {}
	for i, c in ipairs(cols) do
		local wheel = UI.Wheel(p, c[1], c[2], c[3])
		wheel.PerformLayout = function(s)
			local cw = p:GetWide() / #cols
			s:SetPos((i - 1) * cw, 0)
			s:SetSize(c[4] and cw * 0.6 or cw, p:GetTall())
		end
		p.Wheels[i] = wheel
		if c[4] then
			local label = vgui.Create("DPanel", p)
			label:SetMouseInputEnabled(false)
			label.PerformLayout = function(s)
				local cw = p:GetWide() / #cols
				s:SetPos((i - 1) * cw + cw * 0.6, 0)
				s:SetSize(cw * 0.4, p:GetTall())
			end
			label.Paint = function(s, w, h)
				draw.SimpleText(c[4], "ZPH.sm", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
	return p
end

-- ===== Багаторядкове поле: перший абзац може мати власний шрифт, як заголовок у Нотатках =====
local function USub(s, a, b)
	if utf8 and utf8.sub then return utf8.sub(s, a, b) or "" end
	return string.sub(s, a, b)
end
local function ULen(s)
	return (utf8 and utf8.len and utf8.len(s)) or #s
end

local function WrapLines(text, font, titleFont, maxw)
	local lines = {}
	local y, charIdx = 0, 0
	for pi, para in ipairs(string.Explode("\n", text)) do
		local f = (pi == 1 and titleFont) or font
		surface.SetFont(f)
		local _, tall = surface.GetTextSize("Ag")
		local lh = tall + S(4)
		local rest = para
		local used = 0
		if rest == "" then
			lines[#lines + 1] = { text = "", start = charIdx, len = 0, y = y, h = lh, font = f }
			y = y + lh
		end
		while rest ~= "" do
			local total = ULen(rest)
			-- скільки символів влазить у рядок
			local lo, hi = 1, total
			while lo < hi do
				local mid = math.ceil((lo + hi) / 2)
				if surface.GetTextSize(USub(rest, 1, mid)) <= maxw then lo = mid else hi = mid - 1 end
			end
			local fit = lo
			if fit < total then
				-- ламаємо по пробілу, якщо він є
				local head = USub(rest, 1, fit)
				local space
				for k = ULen(head), 2, -1 do
					if USub(head, k, k) == " " then space = k break end
				end
				if space then fit = space end
			end
			lines[#lines + 1] = { text = USub(rest, 1, fit), start = charIdx + used, len = fit, y = y, h = lh, font = f }
			y = y + lh
			used = used + fit
			rest = USub(rest, fit + 1)
		end
		charIdx = charIdx + ULen(para) + 1
	end
	return lines, y
end

function UI.TextArea(parent, placeholder, font, titleFont, caretCol)
	font = font or "ZPH.md"
	local e = vgui.Create("DTextEntry", parent)
	e:SetMultiline(true)
	e:SetFont(font)
	e:SetTextColor(C.text)
	e:SetPaintBackground(false)
	e.Placeholder = placeholder or ""
	e.ScrollY = 0
	e.ZPH_NoSwipe = true
	local requestFocus = e.RequestFocus
	e.RequestFocus = function(s)
		if IsValid(ZPH.Phone) and s:HasParent(ZPH.Phone) then ZPH.Phone:SetKeyboardInputEnabled(true) end
		return requestFocus(s)
	end

	local cache = {}
	local function Layout(s, w)
		local text = s:GetText() or ""
		if cache.text ~= text or cache.w ~= w then
			cache.text, cache.w = text, w
			cache.lines, cache.total = WrapLines(text, font, titleFont, w)
		end
		return cache.lines, cache.total
	end

	local function CaretLine(lines, caret)
		for i, l in ipairs(lines) do
			local nextLine = lines[i + 1]
			if caret >= l.start and caret <= l.start + l.len and not (nextLine and nextLine.start == caret) then
				return l
			end
		end
		return lines[#lines]
	end

	e.Paint = function(s, w, h)
		local lines, total = Layout(s, w)
		local text = s:GetText() or ""
		local editing = s:HasFocus()
		if text == "" and not editing then
			draw.SimpleText(s.Placeholder, titleFont or font, 0, 0, C.sub)
			return
		end
		-- рядок із кареткою завжди на екрані, поки її рухають
		local caret = isfunction(s.GetCaretPos) and (s:GetCaretPos() or 0) or 0
		local cl = CaretLine(lines, caret)
		if cl and caret ~= s.LastCaret then
			s.LastCaret = caret
			if cl.y < s.ScrollY then s.ScrollY = cl.y end
			if cl.y + cl.h > s.ScrollY + h then s.ScrollY = cl.y + cl.h - h end
		end
		s.ScrollY = math.Clamp(s.ScrollY, 0, math.max(0, total - h))
		for _, l in ipairs(lines) do
			local y = l.y - s.ScrollY
			if y + l.h > 0 and y < h then draw.SimpleText(l.text, l.font, 0, y, C.text) end
		end
		if editing and cl and math.floor(RealTime() * 2) % 2 == 0 then
			surface.SetFont(cl.font)
			local cx = surface.GetTextSize(USub(cl.text, 1, caret - cl.start))
			surface.SetDrawColor(caretCol or C.accent)
			surface.DrawRect(cx, cl.y - s.ScrollY, math.max(2, S(2)), cl.h - S(2))
		end
	end

	e.OnZPHWheel = function(s, dir)
		local _, total = Layout(s, s:GetWide())
		s.ScrollY = math.Clamp(s.ScrollY + dir * S(44), 0, math.max(0, total - s:GetTall()))
		return true
	end

	-- натискання ставить каретку туди, куди вказує курсор телефона
	e.ZPH_OnTap = function(s)
		local mx, my = s:CursorPos()
		local lines = Layout(s, s:GetWide())
		my = my + s.ScrollY
		local target = lines[#lines]
		for _, l in ipairs(lines) do
			if my < l.y + l.h then target = l break end
		end
		if not target then return end
		surface.SetFont(target.font)
		local pos = target.len
		for k = 0, target.len do
			if surface.GetTextSize(USub(target.text, 1, k)) >= mx then
				pos = k
				break
			end
		end
		s:SetCaretPos(target.start + pos)
	end
	return e
end

-- ===== Дзвінок будильника й таймера: чути лише гравцеві =====
local ALARM = "sound/zph/alarm.wav"
local RING_MAX = 60

function ZPH.StopRing()
	local r = ZPH.Ringing
	ZPH.Ringing = nil
	if not r then return end
	r.stopped = true
	if IsValid(r.ch) then r.ch:Stop() end
	if IsValid(ZPH.Screen) and IsValid(ZPH.Screen.RingOverlay) then ZPH.Screen.RingOverlay:Remove() end
end

function ZPH.Ring(title, sub, onSnooze)
	ZPH.StopRing()
	local r = { title = title, sub = sub, onSnooze = onSnooze, t0 = RealTime() }
	ZPH.Ringing = r
	sound.PlayFile(ALARM, "noblock noplay", function(ch)
		if not IsValid(ch) then
			r.fallback = true
			return
		end
		if r.stopped then ch:Stop() return end
		r.ch = ch
		ch:EnableLooping(true)
		ch:SetVolume(math.Clamp((ZPH.Volume or 70) / 100, 0.3, 1))
		ch:Play()
	end)
end

local function BuildRingOverlay(scr, r)
	local ov = vgui.Create("DPanel", scr)
	scr.RingOverlay = ov
	ov:SetSize(scr:GetWide(), scr:GetTall())
	ov:SetZPos(800)
	ov.ZPH_NoSwipe = true
	ov.OnMousePressed = UI.Nop
	ov.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, S(2), { fresh = true, noShadow = true, tint = Color(0, 0, 0, 130), rim = Color(0, 0, 0, 0), solid = Color(0, 0, 0, 225) })
		draw.SimpleText(UI.Trunc(r.title, "ZPH.lg", w - S(40)), "ZPH.lg", w / 2, h * 0.22, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(os.date("%H:%M"), "ZPH.clock", w / 2, h * 0.33, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if r.sub and r.sub ~= "" then
			draw.SimpleText(UI.Trunc(r.sub, "ZPH.md", w - S(40)), "ZPH.md", w / 2, h * 0.42, Color(235, 235, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	local y = ov:GetTall() - S(250)
	if r.onSnooze then
		local snooze = UI.Button(ov, "Snooze", function()
			local fn = r.onSnooze
			ZPH.StopRing()
			fn()
		end, Color(255, 159, 10), "ZPH.title")
		snooze:SetPos(S(36), y)
		snooze:SetSize(ov:GetWide() - S(72), S(64))
		snooze.Radius = S(32)
		y = y + S(80)
	end
	local stop = UI.Button(ov, "Stop", function() ZPH.StopRing() end, Color(99, 99, 102), "ZPH.title")
	stop:SetPos(S(36), y)
	stop:SetSize(ov:GetWide() - S(72), S(64))
	stop.Radius = S(32)
	ov.ZPH_Label = "RingOverlay"
end

hook.Add("Think", "ZPH_RingThink", function()
	local r = ZPH.Ringing
	if not r then return end
	if RealTime() - r.t0 > RING_MAX then ZPH.StopRing() return end
	if r.fallback and RealTime() >= (r.nextBeep or 0) then
		r.nextBeep = RealTime() + 1.2
		surface.PlaySound("zph/msg_in.wav")
	end
	local scr = ZPH.Screen
	if IsValid(scr) and IsValid(ZPH.Phone) and not IsValid(scr.RingOverlay) then BuildRingOverlay(scr, r) end
end)

-- телефон у кишені: нагадуємо, що будильник дзвонить і як його вимкнути
hook.Add("HUDPaint", "ZPH_RingHud", function()
	local r = ZPH.Ringing
	if not r or IsValid(ZPH.Phone) then return end
	local text = r.title .. " - open your phone to stop it"
	surface.SetFont("Trebuchet24")
	local tw = surface.GetTextSize(text)
	local w, x = tw + 48, ScrW() / 2
	local pulse = 180 + 60 * math.sin(RealTime() * 6)
	draw.RoundedBox(20, x - w / 2, 60, w, 44, Color(20, 20, 22, 230))
	draw.SimpleText(text, "Trebuchet24", x, 82, Color(255, 159, 10, pulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

concommand.Add("zph_alarm_stop", function() ZPH.StopRing() end)

