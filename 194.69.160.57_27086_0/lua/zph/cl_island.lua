-- oink.industries
-- lua source: lua/zph/cl_island.lua
-- Dynamic Island: живі активності (дзвінок, запис відео, таймер, секундомір, музика), короткі події
-- (Focus, авіарежим, брелок) і розгорнутий вигляд по тапу з кнопками.
-- Малюється поверх усього екрана (scr.PaintOver у cl_phone), тапи ловить невидима кнопка на місці острівця.
-- Посередині острівця на 13 Pro і 18 Pro Max лежить виріз моделі, тому вміст стиснутого вигляду йде по боках.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local I = ZPH.Island or {}
ZPH.Island = I
I.st = I.st or {}

local GREEN, RED, ORANGE, PURPLE = Color(48, 209, 88), Color(255, 69, 58), Color(255, 159, 10), Color(175, 82, 222)
local DIM = Color(152, 152, 160)
local BTN_DARK = Color(58, 58, 62)
local BLACK = Color(0, 0, 0)

-- Пружина: трохи перелітає і сідає, як острівець iOS
local STIFF, DAMP = 300, 0.6
local function Spring(key, target, dt)
	local st = I.st
	local x, v = st[key], st[key .. "v"] or 0
	if not x then
		st[key], st[key .. "v"] = target, 0
		return target
	end
	local c = 2 * math.sqrt(STIFF) * DAMP
	-- дрібні кроки: на низькому FPS пружина не розгойдується
	local steps = math.min(12, math.max(1, math.ceil(dt * 240)))
	local h = dt / steps
	for _ = 1, steps do
		v = v + (STIFF * (target - x) - c * v) * h
		x = x + v * h
	end
	st[key], st[key .. "v"] = x, v
	return x
end

local function FmtClock(t)
	t = math.max(0, math.floor(t))
	local h = math.floor(t / 3600)
	if h > 0 then return string.format("%d:%02d:%02d", h, math.floor(t % 3600 / 60), t % 60) end
	return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

-- ===== Джерела =====
local function TimerLeft(tm)
	if tm.state == "run" then return math.max(0, tm.endAt - RealTime()) end
	return tm.left or 0
end

local function StopwatchTime(sw)
	return (sw.base or 0) + (sw.running and (RealTime() - (sw.started or RealTime())) or 0)
end

-- Музику на паузі острівець тримає хвилину, далі ховає
local MUSIC_PAUSED_KEEP = 60

local function Activity()
	local v = ZPH.Voice
	if v and v.state and v.state ~= "idle" then return "call" end
	local ce = ZPH.CamEngine
	if ce and ce.Cam and ce.Cam.rec then return "rec" end
	local D = ZPH.ClockData
	if D and D.timer and (D.timer.state == "run" or D.timer.state == "pause") then return "timer" end
	local M = ZPH.Music
	if M and M.track then
		if M.state == "playing" or M.state == "loading" then
			I.musicSeen = RealTime()
			return "music"
		end
		if M.state == "paused" and RealTime() - (I.musicSeen or 0) < MUSIC_PAUSED_KEEP then return "music" end
	end
	if D and D.stopwatch and D.stopwatch.running then return "stopwatch" end
end

-- Коротка подія: значок зліва, текст справа
function ZPH.IslandFlash(icon, text, col, dur)
	I.flash = { icon = icon, text = text, col = col or color_white, t0 = RealTime(), dur = dur or 2.2 }
end

function ZPH.IslandFlashCtl(key, value)
	if key == "focus" then
		ZPH.IslandFlash("moon", value and "Focus On" or "Focus Off", value and PURPLE or DIM)
	elseif key == "air" then
		ZPH.IslandFlash("airplane", value and "Airplane On" or "Airplane Off", value and ORANGE or DIM)
	end
end

-- ===== Еквалайзер: справжній спектр пісні, що грає =====
local fft = {}
local bars = { 0.2, 0.2, 0.2, 0.2, 0.2 }
local BANDS = { { 1, 2 }, { 3, 6 }, { 7, 14 }, { 15, 30 }, { 31, 60 } }
local function UpdateBars(dt)
	local M = ZPH.Music
	local live = M and M.state == "playing" and IsValid(M.ch)
	local n = live and M.ch:FFT(fft, FFT_256) or 0
	for i, b in ipairs(BANDS) do
		local want = 0.14
		if n > 0 then
			local sum = 0
			for k = b[1], math.min(b[2], n) do sum = sum + (fft[k] or 0) end
			-- високі частоти тихіші: підсилюємо їх, щоб усі стовпчики рухались
			want = math.Clamp(math.sqrt(sum / (b[2] - b[1] + 1)) * (2.2 + i * 0.9), 0.14, 1)
		elseif M and (M.state == "loading" or M.state == "playing") then
			-- спектра ще немає (потік вантажиться): стовпчики просто "дихають"
			local t = RealTime()
			want = 0.35 + 0.3 * math.abs(math.sin(t * (3.1 + i * 0.7) + i * 1.9)) * (0.6 + 0.4 * math.sin(t * 1.3 + i))
		end
		-- швидко вгору, повільно вниз
		local k = want > bars[i] and 1 - math.exp(-dt * 30) or 1 - math.exp(-dt * 9)
		bars[i] = bars[i] + (want - bars[i]) * k
	end
end

local function DrawBars(cx, cy, hMax, col, alpha)
	local bw, gap = math.max(2, S(3)), S(2.5)
	local total = #bars * bw + (#bars - 1) * gap
	local x = cx - total / 2
	for i, v in ipairs(bars) do
		local bh = math.max(bw, hMax * v)
		draw.RoundedBox(bw / 2, x + (i - 1) * (bw + gap), cy - bh / 2, bw, bh, Color(col.r, col.g, col.b, alpha))
	end
end

local function Art(x, y, s, r)
	local M = ZPH.Music
	if M and M.DrawArt then
		M.DrawArt(M.track, x, y, s, r)
	else
		draw.RoundedBox(r, x, y, s, s, Color(255, 45, 85))
	end
end

local function ArtColor()
	local M = ZPH.Music
	if M and M.ArtColors then
		local a = M.ArtColors(M.track)
		if a then return a[1] end
	end
	return Color(255, 45, 85)
end

-- ===== Розміри =====
local REST_W, REST_H = 124, 34
-- стиснутий вміщається між вирізом і значками сигналу; подія коротка і може їх накрити, як на iOS
local COMPACT_W, FLASH_W = 228, 340

local function ExpandedH(kind)
	if kind == "music" then return 210 end
	if kind == "call" then return 150 end
	return 140
end

-- ===== Розгорнутий вигляд: кнопки записуються в зони і перевіряються на тап =====
local zones = {}
local function Zone(x, y, w, h, fn)
	zones[#zones + 1] = { x, y, x + w, y + h, fn }
end

local function RoundBtn(cx, cy, r, bg, icon, iconCol, fn, a)
	UI.Circle(cx, cy, r, Color(bg.r, bg.g, bg.b, (bg.a or 255) * a / 255), 28)
	UI.Icon(icon, cx, cy, r * 0.9, Color(iconCol.r, iconCol.g, iconCol.b, a), math.max(2, r * 0.13))
	Zone(cx - r - S(6), cy - r - S(6), r * 2 + S(12), r * 2 + S(12), fn)
end

local function OpenApp(id)
	I.expanded = nil
	if ZPH.OpenApp and ZPH.Apps[id] then ZPH.OpenApp(id) end
end

local Expanded = {}

Expanded.music = function(x, y, w, h, a)
	local M = ZPH.Music
	local white = Color(255, 255, 255, a)
	local top = y + S(54)
	local art = S(56)
	Art(x + S(20), top, art, S(12))
	local tx = x + S(20) + art + S(14)
	draw.SimpleText(UI.Trunc(M.track and M.track.title or "Not Playing", "ZPH.mdb", w - art - S(110)), "ZPH.mdb", tx, top + S(17), white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local sub = M.state == "loading" and "Loading…" or (M.track and M.track.artist or "")
	draw.SimpleText(UI.Trunc(sub, "ZPH.sm", w - art - S(110)), "ZPH.sm", tx, top + S(40), Color(DIM.r, DIM.g, DIM.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	DrawBars(x + w - S(38), top + S(28), S(26), ArtColor(), a)

	-- смуга програвання
	local pos, len = 0, 0
	if M.Time then pos, len = M.Time() end
	local by = top + art + S(20)
	local bx, bw = x + S(66), w - S(132)
	draw.RoundedBox(S(3), bx, by - S(3), bw, S(6), Color(255, 255, 255, 50 * a / 255))
	local k = len > 0 and math.Clamp(pos / len, 0, 1) or 0
	if k > 0 then draw.RoundedBox(S(3), bx, by - S(3), math.max(S(6), bw * k), S(6), white) end
	draw.SimpleText(FmtClock(pos), "ZPH.cap", bx - S(10), by, Color(DIM.r, DIM.g, DIM.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(len > 0 and ("-" .. FmtClock(len - pos)) or "--:--", "ZPH.cap", bx + bw + S(10), by, Color(DIM.r, DIM.g, DIM.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	-- перемотка тапом по смузі
	Zone(bx, by - S(12), bw, S(24), function(cx)
		if len > 0 and M.Seek then M.Seek((cx - bx) / bw * len) end
	end)

	local cy = by + S(40)
	local cx = x + w / 2
	local function Ctl(icon, ox, size, fn)
		UI.Icon(icon, cx + ox, cy, size, white, math.max(2, size * 0.12))
		Zone(cx + ox - S(30), cy - S(24), S(60), S(48), fn)
	end
	Ctl("prev", -S(86), S(30), function() if M.Prev then M.Prev() end end)
	Ctl(M.state == "playing" and "pause" or "play", 0, S(36), function() if M.Toggle then M.Toggle() end end)
	Ctl("next", S(86), S(30), function() if M.Next then M.Next() end end)
end

Expanded.timer = function(x, y, w, h, a)
	local tm = ZPH.ClockData.timer
	local left = TimerLeft(tm)
	local k = (tm.total or 0) > 0 and left / tm.total or 0
	local cy = y + S(88)
	local ox = x + S(46)
	UI.Ring(ox, cy, S(26), S(5), Color(ORANGE.r, ORANGE.g, ORANGE.b, 60 * a / 255), 0, 360, 40)
	if k > 0 then UI.Ring(ox, cy, S(26), S(5), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), -90, -90 + 360 * k, 40) end
	draw.SimpleText("Timer", "ZPH.sm", x + S(86), cy - S(16), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(FmtClock(math.ceil(left)), "ZPH.xl", x + S(85), cy + S(12), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local paused = tm.state == "pause"
	RoundBtn(x + w - S(108), cy, S(24), Color(ORANGE.r, ORANGE.g, ORANGE.b, 70), paused and "play" or "pause", ORANGE, function()
		if tm.state == "run" then
			tm.left = TimerLeft(tm)
			tm.state = "pause"
		elseif tm.state == "pause" then
			tm.endAt = RealTime() + (tm.left or 0)
			tm.state = "run"
		end
	end, a)
	RoundBtn(x + w - S(48), cy, S(24), BTN_DARK, "close", color_white, function()
		tm.state = "idle"
		I.expanded = nil
	end, a)
end

Expanded.stopwatch = function(x, y, w, h, a)
	local sw = ZPH.ClockData.stopwatch
	local t = StopwatchTime(sw)
	local cy = y + S(88)
	UI.Icon("stopwatch", x + S(46), cy, S(40), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), S(3))
	draw.SimpleText("Stopwatch", "ZPH.sm", x + S(86), cy - S(16), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(string.format("%s.%d", FmtClock(t), math.floor(t * 10) % 10), "ZPH.xl", x + S(85), cy + S(12), Color(255, 255, 255, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	RoundBtn(x + w - S(48), cy, S(24), Color(RED.r, RED.g, RED.b, 70), "pause", RED, function()
		sw.base = StopwatchTime(sw)
		sw.running = false
		I.expanded = nil
	end, a)
end

Expanded.call = function(x, y, w, h, a)
	local v = ZPH.Voice
	local cy = y + S(92)
	local peer = IsValid(v.peer) and v.peer:Nick() or "Player"
	UI.Avatar(x + S(48), cy, S(26), peer)
	local status
	if v.state == "active" then
		status = FmtClock(CurTime() - (v.started or CurTime()))
	else
		status = (v.state == "connecting" and "Connecting" or "Calling") .. string.rep(".", math.floor(RealTime() * 3) % 4)
	end
	draw.SimpleText(UI.Trunc(peer, "ZPH.mdb", w - S(220)), "ZPH.mdb", x + S(88), cy - S(12), Color(255, 255, 255, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText((v.video and "FaceTime · " or "") .. status, "ZPH.sm", x + S(88), cy + S(13), Color(GREEN.r, GREEN.g, GREEN.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	RoundBtn(x + w - S(48), cy, S(26), RED, "phone", color_white, function()
		if ZPH.EndVoiceCall then ZPH.EndVoiceCall() end
		I.expanded = nil
	end, a)
end

Expanded.rec = function(x, y, w, h, a)
	local rec = ZPH.CamEngine.Cam.rec
	local cy = y + S(88)
	local pulse = 0.55 + 0.45 * math.abs(math.sin(RealTime() * 3))
	UI.Circle(x + S(46), cy, S(14), Color(RED.r, RED.g, RED.b, a * pulse), 24)
	draw.SimpleText("Recording", "ZPH.sm", x + S(76), cy - S(16), Color(RED.r, RED.g, RED.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(FmtClock(RealTime() - (rec and rec.started or RealTime())), "ZPH.xl", x + S(75), cy + S(12), Color(255, 255, 255, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	RoundBtn(x + w - S(48), cy, S(24), BTN_DARK, "camera", color_white, function() OpenApp("camera") end, a)
end

local APP_OF = { music = "music", timer = "clock", stopwatch = "clock", call = "dialer", rec = "camera" }

-- ===== Стиснутий вигляд: значок зліва, значення справа =====
local function Compact(kind, x, y, w, h, a)
	local lx, rx, cy = x + S(20), x + w - S(13), y + h / 2
	if kind == "music" then
		Art(lx - S(11), cy - S(11), S(22), S(6))
		DrawBars(rx - S(10), cy, S(16), ArtColor(), a)
	elseif kind == "timer" then
		local tm = ZPH.ClockData.timer
		local left = TimerLeft(tm)
		local k = (tm.total or 0) > 0 and left / tm.total or 0
		UI.Ring(lx, cy, S(10), S(3), Color(ORANGE.r, ORANGE.g, ORANGE.b, 70 * a / 255), 0, 360, 24)
		if k > 0 then UI.Ring(lx, cy, S(10), S(3), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), -90, -90 + 360 * k, 24) end
		draw.SimpleText(FmtClock(math.ceil(left)), "ZPH.isl", rx, cy, Color(ORANGE.r, ORANGE.g, ORANGE.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif kind == "stopwatch" then
		UI.Icon("stopwatch", lx, cy, S(20), Color(ORANGE.r, ORANGE.g, ORANGE.b, a), S(2))
		draw.SimpleText(FmtClock(StopwatchTime(ZPH.ClockData.stopwatch)), "ZPH.isl", rx, cy, Color(ORANGE.r, ORANGE.g, ORANGE.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif kind == "call" then
		local v = ZPH.Voice
		UI.Icon("phone", lx, cy, S(18), Color(GREEN.r, GREEN.g, GREEN.b, a), S(2))
		local txt = v.state == "active" and FmtClock(CurTime() - (v.started or CurTime())) or string.rep("·", 1 + math.floor(RealTime() * 3) % 3)
		draw.SimpleText(txt, "ZPH.isl", rx, cy, Color(GREEN.r, GREEN.g, GREEN.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif kind == "rec" then
		local rec = ZPH.CamEngine.Cam.rec
		local pulse = 0.5 + 0.5 * math.abs(math.sin(RealTime() * 3))
		UI.Circle(lx, cy, S(6), Color(RED.r, RED.g, RED.b, a * pulse), 16)
		draw.SimpleText(FmtClock(RealTime() - (rec and rec.started or RealTime())), "ZPH.isl", rx, cy, Color(RED.r, RED.g, RED.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function Flash(f, x, y, w, h, a)
	local cy = y + h / 2
	if ZPH.CtlIcon and (f.icon == "moon" or f.icon == "airplane" or f.icon == "flashlight") then
		ZPH.CtlIcon(f.icon, x + S(26), cy, S(20), Color(f.col.r, f.col.g, f.col.b, a))
	else
		UI.Icon(f.icon, x + S(26), cy, S(20), Color(f.col.r, f.col.g, f.col.b, a), S(2))
	end
	draw.SimpleText(f.text, "ZPH.xs", x + w - S(20), cy, Color(f.col.r, f.col.g, f.col.b, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- ===== Сповіщення (стара велика пігулка) =====
local function KindColor(k)
	if k == "ok" then return C.green end
	if k == "err" then return C.red end
	if k == "warn" then return C.orange end
	return C.accent2
end

local function Notif(n, x, y, w, h, a)
	if n.kind == "err" or n.kind == "warn" then
		UI.Icon("warning", x + S(28), y + h / 2, S(17), KindColor(n.kind), S(2))
	else
		UI.Circle(x + S(28), y + h / 2, S(7), KindColor(n.kind), 16)
	end
	draw.SimpleText(UI.Trunc(n.text, "ZPH.mdb", w - S(80)), "ZPH.mdb", x + S(46), y + h / 2 - (n.sub ~= "" and S(10) or 0), Color(255, 255, 255, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if n.sub ~= "" then
		draw.SimpleText(UI.Trunc(n.sub, "ZPH.xs", w - S(80)), "ZPH.xs", x + S(46), y + h / 2 + S(12), Color(160, 175, 210, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

-- ===== Головне малювання =====
local EXPAND_IDLE = 7

function ZPH.DrawIsland(w, notif)
	local dt = math.min(FrameTime(), 0.05)
	local now = RealTime()
	local fold = ZPH.MyPhone and ZPH.MyPhone().fold
	local kind = Activity()
	if I.expanded and (I.expanded ~= kind or now - (I.touched or 0) > EXPAND_IDLE) then I.expanded = nil end
	local flash = I.flash
	if flash and now - flash.t0 > flash.dur then I.flash, flash = nil, nil end
	if kind == "music" then UpdateBars(dt) end

	-- що показуємо: розгорнутий > сповіщення > подія > активність > спокій
	local mode, tw, th, ty = "rest", S(REST_W), S(REST_H), S(12)
	if I.expanded then
		mode, tw, th = "expanded", w - S(24), S(ExpandedH(I.expanded))
	elseif notif then
		mode, tw, th, ty = "notif", S(330), S(64), S(64)
	elseif flash then
		mode, tw = "flash", S(FLASH_W)
	elseif kind then
		mode, tw = "compact", S(COMPACT_W)
	end
	-- у Duo немає вирізу: у спокої острівця немає зовсім
	local hidden = mode == "rest" and fold
	if hidden then tw, th = S(REST_W) * 0.6, S(REST_H) * 0.6 end

	local iw = Spring("w", tw, dt)
	local ih = Spring("h", th, dt)
	local iy = Spring("y", ty, dt)
	local ia = Spring("a", hidden and 0 or 1, dt)
	iw, ih = math.max(iw, S(20)), math.max(ih, S(14))
	local x = w / 2 - iw / 2
	I.rect = { x, iy, iw, ih }
	I.mode, I.kind = mode, kind

	if ia > 0.02 then
		draw.RoundedBox(math.min(ih / 2, S(mode == "expanded" and 44 or 40)), x, iy, iw, ih, Color(0, 0, 0, 255 * math.Clamp(ia, 0, 1)))
	end

	-- вміст з'являється, коли форма вже майже на місці
	local settle = math.Clamp(1 - (math.abs(iw - tw) + math.abs(ih - th)) / S(46), 0, 1)
	local a = math.floor(255 * settle * settle)
	zones = {}
	if a > 4 then
		if mode == "expanded" and Expanded[I.expanded] then
			Expanded[I.expanded](x, iy, iw, ih, a)
		elseif mode == "notif" then
			Notif(notif, x, iy, iw, ih, a)
		elseif mode == "flash" then
			Flash(flash, x, iy, iw, ih, a)
		elseif mode == "compact" then
			Compact(kind, x, iy, iw, ih, a)
		end
	end
	if mode == "rest" and not fold then
		-- об'єктив праворуч, як на справжньому острівці
		UI.Circle(x + iw - S(22), iy + ih / 2, S(6), Color(14, 18, 34), 14)
	end

	-- тап поза розгорнутим острівцем згортає його
	local held = ZPH.PressHeld == true
	if held and not I.prevHeld and I.expanded then
		local cx, cy = ZPH.Cur.x, ZPH.Cur.y
		if not (cx >= x and cx <= x + iw and cy >= iy and cy <= iy + ih) then I.expanded = nil end
	end
	I.prevHeld = held
	I.SyncHit(x, iy, iw, ih, mode)
end

-- ===== Невидима кнопка для тапів =====
local function Blocked()
	return (ZPH.CCIsOpen and ZPH.CCIsOpen()) or IsValid(ZPH.LockPanel) or IsValid(ZPH.LockSetupPanel) or IsValid(ZPH.GuidePanel)
end

function I.SyncHit(x, y, w, h, mode)
	local b = I.btn
	if not IsValid(b) then return end
	local on = (mode == "compact" or mode == "expanded") and not Blocked()
	if b:IsVisible() ~= on then b:SetVisible(on) end
	if not on then return end
	-- трохи ширша зона: острівець маленький, а палець неточний
	local pad = S(6)
	b:SetPos(math.floor(x - pad), math.floor(y - pad))
	b:SetSize(math.ceil(w + pad * 2), math.ceil(h + pad * 2))
end

function ZPH.IslandAttach(scr)
	-- свій шрифт: цифри мають уміститись між вирізом і значками сигналу
	surface.CreateFont("ZPH.isl", { font = "ZPH SF Text Semibold", size = S(15), weight = 400, extended = true, antialias = true })
	local b = vgui.Create("DButton", scr)
	b:SetText("")
	b:SetZPos(32000)
	b:SetVisible(false)
	b.ZPH_Label = "Island"
	b.Paint = UI.Nop
	b.DoClick = function()
		local kind = I.kind
		if not kind then return end
		I.touched = RealTime()
		if I.mode ~= "expanded" then
			I.expanded = kind
			UI.Click()
			return
		end
		local cx, cy = ZPH.Cur.x, ZPH.Cur.y
		for _, z in ipairs(zones) do
			if cx >= z[1] and cx <= z[3] and cy >= z[2] and cy <= z[4] then
				UI.Click()
				z[5](cx, cy)
				return
			end
		end
		-- тап по самому острівцю відкриває застосунок
		UI.Click()
		if kind == "call" and ZPH.Voice and ZPH.Voice.video then OpenApp("facetime") return end
		OpenApp(APP_OF[kind] or "music")
	end
	I.btn = b
	return b
end

