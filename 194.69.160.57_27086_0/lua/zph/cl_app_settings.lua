-- oink.industries
-- lua source: lua/zph/cl_app_settings.lua
-- Параметри iPhone: згруповані списки і підрозділи. Гравець міняє своє, суперадмін ще й сервер.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- ===== Картки розділів налаштувань =====
local Set = {}
ZPH.SettingsKit = Set

function Set.Section(scroll, text)
	return ZPH.AppKit.Section(scroll, text)
end

function Set.InfoCard(scroll, title, sub)
	local card = UI.Card(scroll, S(88))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		draw.SimpleText(UI.Trunc(title, "ZPH.md", w - S(36)), "ZPH.md", S(18), S(16), C.text)
		draw.SimpleText(UI.Trunc(sub, "ZPH.xs", w - S(36)), "ZPH.xs", S(18), S(50), C.sub)
	end
end

-- Назва, необов'язковий підпис і перемикач із кількох пунктів. right: текст праворуч (функція, бо він може мінятися).
function Set.SegmentCard(scroll, label, opts, cur, fn, hint, right)
	local card = UI.Card(scroll, hint and S(136) or S(112))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		draw.SimpleText(UI.Trunc(label, "ZPH.md", w - S(120)), "ZPH.md", S(18), S(14), C.text)
		if hint then draw.SimpleText(UI.Trunc(hint, "ZPH.xs", w - S(36)), "ZPH.xs", S(18), S(44), C.sub) end
		if right then
			local text, col = right()
			if text then draw.SimpleText(text, "ZPH.sm", w - S(18), S(16), col or C.sub, TEXT_ALIGN_RIGHT) end
		end
	end
	local seg = UI.Segment(card, opts, cur, fn)
	seg.PerformLayout = function(s) s:SetPos(S(14), card:GetTall() - S(60)) s:SetSize(card:GetWide() - S(28), S(46)) end
	card.Seg = seg
	return card
end

-- Перемикач у власній групі; hint - дрібний текст під назвою
function Set.Switch(scroll, label, on, fn, hint)
	local g = UI.Group(scroll)
	g:DockMargin(0, 0, 0, S(16))
	UI.Row(g, { label = label, sub = hint, toggle = on, onToggle = fn, reserve = S(92) })
	return g
end

-- Параметр гравця: convar 0 / 1. Варіанти "Off" і "On" стають звичайним перемикачем iOS.
function Set.ConVarCard(scroll, label, convar, opts, hint)
	local cv = GetConVar(convar)
	local on = cv and cv:GetBool() or false
	if opts[1] == "Off" and opts[2] == "On" then
		return Set.Switch(scroll, label, on, function(v)
			RunConsoleCommand(convar, v and "1" or "0")
		end, hint)
	end
	return Set.SegmentCard(scroll, label, opts, on and 2 or 1, function(i)
		RunConsoleCommand(convar, i == 2 and "1" or "0")
	end, hint)
end

-- ===== Картинки в налаштуваннях =====
-- Варіанти з малюнками й кружком вибору внизу, як Light / Dark на iPhone. opts = { { label, draw(x, y, w, h), ratio }, ... }
function Set.PictureCard(scroll, title, opts, cur, fn, tall, hint)
	local top = title and S(hint and 70 or 46) or S(14)
	local card = UI.Card(scroll, (tall or S(250)) + S(12) + top)
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.Cur = cur
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		if title then draw.SimpleText(title, "ZPH.md", S(18), S(14), C.text) end
		if hint then draw.SimpleText(UI.Trunc(hint, "ZPH.xs", w - S(36)), "ZPH.xs", S(18), S(44), C.sub) end
	end
	for i, o in ipairs(opts) do
		local b = vgui.Create("DButton", card)
		b:SetText("")
		b.ZPH_Label = o[1]
		b.PerformLayout = function(s)
			local cw = card:GetWide() / #opts
			s:SetPos((i - 1) * cw, top)
			s:SetSize(cw, card:GetTall() - top)
		end
		b.Paint = function(s, w, h)
			local picH = h - S(78)
			local picW = o[3] and picH * o[3] or (w - S(20))
			o[2]((w - picW) / 2, 0, picW, picH)
			draw.SimpleText(o[1], "ZPH.sm", w / 2, h - S(60), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local cy, r = h - S(26), S(14)
			if card.Cur == i then
				UI.Circle(w / 2, cy, r, C.accent, 24)
				UI.Icon("check", w / 2, cy, S(17), color_white, S(2.5))
			else
				UI.Ring(w / 2, cy, r, S(1.6), C.sub, 0, 360, 32)
			end
		end
		b.DoClick = function()
			if card.Cur == i then return end
			card.Cur = i
			UI.Click()
			fn(i)
		end
	end
	return card
end

-- Маленький телефон із застосунком у потрібній темі
local function MockPhone(x, y, w, h, theme)
	local T = UI.Themes[theme]
	draw.RoundedBox(w * 0.17, x, y, w, h, Color(16, 16, 18))
	local b = math.max(2, S(3))
	local ix, iy, iw, ih = x + b, y + b, w - b * 2, h - b * 2
	draw.RoundedBox(w * 0.15, ix, iy, iw, ih, T.bg)
	draw.RoundedBox(S(4), x + w / 2 - iw * 0.17, iy + S(6), iw * 0.34, S(8), color_black)
	draw.RoundedBox(S(2), ix + iw * 0.09, iy + ih * 0.11, iw * 0.46, S(9), T.text)
	local cols = { Color(0, 122, 255), Color(255, 59, 48), Color(142, 142, 147), Color(52, 199, 89), Color(255, 149, 0) }
	local rowH = ih * 0.09
	local groups = { { 0.2, 2 }, { 0.46, 3 } }
	local c = 1
	for _, g in ipairs(groups) do
		local gy = iy + ih * g[1]
		draw.RoundedBox(S(6), ix + iw * 0.07, gy, iw * 0.86, rowH * g[2], T.card)
		for r = 0, g[2] - 1 do
			local cy = gy + rowH * (r + 0.5)
			draw.RoundedBox(S(2), ix + iw * 0.12, cy - S(5), S(10), S(10), cols[c])
			draw.RoundedBox(S(1), ix + iw * 0.12 + S(14), cy - S(2), iw * 0.42, S(4), Color(T.text.r, T.text.g, T.text.b, 170))
			c = c + 1
		end
	end
	draw.RoundedBox(S(1), x + w / 2 - iw * 0.2, y + h - b - S(7), iw * 0.4, S(3), T.text)
end

-- Шпалера в заокругленій рамці; u0, v0, us, vs - який шматок показати.
-- Жива шпалера малюється вся, обрізається прямокутником, а кути закриваються кольором рамки maskCol.
local function WallPic(x, y, w, h, r, wall, dark, u0, v0, us, vs, maskCol)
	if UI.LiveWalls and UI.LiveWalls[wall] and UI.WithClip then
		UI.WithClip(x, y, w, h, function() UI.DrawWall(wall, x, y, w, h, dark) end)
		local m = maskCol or C.card
		UI.CornerMask(x, y, r, 1, 1, m)
		UI.CornerMask(x + w, y, r, -1, 1, m)
		UI.CornerMask(x, y + h, r, 1, -1, m)
		UI.CornerMask(x + w, y + h, r, -1, -1, m)
		return
	end
	surface.SetMaterial(UI.WallMat(wall, dark))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(UI.RoundPoly(x, y, w, h, r, function(vx, vy)
		return u0 + (vx - x) / w * us, v0 + (vy - y) / h * vs
	end))
end

-- Скло: сильно збільшений шматок шпалери виглядає розмитим, а суцільна панель - ні
local function BlurPic(x, y, w, h, on)
	local wall = ZPH.Wallpaper or 1
	local dark = UI.ThemeNow == "dark"
	WallPic(x, y, w, h, S(14), wall, dark, 0.05, 0.12, 0.9, 0.42)
	local px, py, pw, ph = x + S(12), y + h * 0.42, w - S(24), h * 0.4
	if on then
		WallPic(px, py, pw, ph, S(14), wall, dark, 0.5, 0.3, 0.05, 0.03)
		draw.RoundedBox(S(14), px, py, pw, ph, Color(255, 255, 255, 60))
	else
		draw.RoundedBox(S(14), px, py, pw, ph, dark and Color(44, 44, 46) or Color(246, 246, 248))
	end
	draw.RoundedBox(S(3), px + S(12), py + ph * 0.3, pw * 0.5, S(6), dark and color_white or Color(0, 0, 0, 200))
	draw.RoundedBox(S(2), px + S(12), py + ph * 0.58, pw * 0.34, S(4), dark and Color(255, 255, 255, 140) or Color(0, 0, 0, 110))
end

-- Сцена гри з телефоном: у руці збоку або великим по центру
local function ScreenPic(x, y, w, h, big)
	draw.RoundedBox(S(12), x, y, w, h, Color(118, 178, 235))
	draw.RoundedBoxEx(S(12), x, y + h * 0.58, w, h * 0.42, Color(92, 124, 84), false, false, true, true)
	local ph = big and h * 0.9 or h * 0.42
	local pw = ph * 0.48
	local px = big and x + (w - pw) / 2 or x + w - pw - S(18)
	local py = big and y + (h - ph) / 2 or y + h - ph - S(10)
	if not big then
		draw.RoundedBox(S(6), px + pw * 0.55, py + ph * 0.4, pw * 0.9, ph * 0.72, Color(214, 170, 140))
	end
	draw.RoundedBox(pw * 0.17, px, py, pw, ph, Color(16, 16, 18))
	local b = math.max(1, S(2))
	WallPic(px + b, py + b, pw - b * 2, ph - b * 2, pw * 0.13, ZPH.Wallpaper or 1, UI.ThemeNow == "dark", 0, 0, 1, 1, Color(16, 16, 18))
end

-- Параметр гравця 0 / 1 із двома картинками
function Set.ConVarPictures(scroll, title, convar, opts, hint, tall)
	local cv = GetConVar(convar)
	return Set.PictureCard(scroll, title, opts, cv and cv:GetBool() and 2 or 1, function(i)
		RunConsoleCommand(convar, i == 2 and "1" or "0")
	end, tall or S(170), hint)
end

-- Клавіша: натиснути кнопку, а потім потрібну клавішу. Esc скасовує.
local KEY_MAX = KEY_COUNT or 107

-- opts (необов'язково): поля для UI.Row (asset, sub...), clearable = Backspace/Delete знімає клавішу
function Set.KeyRow(group, label, getKey, convar, otherKey, opts)
	local ro = { label = label }
	for k, v in pairs(opts or {}) do ro[k] = v end
	local row = UI.Row(group, ro)
	local b = UI.Button(row, "", nil, C.fill, "ZPH.sm")
	b.PerformLayout = function(s) s:SetSize(S(136), S(42)) s:SetPos(row:GetWide() - S(150), (row:GetTall() - S(42)) / 2) end
	b.Think = function(s)
		-- нова клавіша ще затиснута: її відпускання не повинно спрацювати як натискання
		if s.WaitKey then
			if not input.IsKeyDown(s.WaitKey) then
				s.WaitKey = nil
				ZPH.CapturingKey = false
			end
		end
		if not s.Capturing then
			s.Label = ZPH.KeyTitle(getKey())
			return
		end
		s.Label = "Press a key"
		-- клавіша, якою могли ще тиснути, не рахується
		for key = 1, KEY_MAX - 1 do
			if input.IsKeyDown(key) and not s.Held[key] then
				s.Capturing = false
				s.WaitKey = key
				if key == KEY_ESCAPE then return end
				if opts and opts.clearable and (key == KEY_BACKSPACE or key == KEY_DELETE) then
					RunConsoleCommand(convar, "0")
					s.Label = ZPH.KeyTitle(KEY_NONE)
					return
				end
				if otherKey and key == otherKey() then
					ZPH.Notify("Key is already used", ZPH.KeyTitle(key), "err")
					return
				end
				RunConsoleCommand(convar, tostring(key))
				s.Label = ZPH.KeyTitle(key)
				return
			end
		end
	end
	b.DoClick = function(s)
		UI.Click()
		s.Capturing = true
		s.Held = {}
		for key = 1, KEY_MAX - 1 do
			if input.IsKeyDown(key) then s.Held[key] = true end
		end
		ZPH.CapturingKey = true
	end
	b.OnRemove = function(s)
		if s.Capturing or s.WaitKey then ZPH.CapturingKey = false end
	end
	return row
end

-- Повзунок із назвою і значенням
function Set.SliderCard(scroll, label, value, fn, valueText, tall)
	local card = UI.Card(scroll, math.max(tall or 0, S(104)))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		draw.SimpleText(label, "ZPH.md", S(18), S(14), C.text)
		draw.SimpleText(valueText(), "ZPH.sm", w - S(18), S(16), C.sub, TEXT_ALIGN_RIGHT)
	end
	local slider = UI.Slider(card, value, fn)
	slider.PerformLayout = function(s) s:SetPos(S(18), S(52)) s:SetSize(card:GetWide() - S(36), S(40)) end
	card.Slider = slider
	return card
end

-- Підрозділ: заголовок зі стрілкою назад і прокрутка. Повертається назад у Settings.
local function Page(id, title, build)
	ZPH.RegisterApp(id, {
		name = title, icon = "settings", parent = "settings",
		build = function(root)
			UI.Header(root, title, ZPH.AppBack)
			local scroll = UI.Scroll(root)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), S(4), S(16), S(6))
			build(root, scroll)
		end,
	})
end

-- ===== Екран і яскравість =====
Page("settings_display", "Display & Brightness", function(root, scroll)
	Set.Section(scroll, "APPEARANCE")
	Set.PictureCard(scroll, nil, {
		{ "Light", function(x, y, w, h) MockPhone(x, y, w, h, "light") end, 0.49 },
		{ "Dark", function(x, y, w, h) MockPhone(x, y, w, h, "dark") end, 0.49 },
	}, UI.ThemeName() == "dark" and 2 or 1, function(i)
		RunConsoleCommand("zph_theme", i == 2 and "1" or "0")
	end, S(330))

	Set.Section(scroll, "BRIGHTNESS")
	local function BrightToSlider(v) return math.Clamp(math.Round((v - 20) / 80 * 100), 0, 100) end
	Set.SliderCard(scroll, "Screen brightness", BrightToSlider(ZPH.BrightnessGet()), function(value)
		ZPH.BrightnessSet(20 + value / 100 * 80)
	end, function() return math.floor(ZPH.BrightnessGet()) .. "%" end)

	Set.Section(scroll, "GLASS")
	Set.PictureCard(scroll, nil, {
		{ "Blur", function(x, y, w, h) BlurPic(x, y, w, h, true) end },
		{ "Solid", function(x, y, w, h) BlurPic(x, y, w, h, false) end },
	}, UI.BlurOn() and 1 or 2, function(i)
		RunConsoleCommand("zph_blur", i == 1 and "1" or "0")
	end, S(170))
	UI.Caption(scroll, "Solid panels give a few more FPS.")
end)

-- ===== Шпалери =====
Page("settings_wallpaper", "Wallpaper", function(root, scroll)
	if GetConVar("zph_parallax") then
		Set.ConVarCard(scroll, "Perspective Zoom", "zph_parallax", { "Off", "On" }, "The wallpaper moves a little when you look around")
	end
	local cols = 3
	for _, group in ipairs(UI.WallGroups) do
		Set.Section(scroll, group[1])
		local rows = math.ceil(#group[2] / cols)
		local cellH = S(232)
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder:SetTall(rows * cellH)
		holder:DockMargin(0, 0, 0, S(10))
		holder.Paint = UI.Nop
		for n, wall in ipairs(group[2]) do
			local b = vgui.Create("DButton", holder)
			b:SetText("")
			b.ZPH_Label = "wall_" .. wall
			b.PerformLayout = function(s)
				local cw = holder:GetWide() / cols
				s:SetPos(((n - 1) % cols) * cw, math.floor((n - 1) / cols) * cellH)
				s:SetSize(cw, cellH)
			end
			b.Paint = function(s, w, h)
				local ph = h - S(36)
				local pw = math.min(w - S(10), ph * 0.46)
				local px, py = (w - pw) / 2, S(2)
				local sel = (ZPH.Wallpaper or 1) == wall
				if sel then draw.RoundedBox(S(16), px - S(3), py - S(3) + S(3), pw + S(6), ph + S(6) - S(3), C.accent) end
				draw.RoundedBox(S(14), px, py + S(2), pw, ph - S(4), C.bg2)
				WallPic(px + S(2), py + S(4), pw - S(4), ph - S(8), S(12), wall, UI.ThemeNow == "dark", 0, 0, 1, 1, C.bg2)
				draw.SimpleText("9:41", "ZPH.title", w / 2, py + ph * 0.2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if sel then
					UI.Circle(w / 2, py + ph * 0.84, S(12), C.accent, 24)
					UI.Icon("check", w / 2, py + ph * 0.84, S(15), color_white, S(2.5))
				end
				local name = ZPH.Cfg.Wallpapers and ZPH.Cfg.Wallpapers[wall] or ""
				draw.SimpleText(UI.Trunc(name, "ZPH.cap", w - S(4)), "ZPH.cap", w / 2, h - S(16), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				UI.Click()
				ZPH.Wallpaper = wall
				if ZPH.Data.profile then ZPH.Data.profile.wallpaper = wall end
				ZPH.Send("profile_set", { wallpaper = wall })
			end
		end
	end
end)

-- ===== Звуки =====
Page("settings_sounds", "Sounds", function(root, scroll)
	Set.SliderCard(scroll, "Notification volume", ZPH.Volume or 70, function(value, final)
		ZPH.Volume = value
		if final then ZPH.Send("profile_set", { volume = value }) end
	end, function() return math.floor(ZPH.Volume or 70) .. "%" end)
	Set.ConVarCard(scroll, "Tap and keyboard sounds", "zph_tap_sound", { "Off", "On" }, "A soft click on taps and keys")
	if GetConVar("zph_vibrate") then
		Set.ConVarCard(scroll, "Vibration", "zph_vibrate", { "Off", "On" }, "The phone buzzes on messages and calls")
	end
	Set.ConVarCard(scroll, "TikTok notifications", "zph_tt_notify", { "Off", "On" }, "Likes, comments, follows and new videos")
end)

-- ===== Wi-Fi =====
Page("settings_wifi", "Wi-Fi", function(root, scroll)
	local a = UI.Group(scroll)
	a:DockMargin(0, 0, 0, S(14))
	local row = UI.Row(a, { label = "Wi-Fi", toggle = ZPH.CtlGet("wifi"), onToggle = function(v) ZPH.CtlSet("wifi", v) end })
	for _, c in ipairs(row:GetChildren()) do
		if c.On ~= nil then c.Think = function(s) s.On = ZPH.CtlGet("wifi") end end
	end
	Set.Section(scroll, "NETWORKS")
	local b = UI.Group(scroll)
	for i, name in ipairs(ZPH.CtlNetworks()) do
		local r = UI.Row(b, { label = name, reserve = S(70), value = function()
			if not ZPH.CtlGet("wifi") then return "" end
			if ZPH.CtlGet("net") ~= i then return "" end
			return ZPH.CtlConnecting() and "Connecting..." or "Connected"
		end, onClick = function()
			if ZPH.CtlGet("wifi") and ZPH.CtlGet("net") ~= i then ZPH.CtlConnect(i) end
		end })
		r.ZPH_Label = "wifi_" .. i
	end
	UI.Caption(scroll, "Each map has its own network.")
end)

-- ===== Керування =====
Page("settings_controls", "Controls", function(root, scroll)
	-- чутливість курсора (zph_sens, 0.1 - 3)
	local function SensToSlider(v) return math.Clamp(math.Round((v - 0.1) / 2.9 * 100), 0, 100) end
	local function SliderToSens(v) return 0.1 + v / 100 * 2.9 end
	local sensVal = ZPH.GetSens and ZPH.GetSens() or 1

	Set.Section(scroll, "GUIDE")
	local guideGroup = UI.Group(scroll)
	guideGroup:DockMargin(0, 0, 0, S(14))
	UI.Row(guideGroup, { label = "Show the Guide Again", labelCol = C.accent, onClick = function()
		ZPH.GuideStart(true)
	end })

	Set.Section(scroll, "CURSOR")
	local sens = Set.SliderCard(scroll, "Sensitivity", SensToSlider(sensVal), function(value, final)
		sensVal = SliderToSens(value)
		if final and ZPH.SetSens then ZPH.SetSens(sensVal) end
	end, function() return string.format("x%.2f", sensVal) end)

	local group = UI.Group(scroll)
	group:DockMargin(0, 0, 0, S(14))
	UI.Row(group, { label = "Reset sensitivity", labelCol = C.accent, onClick = function()
		sensVal = 1
		sens.Slider.Val = SensToSlider(1)
		if ZPH.SetSens then ZPH.SetSens(1) end
	end })
	Set.KeyRow(group, "Cursor key", ZPH.CursorKey, "zph_cursor_key", ZPH.BigScreenKey)

	Set.Section(scroll, "FINGER")
	Set.ConVarCard(scroll, "Finger follows the cursor", "zph_finger", { "Off", "On" }, "Your left hand points at the screen")
	if GetConVar("zph_phone_motion") then
		Set.ConVarCard(scroll, "Phone sway", "zph_phone_motion", { "Off", "On" }, "The phone moves a little in your hand when you walk")
	end

	Set.Section(scroll, "IPHONE DUO")
	local foldGroup = UI.Group(scroll)
	foldGroup:DockMargin(0, 0, 0, S(14))
	Set.KeyRow(foldGroup, "Fold and unfold key", ZPH.FoldKey, "zph_fold_key", ZPH.CursorKey)

	-- великий екран: для тих, кому рука перекриває телефон
	Set.Section(scroll, "BIG SCREEN")
	local bigGroup = UI.Group(scroll)
	bigGroup:DockMargin(0, 0, 0, S(14))
	Set.KeyRow(bigGroup, "Big screen key", ZPH.BigScreenKey, "zph_bigscreen_key", ZPH.CursorKey)

	local bigCard = Set.PictureCard(scroll, "Show the phone", {
		{ "In hand", function(x, y, w, h) ScreenPic(x, y, w, h, false) end },
		{ "Big screen", function(x, y, w, h) ScreenPic(x, y, w, h, true) end },
	}, (ZPH.BigScreenOn and ZPH.BigScreenOn()) and 2 or 1, function(i)
		if ZPH.SetBigScreen then ZPH.SetBigScreen(i == 2) end
	end, S(190))
	bigCard.Think = function(s)
		-- клавіша могла перемкнути режим, поки відкриті налаштування
		s.Cur = (ZPH.BigScreenOn and ZPH.BigScreenOn()) and 2 or 1
	end

	local bigSize = GetConVar("zph_bigscreen_size") and GetConVar("zph_bigscreen_size"):GetInt() or 86
	local function SizeToSlider(v) return math.Clamp(math.Round((v - 50) / 46 * 100), 0, 100) end
	Set.SliderCard(scroll, "Big screen size", SizeToSlider(bigSize), function(value, final)
		bigSize = math.Round(50 + value / 100 * 46)
		-- розмір міняється одразу, щоб у режимі великого екрана було видно результат
		if final or value % 5 == 0 then RunConsoleCommand("zph_bigscreen_size", tostring(bigSize)) end
	end, function() return bigSize .. "%" end)
end)

-- ===== Камера =====
Page("settings_camera", "Camera", function(root, scroll)
	Set.ConVarCard(scroll, "Your voice in videos", "zph_cam_own_voice", { "Off", "On" }, "Others and game sounds always record")
	Set.ConVarCard(scroll, "Others' Duo preview", "zph_dualview", { "Off", "On" }, "See yourself on the outer screen when someone films you. Off gives a few more FPS.")
	UI.Caption(scroll, "Photos and videos are saved on your computer.")
end)

-- ===== Addon Apps: застосунки сторонніх аддонів. Гравець заходить у свої, суперадмін ще й вмикає чи вимикає =====
ZPH.RegisterApp("settings_addons", {
	name = "Addon Apps", icon = "box", parent = "settings",
	build = function(root)
		UI.Header(root, "Addon Apps", ZPH.AppBack)
		local scroll = UI.Scroll(root)
		scroll:Dock(FILL)
		scroll:DockMargin(S(16), S(4), S(16), S(6))

		local super = ZPH.Level(LocalPlayer()) >= 4
		if not super then return end

		Set.Section(scroll, "APPS")
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop

		local MODE_LIST, NAMES = { "auto", "on", "off" }, { "Auto", "On", "Off" }
		local function Fill(data)
			holder:Clear()
			local list = data and data.list or {}
			if #list == 0 then
				local l = UI.Label(holder, "Loading…", "ZPH.xs", C.sub)
				l:Dock(TOP)
				l:SetTall(S(24))
				holder:SetTall(S(24))
				return
			end
			local total = 0
			for _, e in ipairs(list) do
				local def = ZPH.Apps[e.id]
				local cur = 1
				for i, m in ipairs(MODE_LIST) do if m == e.mode then cur = i end end
				local card = Set.SegmentCard(holder, def and def.name or e.id, NAMES, cur, function(i)
					ZPH.Send("apps_set", { id = e.id, mode = MODE_LIST[i] })
				end, e.addon .. (e.found and " · installed" or " · not found"), function()
					return e.on and "On" or "Off", e.on and C.green or C.red
				end)
				total = total + card:GetTall() + S(14)
			end
			holder:SetTall(total)
			scroll:InvalidateLayout()
		end
		Fill(ZPH.Data.apps)
		timer.Simple(0.05, function() ZPH.Send("apps_get") end)

		root.OnData = function(self, action, data)
			if action == "apps" and IsValid(holder) then Fill(data) end
		end
	end,
})

-- ===== Головний екран =====
ZPH.RegisterApp("settings", {
	name = "Settings", icon = "settings", asset = "zph/apps/ios_settings.png",
	c1 = Color(180, 184, 192), c2 = Color(92, 98, 110),
	build = function(root)
		UI.TopBar(root, "Settings")
		local scroll = UI.Scroll(root)
		scroll:Dock(FILL)
		scroll:DockMargin(S(16), 0, S(16), S(6))

		local function Open(id)
			return function() ZPH.OpenApp(id) end
		end

		local me = UI.Group(scroll)
		UI.Row(me, { label = LocalPlayer():Nick(), avatar = LocalPlayer():Nick(), sub = "Profile, wallpapers & stats", chevron = true, tall = S(72), onClick = Open("profile") })

		local net = UI.Group(scroll)
		local airRow = UI.Row(net, { label = "Airplane Mode", asset = "zph/cc/set_airplane.png", toggle = ZPH.CtlGet("air"), onToggle = function(v) ZPH.CtlSet("air", v) end })
		airRow.ZPH_Label = "SetAirplane"
		for _, c in ipairs(airRow:GetChildren()) do
			if c.On ~= nil then c.Think = function(s) s.On = ZPH.CtlGet("air") end end
		end
		UI.Row(net, { label = "Wi-Fi", asset = "zph/cc/set_wifi.png", chevron = true, reserve = S(150), value = function() return ZPH.CtlWifiName() end, onClick = Open("settings_wifi") }).ZPH_Label = "SetWifi"

		local phone = UI.Group(scroll)
		UI.Row(phone, { label = "Face ID & Passcode", asset = "zph/cc/set_faceid.png", chevron = true, onClick = Open("settings_faceid") }).ZPH_Label = "SetFaceId"
		UI.Row(phone, { label = "Display & Brightness", icon = "sun", iconCol = Color(0, 122, 255), chevron = true, onClick = Open("settings_display") })
		UI.Row(phone, { label = "Wallpaper", icon = "image", iconCol = Color(50, 173, 230), chevron = true, onClick = Open("settings_wallpaper") })
		UI.Row(phone, { label = "Phone Charm", icon = "star", iconCol = Color(255, 45, 85), chevron = true, onClick = Open("settings_charm") }).ZPH_Label = "SetCharm"
		UI.Row(phone, { label = "Sounds", icon = "speaker", iconCol = Color(255, 59, 48), chevron = true, onClick = Open("settings_sounds") })
		UI.Row(phone, { label = "Controls", icon = "keyboard", iconCol = Color(142, 142, 147), chevron = true, onClick = Open("settings_controls") })

		local apps = UI.Group(scroll)
		UI.Row(apps, { label = "Camera", icon = "camera", iconCol = Color(142, 142, 147), chevron = true, onClick = Open("settings_camera") })
		if ZPH.Level(LocalPlayer()) >= 4 then
			UI.Row(apps, { label = "Addon Apps", icon = "box", iconCol = Color(52, 199, 89), chevron = true, onClick = Open("settings_addons") })
		end

		-- логотип і підпис автора в самому низу налаштувань
		local logo = vgui.Create("DPanel", scroll)
		logo:Dock(TOP)
		logo:SetTall(S(70))
		logo:DockMargin(0, S(10), 0, 0)
		local wm = Material("zph/brand/wordmark.png", "smooth")
		logo.Paint = function(s, w, h)
			if wm:IsError() then return end
			local lh = h * 0.8
			local lw = lh * wm:Width() / wm:Height()
			surface.SetMaterial(wm)
			surface.SetDrawColor(255, 255, 255, 255)
			-- на світлій темі білий "Phone" загубився б: підкладка темна
			if UI.ThemeNow ~= "dark" then draw.RoundedBox(h * 0.3, (w - lw) / 2 - S(10), (h - lh) / 2 - S(2), lw + S(20), lh + S(4), Color(14, 14, 18)) end
			surface.SetMaterial(wm)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect((w - lw) / 2, (h - lh) / 2, lw, lh)
		end
		local credit = UI.Label(scroll, "Remaster  ·  v" .. tostring(ZPH.Version) .. "  ·  made by midex777", "ZPH.xs", C.sub, 5)
		credit:Dock(TOP)
		credit:SetTall(S(44))
		credit:DockMargin(0, S(4), 0, S(8))
	end,
})

