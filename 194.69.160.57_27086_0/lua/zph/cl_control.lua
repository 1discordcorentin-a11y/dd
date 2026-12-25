-- oink.industries
-- lua source: lua/zph/cl_control.lua
-- Control Center: шторка, яка витягується пальцем від верхнього краю екрана.
-- Працює: Wi-Fi зі списком мереж, авіарежим, стільниковий, Bluetooth, музика, Focus, яскравість, гучність,
-- великий екран, темна тема, ліхтарик, таймер, калькулятор, камера.
-- Авіарежим, або вимкнені разом Wi-Fi і стільниковий, вимикають дзвінки й надсилання повідомлень. Wi-Fi і Bluetooth самі по собі лише перемикачі телефона.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local WHITE_FILL = Color(255, 255, 255, 34)
local ACTIVE_TILE = Color(245, 245, 247)
local ORANGE, GREEN, BLUE = Color(255, 149, 0), Color(52, 199, 89), Color(0, 122, 255)
local OPEN_SPEED = 13
local COMMIT = 0.18 -- яка частина висоти екрана вирішує жест
local FLICK_TIME, FLICK_DIST = 0.3, 50
local CONNECT_TIME = 1.3

local DEFAULTS = { wifi = true, cell = true, bt = true, air = false, focus = false, net = 1 }
local cfg

local function Cfg()
	if cfg then return cfg end
	cfg = ZPH.Store.Load("control", {})
	for k, v in pairs(DEFAULTS) do
		if cfg[k] == nil then cfg[k] = v end
	end
	return cfg
end

local function SyncServer()
	local c = Cfg()
	ZPH.Send("ctl_state", { offline = c.air or not (c.wifi or c.cell) })
end

function ZPH.CtlGet(key) return Cfg()[key] end

function ZPH.CtlSet(key, value)
	local c = Cfg()
	c[key] = value
	if key == "air" then
		-- як на iPhone: авіарежим вимикає все, а після нього все повертається як було
		if value then
			c.before = { wifi = c.wifi, cell = c.cell, bt = c.bt }
			c.wifi, c.cell, c.bt = false, false, false
		elseif c.before then
			c.wifi, c.cell, c.bt = c.before.wifi, c.before.cell, c.before.bt
			c.before = nil
		end
	end
	ZPH.Store.Save("control", c)
	SyncServer()
	-- острівець коротко показує Focus і авіарежим, як iPhone показує беззвучний режим
	if ZPH.IslandFlashCtl then ZPH.IslandFlashCtl(key, value) end
end

hook.Add("InitPostEntity", "ZPH_CtlSync", function()
	timer.Simple(4, SyncServer)
end)

-- Мережі: як у тому телефоні, мережа належить карті. Другою йде мережа самого сервера.
local connectingUntil = 0

function ZPH.CtlNetworks()
	return { game.GetMap(), string.Trim(GetHostName() or "") ~= "" and GetHostName() or "Server" }
end

function ZPH.CtlConnecting()
	return RealTime() < connectingUntil
end

function ZPH.CtlConnect(i)
	Cfg().net = i
	connectingUntil = RealTime() + CONNECT_TIME
	if not Cfg().wifi then ZPH.CtlSet("wifi", true) else ZPH.Store.Save("control", Cfg()) end
end

function ZPH.CtlWifiName()
	local c = Cfg()
	if not c.wifi then return "Off" end
	if ZPH.CtlConnecting() then return "Connecting..." end
	return ZPH.CtlNetworks()[c.net] or ZPH.CtlNetworks()[1]
end

-- ===== Яскравість екрана телефона =====
local cv_bright = CreateClientConVar("zph_brightness", "100", true, false, "phone screen brightness, % (20-100)", 20, 100)

function ZPH.BrightnessGet() return cv_bright:GetFloat() end
function ZPH.BrightnessSet(v) RunConsoleCommand("zph_brightness", tostring(math.Clamp(math.Round(v), 20, 100))) end

-- Наскільки затемнити готовий кадр екрана
function ZPH.ScreenDim()
	return (100 - math.Clamp(cv_bright:GetFloat(), 20, 100)) / 100 * 255
end

-- ===== Значки =====
local mats = {}
local function Ico(name, cx, cy, size, col)
	local m = mats[name]
	if not m then
		m = Material("zph/cc/" .. name .. ".png", "smooth")
		mats[name] = m
	end
	surface.SetMaterial(m)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawTexturedRect(cx - size / 2, cy - size / 2, size, size)
end
ZPH.CtlIcon = Ico

-- ===== Шторка =====
local function Sheet() return ZPH.CCPanel end

function ZPH.CCIsOpen()
	return IsValid(ZPH.CCPanel)
end

local function ApplyXF(p)
	p.ZPH_XF = { s = 1, x = 0, y = (p.K - 1) * p:GetTall(), a = 1 }
end

function ZPH.CCClose()
	local p = Sheet()
	if IsValid(p) then
		p.Dragging = false
		p.Target = 0
	end
end

-- Абсолютна позиція на екрані телефона: курсор віртуальний
local function AbsY(p)
	local y = 0
	while IsValid(p) and p ~= ZPH.Screen do
		local _, py = p:GetPos()
		y = y + py
		p = p:GetParent()
	end
	return y
end

local function Button(parent, x, y, w, h, label, paint, click)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(x, y)
	b:SetSize(w, h)
	b.ZPH_Label = label
	b.Paint = paint
	b.DoClick = function(s)
		UI.Click()
		click(s)
	end
	return b
end

local function RoundToggle(parent, x, y, d, label, icon, col, get, click)
	Button(parent, x, y, d, d, label, function(s, w, h)
		local on = get()
		UI.Circle(w / 2, h / 2, w / 2, on and col or WHITE_FILL, 32)
		Ico(icon, w / 2, h / 2, w * 0.52, color_white)
		if s:IsDown() then UI.Circle(w / 2, h / 2, w / 2, Color(0, 0, 0, 50), 32) end
	end, click)
end

-- Квадратна плитка: увімкнена світла, значок темний
local function Tile(parent, x, y, u, label, icon, get, click)
	Button(parent, x, y, u, u, label, function(s, w, h)
		local on = get and get()
		draw.RoundedBox(S(22), 0, 0, w, h, on and ACTIVE_TILE or WHITE_FILL)
		local col = on and Color(20, 20, 24) or color_white
		if isfunction(icon) then
			icon(w / 2, h / 2, w * 0.42, col)
		else
			Ico(icon, w / 2, h / 2, w * 0.42, col)
		end
		if s:IsDown() then draw.RoundedBox(S(22), 0, 0, w, h, Color(0, 0, 0, 50)) end
	end, click)
end

local function VSlider(parent, x, y, w, h, label, icon, get, set)
	local p = vgui.Create("DPanel", parent)
	p:SetPos(x, y)
	p:SetSize(w, h)
	p.ZPH_Label = label
	p.ZPH_NoSwipe = true
	p.Paint = function(s, pw, ph)
		local r = S(22)
		draw.RoundedBox(r, 0, 0, pw, ph, WHITE_FILL)
		local fh = math.Clamp(get(), 0, 1) * ph
		if fh > 1 then draw.RoundedBox(math.min(r, fh / 2), 0, ph - fh, pw, fh, ACTIVE_TILE) end
		local iy = ph - pw / 2
		local col = fh > pw * 0.6 and Color(40, 40, 46) or color_white
		if isfunction(icon) then icon(pw / 2, iy, pw * 0.42, col) end
	end
	local function Apply(s, final)
		local v = 1 - (ZPH.Cur.y - AbsY(s)) / s:GetTall()
		set(math.Clamp(v, 0, 1), final)
	end
	p.OnMousePressed = function(s)
		s.Drag = true
		Apply(s, false)
	end
	p.OnMouseReleased = function(s)
		if s.Drag then Apply(s, true) end
		s.Drag = false
	end
	p.Think = function(s)
		if not s.Drag then return end
		if not input.IsMouseDown(MOUSE_LEFT) then
			Apply(s, true)
			s.Drag = false
			return
		end
		Apply(s, false)
	end
	return p
end

-- Шторка закривається, а застосунок відкривається під нею. На заблокованому телефоні спершу розблокування.
local function OpenFromCC(id)
	ZPH.CCClose()
	if ZPH.LockFinish then ZPH.LockFinish() end
	ZPH.OpenApp(id)
end

-- Список мереж всередині шторки
local function WifiMenu(sheet)
	if IsValid(sheet.WifiMenu) then sheet.WifiMenu:Remove() end
	local W, H = sheet:GetSize()
	local ov = vgui.Create("DPanel", sheet)
	sheet.WifiMenu = ov
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(50)
	ov.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 110)
		surface.DrawRect(0, 0, w, h)
	end
	ov.DoClick = function(s) s:Remove() end
	local cw = math.min(W - S(40), S(520))
	local nets = ZPH.CtlNetworks()
	local card = vgui.Create("DPanel", ov)
	local rowH = S(58)
	card:SetSize(cw, S(70) + #nets * rowH + S(64))
	card:SetPos((W - cw) / 2, S(120))
	card.OnMousePressed = UI.Nop
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(26), 0, 0, w, h, Color(40, 40, 46, 250))
		Ico("wifi", S(38), S(36), S(30), ZPH.CtlGet("wifi") and BLUE or color_white)
		draw.SimpleText("Wi-Fi", "ZPH.lg", S(62), S(36), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local t = UI.Toggle(card, ZPH.CtlGet("wifi"), function(v) ZPH.CtlSet("wifi", v) end)
	t:SetPos(cw - S(72), S(19))
	t.ZPH_Label = "WifiToggle"
	t.Think = function(s) s.On = ZPH.CtlGet("wifi") end
	for i, name in ipairs(nets) do
		Button(card, 0, S(70) + (i - 1) * rowH, cw, rowH, "net_" .. i, function(s, w, h)
			if not ZPH.CtlGet("wifi") then
				draw.SimpleText(UI.Trunc(name, "ZPH.md", w - S(120)), "ZPH.md", S(50), h / 2, Color(255, 255, 255, 90), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				return
			end
			if s:IsDown() then surface.SetDrawColor(255, 255, 255, 18) surface.DrawRect(0, 0, w, h) end
			if ZPH.CtlGet("net") == i then
				if ZPH.CtlConnecting() then
					UI.Ring(S(26), h / 2, S(9), S(2.5), color_white, RealTime() * 360 % 360, RealTime() * 360 % 360 + 260, 16)
				else
					UI.Icon("check", S(26), h / 2, S(18), color_white, S(2.5))
				end
			end
			draw.SimpleText(UI.Trunc(name, "ZPH.md", w - S(120)), "ZPH.md", S(50), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.Icon("lock", w - S(66), h / 2, S(15), Color(255, 255, 255, 170), S(2))
			Ico("wifi", w - S(34), h / 2, S(20), color_white)
		end, function()
			if ZPH.CtlGet("wifi") and ZPH.CtlGet("net") ~= i then ZPH.CtlConnect(i) end
		end)
	end
	Button(card, 0, card:GetTall() - S(58), cw, S(58), "WifiSettings", function(s, w, h)
		draw.SimpleText("Wi-Fi Settings", "ZPH.md", S(20), h / 2, Color(100, 170, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end, function() OpenFromCC("settings_wifi") end)
end

local function MusicModule(parent, x, y, size)
	local M = ZPH.Music
	local p = vgui.Create("DPanel", parent)
	p:SetPos(x, y)
	p:SetSize(size, size)
	p.Paint = function(s, w, h)
		draw.RoundedBox(S(26), 0, 0, w, h, WHITE_FILL)
		local t = M and M.track
		draw.SimpleText(UI.Trunc(t and t.title or "Not Playing", "ZPH.mdb", w - S(32)), "ZPH.mdb", S(16), S(38), color_white)
		if t and t.artist then draw.SimpleText(UI.Trunc(t.artist, "ZPH.sm", w - S(32)), "ZPH.sm", S(16), S(62), Color(255, 255, 255, 170)) end
	end
	Button(p, 0, 0, size, size * 0.55, "CCMusicOpen", UI.Nop, function() OpenFromCC("music") end)
	local d = size / 3.4
	local by = size - d - S(14)
	local function Ctrl(i, label, icon, fn)
		Button(p, S(8) + (i - 1) * ((size - S(16)) / 3), by, (size - S(16)) / 3, d, label, function(s, w, h)
			local name = isfunction(icon) and icon() or icon
			UI.Icon(name, w / 2, h / 2, S(26), M and M.track and color_white or Color(255, 255, 255, 90), S(2.5))
		end, function()
			if M and M.track then fn() end
		end)
	end
	Ctrl(1, "CCPrev", "prev", function() M.Prev() end)
	Ctrl(2, "CCPlay", function() return M and M.state == "playing" and "pause" or "play" end, function() M.Toggle() end)
	Ctrl(3, "CCNext", "next", function() M.Next() end)
end

local function Build()
	local scr = ZPH.Screen
	if not IsValid(scr) then return end
	if IsValid(ZPH.CCPanel) then ZPH.CCPanel:Remove() end
	local W, H = scr:GetSize()
	local ov = vgui.Create("DPanel", scr)
	ZPH.CCPanel = ov
	ov:SetPos(0, 0)
	ov:SetSize(W, H)
	ov:SetZPos(900)
	ov.ZPH_Theme = "dark"
	ov.K, ov.Target = 0, 1
	ApplyXF(ov)
	ov.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, 0, { fresh = true, noShadow = true, rim = Color(0, 0, 0, 0), tint = Color(10, 10, 16, 150), solid = Color(18, 18, 24, 240) })
		draw.RoundedBox(S(3), w / 2 - S(36), h - S(30), S(72), S(5), Color(255, 255, 255, 120))
	end
	-- порожнє місце закриває шторку
	ov.DoClick = function() ZPH.CCClose() end
	ov.Think = function(s)
		if s.Dragging then return end
		s.K = Lerp(1 - math.exp(-OPEN_SPEED * FrameTime()), s.K, s.Target)
		if math.abs(s.K - s.Target) < 0.004 then s.K = s.Target end
		ApplyXF(s)
		if s.K <= 0 and s.Target == 0 then
			s:Remove()
			ZPH.CCPanel = nil
		end
	end

	local cw = math.min(W - S(40), S(500))
	local gap = S(14)
	local u = (cw - gap * 3) / 4
	local big = u * 2 + gap
	local x0, y0 = (W - cw) / 2, S(92)
	local grid = vgui.Create("DPanel", ov)
	grid:SetPos(x0, y0)
	grid:SetSize(cw, big * 2 + u + gap * 2)
	grid.Paint = UI.Nop

	-- Зв'язок: чотири круглі кнопки і рядок мережі
	local net = vgui.Create("DPanel", grid)
	net:SetPos(0, 0)
	net:SetSize(big, big)
	net.Paint = function(s, w, h) draw.RoundedBox(S(26), 0, 0, w, h, WHITE_FILL) end
	local nameH = S(38)
	local d = math.min((big - nameH - S(30)) / 2, (big - S(30)) / 2)
	local m = (big - d * 2) / 3
	RoundToggle(net, m, S(10), d, "CCAir", "airplane", ORANGE, function() return ZPH.CtlGet("air") end, function() ZPH.CtlSet("air", not ZPH.CtlGet("air")) end)
	RoundToggle(net, m * 2 + d, S(10), d, "CCCell", "cell", GREEN, function() return ZPH.CtlGet("cell") end, function() ZPH.CtlSet("cell", not ZPH.CtlGet("cell")) end)
	RoundToggle(net, m, S(16) + d, d, "CCWifi", "wifi", BLUE, function() return ZPH.CtlGet("wifi") end, function() ZPH.CtlSet("wifi", not ZPH.CtlGet("wifi")) end)
	RoundToggle(net, m * 2 + d, S(16) + d, d, "CCBluetooth", "bluetooth", BLUE, function() return ZPH.CtlGet("bt") end, function() ZPH.CtlSet("bt", not ZPH.CtlGet("bt")) end)
	Button(net, S(8), big - nameH - S(4), big - S(16), nameH, "CCWifiName", function(s, w, h)
		draw.SimpleText(UI.Trunc(ZPH.CtlWifiName(), "ZPH.sm", w - S(26)), "ZPH.sm", w / 2 - S(6), h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.Line(w - S(12), h / 2 - S(5), w - S(7), h / 2, S(2), Color(255, 255, 255, 170))
		UI.Line(w - S(7), h / 2, w - S(12), h / 2 + S(5), S(2), Color(255, 255, 255, 170))
	end, function() WifiMenu(ov) end)

	MusicModule(grid, big + gap, 0, big)

	-- Focus широка, під нею великий екран і темна тема, праворуч повзунки
	local y1 = big + gap
	Button(grid, 0, y1, big, u, "CCFocus", function(s, w, h)
		local on = ZPH.CtlGet("focus")
		draw.RoundedBox(S(22), 0, 0, w, h, on and ACTIVE_TILE or WHITE_FILL)
		local col = on and Color(88, 86, 214) or color_white
		UI.Circle(h / 2, h / 2, h * 0.3, on and Color(88, 86, 214, 40) or Color(255, 255, 255, 30), 28)
		Ico("moon", h / 2, h / 2, h * 0.34, col)
		draw.SimpleText("Focus", "ZPH.mdb", h * 0.95, h / 2 - S(10), on and Color(20, 20, 24) or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(on and "On" or "Off", "ZPH.xs", h * 0.95, h / 2 + S(12), on and Color(70, 70, 76) or Color(255, 255, 255, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end, function() ZPH.CtlSet("focus", not ZPH.CtlGet("focus")) end)
	Tile(grid, 0, y1 + u + gap, u, "CCBig", "mirror", function() return ZPH.BigScreenOn() end, function() ZPH.SetBigScreen(not ZPH.BigScreenOn()) end)
	Tile(grid, u + gap, y1 + u + gap, u, "CCDark", "contrast", function() return UI.ThemeName() == "dark" end, function()
		RunConsoleCommand("zph_theme", UI.ThemeName() == "dark" and "0" or "1")
	end)
	VSlider(grid, big + gap, y1, u, big, "CCBright", function(cx, cy, size, col) UI.Icon("sun", cx, cy, size, col, S(2.2)) end, function()
		return (ZPH.BrightnessGet() - 20) / 80
	end, function(v) ZPH.BrightnessSet(20 + v * 80) end)
	VSlider(grid, big + gap + u + gap, y1, u, big, "CCVolume", function(cx, cy, size, col) UI.Icon("speaker", cx, cy, size, col, S(2.2)) end, function()
		return (ZPH.Volume or 70) / 100
	end, function(v, final)
		ZPH.Volume = math.Round(v * 100)
		if final then ZPH.Send("profile_set", { volume = ZPH.Volume }) end
	end)

	-- Нижній ряд
	local y2 = y1 + big + gap
	Tile(grid, 0, y2, u, "CCFlash", "flashlight", function()
		local lp = LocalPlayer()
		return IsValid(lp) and lp:FlashlightIsOn()
	end, function() RunConsoleCommand("impulse", "100") end)
	Tile(grid, u + gap, y2, u, "CCTimer", function(cx, cy, size, col) UI.Icon("timer", cx, cy, size, col, S(2.2)) end, nil, function() OpenFromCC("clock") end)
	Tile(grid, (u + gap) * 2, y2, u, "CCCalc", "calc", nil, function() OpenFromCC("calculator") end)
	Tile(grid, (u + gap) * 3, y2, u, "CCCamera", function(cx, cy, size, col) UI.Icon("camera", cx, cy, size, col, S(2.2)) end, nil, function() OpenFromCC("camera") end)
end

-- ===== Жест: край шторки йде за пальцем =====
function ZPH.CCDragStart(grabbedOpen)
	if not grabbedOpen then Build() end
	local p = Sheet()
	if not IsValid(p) then return end
	p.Dragging = true
	p.OpenedAtStart = grabbedOpen == true
	if ZPH.CloseKeyboard then ZPH.CloseKeyboard() end
end

-- moved: скільки пальцем пройдено вниз (мінус - угору)
function ZPH.CCDragMove(fingerY, moved)
	local p = Sheet()
	if not IsValid(p) then return end
	local H = p:GetTall()
	p.K = p.OpenedAtStart and math.Clamp(1 + moved / H, 0, 1) or math.Clamp(fingerY / H, 0, 1)
	ApplyXF(p)
end

function ZPH.CCDragEnd(moved, elapsed)
	local p = Sheet()
	if not IsValid(p) then return end
	p.Dragging = false
	local H = p:GetTall()
	local flick = elapsed < FLICK_TIME and math.abs(moved) > S(FLICK_DIST)
	if p.OpenedAtStart then
		p.Target = (moved < 0 and (flick or -moved > H * COMMIT)) and 0 or 1
	else
		p.Target = (moved > 0 and (flick or moved > H * COMMIT)) and 1 or 0
	end
end

