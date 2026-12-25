-- oink.industries
-- lua source: lua/zph/cl_ui.lua
ZPH.UI = ZPH.UI or {}
ZPH.Data = ZPH.Data or {}
ZPH.Volume = ZPH.Volume or 70
ZPH.Scale = ZPH.Scale or 1

local UI = ZPH.UI

function ZPH.S(n)
	return math.Round(n * ZPH.Scale)
end
local S = ZPH.S

-- Палітри повторюють системні кольори iOS. Об'єкти кольорів у UI.C не міняються, змінюються лише їхні значення:
-- так тема діє навіть там, де панель запам'ятала колір під час створення.
-- ink - темний текст на світлих кнопках, fill - сіра заливка елементів (перемикачі, поля).
local function Pal(t)
	local out = {}
	for k, v in pairs(t) do out[k] = Color(v[1], v[2], v[3], v[4] or 255) end
	return out
end

UI.Themes = {
	light = Pal({
		bg = { 242, 242, 247 }, bg2 = { 229, 229, 234 }, card = { 255, 255, 255 }, card2 = { 239, 239, 244 },
		text = { 0, 0, 0 }, sub = { 112, 112, 118 }, line = { 60, 60, 67, 60 }, fill = { 120, 120, 128, 40 },
		accent = { 0, 122, 255 }, accent2 = { 0, 122, 255 }, green = { 52, 199, 89 }, red = { 255, 59, 48 },
		orange = { 255, 149, 0 }, purple = { 175, 82, 222 }, yellow = { 255, 204, 0 }, ink = { 0, 0, 0 },
		bubble = { 233, 233, 235 }, knob = { 255, 255, 255 },
		glass = { 255, 255, 255, 96 }, glassSolid = { 246, 246, 248, 240 }, rim = { 255, 255, 255, 170 }, shade = { 0, 0, 0, 90 },
	}),
	dark = Pal({
		bg = { 0, 0, 0 }, bg2 = { 44, 44, 46 }, card = { 28, 28, 30 }, card2 = { 44, 44, 46 },
		text = { 255, 255, 255 }, sub = { 152, 152, 159 }, line = { 84, 84, 88, 150 }, fill = { 120, 120, 128, 80 },
		accent = { 10, 132, 255 }, accent2 = { 10, 132, 255 }, green = { 48, 209, 88 }, red = { 255, 69, 58 },
		orange = { 255, 159, 10 }, purple = { 191, 90, 242 }, yellow = { 255, 214, 10 }, ink = { 0, 0, 0 },
		bubble = { 38, 38, 41 }, knob = { 255, 255, 255 },
		glass = { 28, 28, 32, 110 }, glassSolid = { 36, 36, 40, 240 }, rim = { 255, 255, 255, 50 }, shade = { 0, 0, 0, 120 },
	}),
}

UI.C = {}
local C = UI.C

function UI.ApplyTheme(name)
	if UI.ThemeNow == name then return end
	UI.ThemeNow = name
	for k, v in pairs(UI.Themes[name] or UI.Themes.light) do
		local c = C[k]
		if c then
			c.r, c.g, c.b, c.a = v.r, v.g, v.b, v.a
		else
			C[k] = Color(v.r, v.g, v.b, v.a)
		end
	end
end
UI.ApplyTheme("light")

local cv_theme = CreateClientConVar("zph_theme", "0", true, false, "Phone appearance: 0 = light, 1 = dark", 0, 1)
function UI.ThemeName() return cv_theme:GetBool() and "dark" or "light" end

local function nop() end
UI.Nop = nop

local function EntryTextLength(value)
	if utf8 and utf8.len then return utf8.len(value) or #value end
	return #value
end

local function EntryTextSlice(value, first, last)
	if last < first then return "" end
	if utf8 and utf8.sub then return utf8.sub(value, first, last) or "" end
	return string.sub(value, first, last)
end

function UI.BuildFonts()
	local function mk(name, size, face)
		-- кожна вага SF Pro лежить окремою сім'єю (resource/fonts), тому товщину не підробляємо
		surface.CreateFont("ZPH." .. name, { font = face, size = S(size), weight = 400, extended = true, antialias = true })
	end
	local TEXT, MEDIUM, SEMI, BOLD = "ZPH SF Text", "ZPH SF Text Medium", "ZPH SF Text Semibold", "ZPH SF Text Bold"
	local DISPLAY, DSEMI, DBOLD, DLIGHT, DTHIN = "ZPH SF Display", "ZPH SF Display Semibold", "ZPH SF Display Bold", "ZPH SF Display Light", "ZPH SF Display Thin"
	-- 9.20: увесь текст на два пункти більший, ніж у "справжньому" iOS: телефон у грі менший за живий,
	-- тож підписи 12-14 пунктів не читались. Тепер найдрібніший текст 14, основний 21.
	mk("cap", 14, MEDIUM) mk("tab", 14, MEDIUM)
	mk("xs", 16, TEXT) mk("sm", 18, TEXT) mk("md", 21, TEXT) mk("mdb", 21, SEMI) mk("head", 19, SEMI)
	mk("wnum", 26, DSEMI) mk("lg", 26, DBOLD) mk("xl", 34, DBOLD) mk("xxl", 50, DBOLD) mk("large", 38, DBOLD)
	mk("title", 23, SEMI) mk("lnum", 44, DLIGHT) mk("lnum2", 58, DLIGHT) mk("num", 42, DSEMI) mk("clock", 92, DLIGHT) mk("thin", 72, DTHIN) mk("disp", 26, DISPLAY) mk("med", 21, MEDIUM) mk("bold", 21, BOLD)
	mk("btn", 22, SEMI) mk("sec", 20, SEMI)
end

-- у Coolvetica немає символу "…", тому для дисплейних шрифтів обрізаємо трьома крапками
local DISPLAY_FONTS = {}

-- ===== Малювання =====
function UI.Box(r, x, y, w, h, col)
	draw.RoundedBox(r, x, y, w, h, col)
end

function UI.Text(txt, font, x, y, col, ax, ay)
	draw.SimpleText(txt, font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function UI.GradV(x, y, w, h, c1, c2, steps)
	steps = steps or 24
	local sh = h / steps
	for i = 0, steps - 1 do
		local f = i / (steps - 1)
		surface.SetDrawColor(Lerp(f, c1.r, c2.r), Lerp(f, c1.g, c2.g), Lerp(f, c1.b, c2.b), Lerp(f, c1.a or 255, c2.a or 255))
		surface.DrawRect(x, y + math.floor(i * sh), w, math.ceil(sh) + 1)
	end
end

-- surface.DrawPoly вимагає вершини за годинниковою стрілкою (на екрані)
local function PolyAny(pts)
	local s = 0
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		s = s + (b.x - a.x) * (b.y + a.y)
	end
	if s > 0 then
		local n = #pts
		for i = 1, math.floor(n / 2) do pts[i], pts[n - i + 1] = pts[n - i + 1], pts[i] end
	end
	surface.DrawPoly(pts)
end
UI.PolyAny = PolyAny

function UI.Circle(x, y, r, col, seg)
	seg = seg or 36
	local pts = {}
	for i = 0, seg - 1 do
		local a = math.rad(i / seg * 360)
		pts[#pts + 1] = { x = x + math.cos(a) * r, y = y + math.sin(a) * r }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	PolyAny(pts)
end

-- круг, залитий картинкою (аватарки, фото монет)
function UI.TexCircle(x, y, r, mat, seg)
	seg = seg or 40
	local pts = {}
	for i = 0, seg - 1 do
		local a = math.rad(i / seg * 360)
		local c, s = math.cos(a), math.sin(a)
		pts[#pts + 1] = { x = x + c * r, y = y + s * r, u = 0.5 + c * 0.5, v = 0.5 + s * 0.5 }
	end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	PolyAny(pts)
end

local photoCache = {}
-- матеріал з аддона (напр. "zph/crypto/midex.jpg"); nil, якщо файла немає
function UI.Photo(path)
	if not isstring(path) or path == "" then return end
	if photoCache[path] == nil then
		local mat = Material(path, "smooth mips")
		photoCache[path] = (mat and not mat:IsError()) and mat or false
	end
	return photoCache[path] or nil
end

function UI.Ellipse(x, y, rx, ry, col, seg)
	seg = seg or 48
	local pts = {}
	for i = 0, seg - 1 do
		local a = math.rad(i / seg * 360)
		pts[#pts + 1] = { x = x + math.cos(a) * rx, y = y + math.sin(a) * ry }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	PolyAny(pts)
end

-- дуга від кута a0 до a1 (градуси, 0 = вправо, за годинниковою)
function UI.Ring(x, y, r, th, col, a0, a1, seg)
	a0 = a0 or 0
	a1 = a1 or 360
	seg = seg or 36
	draw.NoTexture()
	surface.SetDrawColor(col)
	for i = 0, seg - 1 do
		local u0 = math.rad(a0 + (a1 - a0) * i / seg)
		local u1 = math.rad(a0 + (a1 - a0) * (i + 1) / seg)
		PolyAny({
			{ x = x + math.cos(u0) * r, y = y + math.sin(u0) * r },
			{ x = x + math.cos(u1) * r, y = y + math.sin(u1) * r },
			{ x = x + math.cos(u1) * (r - th), y = y + math.sin(u1) * (r - th) },
			{ x = x + math.cos(u0) * (r - th), y = y + math.sin(u0) * (r - th) },
		})
	end
end

function UI.Line(x1, y1, x2, y2, t, col)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 0.01 then return end
	local nx, ny = -dy / len * t / 2, dx / len * t / 2
	draw.NoTexture()
	surface.SetDrawColor(col)
	PolyAny({
		{ x = x1 + nx, y = y1 + ny }, { x = x2 + nx, y = y2 + ny },
		{ x = x2 - nx, y = y2 - ny }, { x = x1 - nx, y = y1 - ny },
	})
	UI.Circle(x1, y1, t / 2, col, 10)
	UI.Circle(x2, y2, t / 2, col, 10)
end

-- Маска зовнішнього кута (для заокруглення екрана). (x,y) - точний кут, sx/sy - напрям усередину
function UI.CornerMask(x, y, r, sx, sy, col)
	local cx, cy = x + sx * r, y + sy * r
	local pts = { { x = x, y = y } }
	for i = 0, 14 do
		local a = math.rad(90 * i / 14)
		pts[#pts + 1] = { x = cx - sx * r * math.sin(a), y = cy - sy * r * math.cos(a) }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	PolyAny(pts)
end

function UI.Trunc(text, font, maxw)
	surface.SetFont(font)
	if surface.GetTextSize(text) <= maxw then return text end
	local dots = DISPLAY_FONTS[font] and "..." or "…"
	-- по одному символу з кінця; нік може містити биті байти, тому без utf8.offset
	while #text > 1 and surface.GetTextSize(text .. dots) > maxw do
		local i = #text
		while i > 1 do
			local byte = string.byte(text, i)
			if byte < 128 or byte >= 192 then break end
			i = i - 1
		end
		text = string.sub(text, 1, i - 1)
	end
	return text .. dots
end

function UI.Wrap(text, font, maxw)
	surface.SetFont(font)
	local lines, line = {}, ""
	for word in string.gmatch(tostring(text), "%S+") do
		local test = (line == "") and word or (line .. " " .. word)
		if surface.GetTextSize(test) > maxw and line ~= "" then
			lines[#lines + 1] = line
			line = word
		else
			line = test
		end
	end
	if line ~= "" then lines[#lines + 1] = line end
	if #lines == 0 then lines[1] = "" end
	return lines
end

-- Усі звуки телефона наші (sound/zph), синтезовані: стандартних звуків гри в інтерфейсі немає
function UI.Sfx(name, vol)
	local ply = LocalPlayer()
	if IsValid(ply) then ply:EmitSound("zph/" .. name .. ".wav", 60, 100, math.Clamp(ZPH.Volume / 100, 0, 1) * (vol or 0.6), CHAN_ITEM) end
end

local cv_tap = CreateClientConVar("zph_tap_sound", "1", true, false, "1 = soft click on taps and keyboard keys")

function UI.Click()
	if cv_tap:GetBool() then UI.Sfx("ui_tap", 0.4) end
end

function UI.KeyClick()
	if cv_tap:GetBool() then UI.Sfx("key_tap", 0.4) end
end

function UI.TimeAgo(sec)
	sec = math.max(0, sec)
	if sec < 60 then return sec .. "s ago" end
	if sec < 3600 then return math.floor(sec / 60) .. "m ago" end
	if sec < 86400 then return math.floor(sec / 3600) .. "h ago" end
	return math.floor(sec / 86400) .. "d ago"
end

function UI.Dur(sec)
	sec = math.floor(sec)
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	if h > 0 then return h .. "h " .. m .. "m" end
	return m .. "m"
end

-- ===== Іконки =====
function UI.Icon(name, cx, cy, s, col, t)
	t = t or math.max(2, s * 0.12)
	if name == "gear" then
		for i = 0, 7 do
			local a = i * math.pi / 4
			UI.Line(cx + math.cos(a) * s * 0.3, cy + math.sin(a) * s * 0.3, cx + math.cos(a) * s * 0.46, cy + math.sin(a) * s * 0.46, t * 1.6, col)
		end
		UI.Ring(cx, cy, s * 0.34, t * 1.2, col, 0, 360, 24)
		UI.Ring(cx, cy, s * 0.12, t, col, 0, 360, 14)
		return
	elseif name == "reply" then
		UI.Line(cx - s * 0.36, cy - s * 0.06, cx - s * 0.08, cy - s * 0.32, t, col)
		UI.Line(cx - s * 0.36, cy - s * 0.06, cx - s * 0.08, cy + s * 0.2, t, col)
		UI.Line(cx - s * 0.34, cy - s * 0.06, cx + s * 0.1, cy - s * 0.06, t, col)
		UI.Ring(cx + s * 0.1, cy + s * 0.14, s * 0.2, t, col, -90, 90, 10)
		return
	elseif name == "copy" then
		UI.Ring(cx, cy, 0, 0, col, 0, 0, 1)
		surface.SetDrawColor(col)
		surface.DrawOutlinedRect(cx - s * 0.32, cy - s * 0.18, s * 0.5, s * 0.52, math.max(1, t))
		surface.DrawOutlinedRect(cx - s * 0.14, cy - s * 0.36, s * 0.5, s * 0.52, math.max(1, t))
		return
	elseif name == "pin" then
		UI.Circle(cx, cy - s * 0.16, s * 0.2, col, 16)
		UI.Line(cx, cy, cx, cy + s * 0.42, t, col)
		return
	elseif name == "clip" then
		UI.Ring(cx, cy - s * 0.16, s * 0.16, t, col, 180, 360, 10)
		UI.Ring(cx, cy + s * 0.16, s * 0.16, t, col, 0, 180, 10)
		UI.Line(cx - s * 0.16, cy - s * 0.16, cx - s * 0.16, cy + s * 0.16, t, col)
		UI.Line(cx + s * 0.16, cy - s * 0.16, cx + s * 0.16, cy + s * 0.16, t, col)
		UI.Line(cx - s * 0.03, cy - s * 0.1, cx - s * 0.03, cy + s * 0.14, t, col)
		return
	elseif name == "smile" then
		UI.Ring(cx, cy, s * 0.42, t, col, 0, 360, 24)
		UI.Circle(cx - s * 0.14, cy - s * 0.1, s * 0.05, col, 8)
		UI.Circle(cx + s * 0.14, cy - s * 0.1, s * 0.05, col, 8)
		UI.Ring(cx, cy + s * 0.02, s * 0.22, t, col, 20, 160, 10)
		return
	elseif name == "gift" then
		draw.RoundedBox(s * 0.04, cx - s * 0.38, cy - s * 0.14, s * 0.76, s * 0.18, col)
		draw.RoundedBox(s * 0.04, cx - s * 0.32, cy + s * 0.08, s * 0.64, s * 0.3, col)
		UI.Ring(cx - s * 0.12, cy - s * 0.26, s * 0.12, t, col, 0, 360, 12)
		UI.Ring(cx + s * 0.12, cy - s * 0.26, s * 0.12, t, col, 0, 360, 12)
		return
	elseif name == "lock" then
		draw.RoundedBox(s * 0.07, cx - s * 0.28, cy - s * 0.06, s * 0.56, s * 0.42, col)
		UI.Ring(cx, cy - s * 0.08, s * 0.2, t, col, 180, 360, 12)
		return
	elseif name == "bookmark" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx - s * 0.26, y = cy - s * 0.38 }, { x = cx + s * 0.26, y = cy - s * 0.38 }, { x = cx + s * 0.26, y = cy + s * 0.4 }, { x = cx, y = cy + s * 0.18 }, { x = cx - s * 0.26, y = cy + s * 0.4 } })
		return
	elseif name == "megaphone" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx - s * 0.36, y = cy - s * 0.12 }, { x = cx + s * 0.28, y = cy - s * 0.36 }, { x = cx + s * 0.28, y = cy + s * 0.3 }, { x = cx - s * 0.36, y = cy + s * 0.08 } })
		return
	elseif name == "people" then
		UI.Circle(cx - s * 0.16, cy - s * 0.14, s * 0.16, col, 12)
		UI.Circle(cx + s * 0.2, cy - s * 0.14, s * 0.14, col, 12)
		draw.RoundedBox(s * 0.14, cx - s * 0.4, cy + s * 0.06, s * 0.48, s * 0.28, col)
		draw.RoundedBox(s * 0.12, cx + s * 0.02, cy + s * 0.06, s * 0.38, s * 0.28, col)
		return
	elseif name == "home" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx, y = cy - s * 0.42 }, { x = cx + s * 0.46, y = cy - s * 0.02 }, { x = cx - s * 0.46, y = cy - s * 0.02 } })
		draw.RoundedBox(s * 0.05, cx - s * 0.32, cy - s * 0.04, s * 0.64, s * 0.44, col)
		return
	elseif name == "globe" then
		UI.Ring(cx, cy, s * 0.44, t, col)
		UI.Line(cx - s * 0.44, cy, cx + s * 0.44, cy, t * 0.8, col)
		for i = 0, 15 do
			local a0, a1 = math.pi * (i / 16 - 0.5), math.pi * ((i + 1) / 16 - 0.5)
			local rx = s * 0.2
			UI.Line(cx + math.cos(a0) * rx, cy + math.sin(a0) * s * 0.44, cx + math.cos(a1) * rx, cy + math.sin(a1) * s * 0.44, t * 0.8, col)
			UI.Line(cx - math.cos(a0) * rx, cy + math.sin(a0) * s * 0.44, cx - math.cos(a1) * rx, cy + math.sin(a1) * s * 0.44, t * 0.8, col)
		end
		return
	elseif name == "clock" or name == "alarm" or name == "stopwatch" or name == "timer" then
		local r = s * 0.38
		local oy = name == "clock" and 0 or s * 0.06
		UI.Ring(cx, cy + oy, r, t, col, 0, 360, 28)
		UI.Line(cx, cy + oy, cx, cy + oy - r * 0.62, t, col)
		if name == "alarm" then
			UI.Line(cx, cy + oy, cx + r * 0.42, cy + oy + r * 0.2, t, col)
			UI.Line(cx - r * 1.05, cy + oy - r * 0.72, cx - r * 0.62, cy + oy - r * 1.12, t * 1.2, col)
			UI.Line(cx + r * 1.05, cy + oy - r * 0.72, cx + r * 0.62, cy + oy - r * 1.12, t * 1.2, col)
		elseif name == "stopwatch" then
			UI.Line(cx - r * 0.3, cy + oy - r * 1.28, cx + r * 0.3, cy + oy - r * 1.28, t * 1.3, col)
			UI.Line(cx, cy + oy - r * 1.28, cx, cy + oy - r, t, col)
		elseif name == "timer" then
			UI.Line(cx, cy + oy, cx + r * 0.5, cy + oy - r * 0.45, t, col)
			UI.Line(cx - r * 0.3, cy + oy - r * 1.28, cx + r * 0.3, cy + oy - r * 1.28, t * 1.3, col)
		else
			UI.Line(cx, cy, cx + r * 0.45, cy + r * 0.25, t, col)
		end
		return
	elseif name == "forward" then
		UI.Line(cx - s * 0.14, cy - s * 0.34, cx + s * 0.18, cy, t, col)
		UI.Line(cx + s * 0.18, cy, cx - s * 0.14, cy + s * 0.34, t, col)
		return
	elseif name == "note" then
		UI.Circle(cx - s * 0.2, cy + s * 0.28, s * 0.14, col, 14)
		UI.Circle(cx + s * 0.26, cy + s * 0.18, s * 0.14, col, 14)
		draw.RoundedBox(0, cx - s * 0.08, cy - s * 0.3, s * 0.07, s * 0.58, col)
		draw.RoundedBox(0, cx + s * 0.33, cy - s * 0.4, s * 0.07, s * 0.58, col)
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx - s * 0.08, y = cy - s * 0.3 }, { x = cx + s * 0.4, y = cy - s * 0.42 }, { x = cx + s * 0.4, y = cy - s * 0.24 }, { x = cx - s * 0.08, y = cy - s * 0.12 } })
		return
	elseif name == "play" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx - s * 0.3, y = cy - s * 0.42 }, { x = cx + s * 0.42, y = cy }, { x = cx - s * 0.3, y = cy + s * 0.42 } })
		return
	elseif name == "pause" then
		draw.RoundedBox(s * 0.04, cx - s * 0.32, cy - s * 0.4, s * 0.22, s * 0.8, col)
		draw.RoundedBox(s * 0.04, cx + s * 0.1, cy - s * 0.4, s * 0.22, s * 0.8, col)
		return
	elseif name == "next" or name == "prev" then
		local d = name == "next" and 1 or -1
		draw.NoTexture()
		surface.SetDrawColor(col)
		UI.PolyAny({ { x = cx - d * s * 0.46, y = cy - s * 0.3 }, { x = cx - d * s * 0.02, y = cy }, { x = cx - d * s * 0.46, y = cy + s * 0.3 } })
		UI.PolyAny({ { x = cx - d * s * 0.02, y = cy - s * 0.3 }, { x = cx + d * s * 0.42, y = cy }, { x = cx - d * s * 0.02, y = cy + s * 0.3 } })
		return
	elseif name == "back15" or name == "fwd15" then
		local d = name == "fwd15" and 1 or -1
		local r = s * 0.42
		if d > 0 then
			UI.Ring(cx, cy, r, t, col, -60, 240, 24)
		else
			UI.Ring(cx, cy, r, t, col, -60 + 0, 240, 24)
		end
		local ax, ay = cx + d * r * 0.5, cy - r * 0.87
		UI.Line(ax, ay, ax - d * s * 0.16, ay - s * 0.13, t, col)
		UI.Line(ax, ay, ax - d * s * 0.16, ay + s * 0.13, t, col)
		draw.SimpleText("15", s > S(30) and "ZPH.xs" or "ZPH.cap", cx, cy + s * 0.02, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	elseif name == "mute" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		surface.DrawRect(cx - s * 0.42, cy - s * 0.14, s * 0.2, s * 0.28)
		UI.PolyAny({ { x = cx - s * 0.22, y = cy - s * 0.14 }, { x = cx + s * 0.06, y = cy - s * 0.38 }, { x = cx + s * 0.06, y = cy + s * 0.38 }, { x = cx - s * 0.22, y = cy + s * 0.14 } })
		UI.Line(cx + s * 0.16, cy - s * 0.14, cx + s * 0.44, cy + s * 0.14, t, col)
		UI.Line(cx + s * 0.44, cy - s * 0.14, cx + s * 0.16, cy + s * 0.14, t, col)
		return
	elseif name == "calendar" then
		draw.RoundedBox(s * 0.1, cx - s * 0.42, cy - s * 0.36, s * 0.84, s * 0.76, col)
		draw.RoundedBox(s * 0.03, cx - s * 0.34, cy - s * 0.12, s * 0.68, s * 0.44, Color(0, 0, 0, 120))
		return
	elseif name == "tray" then
		draw.RoundedBox(s * 0.1, cx - s * 0.42, cy - s * 0.1, s * 0.84, s * 0.44, col)
		UI.Line(cx - s * 0.42, cy - s * 0.04, cx - s * 0.24, cy - s * 0.38, t, col)
		UI.Line(cx + s * 0.42, cy - s * 0.04, cx + s * 0.24, cy - s * 0.38, t, col)
		UI.Line(cx - s * 0.24, cy - s * 0.38, cx + s * 0.24, cy - s * 0.38, t, col)
		return
	elseif name == "list" then
		for i = -1, 1 do
			UI.Circle(cx - s * 0.32, cy + i * s * 0.28, s * 0.07, col, 10)
			UI.Line(cx - s * 0.14, cy + i * s * 0.28, cx + s * 0.42, cy + i * s * 0.28, t, col)
		end
		return
	elseif name == "swap" then
		UI.Line(cx - s * 0.38, cy - s * 0.16, cx + s * 0.36, cy - s * 0.16, t, col)
		UI.Line(cx + s * 0.38, cy - s * 0.16, cx + s * 0.16, cy - s * 0.36, t, col)
		UI.Line(cx + s * 0.38, cy + s * 0.16, cx - s * 0.36, cy + s * 0.16, t, col)
		UI.Line(cx - s * 0.38, cy + s * 0.16, cx - s * 0.16, cy + s * 0.36, t, col)
		return
	elseif name == "arrowdown" then
		UI.Line(cx, cy - s * 0.34, cx, cy + s * 0.3, t, col)
		UI.Line(cx - s * 0.26, cy + s * 0.04, cx, cy + s * 0.32, t, col)
		UI.Line(cx + s * 0.26, cy + s * 0.04, cx, cy + s * 0.32, t, col)
		return
	elseif name == "shuffle" then
		UI.Line(cx - s * 0.42, cy - s * 0.24, cx + s * 0.36, cy + s * 0.24, t, col)
		UI.Line(cx - s * 0.42, cy + s * 0.24, cx + s * 0.36, cy - s * 0.24, t, col)
		UI.Line(cx + s * 0.4, cy - s * 0.24, cx + s * 0.2, cy - s * 0.36, t, col)
		UI.Line(cx + s * 0.4, cy - s * 0.24, cx + s * 0.22, cy - s * 0.08, t, col)
		UI.Line(cx + s * 0.4, cy + s * 0.24, cx + s * 0.2, cy + s * 0.36, t, col)
		UI.Line(cx + s * 0.4, cy + s * 0.24, cx + s * 0.22, cy + s * 0.08, t, col)
		return
	elseif name == "repeat" then
		UI.Ring(cx, cy, s * 0.36, t, col, -70, 250, 24)
		local ax, ay = cx + s * 0.12, cy - s * 0.34
		UI.Line(ax, ay, ax - s * 0.14, ay - s * 0.13, t, col)
		UI.Line(ax, ay, ax - s * 0.14, ay + s * 0.13, t, col)
		return
	elseif name == "chevdown" then
		UI.Line(cx - s * 0.34, cy - s * 0.12, cx, cy + s * 0.18, t, col)
		UI.Line(cx, cy + s * 0.18, cx + s * 0.34, cy - s * 0.12, t, col)
		return
	elseif name == "sun" then
		UI.Circle(cx, cy, s * 0.22, col, 18)
		for i = 0, 7 do
			local a = i * math.pi / 4
			local c1, s1 = math.cos(a), math.sin(a)
			UI.Line(cx + c1 * s * 0.33, cy + s1 * s * 0.33, cx + c1 * s * 0.46, cy + s1 * s * 0.46, t, col)
		end
		return
	elseif name == "speaker" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		surface.DrawRect(cx - s * 0.42, cy - s * 0.14, s * 0.2, s * 0.28)
		surface.DrawPoly({ { x = cx - s * 0.22, y = cy - s * 0.14 }, { x = cx + s * 0.06, y = cy - s * 0.38 }, { x = cx + s * 0.06, y = cy + s * 0.38 }, { x = cx - s * 0.22, y = cy + s * 0.14 } })
		UI.Ring(cx + s * 0.04, cy, s * 0.26, t, col, -45, 45, 8)
		UI.Ring(cx + s * 0.04, cy, s * 0.42, t, col, -45, 45, 8)
		return
	elseif name == "keyboard" then
		draw.RoundedBox(s * 0.1, cx - s * 0.46, cy - s * 0.3, s * 0.92, s * 0.6, col)
		local key = Color(0, 0, 0, 90)
		for row = 0, 1 do
			for k = 0, 3 do
				draw.RoundedBox(1, cx - s * 0.36 + k * s * 0.19, cy - s * 0.2 + row * s * 0.17, s * 0.12, s * 0.11, key)
			end
		end
		draw.RoundedBox(1, cx - s * 0.22, cy + s * 0.14, s * 0.44, s * 0.08, key)
		return
	elseif name == "image" then
		draw.RoundedBox(s * 0.1, cx - s * 0.44, cy - s * 0.34, s * 0.88, s * 0.68, col)
		draw.NoTexture()
		surface.SetDrawColor(0, 0, 0, 110)
		surface.DrawPoly({ { x = cx - s * 0.34, y = cy + s * 0.24 }, { x = cx - s * 0.08, y = cy - s * 0.1 }, { x = cx + s * 0.1, y = cy + s * 0.24 } })
		surface.DrawPoly({ { x = cx - s * 0.02, y = cy + s * 0.24 }, { x = cx + s * 0.16, y = cy + s * 0.02 }, { x = cx + s * 0.34, y = cy + s * 0.24 } })
		UI.Circle(cx + s * 0.2, cy - s * 0.14, s * 0.07, Color(0, 0, 0, 110), 10)
		return
	elseif name == "camera" then
		draw.RoundedBox(s * 0.1, cx - s * 0.44, cy - s * 0.26, s * 0.88, s * 0.58, col)
		draw.RoundedBox(s * 0.04, cx - s * 0.16, cy - s * 0.36, s * 0.32, s * 0.14, col)
		UI.Circle(cx, cy + s * 0.03, s * 0.17, Color(0, 0, 0, 120), 16)
		UI.Circle(cx, cy + s * 0.03, s * 0.1, col, 12)
		return
	elseif name == "arrowup" then
		UI.Line(cx, cy + s * 0.34, cx, cy - s * 0.3, t, col)
		UI.Line(cx - s * 0.26, cy - s * 0.04, cx, cy - s * 0.32, t, col)
		UI.Line(cx + s * 0.26, cy - s * 0.04, cx, cy - s * 0.32, t, col)
		return
	elseif name == "video" then
		draw.RoundedBox(s * 0.1, cx - s * 0.44, cy - s * 0.26, s * 0.58, s * 0.52, col)
		draw.NoTexture()
		surface.SetDrawColor(col)
		surface.DrawPoly({ { x = cx + s * 0.18, y = cy - s * 0.06 }, { x = cx + s * 0.44, y = cy - s * 0.24 }, { x = cx + s * 0.44, y = cy + s * 0.24 }, { x = cx + s * 0.18, y = cy + s * 0.06 } })
		return
	elseif name == "phone" then
		-- слухавка: дуга навколо верхнього правого кута, кінці товщі за середину
		local ox, oy, radius = cx + s * 0.5, cy - s * 0.5, s * 0.78
		for i = 0, 16 do
			local k = i / 16
			local ang = math.rad(92 + 86 * k)
			local thick = 0.09 + 0.07 * math.abs(k - 0.5) * 2
			UI.Circle(ox + math.cos(ang) * radius, oy + math.sin(ang) * radius, s * thick, col, 10)
		end
		return
	elseif name == "back" then
		UI.Line(cx + s * 0.15, cy - s * 0.4, cx - s * 0.2, cy, t, col)
		UI.Line(cx - s * 0.2, cy, cx + s * 0.15, cy + s * 0.4, t, col)
	elseif name == "plus" then
		UI.Line(cx - s * 0.4, cy, cx + s * 0.4, cy, t, col)
		UI.Line(cx, cy - s * 0.4, cx, cy + s * 0.4, t, col)
	elseif name == "close" then
		UI.Line(cx - s * 0.33, cy - s * 0.33, cx + s * 0.33, cy + s * 0.33, t, col)
		UI.Line(cx - s * 0.33, cy + s * 0.33, cx + s * 0.33, cy - s * 0.33, t, col)
	elseif name == "refresh" then
		UI.Ring(cx, cy, s * 0.35, t, col, 35, 305, 24)
		UI.Line(cx + s * 0.2, cy - s * 0.38, cx + s * 0.46, cy - s * 0.38, t, col)
		UI.Line(cx + s * 0.46, cy - s * 0.38, cx + s * 0.42, cy - s * 0.12, t, col)
		UI.Ring(cx, cy, s * 0.35, t, col, 215, 485, 24)
		UI.Line(cx - s * 0.2, cy + s * 0.38, cx - s * 0.46, cy + s * 0.38, t, col)
		UI.Line(cx - s * 0.46, cy + s * 0.38, cx - s * 0.42, cy + s * 0.12, t, col)
	elseif name == "search" then
		UI.Ring(cx - s * 0.08, cy - s * 0.08, s * 0.27, t, col, 0, 360, 24)
		UI.Line(cx + s * 0.12, cy + s * 0.12, cx + s * 0.4, cy + s * 0.4, t, col)
	elseif name == "check" then
		UI.Line(cx - s * 0.38, cy + s * 0.02, cx - s * 0.1, cy + s * 0.3, t, col)
		UI.Line(cx - s * 0.1, cy + s * 0.3, cx + s * 0.4, cy - s * 0.3, t, col)
	elseif name == "info" then
		UI.Ring(cx, cy, s * 0.46, t, col, 0, 360, 24)
		UI.Circle(cx, cy - s * 0.22, t * 0.65, col, 12)
		UI.Line(cx, cy - s * 0.02, cx, cy + s * 0.28, t, col)
	elseif name == "warning" then
		UI.Line(cx, cy - s * 0.48, cx + s * 0.46, cy + s * 0.38, t, col)
		UI.Line(cx + s * 0.46, cy + s * 0.38, cx - s * 0.46, cy + s * 0.38, t, col)
		UI.Line(cx - s * 0.46, cy + s * 0.38, cx, cy - s * 0.48, t, col)
		UI.Line(cx, cy - s * 0.16, cx, cy + s * 0.12, t, col)
		UI.Circle(cx, cy + s * 0.26, t * 0.55, col, 12)
	elseif name == "edit" then
		UI.Line(cx - s * 0.3, cy + s * 0.3, cx + s * 0.32, cy - s * 0.32, t * 1.9, col)
		UI.Line(cx - s * 0.42, cy + s * 0.42, cx - s * 0.32, cy + s * 0.32, t * 0.9, col)
	elseif name == "trash" then
		UI.Box(2, cx - s * 0.28, cy - s * 0.15, s * 0.56, s * 0.55, col)
		UI.Line(cx - s * 0.4, cy - s * 0.25, cx + s * 0.4, cy - s * 0.25, t, col)
		UI.Line(cx - s * 0.12, cy - s * 0.4, cx + s * 0.12, cy - s * 0.4, t, col)
	elseif name == "coin" then
		UI.Ring(cx, cy, s * 0.5, t * 1.1, col, 0, 360, 28)
		draw.SimpleText("$", "ZPH.mdb", cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif name == "crypto" then
		-- шестикутна монета з літерою Z
		local pts = {}
		for i = 0, 5 do
			local a = math.rad(-90 + i * 60)
			pts[#pts + 1] = { x = cx + math.cos(a) * s * 0.5, y = cy + math.sin(a) * s * 0.5 }
		end
		for i = 1, 6 do
			local a, b = pts[i], pts[i % 6 + 1]
			UI.Line(a.x, a.y, b.x, b.y, t, col)
		end
		UI.Line(cx - s * 0.17, cy - s * 0.18, cx + s * 0.17, cy - s * 0.18, t, col)
		UI.Line(cx + s * 0.17, cy - s * 0.18, cx - s * 0.17, cy + s * 0.18, t, col)
		UI.Line(cx - s * 0.17, cy + s * 0.18, cx + s * 0.17, cy + s * 0.18, t, col)
	elseif name == "quiz" then
		-- бульбашка діалогу зі знаком питання
		UI.Ring(cx, cy - s * 0.04, s * 0.44, t, col, 0, 360, 28)
		UI.Line(cx - s * 0.22, cy + s * 0.32, cx - s * 0.34, cy + s * 0.48, t, col)
		UI.Ring(cx, cy - s * 0.12, s * 0.14, t, col, 180, 405, 14)
		UI.Line(cx + s * 0.1, cy - s * 0.02, cx, cy + s * 0.08, t, col)
		UI.Circle(cx, cy + s * 0.22, t * 0.6, col, 10)
	elseif name == "bag" then
		UI.Box(s * 0.12, cx - s * 0.4, cy - s * 0.12, s * 0.8, s * 0.58, col)
		UI.Ring(cx, cy - s * 0.12, s * 0.22, t, col, 180, 360, 14)
	elseif name == "upgrader" then
		for i = -1, 1 do
			local top = cy + i * s * 0.23 - s * 0.04
			local bottom = top + s * 0.22
			UI.Line(cx - s * 0.33, bottom, cx, top, t, col)
			UI.Line(cx, top, cx + s * 0.33, bottom, t, col)
		end
	elseif name == "star" then
		local pts = {}
		for i = 0, 9 do
			local r = (i % 2 == 0) and s * 0.5 or s * 0.22
			local a = math.rad(-90 + i * 36)
			pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
		end
		draw.NoTexture()
		surface.SetDrawColor(col)
		-- зірка опукла частинами: малюємо як віяло трикутників
		for i = 1, 10 do
			local a, b = pts[i], pts[i % 10 + 1]
			PolyAny({ { x = cx, y = cy }, a, b })
		end
	elseif name == "bell" then
		UI.Ring(cx, cy - s * 0.02, s * 0.34, s * 0.34, col, 180, 360, 16)
		UI.Box(2, cx - s * 0.34, cy - s * 0.04, s * 0.68, s * 0.3, col)
		UI.Line(cx - s * 0.42, cy + s * 0.26, cx + s * 0.42, cy + s * 0.26, t, col)
		UI.Circle(cx, cy + s * 0.4, s * 0.09, col, 10)
	elseif name == "flag" then
		UI.Line(cx - s * 0.3, cy - s * 0.42, cx - s * 0.3, cy + s * 0.46, t, col)
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({ { x = cx - s * 0.3, y = cy - s * 0.4 }, { x = cx + s * 0.42, y = cy - s * 0.2 }, { x = cx - s * 0.3, y = cy + s * 0.08 } })
	elseif name == "user" then
		UI.Circle(cx, cy - s * 0.18, s * 0.2, col, 20)
		UI.Ring(cx, cy + s * 0.5, s * 0.38, s * 0.38, col, 180, 360, 16)
	elseif name == "box" then
		UI.Line(cx - s * 0.4, cy - s * 0.28, cx, cy - s * 0.48, t, col)
		UI.Line(cx, cy - s * 0.48, cx + s * 0.4, cy - s * 0.28, t, col)
		UI.Line(cx - s * 0.4, cy - s * 0.28, cx, cy - s * 0.06, t, col)
		UI.Line(cx + s * 0.4, cy - s * 0.28, cx, cy - s * 0.06, t, col)
		UI.Line(cx, cy - s * 0.06, cx, cy + s * 0.45, t, col)
		UI.Line(cx - s * 0.4, cy - s * 0.28, cx - s * 0.4, cy + s * 0.24, t, col)
		UI.Line(cx + s * 0.4, cy - s * 0.28, cx + s * 0.4, cy + s * 0.24, t, col)
		UI.Line(cx - s * 0.4, cy + s * 0.24, cx, cy + s * 0.46, t, col)
		UI.Line(cx + s * 0.4, cy + s * 0.24, cx, cy + s * 0.46, t, col)
	elseif name == "tent" then
		UI.Line(cx - s * 0.45, cy + s * 0.38, cx, cy - s * 0.42, t, col)
		UI.Line(cx, cy - s * 0.42, cx + s * 0.45, cy + s * 0.38, t, col)
		UI.Line(cx - s * 0.45, cy + s * 0.38, cx + s * 0.45, cy + s * 0.38, t, col)
		UI.Line(cx, cy - s * 0.42, cx, cy + s * 0.38, t, col)
		UI.Line(cx, cy + s * 0.12, cx + s * 0.2, cy + s * 0.38, t, col)
	elseif name == "flask" then
		UI.Line(cx - s * 0.15, cy - s * 0.46, cx + s * 0.15, cy - s * 0.46, t, col)
		UI.Line(cx - s * 0.1, cy - s * 0.42, cx - s * 0.1, cy - s * 0.12, t, col)
		UI.Line(cx + s * 0.1, cy - s * 0.42, cx + s * 0.1, cy - s * 0.12, t, col)
		UI.Line(cx - s * 0.1, cy - s * 0.12, cx - s * 0.39, cy + s * 0.34, t, col)
		UI.Line(cx + s * 0.1, cy - s * 0.12, cx + s * 0.39, cy + s * 0.34, t, col)
		UI.Line(cx - s * 0.39, cy + s * 0.34, cx - s * 0.25, cy + s * 0.44, t, col)
		UI.Line(cx + s * 0.39, cy + s * 0.34, cx + s * 0.25, cy + s * 0.44, t, col)
		UI.Line(cx - s * 0.25, cy + s * 0.44, cx + s * 0.25, cy + s * 0.44, t, col)
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({
			{ x = cx - s * 0.25, y = cy + s * 0.2 }, { x = cx + s * 0.25, y = cy + s * 0.2 },
			{ x = cx + s * 0.35, y = cy + s * 0.35 }, { x = cx + s * 0.22, y = cy + s * 0.4 },
			{ x = cx - s * 0.22, y = cy + s * 0.4 }, { x = cx - s * 0.35, y = cy + s * 0.35 },
		})
		UI.Circle(cx + s * 0.12, cy + s * 0.04, t * 0.65, col, 12)
		UI.Circle(cx - s * 0.16, cy + s * 0.12, t * 0.45, col, 12)
	elseif name == "hammer" then
		UI.Line(cx - s * 0.26, cy + s * 0.4, cx + s * 0.23, cy - s * 0.1, t * 1.8, col)
		UI.Line(cx - s * 0.36, cy - s * 0.18, cx - s * 0.08, cy - s * 0.46, t * 1.8, col)
		UI.Line(cx - s * 0.08, cy - s * 0.46, cx + s * 0.38, cy - s * 0.28, t * 1.8, col)
		UI.Line(cx + s * 0.38, cy - s * 0.28, cx + s * 0.17, cy - s * 0.06, t * 1.8, col)
	elseif name == "car" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({ { x = cx - s * 0.46, y = cy + s * 0.2 }, { x = cx - s * 0.34, y = cy - s * 0.12 }, { x = cx - s * 0.16, y = cy - s * 0.3 }, { x = cx + s * 0.23, y = cy - s * 0.3 }, { x = cx + s * 0.4, y = cy - s * 0.05 }, { x = cx + s * 0.48, y = cy + s * 0.2 } })
		UI.Box(2, cx - s * 0.47, cy + s * 0.12, s * 0.94, s * 0.22, col)
		UI.Circle(cx - s * 0.26, cy + s * 0.34, s * 0.12, C.bg2, 16)
		UI.Circle(cx + s * 0.27, cy + s * 0.34, s * 0.12, C.bg2, 16)
	elseif name == "wind" then
		UI.Line(cx - s * 0.42, cy - s * 0.24, cx + s * 0.4, cy - s * 0.24, t, col)
		UI.Line(cx + s * 0.4, cy - s * 0.24, cx + s * 0.48, cy - s * 0.34, t, col)
		UI.Line(cx - s * 0.48, cy, cx + s * 0.24, cy, t, col)
		UI.Line(cx + s * 0.24, cy, cx + s * 0.34, cy + s * 0.1, t, col)
		UI.Line(cx - s * 0.28, cy + s * 0.25, cx + s * 0.08, cy + s * 0.25, t, col)
	elseif name == "cart" then
		UI.Line(cx - s * 0.43, cy - s * 0.34, cx - s * 0.29, cy - s * 0.34, t, col)
		UI.Line(cx - s * 0.29, cy - s * 0.34, cx - s * 0.17, cy + s * 0.2, t, col)
		UI.Line(cx - s * 0.17, cy + s * 0.2, cx + s * 0.32, cy + s * 0.2, t, col)
		UI.Line(cx - s * 0.12, cy + s * 0.03, cx + s * 0.4, cy + s * 0.03, t, col)
		UI.Line(cx - s * 0.2, cy - s * 0.05, cx + s * 0.44, cy - s * 0.05, t, col)
		UI.Circle(cx - s * 0.08, cy + s * 0.4, s * 0.07, col, 16)
		UI.Circle(cx + s * 0.27, cy + s * 0.4, s * 0.07, col, 16)
	elseif name == "forbes" then
		UI.Line(cx - s * 0.25, cy - s * 0.42, cx - s * 0.25, cy + s * 0.42, t * 1.5, col)
		UI.Line(cx - s * 0.25, cy - s * 0.42, cx + s * 0.32, cy - s * 0.42, t * 1.5, col)
		UI.Line(cx - s * 0.25, cy - s * 0.04, cx + s * 0.2, cy - s * 0.04, t * 1.5, col)
	elseif name == "send" then
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({ { x = cx - s * 0.42, y = cy - s * 0.38 }, { x = cx + s * 0.45, y = cy }, { x = cx - s * 0.42, y = cy + s * 0.38 }, { x = cx - s * 0.22, y = cy } })
	elseif name == "shield" then
		local function P(x, y) return { x = cx + s * x, y = cy + s * y } end
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({ P(-0.36, -0.36), P(0, -0.48), P(0.36, -0.36), P(0.36, 0.04), P(0.28, 0.24), P(0.14, 0.38), P(0, 0.46), P(-0.14, 0.38), P(-0.28, 0.24), P(-0.36, 0.04) })
		surface.SetDrawColor(0, 0, 0, 60)
		PolyAny({ P(0, -0.48), P(0.36, -0.36), P(0.36, 0.04), P(0.28, 0.24), P(0.14, 0.38), P(0, 0.46) })
	elseif name == "chat" then
		UI.Ellipse(cx, cy - s * 0.06, s * 0.46, s * 0.36, col, 28)
		draw.NoTexture()
		surface.SetDrawColor(col)
		PolyAny({ { x = cx - s * 0.3, y = cy + s * 0.16 }, { x = cx - s * 0.08, y = cy + s * 0.26 }, { x = cx - s * 0.4, y = cy + s * 0.46 } })
	elseif name == "target" then
		UI.Ring(cx, cy, s * 0.4, t, col, 0, 360, 28)
		UI.Ring(cx, cy, s * 0.18, t, col, 0, 360, 20)
		UI.Line(cx, cy - s * 0.52, cx, cy - s * 0.26, t, col)
		UI.Line(cx, cy + s * 0.26, cx, cy + s * 0.52, t, col)
		UI.Line(cx - s * 0.52, cy, cx - s * 0.26, cy, t, col)
		UI.Line(cx + s * 0.26, cy, cx + s * 0.52, cy, t, col)
	elseif name == "swords" then
		UI.Line(cx - s * 0.34, cy - s * 0.34, cx + s * 0.26, cy + s * 0.26, t, col)
		UI.Line(cx - s * 0.26, cy - s * 0.26, cx - s * 0.4, cy - s * 0.4, t * 1.5, col)
		UI.Line(cx + s * 0.34, cy - s * 0.34, cx - s * 0.26, cy + s * 0.26, t, col)
		UI.Line(cx + s * 0.26, cy - s * 0.26, cx + s * 0.4, cy - s * 0.4, t * 1.5, col)
	elseif name == "stocks" then
		-- стовпчики + лінія росту зі стрілкою
		UI.Box(1, cx - s * 0.42, cy + s * 0.12, s * 0.16, s * 0.3, col)
		UI.Box(1, cx - s * 0.16, cy - s * 0.02, s * 0.16, s * 0.44, col)
		UI.Box(1, cx + s * 0.1, cy - s * 0.18, s * 0.16, s * 0.6, col)
		UI.Line(cx - s * 0.44, cy - s * 0.06, cx - s * 0.1, cy - s * 0.3, t, col)
		UI.Line(cx - s * 0.1, cy - s * 0.3, cx + s * 0.06, cy - s * 0.18, t, col)
		UI.Line(cx + s * 0.06, cy - s * 0.18, cx + s * 0.42, cy - s * 0.44, t, col)
		UI.Line(cx + s * 0.42, cy - s * 0.44, cx + s * 0.24, cy - s * 0.44, t, col)
		UI.Line(cx + s * 0.42, cy - s * 0.44, cx + s * 0.42, cy - s * 0.27, t, col)
	end
end

-- ===== Скло (Liquid Glass) =====
-- Те, що вже намальовано на екрані телефона, копіюється в меншу текстуру й розмивається, а панель
-- малює її у своїй формі. Копія одна на кадр; нижчий шар (fresh) просить свіжу, якщо лежить над іншим склом.
local cv_blur = CreateClientConVar("zph_blur", "1", true, false, "Blur behind the phone's glass panels (turn off for more FPS)", 0, 1)
function UI.BlurOn() return cv_blur:GetBool() end

local glass = {}

local function GlassTarget()
	local W, H = ZPH.Phone:GetSize()
	local w, h = math.ceil(W / 3), math.ceil(H / 3)
	if glass.w == w and glass.h == h then return end
	glass.w, glass.h = w, h
	local name = "zph_glass_" .. w .. "x" .. h
	glass.rt = GetRenderTarget(name, w, h)
	glass.mat = CreateMaterial(name .. "_m", "UnlitGeneric", { ["$basetexture"] = name, ["$ignorez"] = 1, ["$vertexcolor"] = 1 })
	glass.mat:SetTexture("$basetexture", glass.rt)
end

local function GlassGrab(fresh)
	local frame = FrameNumber()
	if glass.frame == frame and not fresh then return end
	glass.frame = frame
	GlassTarget()
	render.SetScissorRect(0, 0, 0, 0, false)
	render.CopyRenderTargetToTexture(glass.rt)
	-- Розмиття псує стан малювання (після нього на екран телефона нічого не лягало), тому на цей час
	-- повністю виходимо з малювання в RT і заходимо назад: матриця панелі, 2D і сама ціль
	cam.PopModelMatrix()
	cam.End2D()
	render.PopRenderTarget()
	-- Власна пара Push/Pop: без неї зіпсований стан запам'ятовувався як основний екран і лишався після повернення з RT.
	-- Тоді на екранах зі склом зникав HUD гри й великий екран, хоч режим і вмикався.
	render.PushRenderTarget(glass.rt)
	render.BlurRenderTarget(glass.rt, 5, 5, 2)
	render.PopRenderTarget()
	render.PushRenderTarget(ZPH.RT)
	cam.Start2D()
	cam.PushModelMatrix(UI.PaintMatrix)
	local c = UI.Clip
	if c then render.SetScissorRect(c[1], c[2], c[3], c[4], true) end
end

-- Опуклий прямокутник із заокругленими кутами як вершини для surface.DrawPoly.
-- uv(x, y) необов'язкова: тоді вершини несуть текстурні координати.
function UI.RoundPoly(x, y, w, h, r, uv)
	r = math.min(r, w / 2, h / 2)
	local verts, seg = {}, 6
	local corners = { { x + w - r, y + r, -90 }, { x + w - r, y + h - r, 0 }, { x + r, y + h - r, 90 }, { x + r, y + r, 180 } }
	for _, c in ipairs(corners) do
		for i = 0, seg do
			local a = math.rad(c[3] + 90 * i / seg)
			local vx, vy = c[1] + math.cos(a) * r, c[2] + math.sin(a) * r
			local v = { x = vx, y = vy }
			if uv then v.u, v.v = uv(vx, vy) end
			verts[#verts + 1] = v
		end
	end
	return verts
end

function UI.Glass(x, y, w, h, r, opts)
	opts = opts or {}
	if not UI.BlurOn() or not UI.PaintS or not IsValid(ZPH.Phone) then
		draw.RoundedBox(r, x, y, w, h, opts.solid or C.glassSolid)
		return
	end
	GlassGrab(opts.fresh)
	if not opts.noShadow then
		for i = 1, 3 do
			draw.RoundedBox(r + i, x - i, y - i + S(2), w + i * 2, h + i * 2, Color(C.shade.r, C.shade.g, C.shade.b, C.shade.a / (i * 6)))
		end
	end
	-- світлий обідець лишається видимим навколо скла
	draw.RoundedBox(r, x, y, w, h, opts.rim or C.rim)
	local W, H = ZPH.Phone:GetSize()
	local px, py, ps = UI.PaintX, UI.PaintY, UI.PaintS
	surface.SetMaterial(glass.mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(UI.RoundPoly(x + 1, y + 1, w - 2, h - 2, math.max(0, r - 1), function(vx, vy)
		return (px + vx * ps) / W, (py + vy * ps) / H
	end))
	draw.RoundedBox(math.max(0, r - 1), x + 1, y + 1, w - 2, h - 2, opts.tint or C.glass)
end

-- ===== Віджети =====
-- Мінімальна висота елемента керування. Застосунки задавали сегментам і полям вводу 32-40 пунктів:
-- у грі в такі смужки важко влучити. Діє лише на SetTall (елементи в стовпчику Dock(TOP));
-- там, де розмір ставить SetSize вручну, макет не чіпаємо.
function UI.MinTall(p, min)
	local setTall = p.SetTall
	p.SetTall = function(s, h) setTall(s, math.max(h or 0, min)) end
	p.SetHeight = p.SetTall
	setTall(p, min)
end

function UI.Label(parent, text, font, col, align)
	local l = vgui.Create("DLabel", parent)
	l:SetText(text)
	l:SetFont(font or "ZPH.md")
	l:SetTextColor(col or C.text)
	if align then l:SetContentAlignment(align) end
	l.ZPH_Align = align or 4
	return l
end

function UI.Button(parent, text, fn, col, font)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Col = col or C.accent
	b.Label = text
	b.Hov = 0
	b.Radius = S(15)
	b.Font = font or "ZPH.mdb"
	b.Paint = function(s, w, h)
		local c = s.Col
		local k = s:IsEnabled() and 1 or 0.4
		-- на світлих кнопках темний текст, інакше він не читається
		-- напівпрозора кнопка лежить на фоні, тож текст звичайного кольору теми
		local textLum = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
		local textCol = (c.a or 255) < 200 and C.text or (textLum > 150 and C.ink or color_white)
		draw.RoundedBox(s.Radius, 0, 0, w, h, Color(c.r, c.g, c.b, (c.a or 255) * k))
		-- натиснута кнопка трохи темнішає, як на iOS
		if s:IsDown() and s:IsEnabled() then draw.RoundedBox(s.Radius, 0, 0, w, h, Color(0, 0, 0, 45)) end
		draw.SimpleText(s.Label, s.Font, w / 2, h / 2, Color(textCol.r, textCol.g, textCol.b, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function(s)
		UI.Click()
		if fn then fn(s) end
	end
	return b
end

function UI.IconButton(parent, icon, fn, col, bg)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Hov = 0
	b.Paint = function(s, w, h)
		local c = bg or C.fill
		draw.RoundedBox(h / 2, 0, 0, w, h, c)
		if s:IsDown() then draw.RoundedBox(h / 2, 0, 0, w, h, Color(0, 0, 0, 40)) end
		UI.Icon(icon, w / 2, h / 2, math.min(w, h) * 0.5, col or C.text)
	end
	b.DoClick = function(s)
		UI.Click()
		if fn then fn(s) end
	end
	return b
end

function UI.Entry(parent, placeholder, numeric)
	local e = vgui.Create("DTextEntry", parent)
	e:SetFont("ZPH.md")
	e:SetNumeric(numeric or false)
	e:SetTextColor(C.text)
	e:SetCursorColor(C.accent)
	e:SetHighlightColor(C.accent)
	e:SetTextInset(S(10), 0)
	e.ZPH_Numeric = numeric == true
	e.Placeholder = placeholder or ""
	UI.MinTall(e, S(46))
	e.Paint = function(s, w, h)
		local editing = s:HasFocus() or ZPH.KeyboardTarget == s
		draw.RoundedBox(S(11), 0, 0, w, h, C.fill)
		local value = s:GetText() or ""
		if value == "" and not editing then
			draw.SimpleText(s.Placeholder, "ZPH.md", S(10), h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		-- Draw entry text in this panel's local RT coordinates. The stock text
		-- painter drifts when called through the phone's manual RT panel walker;
		-- keep the text, selection, and caret anchored to this field instead.
		local length = EntryTextLength(value)
		surface.SetFont("ZPH.md")
		local startIndex = 0
		if editing and isfunction(s.GetScrollStartIndexes) then
			startIndex = math.floor(math.Clamp(select(1, s:GetScrollStartIndexes()) or 0, 0, length))
		end
		local caret = math.Clamp(isfunction(s.GetCaretPos) and (s:GetCaretPos() or length) or length, 0, length)
		startIndex = math.min(startIndex, caret)
		local visibleWidth = math.max(1, w - S(20))
		while editing and startIndex < caret and surface.GetTextSize(EntryTextSlice(value, startIndex + 1, caret)) > visibleWidth do
			startIndex = startIndex + 1
		end
		while editing and startIndex > 0 and surface.GetTextSize(EntryTextSlice(value, startIndex, caret)) < visibleWidth * 0.65 do
			startIndex = startIndex - 1
		end
		local startChar = math.floor(startIndex) + 1
		local endChar = math.floor(length)
		local selectedFrom, selectedTo = 0, 0
		if editing and isfunction(s.GetSelectedTextRange) then
			selectedFrom, selectedTo = s:GetSelectedTextRange()
			selectedFrom = math.Clamp(math.floor(tonumber(selectedFrom) or 0), startIndex, length)
			selectedTo = math.Clamp(math.floor(tonumber(selectedTo) or 0), startIndex, length)
			if selectedFrom > selectedTo then selectedFrom, selectedTo = selectedTo, selectedFrom end
		end

		local x = S(10)
		local textY = h / 2
		if selectedTo > selectedFrom then
			local before = EntryTextSlice(value, startChar, selectedFrom)
			local selected = EntryTextSlice(value, selectedFrom + 1, selectedTo)
			local after = EntryTextSlice(value, selectedTo + 1, endChar)
			local beforeW = surface.GetTextSize(before)
			local selectedW = surface.GetTextSize(selected)
			local _, textH = surface.GetTextSize("Ag")
			draw.SimpleText(before, "ZPH.md", x, textY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.RoundedBox(S(2), x + beforeW, textY - textH / 2, math.max(S(2), selectedW), textH, C.accent)
			draw.SimpleText(selected, "ZPH.md", x + beforeW, textY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(after, "ZPH.md", x + beforeW + selectedW, textY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(EntryTextSlice(value, startChar, endChar), "ZPH.md", x, textY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if editing and math.floor(CurTime() * 2) % 2 == 0 then
			local visibleCaret = math.max(startIndex, caret)
			local caretText = EntryTextSlice(value, startChar, visibleCaret)
			local caretX = math.min(w - S(6), x + surface.GetTextSize(caretText))
			surface.SetDrawColor(C.accent2)
			surface.DrawRect(caretX, h / 2 - S(8), math.max(1, S(1)), S(16))
		end
	end
	e:SetPaintBackground(false)
	local requestFocus = e.RequestFocus
	e.RequestFocus = function(s)
		if IsValid(ZPH.Phone) and s:HasParent(ZPH.Phone) then ZPH.Phone:SetKeyboardInputEnabled(true) end
		return requestFocus(s)
	end
	return e
end

-- клавіатура вмикається тільки коли фокус у полі вводу телефона
hook.Add("OnTextEntryGetFocus", "ZPH_KB_On", function(pnl)
	if IsValid(ZPH.Phone) and pnl:HasParent(ZPH.Phone) then ZPH.Phone:SetKeyboardInputEnabled(true) end
end)
hook.Add("OnTextEntryLoseFocus", "ZPH_KB_Off", function(pnl)
	if IsValid(ZPH.Phone) and pnl:HasParent(ZPH.Phone) then ZPH.Phone:SetKeyboardInputEnabled(false) end
end)

function UI.Scroll(parent)
	local s = vgui.Create("DScrollPanel", parent)
	local sb = s:GetVBar()
	sb:SetWide(S(4))
	sb.Paint = nop
	sb.btnUp.Paint = nop
	sb.btnDown.Paint = nop
	sb.btnGrip.Paint = function(_, w, h) draw.RoundedBox(w / 2, 0, 0, w, h, Color(C.sub.r, C.sub.g, C.sub.b, 110)) end
	return s
end

function UI.Card(parent, h, col)
	local p = vgui.Create("DPanel", parent)
	if h then p:SetTall(h) end
	p.Col = col or C.card
	p.Paint = function(s, w, hh) draw.RoundedBox(S(18), 0, 0, w, hh, s.Col) end
	return p
end

-- Панель навігації iOS: синя стрілка "Back" зліва, назва по центру
function UI.Header(parent, title, onBack)
	local h = vgui.Create("DPanel", parent)
	h:SetTall(S(58))
	h:Dock(TOP)
	h.Title = title
	h.Paint = function(s, w, hh)
		draw.SimpleText(UI.Trunc(s.Title or "", "ZPH.title", w - S(236)), "ZPH.title", w / 2, hh / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local b = vgui.Create("DButton", h)
	b:SetText("")
	b:SetSize(S(112), S(52))
	b:SetPos(S(4), S(3))
	b.Paint = function(s, w, hh)
		local a = s:IsDown() and 120 or 255
		local base = h.BackCol or C.accent
		local col = Color(base.r, base.g, base.b, a)
		UI.Icon("back", S(18), hh / 2, S(34), col, S(3.5))
		draw.SimpleText(h.BackText or "Back", "ZPH.md", S(34), hh / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		UI.Click()
		if onBack then onBack() end
	end
	return h
end

-- Великий заголовок iOS на початку екрана
function UI.LargeTitle(parent, text)
	local l = UI.Label(parent, text, "ZPH.large", C.text)
	l:Dock(TOP)
	l:SetTall(S(52))
	l:DockMargin(S(4), 0, 0, S(6))
	return l
end

-- Підпис над або під групою: дрібний сірий текст
function UI.Caption(parent, text)
	local l = UI.Label(parent, text, "ZPH.xs", C.sub)
	l:Dock(TOP)
	l:SetTall(S(26))
	l:DockMargin(S(16), S(6), S(16), 0)
	return l
end

-- Remaster: порожній стан зі значком, що плаває, і хвилею від нього. Малюється всередині Paint панелі.
function UI.DrawEmpty(w, h, icon, title, sub, col)
	col = col or C.accent
	local t = RealTime()
	local cx, cy = w / 2, h / 2 - S(34) + math.sin(t * 1.6) * S(3)
	local r = S(34)
	local wave = (t * 0.45) % 1
	UI.Ring(cx, cy, r + wave * S(22), math.max(1, S(2)), Color(col.r, col.g, col.b, 70 * (1 - wave)), 0, 360, 40)
	UI.Circle(cx, cy, r, Color(col.r, col.g, col.b, 40), 40)
	UI.Icon(icon, cx, cy, S(34), col, math.max(2, S(2.5)))
	draw.SimpleText(title, "ZPH.title", w / 2, h / 2 + S(26), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if sub and sub ~= "" then
		for i, line in ipairs(UI.Wrap(sub, "ZPH.sm", w - S(56))) do
			draw.SimpleText(line, "ZPH.sm", w / 2, h / 2 + S(56) + (i - 1) * S(23), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

-- Сегментований перемикач iOS: сірий жолоб і біла пігулка, що їде до вибраного пункту
function UI.Segment(parent, opts, cur, fn)
	local p = vgui.Create("DButton", parent)
	p:SetText("")
	p.Cur = cur or 1
	p.Pos = p.Cur
	p.Opts = opts
	UI.MinTall(p, S(46))
	p.Paint = function(s, w, h)
		local r = S(11)
		draw.RoundedBox(r, 0, 0, w, h, C.fill)
		local n = #s.Opts
		s.Pos = Lerp(FrameTime() * 16, s.Pos, s.Cur)
		local cw = (w - S(4)) / n
		local px = S(2) + (s.Pos - 1) * cw
		draw.RoundedBox(r - 1, px, S(3), cw, h - S(5), Color(0, 0, 0, 22))
		local pill = UI.ThemeNow == "dark" and Color(99, 99, 102) or C.card
		draw.RoundedBox(r - 1, px, S(2), cw, h - S(4), pill)
		for i, o in ipairs(s.Opts) do
			local on = i == s.Cur
			draw.SimpleText(UI.Trunc(o, on and "ZPH.head" or "ZPH.sm", cw - S(8)), on and "ZPH.head" or "ZPH.sm", S(2) + (i - 0.5) * cw, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	p.DoClick = function(s)
		local mx = s:CursorPos()
		local idx = math.Clamp(math.floor(mx / (s:GetWide() / #s.Opts)) + 1, 1, #s.Opts)
		if idx ~= s.Cur then
			s.Cur = idx
			UI.Click()
			if fn then fn(idx) end
		end
	end
	return p
end

-- Перемикач iOS: зелений, коли ввімкнено
function UI.Toggle(parent, on, fn)
	local p = vgui.Create("DButton", parent)
	p:SetText("")
	p.On = on and true or false
	p.K = p.On and 1 or 0
	p:SetSize(S(64), S(38))
	p.Paint = function(s, w, h)
		s.K = Lerp(FrameTime() * 16, s.K, s.On and 1 or 0)
		local off, onc = C.fill, C.green
		draw.RoundedBox(h / 2, 0, 0, w, h, off)
		draw.RoundedBox(h / 2, 0, 0, w, h, Color(onc.r, onc.g, onc.b, 255 * s.K))
		local r = h / 2 - S(2)
		local x = S(2) + r + (w - S(4) - r * 2) * s.K
		UI.Circle(x, h / 2 + S(1), r, Color(0, 0, 0, 40), 24)
		UI.Circle(x, h / 2, r, C.knob, 24)
	end
	p.DoClick = function(s)
		s.On = not s.On
		UI.Click()
		if fn then fn(s.On) end
	end
	return p
end

-- Сірий кружок із першою літерою імені, як контакт без фото
function UI.Avatar(cx, cy, r, name)
	UI.Circle(cx, cy, r, Color(142, 142, 147), 28)
	local first = "?"
	name = tostring(name or "")
	if name ~= "" then
		local i = 2
		while i <= #name do
			local byte = string.byte(name, i)
			if byte < 128 or byte >= 192 then break end
			i = i + 1
		end
		first = string.upper(string.sub(name, 1, i - 1))
	end
	draw.SimpleText(first, "ZPH.mdb", cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Верхній рівень застосунку iOS: великий заголовок зліва, кнопки праворуч, без "Back".
-- buttons = { { icon, fn }, ... }; додому ведуть смужка внизу екрана, свайп вправо і Esc.
function UI.TopBar(parent, title, buttons, btnCol)
	local h = vgui.Create("DPanel", parent)
	h:SetTall(S(64))
	h:Dock(TOP)
	h.Title = title
	h.BtnCol = btnCol
	h.Paint = function(s, w, hh)
		draw.SimpleText(UI.Trunc(s.Title or "", "ZPH.large", w - S(120)), "ZPH.large", S(18), hh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	for i, btn in ipairs(buttons or {}) do
		local b = vgui.Create("DButton", h)
		b:SetText("")
		b:SetSize(S(44), S(44))
		b.PerformLayout = function(s) s:SetPos(h:GetWide() - i * S(46) - S(4), S(10)) end
		b.Paint = function(s, w, hh)
			local base = h.BtnCol or C.accent
			local col = s:IsDown() and Color(base.r, base.g, base.b, 120) or base
			UI.Icon(btn[1], w / 2, hh / 2, S(28), col, S(3))
		end
		b.DoClick = function()
			UI.Click()
			btn[2]()
		end
	end
	return h
end

-- Кругла кнопка екрана дзвінка з підписом
function UI.RoundAction(parent, icon, col, label, fn)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(84), S(112))
	b.Paint = function(s, w, h)
		local r = S(38)
		UI.Circle(w / 2, r + S(2), r, col, 40)
		if s:IsDown() then UI.Circle(w / 2, r + S(2), r, Color(0, 0, 0, 60), 40) end
		UI.Icon(icon, w / 2, r + S(2), S(38), color_white, S(3))
		draw.SimpleText(label, "ZPH.xs", w / 2, h - S(14), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		UI.Click()
		fn()
	end
	return b
end

-- ===== Згрупований список iOS =====
-- Біла заокруглена група з рядками, між рядками тонка лінія з відступом
function UI.Group(parent)
	local g = vgui.Create("DPanel", parent)
	g:Dock(TOP)
	g:DockMargin(0, 0, 0, S(22))
	g:SetTall(0)
	g.Rows = {}
	g.Paint = function(s, w, h) draw.RoundedBox(S(18), 0, 0, w, h, C.card) end
	return g
end

-- o: label, value (текст або функція), icon, iconCol, asset, chevron, onClick, toggle (значення), onToggle, tall, sub,
-- drawIcon(x, y, size): своя картинка на місці значка (напр. прев'ю з Workshop)
function UI.Row(g, o)
	local tall = o.tall or (o.sub and S(74) or S(60))
	local r = vgui.Create("DButton", g)
	r:SetText("")
	r:Dock(TOP)
	r:SetTall(tall)
	r.ZPH_Label = o.label
	g.Rows[#g.Rows + 1] = r
	g:SetTall(g:GetTall() + tall)
	local index = #g.Rows
	local left = (o.icon or o.avatar or o.asset or o.drawIcon) and S(66) or S(18)
	local reserve = o.reserve or S(96)
	r.Paint = function(s, w, h)
		if o.onClick and s:IsDown() then
			local first, last = index == 1, index == #g.Rows
			draw.RoundedBoxEx(S(18), 0, 0, w, h, C.fill, first, first, last, last)
		end
		local sz = S(40)
		if o.drawIcon then
			o.drawIcon(S(14), (h - sz) / 2, sz)
		elseif o.asset then
			r.AssetMat = r.AssetMat or Material(o.asset, "smooth")
			surface.SetMaterial(r.AssetMat)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(S(14), (h - sz) / 2, sz, sz)
		elseif o.icon then
			draw.RoundedBox(S(10), S(14), (h - sz) / 2, sz, sz, o.iconCol or C.accent)
			UI.Icon(o.icon, S(14) + sz / 2, h / 2, sz * 0.6, color_white, math.max(2, S(2.5)))
		elseif o.avatar then
			if not (o.avatarSid and ZPH.TgAvatar and ZPH.TgAvatar.Draw(S(34), h / 2, S(21), o.avatarSid)) then
				UI.Avatar(S(34), h / 2, S(21), o.avatar)
			end
		end
		local labelCol = o.labelCol or C.text
		if o.sub then
			draw.SimpleText(UI.Trunc(o.label, "ZPH.md", w - left - reserve), "ZPH.md", left, h / 2 - S(12), labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.Trunc(isfunction(o.sub) and o.sub() or o.sub, "ZPH.xs", w - left - reserve), "ZPH.xs", left, h / 2 + S(13), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(UI.Trunc(o.label, "ZPH.md", w - left - reserve), "ZPH.md", left, h / 2, labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if o.trail then
			UI.Icon(o.trail, w - S(30), h / 2, S(26), o.trailCol or C.accent, S(2))
		end
		local rx = w - S(16)
		if o.chevron then
			local cs = S(18)
			UI.Line(rx - cs * 0.5, h / 2 - cs * 0.45, rx, h / 2, S(2.5), C.sub)
			UI.Line(rx, h / 2, rx - cs * 0.5, h / 2 + cs * 0.45, S(2.5), C.sub)
			rx = rx - S(22)
		end
		local value = o.value
		if isfunction(value) then value = value() end
		if value then draw.SimpleText(tostring(value), o.valueFont or "ZPH.md", rx, h / 2, o.valueCol or C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
	end
	r.PaintOver = function(s, w, h)
		if index < #g.Rows then
			surface.SetDrawColor(C.line)
			surface.DrawRect(left, h - 1, w - left, 1)
		end
	end
	if o.onClick then
		r.DoClick = function()
			UI.Click()
			o.onClick(r)
		end
	else
		r.DoClick = nop
	end
	if o.toggle ~= nil then
		local t = UI.Toggle(r, o.toggle, o.onToggle)
		t.PerformLayout = function(s) s:SetPos(r:GetWide() - s:GetWide() - S(14), (r:GetTall() - s:GetTall()) / 2) end
		r.Toggle = t
	end
	return r
end

-- Панель вкладок iOS: скляна пігулка над низом екрана. tabs = { { label, icon }, ... }
function UI.TabBar(parent, tabs, cur, fn)
	local p = vgui.Create("DPanel", parent)
	p:SetTall(S(76))
	p:SetZPos(50)
	p.Cur = cur or 1
	p.Paint = function(s, w, h)
		UI.Glass(S(14), S(2), w - S(28), h - S(6), (h - S(6)) / 2)
		local n = #tabs
		local cw = (w - S(36)) / n
		draw.RoundedBox((h - S(14)) / 2, S(18) + (s.Cur - 1) * cw, S(6), cw, h - S(14), C.fill)
		for i, t in ipairs(tabs) do
			local x = S(18) + (i - 0.5) * cw
			local col = i == s.Cur and (s.ActiveCol or C.accent) or C.text
			UI.Icon(t[2], x, h / 2 - S(10), S(27), col, S(2.5))
			draw.SimpleText(t[1], "ZPH.tab", x, h / 2 + S(16), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	for i in ipairs(tabs) do
		local b = vgui.Create("DButton", p)
		b:SetText("")
		b.Paint = nop
		b.PerformLayout = function(s)
			local cw = (p:GetWide() - S(36)) / #tabs
			s:SetPos(S(18) + (i - 1) * cw, 0)
			s:SetSize(cw, p:GetTall())
		end
		b.DoClick = function()
			if p.Cur == i then return end
			p.Cur = i
			UI.Click()
			if fn then fn(i) end
		end
	end
	return p
end

-- вибір стрілками
function UI.Cycle(parent, opts, idx, fn)
	local p = vgui.Create("DPanel", parent)
	p.Idx = idx or 1
	p.Opts = opts
	UI.MinTall(p, S(46))
	p.Paint = function(s, w, h)
		draw.RoundedBox(S(12), 0, 0, w, h, C.fill)
		draw.SimpleText(s.Opts[s.Idx] or "", "ZPH.md", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local function step(d)
		p.Idx = ((p.Idx - 1 + d) % #p.Opts) + 1
		UI.Click()
		if fn then fn(p.Idx, p.Opts[p.Idx]) end
	end
	local l = UI.IconButton(p, "back", function() step(-1) end)
	l.PerformLayout = function(s) local z = math.min(S(38), p:GetTall() - S(6)) s:SetSize(z, z) s:SetPos(S(4), (p:GetTall() - z) / 2) end
	local r = UI.IconButton(p, "back", function() step(1) end)
	r.Paint = function(s, w, h)
		s.Hov = Lerp(FrameTime() * 12, s.Hov or 0, s:IsHovered() and 1 or 0)
		draw.RoundedBox(h / 2, 0, 0, w, h, Color(C.card2.r, C.card2.g, C.card2.b, 120 + 120 * s.Hov))
		UI.Icon("back", w / 2 + S(1), h / 2, h * 0.5, C.text)
		-- віддзеркалення зроблено повторною лінією з іншого боку
	end
	r.PerformLayout = function(s) local z = math.min(S(38), p:GetTall() - S(6)) s:SetSize(z, z) s:SetPos(p:GetWide() - z - S(4), (p:GetTall() - z) / 2) end
	-- права стрілка малюється власним способом
	r.Paint = function(s, w, h)
		draw.RoundedBox(h / 2, 0, 0, w, h, C.fill)
		local sz = h * 0.5
		UI.Line(w / 2 - sz * 0.15, h / 2 - sz * 0.4, w / 2 + sz * 0.2, h / 2, math.max(2, sz * 0.12), C.text)
		UI.Line(w / 2 + sz * 0.2, h / 2, w / 2 - sz * 0.15, h / 2 + sz * 0.4, math.max(2, sz * 0.12), C.text)
	end
	function p:SetIndex(i) self.Idx = math.Clamp(i, 1, #self.Opts) end
	return p
end

function UI.Slider(parent, val, fn)
	local p = vgui.Create("DPanel", parent)
	p.ZPH_NoSwipe = true
	p.Val = val or 50
	p.Paint = function(s, w, h)
		local th = S(4)
		local r = S(14)
		local x = math.Clamp(w * s.Val / 100, r, w - r)
		draw.RoundedBox(th / 2, 0, h / 2 - th / 2, w, th, C.fill)
		draw.RoundedBox(th / 2, 0, h / 2 - th / 2, x, th, C.accent)
		UI.Circle(x, h / 2 + S(1), r, Color(0, 0, 0, 45), 28)
		UI.Circle(x, h / 2, r, C.knob, 28)
	end
	local function setFromMouse(s)
		local mx = s:CursorPos()
		s.Val = math.Clamp(math.Round(mx / s:GetWide() * 100), 0, 100)
		if fn then fn(s.Val, false) end
	end
	p.OnMousePressed = function(s) s.Drag = true setFromMouse(s) s:MouseCapture(true) end
	p.OnMouseReleased = function(s)
		s.Drag = false
		s:MouseCapture(false)
		if fn then fn(s.Val, true) end
	end
	p.OnCursorMoved = function(s) if s.Drag then setFromMouse(s) end end
	-- курсор телефона віртуальний, тож OnCursorMoved не приходить - тягнемо в Think
	p.Think = function(s)
		if not s.Drag then return end
		if not input.IsMouseDown(MOUSE_LEFT) then
			s.Drag = false
			s:MouseCapture(false)
			if fn then fn(s.Val, true) end
			return
		end
		local old = s.Val
		local mx = s:CursorPos()
		local v = math.Clamp(math.Round(mx / math.max(1, s:GetWide()) * 100), 0, 100)
		if v ~= old then s.Val = v if fn then fn(v, false) end end
	end
	return p
end

-- Модальне вікно всередині екрана телефона
function UI.Modal(parent, title, h)
	local ov = vgui.Create("DPanel", parent)
	ov:SetSize(parent:GetWide(), parent:GetTall())
	ov:SetPos(0, 0)
	-- нове вікно завжди поверх уже відкритого, інакше підтвердження ховається під вибором
	local z = 500
	for _, other in ipairs(parent:GetChildren()) do
		if other.ZPH_Modal and other ~= ov then z = math.max(z, other:GetZPos() + 1) end
	end
	ov:SetZPos(z)
	ov.ZPH_NoSwipe = true
	ov.ZPH_Modal = true
	ov.ZPH_Theme = IsValid(ZPH.App) and ZPH.App.ZPH_Theme or nil
	ov.A = 0
	ov.Paint = function(s, w, hh)
		s.A = Lerp(FrameTime() * 12, s.A, 1)
		surface.SetDrawColor(0, 0, 0, 110 * s.A)
		surface.DrawRect(0, 0, w, hh)
	end
	ov.OnMousePressed = nop

	h = math.min(h, parent:GetTall() - S(110))
	local card = vgui.Create("DPanel", ov)
	card:SetSize(parent:GetWide() - S(16), h)
	card:SetPos(S(8), parent:GetTall())
	card:MoveTo(S(8), math.max(S(56), parent:GetTall() - h - S(36)), 0.3, 0, 0.25)
	card.Title = title
	card.Paint = function(s, w, hh)
		draw.RoundedBox(S(26), 0, 0, w, hh, C.card)
		draw.RoundedBox(S(2), w / 2 - S(18), S(6), S(36), S(5), C.fill)
		draw.SimpleText(s.Title, "ZPH.title", S(20), S(30), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	function card:Close() if IsValid(ov) then ov:Remove() end end
	local x = UI.IconButton(card, "close", function() card:Close() end, C.sub)
	x:SetSize(S(38), S(38))
	x:SetPos(card:GetWide() - S(52), S(11))
	card.Body = vgui.Create("DPanel", card)
	card.Body:SetPos(S(16), S(56))
	card.Body:SetSize(card:GetWide() - S(32), h - S(70))
	card.Body.Paint = nop
	return card
end

-- Список players online з пошуком
ZPH.PlayerLists = ZPH.PlayerLists or {}
function UI.PlayerList(parent, multi, noSelf)
	local p = vgui.Create("DPanel", parent)
	p.Paint = nop
	p.Sel = {}
	p.SelCount = 0
	local search = UI.Entry(p, "Search players...")
	search:Dock(TOP)
	search:SetTall(S(46))
	search:DockMargin(0, 0, 0, S(8))
	local list = UI.Scroll(p)
	list:Dock(FILL)

	function p:Fill()
		list:Clear()
		local q = string.lower(search:GetText() or "")
		local me = IsValid(LocalPlayer()) and ZPH.SID(LocalPlayer()) or ""
		local data = ZPH.Data.players and ZPH.Data.players.list or {}
		for _, pl in ipairs(data) do
			if not (noSelf and pl.sid == me) and (q == "" or string.find(string.lower(pl.name), q, 1, true)) then
				local row = vgui.Create("DButton", list)
				row:SetText("")
				row:Dock(TOP)
				row:SetTall(S(58))
				row:DockMargin(0, 0, 0, S(6))
				row.Hov = 0
				row.Paint = function(s, w, h)
					local sel = p.Sel[pl.sid] ~= nil
					draw.RoundedBox(S(14), 0, 0, w, h, sel and Color(C.accent.r, C.accent.g, C.accent.b, 46) or C.card)
					UI.Circle(S(30), h / 2, S(20), sel and C.accent or Color(142, 142, 147), 24)
					draw.SimpleText(string.upper(utf8.len(pl.name) > 0 and string.sub(pl.name, 1, utf8.offset(pl.name, 2) - 1) or "?"), "ZPH.mdb", S(30), h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText(UI.Trunc(pl.name, "ZPH.md", w - S(130)), "ZPH.md", S(60), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if pl.lvl > 0 then
						draw.SimpleText(ZPH.RankName(pl.lvl), "ZPH.xs", w - S(40), h / 2, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					end
					if sel then UI.Icon("check", w - S(20), h / 2, S(18), C.green, S(3)) end
				end
				row.DoClick = function()
					UI.Click()
					if multi then
						if p.Sel[pl.sid] then p.Sel[pl.sid] = nil else p.Sel[pl.sid] = pl.name end
					else
						p.Sel = { [pl.sid] = pl.name }
					end
					if p.OnSelect then p.OnSelect(p.Sel) end
				end
			end
		end
	end
	search.OnChange = function() p:Fill() end
	function p:GetSelected() return self.Sel end
	function p:GetFirst()
		for sid, name in pairs(self.Sel) do return sid, name end
	end
	ZPH.PlayerLists[#ZPH.PlayerLists + 1] = p
	ZPH.Send("players_get")
	p:Fill()
	return p
end

-- ===== Wallpapers =====
-- Офіційні шпалери Apple. Де є дві версії, світла й темна міняються разом із темою телефона, як на iPhone.
local WALLS = {
	{ "celosia_light", "celosia_dark" }, { "celosia_blue" },
	{ "p18_silver" }, { "p18_glacier" }, { "p18_black" }, { "p18_burgundy" },
	{ "sky_light", "sky_dark" }, { "shadow_light", "shadow_dark" }, { "halo_light", "halo_dark" }, { "dusk_light", "dusk_dark" },
}
UI.WallGroups = {
	{ "iOS 27", { 1, 2 } },
	{ "iPhone 18 Pro", { 3, 4, 5, 6 } },
	{ "iOS 26", { 7, 8, 9, 10 } },
}
UI.WallCount = #WALLS

local WALL_MATS = {}
function UI.WallMat(i, dark)
	local w = WALLS[i] or WALLS[1]
	local name = (dark and w[2]) or w[1]
	local mat = WALL_MATS[name]
	if not mat then
		mat = Material("zph/wall/" .. name .. ".jpg", "smooth")
		WALL_MATS[name] = mat
	end
	return mat
end

-- файл 660 x 1434: заповнюємо, обрізаючи зайве по краях
function UI.WallUV(w, h)
	local a, aspect = w / h, 660 / 1434
	if a > aspect then
		local v = (1 - aspect / a) / 2
		return 0, v, 1, 1 - v
	end
	local u = (1 - a / aspect) / 2
	return u, 0, 1 - u, 1
end

UI.Wallpapers = {}
for i in ipairs(WALLS) do
	UI.Wallpapers[i] = function(w, h)
		surface.SetMaterial(UI.WallMat(i, UI.ThemeName() == "dark"))
		surface.SetDrawColor(255, 255, 255, 255)
		local u0, v0, u1, v1 = UI.WallUV(w, h)
		surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
	end
end

