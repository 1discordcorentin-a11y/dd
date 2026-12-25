-- oink.industries
-- lua source: lua/zph/cl_app_kit.lua
-- Спільні картки застосунків: шапка-зведення, плитки з числами, кроки "як це працює" з клавішами,
-- іконки рядків як у Параметрах iOS, сітка товарів із моделями. Усі кольори - з теми (UI.C).
-- 9.20: спокійний системний вигляд замість кольорових градієнтів, більший текст і кнопки.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local K = {}
ZPH.AppKit = K

function K.Alpha(col, a) return Color(col.r, col.g, col.b, a) end
local Alpha = K.Alpha

-- Середнє двох кольорів (з пари старого градієнта виходить один рівний колір плитки)
function K.Mix(a, b, k)
	k = k or 0.5
	return Color(Lerp(k, a.r, b.r), Lerp(k, a.g, b.g), Lerp(k, a.b, b.b), 255)
end

-- "YOUR SHIFT" -> "Your Shift": підписи великими літерами дрібним шрифтом погано читались.
-- Текст, у якому вже є малі літери, не чіпаємо.
local SMALL = { a = true, an = true, the = true, to = true, of = true, ["in"] = true, on = true, ["and"] = true, ["or"] = true, ["for"] = true, with = true, at = true, by = true }
local KEEP = { ios = "iOS", iphone = "iPhone", fpp = "FPP", ulx = "ULX", jft = "JFT", tiktok = "TikTok", npc = "NPC", hud = "HUD", fps = "FPS", id = "ID", ui = "UI", pc = "PC", vip = "VIP", ["3d"] = "3D", tv = "TV", usd = "USD", hp = "HP", ok = "OK" }
local niceCache = {}
function K.Nice(text)
	text = tostring(text or "")
	local hit = niceCache[text]
	if hit then return hit end
	local out = text
	if text ~= "" and text == string.upper(text) and string.find(text, "%a") then
		local first = true
		out = string.gsub(string.lower(text), "[%w']+", function(word)
			local res
			if KEEP[word] then
				res = KEEP[word]
			elseif SMALL[word] and not first then
				res = word
			else
				res = string.upper(string.sub(word, 1, 1)) .. string.sub(word, 2)
			end
			first = false
			return res
		end)
	end
	niceCache[text] = out
	return out
end

local GRAD = Material("gui/gradient_down")

-- Заокруглений прямокутник із вертикальним градієнтом c1 -> c2 (лишився для іконок і карток банку)
function K.GradBox(r, x, y, w, h, c1, c2)
	draw.RoundedBox(r, x, y, w, h, c2)
	surface.SetMaterial(GRAD)
	surface.SetDrawColor(c1)
	surface.DrawPoly(UI.RoundPoly(x, y, w, h, r, function(vx, vy) return (vx - x) / w, (vy - y) / h end))
end

-- Рівна кольорова картка: один колір із пари, якою раніше малювали градієнт
function K.FlatBox(r, x, y, w, h, c1, c2)
	draw.RoundedBox(r, x, y, w, h, K.Mix(c1, c2 or c1, 0.6))
end

-- ===== Сторінка: шапка iOS і прокрутка з відступами =====
function K.Page(root, title, onBack)
	local head = UI.Header(root, title, onBack or ZPH.Home)
	local scroll = UI.Scroll(root)
	scroll:Dock(FILL)
	scroll:DockMargin(S(14), S(4), S(14), S(6))
	return scroll, head
end

-- Заголовок розділу: помітний напівжирний текст, як у сучасних застосунках iOS
function K.Section(scroll, text)
	local l = UI.Label(scroll, K.Nice(text), "ZPH.sec", C.text)
	l:Dock(TOP)
	l:SetTall(S(32))
	l:DockMargin(S(6), S(6), 0, S(6))
	return l
end

-- Сірий пояснювальний текст, що переноситься на кілька рядків
function K.Note(scroll, text)
	local p = vgui.Create("DPanel", scroll)
	p:Dock(TOP)
	p:DockMargin(S(8), 0, S(8), S(18))
	p:SetTall(S(22))
	local lines
	p.PerformLayout = function(s, w)
		lines = UI.Wrap(isfunction(text) and text() or text, "ZPH.xs", w)
		local h = #lines * S(22) + S(2)
		if s:GetTall() ~= h then s:SetTall(h) end
	end
	p.Paint = function(s, w, h)
		for i, l in ipairs(lines or {}) do draw.SimpleText(l, "ZPH.xs", 0, (i - 1) * S(22), C.sub) end
	end
	return p
end

-- ===== Значки рядків: кольоровий квадратик із білим символом (як у Параметрах iOS) =====
function K.Tile(bg, icon, glyph)
	return function(x, y, sz)
		draw.RoundedBox(math.floor(sz * 0.26), x, y, sz, sz, bg)
		if glyph then
			draw.SimpleText(glyph, "ZPH.mdb", x + sz / 2, y + sz / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		elseif icon then
			UI.Icon(icon, x + sz / 2, y + sz / 2, sz * 0.6, color_white, math.max(2, S(2.5)))
		end
	end
end

-- Номер кроку в кружку
function K.StepIcon(n, col)
	return function(x, y, sz)
		UI.Circle(x + sz / 2, y + sz / 2, sz / 2, col or C.accent, 28)
		draw.SimpleText(tostring(n), "ZPH.mdb", x + sz / 2, y + sz / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

-- Клавіша з написом; повертає ширину й висоту
function K.Keycap(x, y, label, font)
	font = font or "ZPH.head"
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(label)
	local w, h = math.max(tw + S(18), S(36)), th + S(10)
	draw.RoundedBox(S(8), x, y + S(2), w, h, Alpha(C.sub, 90))
	draw.RoundedBox(S(8), x, y, w, h, C.card2)
	draw.SimpleText(label, font, x + w / 2, y + h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w, h
end

-- Ряд клавіш; "+" малюється як знак між ними
function K.Keys(x, y, keys)
	local kx = x
	for _, k in ipairs(keys) do
		if k == "+" then
			draw.SimpleText("+", "ZPH.md", kx + S(4), y + S(17), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			kx = kx + S(22)
		else
			kx = kx + K.Keycap(kx, y, k) + S(8)
		end
	end
	return kx - x
end

-- Невеликий бейдж-пігулка; повертає ширину
function K.Pill(x, y, text, col, font, alignRight)
	font = font or "ZPH.cap"
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(text)
	local w, h = tw + S(18), th + S(8)
	if alignRight then x = x - w end
	draw.RoundedBox(h / 2, x, y, w, h, Alpha(col, 46))
	draw.SimpleText(text, font, x + w / 2, y + h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w, h
end

-- ===== Шапка застосунку: спокійна картка з великим значенням і плиткою-малюнком праворуч =====
-- o: c1, c2 (колір плитки), label (підпис), value() -> текст, sub() -> текст, art(x, y, w, h) - малюнок.
-- Висота рахується сама з довжини пояснення (o.tall більше не потрібен).
function K.Hero(scroll, o)
	local card = vgui.Create("DPanel", scroll)
	card:Dock(TOP)
	card:SetTall(S(140))
	card:DockMargin(0, 0, 0, S(16))
	local PAD, TILE, SUB_Y, LINE = S(18), o.art and S(104) or 0, S(92), S(22)
	local function TextW(w) return w - PAD * 2 - (o.art and TILE + S(12) or 0) end
	local function SubText()
		local sub = isfunction(o.sub) and o.sub() or o.sub
		return sub and tostring(sub) or ""
	end
	card.PerformLayout = function(s, w)
		local sub = SubText()
		s.SubText, s.SubW = sub, w
		-- рядки поруч із плиткою вужчі, нижче плитки - на всю ширину картки
		local lines, line = {}, ""
		surface.SetFont("ZPH.xs")
		local function Width(i)
			if SUB_Y + (i - 1) * LINE >= PAD + TILE + S(4) then return w - PAD * 2 end
			return TextW(w)
		end
		for word in string.gmatch(sub, "%S+") do
			local test = line == "" and word or (line .. " " .. word)
			if line ~= "" and surface.GetTextSize(test) > Width(#lines + 1) then
				lines[#lines + 1] = line
				line = word
			else
				line = test
			end
		end
		if line ~= "" then lines[#lines + 1] = line end
		s.Lines = lines
		local h = math.max(o.art and (PAD * 2 + TILE) or S(104), SUB_Y + #lines * LINE + S(16))
		if s:GetTall() ~= h then s:SetTall(h) end
	end
	card.Think = function(s)
		if s.SubText ~= SubText() then s:InvalidateLayout() end
	end
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(22), 0, 0, w, h, C.card)
		if o.art then
			local tx, ty = w - TILE - PAD, PAD
			draw.RoundedBox(math.floor(TILE * 0.24), tx, ty, TILE, TILE, K.Mix(o.c1 or C.accent, o.c2 or C.accent, 0.45))
			o.art(tx, ty, TILE, TILE)
		end
		local tw = TextW(w)
		draw.SimpleText(UI.Trunc(K.Nice(o.label or ""), "ZPH.sm", tw), "ZPH.sm", PAD, S(16), C.sub)
		local value = isfunction(o.value) and o.value() or o.value
		if value then draw.SimpleText(UI.Trunc(tostring(value), "ZPH.xl", tw), "ZPH.xl", PAD, S(42), C.text) end
		for i, l in ipairs(s.Lines or {}) do
			draw.SimpleText(l, "ZPH.xs", PAD, SUB_Y + (i - 1) * LINE, C.sub)
		end
	end
	return card
end

-- ===== Плитки з числами в один ряд. items = { { label, value() , col, icon } } =====
function K.Stats(scroll, items)
	local row = vgui.Create("DPanel", scroll)
	row:Dock(TOP)
	row:SetTall(S(104))
	row:DockMargin(0, 0, 0, S(16))
	row.Paint = function(s, w, h)
		local n = #items
		local gap = S(10)
		local tw = (w - gap * (n - 1)) / n
		for i, it in ipairs(items) do
			local x = (i - 1) * (tw + gap)
			draw.RoundedBox(S(18), x, 0, tw, h, C.card)
			local col = (isfunction(it[3]) and it[3]() or it[3]) or C.accent
			if it[4] then
				UI.Circle(x + S(28), S(30), S(15), Alpha(col, 50), 20)
				UI.Icon(it[4], x + S(28), S(30), S(19), col, math.max(1, S(2.2)))
			end
			local lx = it[4] and S(50) or S(16)
			draw.SimpleText(UI.Trunc(K.Nice(it[1]), "ZPH.xs", tw - lx - S(8)), "ZPH.xs", x + lx, S(30), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local v = isfunction(it[2]) and it[2]() or it[2]
			draw.SimpleText(UI.Trunc(tostring(v or "-"), "ZPH.lg", tw - S(28)), "ZPH.lg", x + S(16), h - S(34), col == C.sub and C.text or col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	return row
end

-- ===== Велика кнопка на всю ширину. update(btn) кожен кадр може змінити Label, Col і SetEnabled =====
function K.BigButton(scroll, label, fn, col, update)
	local b = UI.Button(scroll, label, fn, col or C.accent, "ZPH.btn")
	b:Dock(TOP)
	b:SetTall(S(64))
	b:DockMargin(0, 0, 0, S(16))
	b.Radius = S(18)
	if update then b.Think = update end
	return b
end

-- ===== Порожній стан: значок у кружку, заголовок і пояснення =====
function K.Empty(scroll, icon, title, sub, col)
	local card = UI.Card(scroll, S(170))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	local lines
	card.PerformLayout = function(s, w)
		lines = UI.Wrap(sub or "", "ZPH.xs", w - S(48))
		local h = S(134) + #lines * S(22)
		if s:GetTall() ~= h then s:SetTall(h) end
	end
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		local c = col or C.accent
		UI.Circle(w / 2, S(48), S(30), Alpha(c, 45), 32)
		UI.Icon(icon, w / 2, S(48), S(32), c, math.max(2, S(2.5)))
		draw.SimpleText(title, "ZPH.mdb", w / 2, S(100), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		for i, l in ipairs(lines or {}) do
			draw.SimpleText(l, "ZPH.xs", w / 2, S(120) + (i - 1) * S(22), C.sub, TEXT_ALIGN_CENTER)
		end
	end
	return card
end

-- ===== Картка "як це працює": заголовок, малюнок, клавіші, текст =====
-- pic(x, y, w, h) малює картинку; ratio - ширина / висота картинки; keys() -> { "W", "+", "E" }
-- models = { "models/...mdl", ... } - замість малюнка ряд справжніх моделей
function K.HowCard(scroll, title, text, pic, keys, ratio, models)
	local card = UI.Card(scroll, S(10))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.ZPH_Label = title
	ratio = ratio or 2.2
	local hasPic = pic ~= nil or models ~= nil
	local lines
	local TOP_H, LINE = S(52), S(24)
	local function PicH(w) return hasPic and math.floor((w - S(28)) / ratio) or 0 end
	card.PerformLayout = function(s, w)
		lines = UI.Wrap(isfunction(text) and text() or text, "ZPH.sm", w - S(36))
		local h = TOP_H + (hasPic and PicH(w) + S(14) or 0) + #lines * LINE + (keys and S(50) or 0) + S(14)
		if s:GetTall() ~= h then s:SetTall(h) end
		if s.Models then
			local n = #s.Models
			local ph = PicH(w)
			local sz = math.min(ph - S(16), (w - S(28) - S(8) * (n + 1)) / n)
			local total = n * sz + (n - 1) * S(8)
			for i, m in ipairs(s.Models) do
				m:SetSize(sz, sz)
				m:SetPos((w - total) / 2 + (i - 1) * (sz + S(8)), TOP_H + (ph - sz) / 2)
			end
		end
	end
	card.Paint = function(s, w, h)
		local ph = PicH(w)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		draw.SimpleText(UI.Trunc(title, "ZPH.mdb", w - S(36)), "ZPH.mdb", S(18), S(14), C.text)
		if pic then
			pic(S(14), TOP_H, w - S(28), ph)
		elseif models then
			draw.RoundedBox(S(14), S(14), TOP_H, w - S(28), ph, C.card2)
		end
		local ty = TOP_H + (hasPic and ph + S(12) or 0)
		if keys then
			K.Keys(S(18), ty, isfunction(keys) and keys() or keys)
			ty = ty + S(50)
		end
		for i, l in ipairs(lines or {}) do
			draw.SimpleText(l, "ZPH.sm", S(18), ty + (i - 1) * LINE, C.sub)
		end
	end
	if models then
		card.Models = {}
		for _, mdl in ipairs(models) do
			card.Models[#card.Models + 1] = K.Model(card, mdl, S(60))
		end
	end
	return card
end

-- ===== Прев'ю моделей =====
-- Телефон малює панелі сам (WalkPaint), тож рушійний SpawnIcon у нього не потрапляє.
-- Тому кожну модель один раз рендеримо у свою текстуру в HUDPaint (як сцену Mog Battle) і далі малюємо її.
local THUMB = 256
local thumbs, queue = {}, {}

local function ThumbBg()
	local c = C.card2
	return c.r, c.g, c.b
end

function K.Thumb(model)
	if not (isstring(model) and string.EndsWith(model, ".mdl") and file.Exists(model, "GAME")) then return end
	local t = thumbs[model]
	if not t then
		local name = "zph_thumb_" .. util.CRC(model)
		local rt = GetRenderTarget(name, THUMB, THUMB)
		local mat = CreateMaterial(name .. "_mat", "UnlitGeneric", { ["$basetexture"] = rt:GetName() })
		mat:SetTexture("$basetexture", rt)
		t = { rt = rt, mat = mat }
		thumbs[model] = t
		queue[#queue + 1] = model
	end
	-- тло текстури - колір плитки, тож при зміні теми перемальовуємо
	if t.done and t.theme ~= UI.ThemeNow and not t.queued then
		t.queued = true
		queue[#queue + 1] = model
	end
	if t.failed then return end
	return t.done and t.mat or nil
end

local function RenderThumb(model)
	local t = thumbs[model]
	if not t then return end
	t.queued = nil
	local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then t.done, t.failed = true, true return end
	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()
	local mn, mx = ent:GetModelBounds()
	local center = (mn + mx) * 0.5
	local radius = math.max((mx - mn):Length() * 0.5, 1)
	local dir = Vector(1, 0.75, 0.55):GetNormalized()
	local fov = 34
	local dist = radius / math.sin(math.rad(fov * 0.5)) * 0.92
	local pos = center + dir * dist
	local ang = (center - pos):Angle()
	local r, g, b = ThumbBg()
	local pushed, started, suppressed = false, false, false
	local ok, err = pcall(function()
		render.PushRenderTarget(t.rt)
		pushed = true
		render.Clear(r, g, b, 255, true, true)
		cam.Start3D(pos, ang, fov, 0, 0, THUMB, THUMB, 1, dist + radius * 4)
		started = true
		render.SuppressEngineLighting(true)
		suppressed = true
		render.ResetModelLighting(0.42, 0.42, 0.46)
		render.SetModelLighting(BOX_TOP, 1, 1, 1)
		render.SetModelLighting(BOX_FRONT, 0.9, 0.9, 0.95)
		render.SetModelLighting(BOX_RIGHT, 0.6, 0.6, 0.65)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
		render.SetLightingOrigin(center)
		ent:DrawModel()
		render.SuppressEngineLighting(false)
		suppressed = false
		cam.End3D()
		started = false
		render.PopRenderTarget()
		pushed = false
	end)
	if suppressed then render.SuppressEngineLighting(false) end
	if started then pcall(cam.End3D) end
	if pushed then pcall(render.PopRenderTarget) end
	ent:Remove()
	t.done = true
	t.theme = UI.ThemeNow
	if not ok then
		t.failed = true
		print("[ZPH] model preview " .. model .. ": " .. tostring(err))
	end
end

hook.Add("HUDPaint", "ZPH_KitThumbs", function()
	-- по дві моделі за кадр: сітка магазину заповнюється за долі секунди і не гальмує гру
	for _ = 1, 2 do
		local model = table.remove(queue, 1)
		if not model then return end
		RenderThumb(model)
	end
end)

-- Малює прев'ю моделі в заокругленій рамці; поки готується - значок
function K.DrawModel(model, x, y, w, h, icon, col)
	draw.RoundedBox(S(12), x, y, w, h, C.card2)
	local mat = K.Thumb(model)
	if mat then
		local sz = math.min(w, h)
		local px, py = x + (w - sz) / 2, y + (h - sz) / 2
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawPoly(UI.RoundPoly(px, py, sz, sz, S(12), function(vx, vy) return (vx - px) / sz, (vy - py) / sz end))
	else
		UI.Icon(icon or "box", x + w / 2, y + h / 2, math.min(w, h) * 0.42, col or C.sub, math.max(2, S(2)))
	end
end

-- Панель з прев'ю моделі (для рядів моделей у HowCard і сітки)
function K.Model(parent, model, size, icon, col)
	local box = vgui.Create("DPanel", parent)
	box:SetSize(size, size)
	box:SetMouseInputEnabled(false)
	box.Paint = function(s, w, h) K.DrawModel(model, 0, 0, w, h, icon, col) end
	return box
end

-- ===== Сітка товарів у дві колонки =====
-- items = { { id, name, model, icon } }; o.price(item) -> текст, o.state(item) -> label, enabled, col (кнопка),
-- o.badge(item) -> текст/nil (праворуч угорі), o.sub(item) -> другий рядок, o.buy(item)
function K.Grid(scroll, items, o)
	local grid = vgui.Create("DPanel", scroll)
	grid:Dock(TOP)
	grid:DockMargin(0, 0, 0, S(16))
	grid.Paint = UI.Nop
	grid.Tiles = {}
	local gap = S(10)
	for _, it in ipairs(items) do
		local item = it
		local tile = vgui.Create("DPanel", grid)
		tile.ZPH_Label = item.name
		tile.Paint = function(s, w, h)
			draw.RoundedBox(S(18), 0, 0, w, h, C.card)
			-- малюнок займає квадрат зверху (до w - S(30)), під ним назва і другий рядок, внизу кнопка
			draw.SimpleText(UI.Trunc(item.name, "ZPH.head", w - S(24)), "ZPH.head", S(12), w - S(24), C.text)
			local sub = o.sub and o.sub(item)
			if sub then
				local sc = o.subCol and o.subCol(item) or C.sub
				draw.SimpleText(UI.Trunc(sub, "ZPH.xs", w - S(24)), "ZPH.xs", S(12), w + S(2), sc)
			end
			local badge = o.badge and o.badge(item)
			if badge then K.Pill(w - S(16), S(16), badge, o.badgeCol and o.badgeCol(item) or C.green, "ZPH.cap", true) end
		end
		local art = K.Model(tile, item.model, S(60), item.icon, o.iconCol)
		local btn = UI.Button(tile, "", function() if o.buy then o.buy(item) end end, C.accent, "ZPH.head")
		btn.Radius = S(13)
		btn.Think = function(s)
			local label, enabled, col = o.state(item)
			s.Label = label or ""
			s.Col = col or C.accent
			s:SetEnabled(enabled == true)
		end
		tile.PerformLayout = function(s, w, h)
			art:SetSize(w - S(24), w - S(24) - S(18))
			art:SetPos(S(12), S(12))
			btn:SetSize(w - S(24), S(46))
			btn:SetPos(S(12), h - S(58))
		end
		grid.Tiles[#grid.Tiles + 1] = tile
	end
	grid.PerformLayout = function(s, w)
		if w <= 0 then return end
		local tw = math.floor((w - gap) / 2)
		local th = tw + S(112)
		for i, t in ipairs(s.Tiles) do
			local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
			t:SetPos(col * (tw + gap), row * (th + gap))
			t:SetSize(tw, th)
		end
		local rows = math.ceil(#s.Tiles / 2)
		local h = math.max(0, rows * th + (rows - 1) * gap)
		if s:GetTall() ~= h then s:SetTall(h) end
	end
	return grid
end

-- ===== Шкала заповнення: тонка смужка з підписом =====
function K.Bar(x, y, w, h, frac, col, bg)
	draw.RoundedBox(h / 2, x, y, w, h, bg or C.fill)
	frac = math.Clamp(frac or 0, 0, 1)
	if frac > 0 then draw.RoundedBox(h / 2, x, y, math.max(h, w * frac), h, col or C.accent) end
end

-- Справжній кадр із гри (materials/zph/settings/<name>.jpg); якщо файлу немає - fallback(x, y, w, h)
local PICS = {}
function K.Photo(name, fallback)
	return function(x, y, w, h)
		local mat = PICS[name]
		if mat == nil then
			mat = Material("zph/settings/" .. name .. ".jpg", "smooth")
			if mat:IsError() then mat = false end
			PICS[name] = mat
		end
		if not mat then
			if fallback then return fallback(x, y, w, h) end
			draw.RoundedBox(S(12), x, y, w, h, C.card2)
			return
		end
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawPoly(UI.RoundPoly(x, y, w, h, S(12), function(vx, vy) return (vx - x) / w, (vy - y) / h end))
	end
end

-- ===== Контейнер, що перебудовується з даних: висота завжди = сума дітей =====
-- (діти міняють висоту у своєму PerformLayout, тому перевіряємо щокадру)
function K.AutoBox(scroll)
	local box = vgui.Create("DPanel", scroll)
	box:Dock(TOP)
	box:SetTall(0)
	box.Paint = UI.Nop
	box.Think = function(s)
		local h = 0
		for _, c in ipairs(s:GetChildren()) do
			if c:IsVisible() then
				local _, t, _, b = c:GetDockMargin()
				h = h + c:GetTall() + t + b
			end
		end
		if s:GetTall() ~= h then
			s:SetTall(h)
			scroll:InvalidateLayout()
		end
	end
	return box
end

-- ===== Повзунок як у Wheelie: назва, значення, межі, кнопка "Default" =====
-- o: label, hint, value, min, max, default, decimals, fmt(v), set(v) (коли відпустили), pic(x, y, w, h, v)
function K.SliderCard(scroll, o)
	local value = o.value
	local range = math.max(o.max - o.min, 0.0001)
	local decimals = o.decimals or (range > 20 and 0 or (range > 4 and 1 or 2))
	local fmt = o.fmt or function(v) return string.format("%." .. decimals .. "f", v) end
	local picH = o.pic and S(140) or 0
	local hint = o.hint

	local card = UI.Card(scroll, S(166) + picH + (hint and S(24) or 0))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.ZPH_Label = o.label
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		draw.SimpleText(UI.Trunc(o.label, "ZPH.md", w * 0.62), "ZPH.md", S(18), S(14), C.text)
		draw.SimpleText(fmt(value), "ZPH.mdb", w - S(18), S(14), C.accent, TEXT_ALIGN_RIGHT)
		if o.pic then o.pic(S(14), S(50), w - S(28), picH, value) end
		if hint then draw.SimpleText(UI.Trunc(hint, "ZPH.xs", w - S(36)), "ZPH.xs", S(18), S(58) + picH - (o.pic and 0 or S(10)), C.sub) end
	end

	local top = S(58) + picH + (hint and S(26) or 0) - (o.pic and 0 or S(6))
	local slider = UI.Slider(card, (value - o.min) / range * 100, function(v, final)
		value = math.Round(o.min + v / 100 * range, decimals)
		if final and o.set then o.set(value) end
	end)
	slider.PerformLayout = function(s) s:SetPos(S(18), top) s:SetSize(card:GetWide() - S(36), S(38)) end

	local ends = vgui.Create("DPanel", card)
	ends:SetMouseInputEnabled(false)
	ends.Paint = function(s, w, h)
		draw.SimpleText(fmt(o.min), "ZPH.cap", 0, 0, C.sub)
		draw.SimpleText(fmt(o.max), "ZPH.cap", w, 0, C.sub, TEXT_ALIGN_RIGHT)
	end
	ends.PerformLayout = function(s) s:SetPos(S(18), top + S(40)) s:SetSize(card:GetWide() - S(36), S(20)) end

	if o.default ~= nil then
		local def = o.default
		local reset = UI.Button(card, "", function()
			value = def
			slider.Val = (def - o.min) / range * 100
			if o.set then o.set(def) end
		end, C.fill, "ZPH.xs")
		reset.Paint = function(s, w, h)
			local same = math.abs(value - def) < range * 0.005
			draw.RoundedBox(h / 2, 0, 0, w, h, same and Alpha(C.fill, 40) or C.fill)
			draw.SimpleText(same and "Default" or ("Default: " .. fmt(def)), "ZPH.xs", w / 2, h / 2, same and C.sub or C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		reset.PerformLayout = function(s)
			surface.SetFont("ZPH.xs")
			local tw = surface.GetTextSize("Default: " .. fmt(def))
			s:SetSize(tw + S(28), S(34))
			s:SetPos(card:GetWide() - s:GetWide() - S(14), card:GetTall() - S(44))
		end
	end
	return card
end

-- ===== Таблиця лідерів: подіум для трійки і список далі =====
K.MEDAL = { Color(255, 204, 60), Color(200, 206, 216), Color(222, 146, 84) }

-- Кружок з номером місця (золото, срібло, бронза, далі сірий)
function K.RankIcon(rank)
	return function(x, y, sz)
		local col = K.MEDAL[rank]
		UI.Circle(x + sz / 2, y + sz / 2, sz / 2, col or C.fill, 24)
		draw.SimpleText(tostring(rank), "ZPH.head", x + sz / 2, y + sz / 2, col and Color(60, 40, 10) or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

-- getList() -> { { name, online, ... } } або nil (вантажиться); o.value(e) -> текст, o.col - колір значення,
-- o.empty - текст, коли список порожній
function K.Podium(scroll, getList, o)
	local card = UI.Card(scroll, S(228))
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, S(16))
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		local list = getList()
		if not list then
			draw.SimpleText("Loading...", "ZPH.sm", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		if #list == 0 then
			UI.Icon(o.icon or "star", w / 2, h / 2 - S(20), S(36), o.col or C.accent, S(2))
			draw.SimpleText(o.empty or "Nobody here yet", "ZPH.md", w / 2, h / 2 + S(20), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		local order = { 2, 1, 3 }
		local heights = { [1] = S(70), [2] = S(50), [3] = S(36) }
		local cw = (w - S(24)) / 3
		local base = h - S(14)
		for col, rank in ipairs(order) do
			local e = list[rank]
			local x = S(12) + (col - 1) * cw
			local ph = heights[rank]
			local cx = x + cw / 2
			local med = K.MEDAL[rank]
			draw.RoundedBoxEx(S(10), x + S(4), base - ph, cw - S(8), ph, Alpha(med, e and 220 or 30), true, true, false, false)
			draw.SimpleText(tostring(rank), "ZPH.xl", cx, base - ph / 2, e and Color(70, 46, 10) or Alpha(C.sub, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if e then
				local ay = base - ph - S(88)
				UI.Circle(cx, ay, S(25), med, 28)
				if not (e.sid and ZPH.TgAvatar and ZPH.TgAvatar.Draw(cx, ay, S(22), e.sid)) then UI.Avatar(cx, ay, S(22), e.name) end
				if e.online then
					UI.Circle(cx + S(17), ay + S(17), S(6), C.card, 12)
					UI.Circle(cx + S(17), ay + S(17), S(4), C.green, 12)
				end
				draw.SimpleText(UI.Trunc(e.name or "Player", "ZPH.xs", cw - S(8)), "ZPH.xs", cx, ay + S(40), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(o.value(e), "ZPH.head", cw - S(4)), "ZPH.head", cx, ay + S(63), o.col or C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
	return card
end

-- Місця з from і далі. o.value(e), o.sub(e), o.col, o.mine(e) -> підсвітити рядок
function K.RankList(scroll, getList, from, o)
	local ROW = S(66)
	local card = UI.Card(scroll, 0)
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, 0)
	card.Think = function(s)
		local list = getList()
		local n = list and math.max(0, #list - from + 1) or 0
		local h = n * ROW
		if s:GetTall() ~= h then
			s:SetTall(h)
			s:DockMargin(0, 0, 0, n > 0 and S(14) or 0)
			scroll:InvalidateLayout()
		end
	end
	card.Paint = function(s, w, h)
		local list = getList()
		if not list or #list < from then return end
		draw.RoundedBox(S(20), 0, 0, w, h, C.card)
		for rank = from, #list do
			local e = list[rank]
			local y = (rank - from) * ROW
			if o.mine and o.mine(e) then draw.RoundedBox(S(10), S(4), y + S(4), w - S(8), ROW - S(8), Alpha(o.col or C.accent, 40)) end
			K.RankIcon(e.rank or rank)(S(12), y + (ROW - S(32)) / 2, S(32))
			local ax = S(70)
			if not (e.sid and ZPH.TgAvatar and ZPH.TgAvatar.Draw(ax, y + ROW / 2, S(19), e.sid)) then UI.Avatar(ax, y + ROW / 2, S(19), e.name) end
			if e.online then
				UI.Circle(ax + S(14), y + ROW / 2 + S(14), S(6), C.card, 12)
				UI.Circle(ax + S(14), y + ROW / 2 + S(14), S(4), C.green, 12)
			end
			local tx = S(100)
			draw.SimpleText(UI.Trunc(e.name or "Player", "ZPH.md", w - tx - S(130)), "ZPH.md", tx, y + ROW / 2 - (o.sub and S(11) or 0), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if o.sub then draw.SimpleText(UI.Trunc(o.sub(e) or "", "ZPH.xs", w - tx - S(130)), "ZPH.xs", tx, y + ROW / 2 + S(13), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
			draw.SimpleText(o.value(e), "ZPH.mdb", w - S(16), y + ROW / 2, o.col or C.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if rank < #list then
				surface.SetDrawColor(C.line)
				surface.DrawRect(tx, y + ROW - 1, w - tx, 1)
			end
		end
	end
	return card
end

