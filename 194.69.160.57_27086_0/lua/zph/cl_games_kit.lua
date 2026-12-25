-- oink.industries
-- lua source: lua/zph/cl_games_kit.lua
-- Ігри телефона: спільна оболонка для всіх ігор папки Games.
-- Тут меню гри, рахунок, рекорди, пауза, екран кінця гри, частинки, тряска й звуки;
-- сама гра описує лише start/update/draw/press/release (див. GK.Register).
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local GK = ZPH.GameKit or {}
ZPH.GameKit = GK
GK.Defs = GK.Defs or {}
GK.Order = GK.Order or {}

-- ===== Шрифти: створюються під поточний масштаб телефона =====
local FONTS = {}
local FACES = { b = "ZPH SF Display Bold", s = "ZPH SF Text Semibold", l = "ZPH SF Display Light", r = "ZPH SF Text" }
function GK.Font(size, kind)
	kind = kind or "b"
	local key = size .. kind .. "_" .. ZPH.Scale
	if FONTS[key] then return FONTS[key] end
	local name = "ZPH.g" .. size .. kind .. "_" .. string.gsub(tostring(ZPH.Scale), "%.", "_")
	surface.CreateFont(name, { font = FACES[kind] or FACES.b, size = math.max(8, S(size)), weight = 400, extended = true, antialias = true })
	FONTS[key] = name
	return name
end

-- ===== Рекорди: лише на цьому комп'ютері (data/zph/games_best.json) =====
local BEST_FILE = "zph/games_best.json"
local function LoadBest()
	if GK.Best then return end
	GK.Best = util.JSONToTable(file.Read(BEST_FILE, "DATA") or "") or {}
end
function GK.GetBest(id)
	LoadBest()
	return tonumber(GK.Best[id]) or 0
end
function GK.SetBest(id, v)
	LoadBest()
	GK.Best[id] = v
	file.CreateDir("zph")
	file.Write(BEST_FILE, util.TableToJSON(GK.Best))
end

-- ===== Звук =====
local cv_sound = CreateClientConVar("zph_game_sound", "1", true, false, "Phone games: 1 = sound effects on", 0, 1)
function GK.Sfx(name, vol, pitch)
	if not cv_sound:GetBool() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	ply:EmitSound("zph/games/" .. name .. ".wav", 60, pitch or 100, math.Clamp(ZPH.Volume / 100, 0, 1) * (vol or 0.5), CHAN_AUTO)
end

-- ===== Плавність =====
function GK.OutCubic(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
function GK.InOut(t) t = math.Clamp(t, 0, 1) return t < 0.5 and 4 * t ^ 3 or 1 - (-2 * t + 2) ^ 3 / 2 end
function GK.OutBack(t)
	t = math.Clamp(t, 0, 1)
	local c1 = 1.70158
	return 1 + (c1 + 1) * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end
function GK.OutElastic(t)
	if t <= 0 then return 0 end
	if t >= 1 then return 1 end
	return 2 ^ (-10 * t) * math.sin((t * 10 - 0.75) * (2 * math.pi / 3)) + 1
end
function GK.Approach(cur, target, speed, dt) return cur + (target - cur) * math.min(1, speed * dt) end

-- кольори: GK.Lerp - між двома, GK.Hsv - веселка для частинок
function GK.LerpCol(t, a, b)
	return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
end
function GK.Hsv(h, s, v) return HSVToColor(h % 360, s or 0.7, v or 1) end

-- ===== Малювання =====
-- Поворот і масштаб навколо точки: множиться на матрицю панелі, тому працює і в анімаціях телефона
-- surface відсікає фігури за межами панелі ще ДО матриці, тобто все з від'ємними координатами
-- навколо (0,0) зникало б. Тому всередині Push відсікання вимкнене: межі екрана телефона
-- тримає scissor, який ставить WalkPaint.
local pushDepth, clipWas = 0, nil
function GK.Push(x, y, ang, sc)
	local m = Matrix()
	m:Translate(Vector(x, y, 0))
	if ang and ang ~= 0 then m:Rotate(Angle(0, ang, 0)) end
	if sc and sc ~= 1 then m:Scale(Vector(sc, sc, 1)) end
	GK.PushM(m)
end
-- готова матриця (нерівномірний масштаб: переворот карт, стискання блоба)
function GK.PushM(m)
	if pushDepth == 0 then clipWas = DisableClipping(true) end
	pushDepth = pushDepth + 1
	cam.PushModelMatrix(m, true)
end
function GK.Pop()
	cam.PopModelMatrix()
	pushDepth = pushDepth - 1
	if pushDepth <= 0 then
		pushDepth = 0
		DisableClipping(clipWas or false)
	end
end

local UNIT = {}
local function Unit(seg)
	local u = UNIT[seg]
	if u then return u end
	u = {}
	for i = 0, seg - 1 do
		local a = i / seg * math.pi * 2
		u[#u + 1] = { math.cos(a), math.sin(a) }
	end
	UNIT[seg] = u
	return u
end

-- круг: am - множник прозорості (щоб не створювати нових Color щокадру)
local PTS = {}
function GK.Disc(x, y, r, col, am, seg)
	if r <= 0.3 then return end
	seg = seg or math.Clamp(math.floor(r * 0.7), 10, 40)
	local u = Unit(seg)
	for i = 1, seg do
		local p = PTS[i]
		if not p then p = {} PTS[i] = p end
		p.x, p.y = x + u[i][1] * r, y + u[i][2] * r
	end
	for i = #PTS, seg + 1, -1 do PTS[i] = nil end
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, (col.a or 255) * (am or 1))
	surface.DrawPoly(PTS)
end

-- м'яке сяйво навколо об'єкта
function GK.Glow(x, y, r, col, k)
	GK.Spr("glow", x, y, r * 4.4, r * 4.4, 0, col, 0.55 * (k or 1))
end

-- ===== Спрайти й фони (materials/zph/games, малюються скриптом make_game_art.py) =====
local SPR = {}
function GK.Mat(name, tile)
	local key = tile and name .. "#t" or name
	local m = SPR[key]
	if not m then
		local ext = string.find(name, "^bg_") and ".jpg" or ".png"
		m = Material("zph/games/" .. name .. ext, tile and "smooth mips noclamp" or "smooth mips")
		SPR[key] = m
	end
	return m
end

local function SetCol(col, am)
	if col then surface.SetDrawColor(col.r, col.g, col.b, (col.a or 255) * (am or 1))
	else surface.SetDrawColor(255, 255, 255, 255 * (am or 1)) end
end

-- спрайт за центром; rot у градусах, як в екранних координатах (за годинниковою стрілкою)
function GK.Spr(name, x, y, w, h, rot, col, am)
	surface.SetMaterial(GK.Mat(name))
	SetCol(col, am)
	if rot and rot ~= 0 then surface.DrawTexturedRectRotated(x, y, w, h, -rot)
	else surface.DrawTexturedRect(x - w / 2, y - h / 2, w, h) end
end

function GK.SprUV(name, x, y, w, h, u0, v0, u1, v1, col, am)
	surface.SetMaterial(GK.Mat(name))
	SetCol(col, am)
	surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- текстура, що повторюється: tw/th - розмір одного повтору, ox/oy - зсув (прокрутка)
function GK.TileRect(name, x, y, w, h, tw, th, ox, oy, col, am)
	surface.SetMaterial(GK.Mat(name, true))
	SetCol(col, am)
	local u0, v0 = (ox or 0) / tw, (oy or 0) / th
	surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u0 + w / tw, v0 + h / th)
end

function GK.Shadow(x, y, w, h, am)
	GK.Spr("shadow", x, y, w, h, 0, color_black, am or 0.6)
end

-- фон на весь екран без розтягування: обрізається по ширині або висоті; vy - де кадр по вертикалі (0 верх, 1 низ)
function GK.Bg(name, w, h, vy)
	local m = GK.Mat(name)
	local iw, ih = m:Width(), m:Height()
	if iw <= 0 or ih <= 0 then iw, ih = 540, 960 end
	local ia, ca = iw / ih, w / h
	local u0, u1, v0, v1 = 0, 1, 0, 1
	if ia > ca then
		local span = ca / ia
		u0 = (1 - span) / 2
		u1 = u0 + span
	else
		local span = ia / ca
		v0 = (1 - span) * (vy or 0.5)
		v1 = v0 + span
	end
	GK.SprUV(name, 0, 0, w, h, u0, v0, u1, v1)
end

function GK.Ring(x, y, r, th, col, am, a0, a1)
	local c = col
	if am and am ~= 1 then c = Color(col.r, col.g, col.b, (col.a or 255) * am) end
	UI.Ring(x, y, r, th, c, a0, a1, math.Clamp(math.floor(r * 0.6), 16, 64))
end

function GK.Line(x1, y1, x2, y2, t, col, am)
	local c = col
	if am and am ~= 1 then c = Color(col.r, col.g, col.b, (col.a or 255) * am) end
	UI.Line(x1, y1, x2, y2, t, c)
end

-- многокутник у будь-якому порядку вершин (DrawPoly потребує годинникового)
function GK.Poly(pts, col, am)
	local s = 0
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		s = s + (b.x - a.x) * (b.y + a.y)
	end
	if s > 0 then
		local n = #pts
		for i = 1, math.floor(n / 2) do pts[i], pts[n - i + 1] = pts[n - i + 1], pts[i] end
	end
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, (col.a or 255) * (am or 1))
	surface.DrawPoly(pts)
end

-- віяло трикутників із точки (cx, cy) до ламаної pts: для неопуклих фігур (каміння, рамки)
-- open = true: pts - відкрита дуга, останній трикутник не замикається
function GK.Fan(cx, cy, pts, col, open)
	local n = #pts
	local tri = { {}, {}, {} }
	for i = 1, open and n - 1 or n do
		local p, q = pts[i], pts[i % n + 1]
		tri[1].x, tri[1].y = cx, cy
		tri[2].x, tri[2].y = p.x, p.y
		tri[3].x, tri[3].y = q.x, q.y
		GK.Poly(tri, col)
	end
end

function GK.Rect(x, y, w, h, col, am)
	surface.SetDrawColor(col.r, col.g, col.b, (col.a or 255) * (am or 1))
	surface.DrawRect(x, y, w, h)
end

function GK.RBox(r, x, y, w, h, col, am)
	if am and am ~= 1 then col = Color(col.r, col.g, col.b, (col.a or 255) * am) end
	draw.RoundedBox(math.max(0, math.min(r, w / 2, h / 2)), x, y, w, h, col)
end

-- текст із тінню; sc - масштаб (через матрицю, для "вистрибування" чисел)
function GK.Text(txt, size, x, y, col, ax, ay, sc, kind, shadow)
	local font = GK.Font(size, kind)
	ax, ay = ax or TEXT_ALIGN_CENTER, ay or TEXT_ALIGN_CENTER
	if sc and sc ~= 1 then
		GK.Push(x, y, 0, sc)
		x, y = 0, 0
	end
	if shadow ~= false then draw.SimpleText(txt, font, x + S(1), y + S(2), Color(0, 0, 0, 90 * (col.a or 255) / 255), ax, ay) end
	draw.SimpleText(txt, font, x, y, col, ax, ay)
	if sc and sc ~= 1 then GK.Pop() end
end

function GK.Wrap(text, size, maxw) return UI.Wrap(text, GK.Font(size, "r"), maxw) end

local ICON_MATS = {}
function GK.IconMat(id)
	local m = ICON_MATS[id]
	if not m then
		m = Material("zph/apps/ic_g_" .. id .. ".png", "smooth mips")
		ICON_MATS[id] = m
	end
	return m
end

-- кнопка всередині полотна гри: малює і запам'ятовує прямокутник для натискання
function GK.CanvasButton(G, key, x, y, w, h, text, bg, fg, am)
	G.btns[key] = { x = x, y = y, w = w, h = h }
	local hover = G.mx >= x and G.mx <= x + w and G.my >= y and G.my <= y + h
	local press = hover and G.down
	local k = press and 0.95 or 1
	GK.Push(x + w / 2, y + h / 2, 0, k)
	GK.RBox(h / 2, -w / 2, -h / 2, w, h, bg, am)
	if hover and not press then GK.RBox(h / 2, -w / 2, -h / 2, w, h, color_white, 0.12 * (am or 1)) end
	GK.Text(text, 19, 0, 0, Color(fg.r, fg.g, fg.b, 255 * (am or 1)), nil, nil, nil, "s", false)
	GK.Pop()
end

local function InBtn(G, key, x, y)
	local b = G.btns[key]
	return b and x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h
end
GK.InBtn = InBtn

-- ===== Сесія гри =====
local Gm = {}
Gm.__index = Gm

function Gm:Sfx(name, vol, pitch) GK.Sfx(name, vol, pitch) end

-- частинки: n штук із точки, spd - швидкість, grav - гравітація (px/с^2)
function Gm:Burst(x, y, col, n, spd, size, grav, life)
	local parts = self.parts
	for i = 1, n do
		if #parts > 450 then break end
		local a = math.random() * math.pi * 2
		local v = (spd or S(220)) * (0.25 + math.random() * 0.75)
		parts[#parts + 1] = {
			x = x, y = y, vx = math.cos(a) * v, vy = math.sin(a) * v,
			t = 0, life = (life or 0.7) * (0.6 + math.random() * 0.6),
			size = (size or S(4)) * (0.6 + math.random() * 0.8), col = col, grav = grav or 0,
			sq = math.random() < 0.45, rot = math.random() * 360, vr = math.random(-400, 400),
		}
	end
end

-- конфеті кольорами веселки (рекорд, перемога)
function Gm:Confetti(x, y, n)
	for i = 1, n or 40 do
		self:Burst(x, y, GK.Hsv(math.random(0, 360), 0.65, 1), 1, S(520), S(6), S(700), 1.6)
	end
end

function Gm:Float(x, y, text, col, size)
	self.floats[#self.floats + 1] = { x = x, y = y, text = text, col = col or color_white, t = 0, size = size or 22 }
end

function Gm:Wave(x, y, col, r1, dur, th)
	self.waves[#self.waves + 1] = { x = x, y = y, col = col or color_white, t = 0, dur = dur or 0.45, r1 = r1 or S(60), th = th or S(4) }
end

function Gm:Shake(a) self.shake = math.max(self.shake, a or S(8)) end
function Gm:Flash(col, a) self.flashCol, self.flashA = col or color_white, a or 0.5 end

function Gm:Add(n, x, y, col)
	self.score = self.score + n
	self.popT = self.t
	if x then self:Float(x, y, (n >= 0 and "+" or "") .. n, col or Color(255, 230, 120)) end
end

function Gm:Over(won)
	if self.state ~= "play" then return end
	self.state = "over"
	self.overT = self.t
	self.won = won
	self.down = false
	local best = GK.GetBest(self.def.id)
	local better = self.def.lowerBetter and (best == 0 or self.score < best) or (not self.def.lowerBetter and self.score > best)
	self.newBest = better and self.score > 0
	if self.newBest then GK.SetBest(self.def.id, self.score) end
	self.best = self.newBest and self.score or best
	self.confettiDone = false
	if won then
		self:Sfx("win", 0.55)
	else
		self:Sfx("lose", 0.5)
		self:Shake(S(12))
	end
end

function Gm:Start()
	self.state = "play"
	self.score = 0
	self.popT = -10
	self.intro = self.def.noIntro and 0 or 0.85
	self.ptime = 0
	self.d = {}
	self.parts, self.floats, self.waves = {}, {}, {}
	self.won, self.newBest = false, false
	self.def.start(self)
	self:Sfx("start", 0.45)
end

function Gm:Press(x, y)
	self.down = true
	self.px, self.py, self.pt = x, y, self.t
	local st = self.state
	if st == "menu" then
		if self.t - self.openT > 0.25 then self:Start() end
		return
	end
	if st == "paused" then
		self.state = "play"
		self.intro = self.def.noIntro and 0 or 0.5
		UI.Click()
		return
	end
	if st == "over" then
		if self.t - self.overT < 0.9 then return end
		if InBtn(self, "again", x, y) then UI.Click() self:Start()
		elseif InBtn(self, "menu", x, y) then UI.Click() self.state = "menu" self.openT = self.t end
		return
	end
	if st == "play" and (self.intro <= 0 or self.def.pressInIntro) and self.def.press then self.def.press(self, x, y) end
end

function Gm:Release(x, y)
	if not self.down then return end
	self.down = false
	if self.state == "play" and self.def.release then self.def.release(self, x or self.mx, y or self.my) end
end

function Gm:TogglePause()
	if self.state == "play" then
		self.state = "paused"
		self.down = false
	elseif self.state == "paused" then
		self.state = "play"
		self.intro = self.def.noIntro and 0 or 0.5
	end
end

function Gm:Tick(dt)
	self.t = self.t + dt
	if self.state == "paused" then return end
	if self.state == "play" then
		if self.intro > 0 then
			self.intro = self.intro - dt
			if self.def.idle then self.def.idle(self, dt) end
		else
			self.ptime = self.ptime + dt
			self.def.update(self, dt)
		end
	elseif self.state == "over" and self.def.overUpdate then
		self.def.overUpdate(self, dt)
	end
	-- ефекти живуть і після кінця гри
	local parts = self.parts
	for i = #parts, 1, -1 do
		local p = parts[i]
		p.t = p.t + dt
		if p.t >= p.life then
			table.remove(parts, i)
		else
			p.vx, p.vy = p.vx * (1 - 1.6 * dt), p.vy * (1 - 1.6 * dt) + p.grav * dt
			p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
			p.rot = p.rot + p.vr * dt
		end
	end
	for i = #self.floats, 1, -1 do
		local f = self.floats[i]
		f.t = f.t + dt
		if f.t > 0.9 then table.remove(self.floats, i) end
	end
	for i = #self.waves, 1, -1 do
		local w = self.waves[i]
		w.t = w.t + dt
		if w.t > w.dur then table.remove(self.waves, i) end
	end
	self.shake = math.max(0, self.shake - dt * self.shake * 9 - dt * S(4))
	self.flashA = math.max(0, self.flashA - dt * 2.6)
	-- фонові вогники меню
	for _, a in ipairs(self.amb) do
		a.y = a.y - a.v * dt
		a.x = a.x + math.sin(self.t * a.f + a.ph) * S(10) * dt
		if a.y < -S(10) then a.y = self.h + S(10) a.x = math.random() * self.w end
	end
end

function Gm:DrawEffects()
	for _, w in ipairs(self.waves) do
		local k = w.t / w.dur
		local e = GK.OutCubic(k)
		GK.Ring(w.x, w.y, math.max(1, w.r1 * e), math.max(1, w.th * (1 - k)), w.col, 1 - k)
	end
	for _, p in ipairs(self.parts) do
		local k = 1 - p.t / p.life
		local sz = p.size * (0.4 + 0.6 * k)
		if p.sq then
			surface.SetDrawColor(p.col.r, p.col.g, p.col.b, 255 * k)
			draw.NoTexture()
			surface.DrawTexturedRectRotated(p.x, p.y, sz * 1.6, sz, p.rot)
		else
			GK.Disc(p.x, p.y, sz, p.col, k, 8)
		end
	end
	for _, f in ipairs(self.floats) do
		local k = f.t / 0.9
		local sc = k < 0.15 and GK.OutBack(k / 0.15) or 1
		GK.Text(f.text, f.size, f.x, f.y - S(50) * GK.OutCubic(k), Color(f.col.r, f.col.g, f.col.b, 255 * (1 - k ^ 2)), nil, nil, math.max(0.01, sc))
	end
end

-- ===== Оверлеї оболонки =====
local function DrawMenu(G, w, h)
	local def = G.def
	local k = GK.OutCubic((G.t - G.openT) / 0.45)
	local ink = def.light and Color(30, 28, 36) or color_white
	-- фон гри лишається видно, лише приглушений, щоб текст читався
	GK.Rect(0, 0, w, h, def.light and color_white or color_black, (def.light and 0.55 or 0.5) * k)
	local cx = w / 2
	local iconS = math.min(w * 0.42, h * 0.26)
	local iy = h * 0.27 + math.sin(G.t * 2.2) * S(8)
	local tilt = math.sin(G.t * 1.6) * 5
	GK.Shadow(cx, iy + iconS * 0.56, iconS * 0.9, iconS * 0.22, 0.55)
	GK.Push(cx, iy, tilt, GK.OutBack(math.min(1, (G.t - G.openT) / 0.5)) * (1 + math.sin(G.t * 3) * 0.02))
	surface.SetMaterial(GK.IconMat(def.id))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(-iconS / 2, -iconS / 2, iconS, iconS)
	GK.Pop()
	local ty = iy + iconS * 0.5 + S(46)
	GK.Text(def.name, 38, cx, ty, Color(ink.r, ink.g, ink.b, 255 * k), nil, nil, nil, nil, not def.light)
	local best = GK.GetBest(def.id)
	local bestTxt = best > 0 and ("Best: " .. (def.fmt and def.fmt(best) or string.Comma(best))) or "No record yet"
	GK.Text(bestTxt, 17, cx, ty + S(36), Color(ink.r, ink.g, ink.b, 180 * k), nil, nil, nil, "s", not def.light)
	-- "Tap to play" дихає
	local pulse = 1 + math.sin(G.t * 4) * 0.05
	local pw, ph = S(190), S(54)
	local py = ty + S(82)
	GK.Push(cx, py + ph / 2, 0, pulse * k)
	GK.RBox(ph / 2, -pw / 2, -ph / 2, pw, ph, def.accent or C.accent)
	GK.Text("Tap to play", 20, 0, 0, def.accentInk or color_white, nil, nil, nil, "s", false)
	GK.Pop()
	-- як грати
	local lines = GK.Wrap(def.how or "", 15, w - S(60))
	local ly = math.max(py + ph + S(28), h - S(30) - #lines * S(20))
	for i, l in ipairs(lines) do
		GK.Text(l, 15, cx, ly + (i - 1) * S(20), Color(ink.r, ink.g, ink.b, 190 * k), nil, nil, nil, "r", false)
	end
end

local function DrawOver(G, w, h)
	local def = G.def
	local t = G.t - G.overT - 0.45
	if t < 0 then return end
	local a = math.min(1, t / 0.3)
	GK.Rect(0, 0, w, h, Color(0, 0, 0), 0.55 * a)
	local e = GK.OutBack(math.min(1, t / 0.5))
	local cw, ch = math.min(w - S(40), S(340)), S(330)
	local cx, cy = w / 2, h / 2 + (1 - e) * h * 0.6
	local x, y = cx - cw / 2, cy - ch / 2
	GK.RBox(S(30), x, y, cw, ch, Color(28, 28, 36, 245))
	GK.RBox(S(30), x, y, cw, S(6), def.accent or C.accent, 0)
	local title = G.won and (def.winText or "You win!") or (def.overText or "Game over")
	GK.Text(title, 30, cx, y + S(44), G.won and Color(120, 255, 160) or color_white)
	-- рахунок рахується вгору
	local shown = G.score
	local ct = math.Clamp((t - 0.25) / 0.8, 0, 1)
	if not def.fmt then shown = math.floor(G.score * GK.OutCubic(ct) + 0.5) end
	local scoreTxt = def.fmt and def.fmt(G.score) or string.Comma(shown)
	GK.Text(def.scoreName or "Score", 15, cx, y + S(92), Color(255, 255, 255, 140), nil, nil, nil, "s")
	GK.Text(scoreTxt, 56, cx, y + S(140), color_white, nil, nil, ct < 1 and 1 or 1 + math.max(0, 0.25 - (t - 1.05)) * 0.8)
	if G.newBest and ct >= 1 then
		if not G.confettiDone then
			G.confettiDone = true
			G:Confetti(cx, y + S(140), 60)
			G:Sfx("power", 0.4)
		end
		local bk = GK.OutElastic(math.min(1, (t - 1.05) / 0.6))
		GK.Push(cx, y + S(190), -4, bk)
		GK.RBox(S(14), -S(70), -S(15), S(140), S(30), Color(255, 204, 0))
		GK.Text("New best!", 16, 0, 0, Color(40, 30, 0), nil, nil, nil, "s", false)
		GK.Pop()
	else
		local bestTxt = def.fmt and def.fmt(G.best) or string.Comma(G.best)
		GK.Text("Best: " .. bestTxt, 16, cx, y + S(190), Color(255, 255, 255, 150), nil, nil, nil, "s")
	end
	local ba = math.Clamp((t - 0.45) / 0.3, 0, 1)
	local bw = (cw - S(54)) / 2
	GK.CanvasButton(G, "menu", x + S(18), y + ch - S(80), bw, S(52), "Menu", Color(60, 60, 72), color_white, ba)
	GK.CanvasButton(G, "again", x + S(36) + bw, y + ch - S(80), bw, S(52), "Play again", def.accent or C.accent, def.accentInk or color_white, ba)
end

local function DrawIntro(G, w, h)
	local k = 1 - G.intro / 0.85
	local txt = k < 0.55 and "Ready" or "Go!"
	local kk = k < 0.55 and k / 0.55 or (k - 0.55) / 0.45
	local sc = 0.6 + GK.OutBack(math.min(1, kk * 2)) * 0.6
	GK.Text(txt, 54, w / 2, h * 0.42, Color(255, 255, 255, 255 * math.min(1, (1 - kk) * 3)), nil, nil, sc)
end

local function DrawPaused(G, w, h)
	GK.Rect(0, 0, w, h, Color(0, 0, 0), 0.55)
	GK.RBox(S(8), w / 2 - S(26), h * 0.4 - S(36), S(18), S(72), color_white)
	GK.RBox(S(8), w / 2 + S(8), h * 0.4 - S(36), S(18), S(72), color_white)
	GK.Text("Paused", 34, w / 2, h * 0.4 + S(74), color_white)
	GK.Text("Tap to continue", 17, w / 2, h * 0.4 + S(112), Color(255, 255, 255, 150 + 60 * math.sin(G.t * 4)), nil, nil, nil, "s")
end

local function DrawHud(G, w, h)
	if G.def.hud == false then return end
	local pk = math.max(0, 1 - (G.t - G.popT) / 0.25)
	local txt = G.def.scoreText and G.def.scoreText(G) or string.Comma(G.score)
	GK.Text(txt, 46, w / 2, S(38), G.def.light and Color(30, 28, 36) or color_white, nil, nil, 1 + pk * 0.3, nil, not G.def.light)
end

-- ===== Застосунок гри =====
local function TopButton(parent, icon, fn)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(40), S(40))
	b.Paint = function(s, w, h)
		-- на світлому фоні кнопка темна, щоб біла іконка читалась
		if s.Light then GK.Disc(w / 2, h / 2, w / 2, Color(30, 28, 36), s:IsDown() and 0.55 or 0.8, 24)
		else GK.Disc(w / 2, h / 2, w / 2, Color(255, 255, 255), s:IsDown() and 0.3 or (s:IsHovered() and 0.2 or 0.12), 24) end
		s.DrawIcon(w, h)
	end
	b.DoClick = function() UI.Click() fn() end
	return b
end

function GK.Build(root, def)
	local G = setmetatable({
		def = def, state = "menu", t = 0, openT = 0, score = 0, popT = -10, intro = 0, ptime = 0,
		d = {}, parts = {}, floats = {}, waves = {}, btns = {}, amb = {},
		shake = 0, flashA = 0, flashCol = color_white, mx = 0, my = 0, w = 100, h = 100, down = false,
	}, Gm)
	root.Game = G

	local bg1, bg2 = def.bg1 or Color(20, 20, 30), def.bg2 or Color(8, 8, 12)
	root.Paint = function(s, w, h)
		if def.bg then GK.Bg(def.bg, w, h, def.bgShift and def.bgShift(G) or nil)
		elseif def.background then def.background(G, w, h)
		else UI.GradV(0, 0, w, h, bg1, bg2, 32) end
		-- смуга під статус-баром і заголовком: текст читається на будь-якому фоні
		GK.Rect(0, 0, w, S(98), def.light and color_white or color_black, def.light and 0.6 or 0.4)
	end

	local top = vgui.Create("DPanel", root)
	top:Dock(TOP)
	top:SetTall(S(46))
	top.Paint = function(s, w, h)
		GK.Text(def.name, 19, w / 2, h / 2, def.light and Color(30, 28, 36) or color_white, nil, nil, nil, "s", false)
	end
	local back = vgui.Create("DButton", top)
	back:SetText("")
	back:SetSize(S(110), S(44))
	back:SetPos(S(4), S(1))
	back.Paint = function(s, w, h)
		local col = def.light and Color(30, 28, 36, s:IsDown() and 110 or 230) or Color(255, 255, 255, s:IsDown() and 110 or 230)
		UI.Icon("back", S(16), h / 2, S(30), col, S(3))
		draw.SimpleText("Games", "ZPH.md", S(30), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	back.DoClick = function()
		UI.Click()
		if G.state == "play" then G:TogglePause() end
		ZPH.AppBack()
	end
	local pause = TopButton(top, "pause", function()
		if G.state == "play" or G.state == "paused" then G:TogglePause() end
	end)
	pause.DrawIcon = function(w, h)
		if G.state == "paused" then
			GK.Poly({ { x = w * 0.4, y = h * 0.3 }, { x = w * 0.72, y = h * 0.5 }, { x = w * 0.4, y = h * 0.7 } }, color_white)
		else
			surface.SetDrawColor(255, 255, 255, (G.state == "play") and 255 or 90)
			surface.DrawRect(w * 0.36, h * 0.3, w * 0.1, h * 0.4)
			surface.DrawRect(w * 0.54, h * 0.3, w * 0.1, h * 0.4)
		end
	end
	local snd = TopButton(top, "sound", function()
		RunConsoleCommand("zph_game_sound", cv_sound:GetBool() and "0" or "1")
	end)
	snd.DrawIcon = function(w, h)
		local col = color_white
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawRect(w * 0.28, h * 0.4, w * 0.12, h * 0.2)
		GK.Poly({ { x = w * 0.38, y = h * 0.4 }, { x = w * 0.54, y = h * 0.27 }, { x = w * 0.54, y = h * 0.73 }, { x = w * 0.38, y = h * 0.6 } }, col)
		if cv_sound:GetBool() then
			GK.Ring(w * 0.52, h * 0.5, w * 0.2, S(2), col, 1, -50, 50)
		else
			GK.Line(w * 0.62, h * 0.4, w * 0.76, h * 0.6, S(2), col)
			GK.Line(w * 0.76, h * 0.4, w * 0.62, h * 0.6, S(2), col)
		end
	end
	pause.Light, snd.Light = def.light, def.light
	top.PerformLayout = function(s, w, h)
		pause:SetPos(w - S(50), S(3))
		snd:SetPos(w - S(96), S(3))
	end

	local cv = vgui.Create("DPanel", root)
	cv:Dock(FILL)
	cv.ZPH_NoSwipe = true
	cv.ZPH_Label = "GameCanvas_" .. def.id
	G.panel = cv
	for i = 1, 22 do
		G.amb[i] = { x = math.random() * S(400), y = math.random() * S(800), r = S(math.random(2, 5)), v = S(math.random(12, 40)), f = math.random() * 2 + 0.5, ph = math.random() * 6, al = 0.15 + math.random() * 0.3 }
	end
	cv.OnMousePressed = function(s, code)
		if code ~= MOUSE_LEFT then return end
		local x, y = s:CursorPos()
		G.mx, G.my = x, y
		G:Press(x, y)
	end
	cv.OnMouseReleased = function(s, code)
		if code ~= MOUSE_LEFT then return end
		local x, y = s:CursorPos()
		G.mx, G.my = x, y
		G:Release(x, y)
	end
	cv.Think = function(s)
		local now = RealTime()
		local dt = math.Clamp(now - (s.LastT or now), 0, 1 / 20)
		s.LastT = now
		G.w, G.h = s:GetSize()
		G.mx, G.my = s:CursorPos()
		-- кнопку могли відпустити поза телефоном або вимкнути курсор
		if G.down and (not input.IsMouseDown(MOUSE_LEFT) or not ZPH.CursorOn) then G:Release() end
		-- згорнутий застосунок не грає далі
		if ZPH.App ~= root and G.state == "play" then G:TogglePause() end
		G:Tick(dt)
	end
	cv.Paint = function(s, w, h)
		G.btns = {}
		local ok, err
		if G.state ~= "menu" then
			local ox, oy = 0, 0
			if G.shake > 0.3 then ox, oy = (math.random() - 0.5) * 2 * G.shake, (math.random() - 0.5) * 2 * G.shake end
			GK.Push(ox, oy)
			ok, err = pcall(def.draw, G, w, h)
			G:DrawEffects()
			GK.Pop()
			if not ok then
				-- гра впала: показуємо помилку замість порожнього екрана
				ErrorNoHalt("[ZPH games] " .. def.id .. ": " .. tostring(err) .. "\n")
				GK.Text("Game error", 20, w / 2, h / 2, Color(255, 120, 120))
				G.state = "menu"
			end
			if G.state ~= "over" then DrawHud(G, w, h) end
		end
		if G.flashA > 0 then GK.Rect(0, 0, w, h, G.flashCol, G.flashA) end
		if G.state == "menu" then DrawMenu(G, w, h)
		elseif G.state == "paused" then DrawPaused(G, w, h)
		elseif G.state == "over" then DrawOver(G, w, h)
		elseif G.intro > 0 and not def.noIntro then DrawIntro(G, w, h) end
	end
	root.OnClose = function()
		if G.state == "play" then G:TogglePause() end
	end
end

-- ===== Реєстрація гри =====
-- def: name, how, accent, bg1/bg2, start(G), update(G, dt), draw(G, w, h), press(G, x, y), release(G, x, y),
-- optional: hud=false, scoreText(G), scoreName, fmt(v), lowerBetter, noIntro, winText, overText, idle, overUpdate
function GK.Register(id, def)
	def.id = id
	GK.Defs[id] = def
	if not table.HasValue(GK.Order, id) then GK.Order[#GK.Order + 1] = id end
	local folder = ZPH.HomeFolders and ZPH.HomeFolders["@games"]
	if folder and not table.HasValue(folder.apps, "g_" .. id) then folder.apps[#folder.apps + 1] = "g_" .. id end
	ZPH.RegisterApp("g_" .. id, {
		name = def.name, icon = "star", asset = "zph/apps/ic_g_" .. id .. ".png",
		c1 = def.accent, c2 = def.bg1, theme = def.light and "light" or "dark",
		build = function(root) GK.Build(root, def) end,
	})
end

-- спільні утиліти для ігор
function GK.Dist2(x1, y1, x2, y2) return (x1 - x2) ^ 2 + (y1 - y2) ^ 2 end
function GK.CircleRect(cx, cy, r, x, y, w, h)
	local nx, ny = math.Clamp(cx, x, x + w), math.Clamp(cy, y, y + h)
	return (cx - nx) ^ 2 + (cy - ny) ^ 2 <= r * r, nx, ny
end
function GK.Shuffle(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

