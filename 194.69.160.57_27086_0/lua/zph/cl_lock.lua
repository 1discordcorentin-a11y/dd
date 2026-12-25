-- oink.industries
-- lua source: lua/zph/cl_lock.lua
-- Блокування телефона. Перший запуск просить налаштувати Face ID і пароль, а далі телефон щоразу відкривається через Face ID:
-- замок відкривається сам, а на головний екран веде свайп угору. Без Face ID (вимикається в Settings) просить пароль.
-- Пароль лежить на комп'ютері гравця лише як хеш із сіллю. Забули: zph_lock_reset у консолі.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local BLUE = Color(0, 122, 255)
local GREEN = Color(52, 199, 89)
local CODE_LEN = 6
local KEEP_UNLOCKED = 1 -- телефон будується заново (складання Duo, нова модель): блокувати не треба
local SCAN_START, SCAN_END = 0.2, 0.85 -- коли Face ID починає і закінчує дивитись
local COMMIT_UP = 0.16
local SCAN_TIME = 2.4
local TICKS = 64

local cfg
local function Cfg()
	if not cfg then cfg = ZPH.Store.Load("lock", {}) end
	return cfg
end
local function Save() ZPH.Store.Save("lock", Cfg()) end

local function HashCode(code, salt)
	return util.SHA256(salt .. code)
end

local function SetCode(code)
	local c = Cfg()
	c.salt = util.SHA256(tostring(SysTime()) .. tostring(math.random()) .. tostring(os.time()))
	c.hash = HashCode(code, c.salt)
	Save()
end

local function CheckCode(code)
	local c = Cfg()
	return c.hash ~= nil and HashCode(code, c.salt or "") == c.hash
end

local unlocked, closedAt = false, nil

-- ===== Значки =====
local function FaceGlyph(cx, cy, s, col, t)
	t = t or math.max(2, s * 0.07)
	local a, b = s * 0.46, s * 0.26
	for _, q in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		local x, y = cx + q[1] * a, cy + q[2] * a
		UI.Line(x, y, x - q[1] * b, y, t, col)
		UI.Line(x, y, x, y - q[2] * b, t, col)
	end
	UI.Line(cx - s * 0.17, cy - s * 0.17, cx - s * 0.17, cy - s * 0.06, t, col)
	UI.Line(cx + s * 0.17, cy - s * 0.17, cx + s * 0.17, cy - s * 0.06, t, col)
	UI.Line(cx + s * 0.02, cy - s * 0.17, cx + s * 0.02, cy + s * 0.04, t, col)
	UI.Line(cx + s * 0.02, cy + s * 0.04, cx - s * 0.05, cy + s * 0.04, t, col)
	UI.Ring(cx, cy + s * 0.02, s * 0.21, t, col, 35, 145, 12)
end

-- k: 0 закрито, 1 відкрито
local function Padlock(cx, cy, k, col)
	local w, h = S(20), S(15)
	local top = cy - S(1)
	local r = S(6.5)
	local t = S(2.6)
	local sx, sy = cx + k * S(13), top - k * S(3)
	UI.Ring(sx, sy, r, t, col, 180, 360, 14)
	UI.Line(sx - r, sy, sx - r, top + S(2) - k * S(3), t, col)
	UI.Line(sx + r, sy, sx + r, top + S(2), t, col)
	draw.RoundedBox(S(3.5), cx - w / 2, top, w, h, col)
end

-- ===== Цифрова клавіатура =====
local LETTERS = { "", "ABC", "DEF", "GHI", "JKL", "MNO", "PQRS", "TUV", "WXYZ" }

local function Keypad(parent, W, H, onDigit)
	local d, gapX, gapY = S(78), S(26), S(14)
	local total = d * 3 + gapX * 2
	local x0 = (W - total) / 2
	local y0 = H - (d * 4 + gapY * 3) - S(70)
	local function Key(col, row, digit, letters)
		local b = vgui.Create("DButton", parent)
		b:SetText("")
		b:SetPos(x0 + (col - 1) * (d + gapX), y0 + (row - 1) * (d + gapY))
		b:SetSize(d, d)
		b.ZPH_Label = "key_" .. digit
		b.Paint = function(s, w, h)
			UI.Circle(w / 2, h / 2, w / 2, s:IsDown() and Color(255, 255, 255, 110) or Color(255, 255, 255, 38), 36)
			draw.SimpleText(digit, "ZPH.num", w / 2, letters ~= "" and h / 2 - S(8) or h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if letters ~= "" then draw.SimpleText(letters, "ZPH.tab", w / 2, h / 2 + S(22), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		end
		b.DoClick = function()
			UI.KeyClick()
			onDigit(digit)
		end
	end
	for i = 1, 9 do Key((i - 1) % 3 + 1, math.floor((i - 1) / 3) + 1, tostring(i), LETTERS[i]) end
	Key(2, 4, "0", "")
	return x0 + d * 2 + gapX * 2, y0 + (d + gapY) * 3, d
end

-- Екран введення пароля. opts: title, sub, onDone(code, screen), onCancel, z
local function CodeScreen(parent, opts)
	local W, H = parent:GetSize()
	local ov = vgui.Create("DPanel", parent)
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(opts.z or 960)
	ov.ZPH_Theme = "dark"
	ov.OnMousePressed = UI.Nop
	ov.Code = ""
	ov.Paint = function(s, w, h)
		if opts.wall then
			local wp = UI.Wallpapers[ZPH.Wallpaper or 1] or UI.Wallpapers[1]
			wp(w, h)
			surface.SetDrawColor(0, 0, 0, 150)
			surface.DrawRect(0, 0, w, h)
		else
			surface.SetDrawColor(0, 0, 0, 255)
			surface.DrawRect(0, 0, w, h)
		end
		draw.SimpleText(s.Title or opts.title, "ZPH.title", w / 2, S(150), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local sub = s.Sub or opts.sub
		if sub then
			for i, l in ipairs(UI.Wrap(sub, "ZPH.sm", w - S(70))) do
				draw.SimpleText(l, "ZPH.sm", w / 2, S(160) + i * S(22), s.Bad and Color(255, 110, 100) or Color(255, 255, 255, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		-- помилка трясе крапки, як на iPhone
		local shake = 0
		if s.ShakeAt then
			local t = RealTime() - s.ShakeAt
			if t < 0.4 then shake = math.sin(t * 40) * S(12) * (1 - t / 0.4) end
		end
		local gap, r = S(30), S(7)
		local x0 = w / 2 - gap * (CODE_LEN - 1) / 2 + shake
		for i = 1, CODE_LEN do
			local x = x0 + (i - 1) * gap
			if i <= #s.Code then
				UI.Circle(x, S(232), r, color_white, 20)
			else
				UI.Ring(x, S(232), r, S(1.6), color_white, 0, 360, 24)
			end
		end
	end
	function ov:Reset(title, sub, bad)
		self.Code = ""
		self.Title, self.Sub, self.Bad = title, sub, bad
		if bad then self.ShakeAt = RealTime() end
	end
	local bx, by, d = Keypad(ov, W, H, function(digit)
		if #ov.Code >= CODE_LEN then return end
		ov.Code = ov.Code .. digit
		if #ov.Code == CODE_LEN then
			local code = ov.Code
			-- остання крапка має встигнути намалюватись
			timer.Simple(0.14, function()
				if IsValid(ov) then opts.onDone(code, ov) end
			end)
		end
	end)
	local del = vgui.Create("DButton", ov)
	del:SetText("")
	del:SetPos(bx, by)
	del:SetSize(d, d)
	del.ZPH_Label = "key_delete"
	del.Paint = function(s, w, h)
		draw.SimpleText(#ov.Code > 0 and "Delete" or (opts.onCancel and "Cancel" or ""), "ZPH.md", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	del.DoClick = function()
		if #ov.Code > 0 then
			UI.KeyClick()
			ov.Code = string.sub(ov.Code, 1, -2)
		elseif opts.onCancel then
			UI.Click()
			opts.onCancel(ov)
		end
	end
	return ov
end

-- ===== Налаштування =====
local Setup = {}

local function SetupDone()
	if IsValid(ZPH.LockSetupPanel) then ZPH.LockSetupPanel:Remove() end
	ZPH.LockSetupPanel = nil
	local mode = Setup.mode
	Setup = {}
	unlocked = true
	if mode == "all" and ZPH.GuideOnOpen then ZPH.GuideOnOpen() end
end

local ShowStep

local function BasePanel()
	local scr = ZPH.Screen
	if IsValid(ZPH.LockSetupPanel) then ZPH.LockSetupPanel:Remove() end
	local W, H = scr:GetSize()
	local ov = vgui.Create("DPanel", scr)
	ZPH.LockSetupPanel = ov
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(950)
	ov.ZPH_Theme = "dark"
	ov.OnMousePressed = UI.Nop
	ov.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawRect(0, 0, w, h)
	end
	local cw = math.min(W - S(56), S(520))
	return ov, W, H, cw, (W - cw) / 2
end

local function BigButton(ov, cx, cw, H, text, fn, label)
	local b = UI.Button(ov, text, fn, BLUE)
	b:SetPos(cx, H - S(122))
	b:SetSize(cw, S(58))
	b.ZPH_Label = label or "LockNext"
	return b
end

local function Texts(ov, title, body, y)
	local t = vgui.Create("DPanel", ov)
	t:SetPos(0, y)
	t:SetSize(ov:GetWide(), S(190))
	t.Paint = function(s, w, h)
		draw.SimpleText(isfunction(title) and title() or title, "ZPH.large", w / 2, S(24), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local text = isfunction(body) and body() or body
		for i, l in ipairs(UI.Wrap(text, "ZPH.md", math.min(w - S(70), S(500)))) do
			draw.SimpleText(l, "ZPH.md", w / 2, S(40) + i * S(26), Color(255, 255, 255, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	return t
end

local function Later(ov, W)
	if Setup.mode == "all" then return end
	local b = vgui.Create("DButton", ov)
	b:SetText("")
	b:SetSize(S(100), S(40))
	b:SetPos(S(12), S(52))
	b.Paint = function(s, w, h) draw.SimpleText("Cancel", "ZPH.md", S(6), h / 2, BLUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	b.DoClick = function()
		UI.Click()
		SetupDone()
	end
end

-- Скан обличчя: кільце рисок заповнюється, як на iPhone
local function ScanStep(n)
	local ov, W, H, cw, cx = BasePanel()
	Later(ov, W)
	local t0 = RealTime()
	local order = {}
	for i = 1, TICKS do order[i] = (i * 23) % TICKS end -- не по колу, а вроздріб
	local done = false
	local go = BigButton(ov, cx, cw, H, "Continue", function()
		if not done then return end
		if n == 1 then ShowStep("scan2") else ShowStep("faceok") end
	end)
	go:SetEnabled(false)
	local art = vgui.Create("DPanel", ov)
	art:SetPos(0, S(150))
	art:SetSize(W, S(330))
	art.Paint = function(s, w, h)
		local k = math.Clamp((RealTime() - t0) / SCAN_TIME, 0, 1)
		local mx, my = w / 2, h / 2
		local r1, r2 = S(120), S(142)
		local lit = math.floor(k * TICKS)
		for i = 1, TICKS do
			local a = i / TICKS * math.pi * 2 - math.pi / 2
			local on = order[i] < lit
			UI.Line(mx + math.cos(a) * r1, my + math.sin(a) * r1, mx + math.cos(a) * r2, my + math.sin(a) * r2, S(3), on and GREEN or Color(90, 90, 96))
		end
		UI.Circle(mx, my, S(108), Color(26, 26, 30), 48)
		if k >= 1 then
			UI.Icon("check", mx, my, S(92), GREEN, S(8))
		else
			FaceGlyph(mx, my, S(120), Color(255, 255, 255, 200), S(5))
		end
	end
	go.Think = function(s)
		if not done and RealTime() - t0 >= SCAN_TIME then
			done = true
			s:SetEnabled(true)
		end
	end
	Texts(ov, function()
		if done then return n == 1 and "First Scan Complete" or "Second Scan Complete" end
		return n == 1 and "Position Your Face" or "One More Time"
	end, function()
		if done then return n == 1 and "Now move your head again to finish the second scan." or "Your face is saved." end
		return "Move your head slowly to complete the circle."
	end, S(490))
end

local function PassStep()
	if IsValid(ZPH.LockSetupPanel) then ZPH.LockSetupPanel:Remove() end
	local first
	local p
	p = CodeScreen(ZPH.Screen, {
		title = "Create a Passcode", sub = "Enter a six-digit passcode.", z = 950,
		onCancel = Setup.mode ~= "all" and function() SetupDone() end or nil,
		onDone = function(code, s)
			if not first then
				first = code
				s:Reset("Verify Passcode", "Enter the same passcode again.")
				return
			end
			if code ~= first then
				first = nil
				s:Reset("Create a Passcode", "Passcodes did not match. Try again.", true)
				return
			end
			SetCode(code)
			local c = Cfg()
			c.set, c.off = true, false
			Save()
			ShowStep("done")
		end,
	})
	ZPH.LockSetupPanel = p
end

function ShowStep(step)
	Setup.step = step
	if step == "intro" then
		local ov, W, H, cw, cx = BasePanel()
		Later(ov, W)
		local art = vgui.Create("DPanel", ov)
		art:SetPos(0, S(160))
		art:SetSize(W, S(240))
		art.Paint = function(s, w, h) FaceGlyph(w / 2, h / 2, S(170), color_white, S(7)) end
		Texts(ov, "Face ID", "Set up Face ID and a passcode. After that your iPhone opens when you look at it.", S(420))
		BigButton(ov, cx, cw, H, "Get Started", function() ShowStep("scan1") end)
	elseif step == "scan1" then
		ScanStep(1)
	elseif step == "scan2" then
		ScanStep(2)
	elseif step == "faceok" then
		local c = Cfg()
		c.face = true
		Save()
		if Setup.mode == "face" then
			ShowStep("done")
			return
		end
		local ov, W, H, cw, cx = BasePanel()
		local art = vgui.Create("DPanel", ov)
		art:SetPos(0, S(160))
		art:SetSize(W, S(240))
		art.Paint = function(s, w, h)
			FaceGlyph(w / 2, h / 2, S(170), GREEN, S(7))
		end
		Texts(ov, "Face ID Is Now Set Up", "Next, create a passcode. It protects Face ID settings.", S(420))
		BigButton(ov, cx, cw, H, "Continue", function() ShowStep("pass") end)
	elseif step == "pass" then
		PassStep()
	elseif step == "done" then
		local ov, W, H, cw, cx = BasePanel()
		local art = vgui.Create("DPanel", ov)
		art:SetPos(0, S(160))
		art:SetSize(W, S(240))
		art.Paint = function(s, w, h)
			UI.Circle(w / 2, h / 2, S(70), GREEN, 48)
			UI.Icon("check", w / 2, h / 2, S(76), color_white, S(7))
		end
		Texts(ov, "All Set", Setup.mode == "all" and "From now on your iPhone unlocks with Face ID. Swipe up from the lock screen to open it." or "Your settings are saved.", S(420))
		BigButton(ov, cx, cw, H, "Done", SetupDone)
	end
end

local function StartSetup(mode, step)
	Setup = { mode = mode }
	ShowStep(step)
end

-- ===== Екран блокування =====
local Lock

local function FinishLock()
	if IsValid(ZPH.LockPanel) then ZPH.LockPanel:Remove() end
	ZPH.LockPanel = nil
	if IsValid(ZPH.LockCodePanel) then ZPH.LockCodePanel:Remove() end
	ZPH.LockCodePanel = nil
	Lock = nil
	unlocked = true
	if ZPH.GuideOnOpen then ZPH.GuideOnOpen() end
end

local function AskCode()
	if IsValid(ZPH.LockCodePanel) then return end
	ZPH.LockCodePanel = CodeScreen(ZPH.Screen, {
		title = "Enter Passcode", wall = true, z = 760,
		onCancel = function(s)
			s:Remove()
			ZPH.LockCodePanel = nil
		end,
		onDone = function(code, s)
			if CheckCode(code) then
				FinishLock()
			else
				s:Reset("Enter Passcode", "Wrong passcode. Try again.", true)
			end
		end,
	})
end

local function BuildLock()
	local scr = ZPH.Screen
	if IsValid(ZPH.LockPanel) then ZPH.LockPanel:Remove() end
	local W, H = scr:GetSize()
	local ov = vgui.Create("DPanel", scr)
	ZPH.LockPanel = ov
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(750)
	ov.ZPH_Theme = "dark"
	ov.OnMousePressed = UI.Nop
	local c = Cfg()
	local useFace = not c.noface
	Lock = { t0 = RealTime(), ok = false, okAt = nil, up = 0, leaving = false }
	local L = Lock

	ov.Paint = function(s, w, h)
		local wp = UI.Wallpapers[ZPH.Wallpaper or 1] or UI.Wallpapers[1]
		wp(w, h)
		local now = RealTime()
		local scanning = useFace and not L.ok and now - L.t0 >= SCAN_START
		local k = 0
		if L.okAt then k = 1 - (1 - math.Clamp((now - L.okAt) / 0.28, 0, 1)) ^ 3 end
		if scanning then
			-- Face ID дивиться: значок дихає там, де стоїть замок
			local pulse = 0.72 + 0.28 * math.sin((now - L.t0) * 9)
			FaceGlyph(w / 2, S(74), S(30), Color(255, 255, 255, 255 * pulse), S(2.4))
		else
			Padlock(w / 2, S(68), k, color_white)
		end
		local date = os.date("%A, %B ") .. tonumber(os.date("%d"))
		draw.SimpleText(date, "ZPH.title", w / 2, S(122), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(os.date("%H:%M"), "ZPH.clock", w / 2, S(186), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local showHint = L.ok or not useFace
		if showHint and c.swipe ~= false or not useFace then
			local a = 150 + 90 * math.sin(now * 2.6)
			draw.SimpleText(useFace and "Swipe up to open" or "Swipe up to unlock", "ZPH.sm", w / 2, h - S(46), Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	ov.Think = function(s)
		local now = RealTime()
		if useFace and not L.ok and now - L.t0 >= SCAN_END then
			L.ok, L.okAt = true, now
			if c.swipe == false then L.leaving = true end
		end
		if L.leaving then
			L.up = L.up + FrameTime() * s:GetTall() * 3.2
			if L.up >= s:GetTall() then
				FinishLock()
				return
			end
		elseif not L.dragging and L.up > 0 then
			L.up = Lerp(1 - math.exp(-16 * FrameTime()), L.up, 0)
			if L.up < 1 then L.up = 0 end
		end
		s.ZPH_XF = L.up > 0 and { s = 1, x = 0, y = -L.up, a = 1 } or nil
	end

	-- Круглі кнопки внизу: ліхтарик і камера
	local d = S(60)
	local function Round(x, label, get, icon, click)
		local b = vgui.Create("DButton", ov)
		b:SetText("")
		b:SetPos(x, H - d - S(66))
		b:SetSize(d, d)
		b.ZPH_Label = label
		b.Paint = function(s, w, h)
			local on = get and get()
			UI.Circle(w / 2, h / 2, w / 2, on and Color(245, 245, 247) or Color(30, 30, 34, 170), 32)
			icon(w / 2, h / 2, w * 0.46, on and Color(20, 20, 24) or color_white)
		end
		b.DoClick = function()
			UI.Click()
			click()
		end
	end
	Round(S(46), "LockFlash", function()
		local lp = LocalPlayer()
		return IsValid(lp) and lp:FlashlightIsOn()
	end, function(cx, cy, size, col) ZPH.CtlIcon("flashlight", cx, cy, size, col) end, function() RunConsoleCommand("impulse", "100") end)
	Round(W - S(46) - d, "LockCamera", nil, function(cx, cy, size, col) UI.Icon("camera", cx, cy, size, col, S(2.2)) end, function()
		if not useFace then return end
		FinishLock()
		ZPH.OpenApp("camera")
	end)
end

-- Свайп угору на екрані блокування: cl_input кличе, коли палець рушив угору
function ZPH.LockDragStart()
	if Lock then Lock.dragging = true end
end
function ZPH.LockDragMove(up)
	if Lock and not Lock.leaving then Lock.up = math.max(0, up) end
end
function ZPH.LockDragEnd(up, elapsed)
	if not Lock then return end
	Lock.dragging = false
	local H = IsValid(ZPH.LockPanel) and ZPH.LockPanel:GetTall() or 1
	local commit = up > H * COMMIT_UP or (elapsed < 0.3 and up > S(50))
	if not commit then return end
	if Cfg().noface then
		Lock.up = 0
		AskCode()
		return
	end
	-- Face ID ще дивиться, а палець уже тягне: він устигає за цей час
	if not Lock.ok then Lock.ok, Lock.okAt = true, RealTime() end
	Lock.leaving = true
end

-- Зі шторки: таймер чи калькулятор на заблокованому телефоні
function ZPH.LockFinish()
	if IsValid(ZPH.LockPanel) then FinishLock() end
end

function ZPH.LockIsOn()
	return IsValid(ZPH.LockPanel)
end

-- Налаштування або пароль перекривають екран: жести під ними не діють
function ZPH.LockBlocksInput()
	return IsValid(ZPH.LockSetupPanel) or IsValid(ZPH.LockCodePanel)
end

-- Esc: перше налаштування закриває телефон і продовжиться наступного разу, решта скасовується
function ZPH.LockEsc()
	if IsValid(ZPH.LockCodePanel) then
		ZPH.LockCodePanel:Remove()
		ZPH.LockCodePanel = nil
		return true
	end
	if IsValid(ZPH.LockSetupPanel) and Setup.mode ~= "all" then
		SetupDone()
		return true
	end
	return false
end

-- ===== Відкриття і закриття телефона =====
function ZPH.LockOnOpen()
	local c = Cfg()
	if not c.set then
		-- продовжуємо з того кроку, де зупинились; пароль на цьому кроці вводиться заново
		StartSetup("all", Setup.mode == "all" and Setup.step or "intro")
		return
	end
	if Setup.mode then
		ShowStep(Setup.step or "intro")
		return
	end
	local keep = unlocked and closedAt and RealTime() - closedAt < KEEP_UNLOCKED
	if keep or c.off then
		unlocked = true
		if ZPH.GuideOnOpen then ZPH.GuideOnOpen() end
		return
	end
	unlocked = false
	BuildLock()
end

function ZPH.LockOnClose()
	closedAt = RealTime()
	Lock = nil
	ZPH.LockPanel, ZPH.LockSetupPanel, ZPH.LockCodePanel = nil, nil, nil
end

concommand.Add("zph_lock_reset", function()
	ZPH.Store.Save("lock", {})
	cfg = nil
	Setup = {}
	unlocked = false
	print("[ZPH] Face ID and passcode reset. They will be set up again when you open the phone.")
end)

-- ===== Settings > Face ID & Passcode =====
ZPH.RegisterApp("settings_faceid", {
	name = "Face ID & Passcode", icon = "settings", parent = "settings",
	build = function(root)
		UI.Header(root, "Face ID & Passcode", ZPH.AppBack)
		local scroll = UI.Scroll(root)
		scroll:Dock(FILL)
		scroll:DockMargin(S(16), S(4), S(16), S(6))
		local c = Cfg()

		local function Head(text)
			local l = UI.Label(scroll, text, "ZPH.xs", C.sub)
			l:Dock(TOP)
			l:SetTall(S(26))
			l:DockMargin(S(14), S(4), 0, 0)
		end

		local function Fill()
			scroll:Clear()
			if c.off then
				local g = UI.Group(scroll)
				UI.Row(g, { label = "Turn Passcode On", labelCol = C.accent, onClick = function() StartSetup("pass", "pass") end }).ZPH_Label = "LockTurnOn"
				UI.Caption(scroll, "The phone opens without unlocking.")
				return
			end
			Head("USE FACE ID FOR")
			local a = UI.Group(scroll)
			UI.Row(a, { label = "iPhone Unlock", toggle = not c.noface, onToggle = function(v)
				c.noface = not v
				Save()
			end })
			Head("LOCK SCREEN")
			local b = UI.Group(scroll)
			UI.Row(b, { label = "Swipe Up to Open", toggle = c.swipe ~= false, onToggle = function(v)
				c.swipe = v
				Save()
			end })
			UI.Caption(scroll, "Off: Face ID goes straight to the Home Screen.")
			local d = UI.Group(scroll)
			d:DockMargin(0, S(14), 0, S(14))
			UI.Row(d, { label = "Set Up Face ID Again", labelCol = C.accent, onClick = function() StartSetup("face", "intro") end }).ZPH_Label = "LockFaceAgain"
			local e = UI.Group(scroll)
			UI.Row(e, { label = "Change Passcode", labelCol = C.accent, onClick = function() StartSetup("pass", "pass") end }).ZPH_Label = "LockChange"
			UI.Row(e, { label = "Turn Passcode Off", labelCol = C.red, onClick = function()
				c.off = true
				Save()
				Fill()
			end }).ZPH_Label = "LockTurnOff"
			scroll:InvalidateLayout(true)
		end
		Fill()

		-- спершу пароль, як на iPhone
		if c.set and not c.off then
			local gate = CodeScreen(root, {
				title = "Enter Passcode", z = 100,
				onCancel = function() ZPH.AppBack() end,
				onDone = function(code, s)
					if CheckCode(code) then
						s:Remove()
					else
						s:Reset("Enter Passcode", "Wrong passcode. Try again.", true)
					end
				end,
			})
			gate.ZPH_Label = "LockGate"
		end
	end,
})

