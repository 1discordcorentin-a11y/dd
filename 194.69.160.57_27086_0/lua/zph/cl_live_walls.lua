-- oink.industries
-- lua source: lua/zph/cl_live_walls.lua
-- Живі шпалери (Aurora, Bokeh, Night Sky, Waves) і паралакс: шпалера трохи відстає, коли гравець повертає погляд,
-- як "Perspective Zoom" на iPhone. Шари живих шпалер зсуваються по-різному, тому видно глибину.
-- Малюються щокадру прямо в екран телефона; світла й темна версії міняються з темою.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local soft = Material("zph/fx/soft.png", "smooth")
local bokehMat = Material("zph/fx/bokeh.png", "smooth")

local cv_par = CreateClientConVar("zph_parallax", "1", true, false, "1 = the wallpaper moves a little when you look around", 0, 1)
function UI.ParallaxOn() return cv_par:GetBool() end

-- стале "випадкове" число для зірки, бульбашки тощо
local function R(i, k)
	local v = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
	return v - math.floor(v)
end

local function Blob(mat, x, y, r, col, a)
	surface.SetMaterial(mat)
	surface.SetDrawColor(col.r, col.g, col.b, a)
	surface.DrawTexturedRect(x - r, y - r, r * 2, r * 2)
end

-- додавання кольору: світіння не бруднить те, що під ним
local function Additive(on)
	if on then
		render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
	else
		render.OverrideBlend(false)
	end
end

local function Grad(x, y, w, h, stops)
	-- кілька зупинок градієнта зверху вниз
	local n = 40
	local sh = h / n
	for i = 0, n - 1 do
		local f = i / (n - 1)
		local a, b = stops[1], stops[#stops]
		local k = 0
		for j = 1, #stops - 1 do
			if f >= stops[j][1] and f <= stops[j + 1][1] then
				a, b = stops[j], stops[j + 1]
				k = (f - a[1]) / math.max(0.0001, b[1] - a[1])
				break
			end
		end
		surface.SetDrawColor(Lerp(k, a[2].r, b[2].r), Lerp(k, a[2].g, b[2].g), Lerp(k, a[2].b, b[2].b), 255)
		surface.DrawRect(x, y + math.floor(i * sh), w, math.ceil(sh) + 1)
	end
end

-- гірський хребет із трапецій (surface.DrawPoly малює лише опуклі фігури)
local function Ridge(x, y, w, h, base, amp, seed, col, shift)
	draw.NoTexture()
	surface.SetDrawColor(col)
	local n = 28
	local function H(k)
		local t = k / n
		return base - amp * (0.55 * math.abs(math.sin(t * 7.1 + seed)) + 0.3 * math.sin(t * 17.3 + seed * 2) + 0.15 * math.sin(t * 41 + seed * 3))
	end
	for k = 0, n - 1 do
		local x0, x1 = x + k / n * w + shift, x + (k + 1) / n * w + shift + 1
		UI.PolyAny({ { x = x0, y = y + H(k) }, { x = x1, y = y + H(k + 1) }, { x = x1, y = y + h }, { x = x0, y = y + h } })
	end
end

local function Stars(x, y, w, h, count, maxY, t, shift, alpha)
	for i = 1, count do
		local sx = x + R(i, 1) * w + shift
		local sy = y + R(i, 2) * h * maxY
		local tw = 0.45 + 0.55 * math.abs(math.sin(t * (0.6 + R(i, 3) * 2.2) + i))
		local s = R(i, 4) > 0.9 and 2 or 1
		surface.SetDrawColor(255, 255, 255, alpha * tw * (0.4 + R(i, 5) * 0.6))
		local sz = math.max(1, w * s * 0.0032)
		surface.DrawRect(sx, sy, sz, sz)
	end
end

-- ===== Шпалери =====
local LIVE = {}

LIVE.aurora = function(x, y, w, h, px, py, dark, t)
	if dark then
		Grad(x, y, w, h, { { 0, Color(4, 8, 24) }, { 0.55, Color(8, 22, 46) }, { 1, Color(6, 30, 44) } })
		Stars(x, y, w, h, 70, 0.7, t, px * S(4), 230)
	else
		Grad(x, y, w, h, { { 0, Color(176, 206, 255) }, { 0.6, Color(214, 226, 255) }, { 1, Color(255, 222, 236) } })
	end
	-- на світлому тлі додавання вигоряє в біле: там звичайне змішування і насиченіші кольори
	Additive(dark)
	-- завіси сяйва: ланцюжки м'яких плям уздовж синусоїди, що повільно колишеться
	local curtains = dark and {
		{ Color(40, 255, 160), 0.30, 0.0, 70 }, { Color(70, 200, 255), 0.40, 2.1, 50 }, { Color(170, 90, 255), 0.22, 4.0, 46 },
	} or {
		{ Color(40, 210, 170), 0.30, 0.0, 42 }, { Color(255, 110, 190), 0.42, 2.1, 36 }, { Color(110, 120, 255), 0.22, 4.0, 34 },
	}
	for ci, c in ipairs(curtains) do
		local shift = px * S(10 + ci * 6)
		for k = 0, 26 do
			local f = k / 26
			local cx = x + f * w * 1.3 - w * 0.15 + shift
			local wave = math.sin(f * 5.2 + t * (0.35 + ci * 0.08) + c[3]) * 0.06 + math.sin(f * 11 - t * 0.5 + c[3]) * 0.025
			local cy = y + h * (c[2] + wave) + py * S(10)
			local pulse = 0.65 + 0.35 * math.sin(t * 0.8 + k * 0.6 + c[3])
			Blob(soft, cx, cy, w * 0.2, c[1], c[4] * pulse)
			-- длинні промені донизу, як у справжнього сяйва
			Blob(soft, cx, cy + h * 0.1, w * 0.13, c[1], c[4] * 0.45 * pulse)
		end
	end
	Additive(false)
	-- темні пагорби внизу
	if dark then
		Ridge(x, y, w, h, h * 0.86, h * 0.07, 1.3, Color(4, 14, 22), px * S(14) - S(14))
		Ridge(x, y, w, h, h * 0.93, h * 0.05, 4.1, Color(2, 6, 12), px * S(22) - S(22))
	else
		Ridge(x, y, w, h, h * 0.86, h * 0.07, 1.3, Color(150, 170, 220), px * S(14) - S(14))
		Ridge(x, y, w, h, h * 0.93, h * 0.05, 4.1, Color(120, 136, 196), px * S(22) - S(22))
	end
end

LIVE.bokeh = function(x, y, w, h, px, py, dark, t)
	if dark then
		Grad(x, y, w, h, { { 0, Color(14, 8, 36) }, { 1, Color(52, 14, 60) } })
	else
		Grad(x, y, w, h, { { 0, Color(255, 236, 214) }, { 1, Color(255, 186, 200) } })
	end
	local pal = dark and { Color(255, 170, 60), Color(255, 80, 140), Color(80, 200, 255), Color(170, 110, 255) }
		or { Color(255, 255, 255), Color(255, 150, 120), Color(255, 210, 120), Color(200, 160, 255) }
	Additive(dark)
	for i = 1, 26 do
		local r = w * (0.037 + R(i, 1) * 0.133)
		local depth = r / (w * 0.17)
		local speed = (6 + R(i, 2) * 14) * w / 437
		local yy = (R(i, 3) * (h + r * 2) - t * speed) % (h + r * 2) - r
		local xx = R(i, 4) * w + math.sin(t * 0.25 + i) * w * 0.032 + px * S(18) * depth
		local col = pal[i % #pal + 1]
		local pulse = 0.6 + 0.4 * math.sin(t * (0.5 + R(i, 5)) + i * 1.7)
		Blob(soft, x + xx, y + yy + py * S(10) * depth, r * 1.8, col, (dark and 55 or 70) * pulse)
		Blob(bokehMat, x + xx, y + yy + py * S(10) * depth, r, col, (dark and 120 or 150) * pulse)
	end
	Additive(false)
end

local shoot = { next = 0 }
LIVE.night = function(x, y, w, h, px, py, dark, t)
	if dark then
		Grad(x, y, w, h, { { 0, Color(2, 4, 16) }, { 0.5, Color(14, 14, 50) }, { 0.8, Color(54, 34, 96) }, { 1, Color(120, 60, 110) } })
	else
		Grad(x, y, w, h, { { 0, Color(36, 52, 128) }, { 0.5, Color(110, 96, 190) }, { 0.8, Color(250, 150, 140) }, { 1, Color(255, 196, 140) } })
	end
	Stars(x, y, w, h, dark and 140 or 70, 0.75, t, px * S(5), dark and 255 or 150)
	-- Чумацький Шлях: смуга м'яких плям навскіс
	Additive(true)
	for k = 0, 14 do
		local f = k / 14
		Blob(soft, x + w * (1.1 - f * 1.2) + px * S(8), y + h * (0.05 + f * 0.5), w * (0.16 + 0.05 * math.sin(k * 1.9)), dark and Color(150, 130, 255) or Color(255, 230, 255), dark and 26 or 30)
	end
	-- місяць зі світінням
	local mx, my = x + w * 0.74 + px * S(6), y + h * 0.16 + py * S(4)
	Blob(soft, mx, my, w * 0.16, Color(200, 210, 255), dark and 70 or 50)
	Additive(false)
	UI.Circle(mx, my, w * 0.037, dark and Color(236, 236, 250) or Color(255, 246, 230), 28)
	-- падаюча зірка раз на кілька секунд
	if t > shoot.next then
		shoot.t0, shoot.next = t, t + 4 + (t * 7.3 % 4)
		shoot.x0, shoot.y0 = 0.3 + (t * 3.7 % 0.6), 0.05 + (t * 5.1 % 0.25)
	end
	if shoot.t0 and t - shoot.t0 < 0.9 then
		local k = (t - shoot.t0) / 0.9
		local hx, hy = x + w * (shoot.x0 - k * 0.45), y + h * (shoot.y0 + k * 0.18)
		for s = 0, 9 do
			local f = s / 9
			local a = (1 - f) * 230 * math.sin(k * math.pi)
			UI.Line(hx + f * w * 0.12, hy - f * h * 0.048, hx + (f + 0.11) * w * 0.12, hy - (f + 0.11) * h * 0.048, math.max(1, w * 0.005 * (1 - f)), Color(255, 255, 255, a))
		end
	end
	-- гори в три шари: дальні рухаються менше
	local c1, c2, c3
	if dark then
		c1, c2, c3 = Color(40, 26, 70), Color(22, 14, 42), Color(8, 6, 18)
	else
		c1, c2, c3 = Color(196, 120, 150), Color(130, 80, 130), Color(70, 46, 90)
	end
	Ridge(x, y, w, h, h * 0.80, h * 0.10, 0.7, c1, px * S(8) - S(10))
	Ridge(x, y, w, h, h * 0.88, h * 0.08, 2.9, c2, px * S(16) - S(18))
	Ridge(x, y, w, h, h * 0.95, h * 0.06, 5.3, c3, px * S(26) - S(28))
end

LIVE.waves = function(x, y, w, h, px, py, dark, t)
	if dark then
		Grad(x, y, w, h, { { 0, Color(14, 16, 52) }, { 0.35, Color(90, 40, 110) }, { 0.52, Color(255, 120, 90) }, { 1, Color(255, 160, 100) } })
	else
		Grad(x, y, w, h, { { 0, Color(96, 170, 255) }, { 0.45, Color(170, 214, 255) }, { 0.55, Color(255, 222, 180) }, { 1, Color(255, 236, 200) } })
	end
	-- сонце над водою
	local sx, sy = x + w * 0.5 + px * S(6), y + h * 0.5 + py * S(4)
	Additive(true)
	Blob(soft, sx, sy, w * 0.34, dark and Color(255, 150, 90) or Color(255, 240, 200), 120)
	Additive(false)
	UI.Circle(sx, sy, w * 0.078, dark and Color(255, 214, 150) or Color(255, 250, 230), 40)
	-- шари хвиль колонками: ближчі темніші, вищі й швидші
	local layers = dark and {
		{ 0.53, 6, 0.9, 0.35, Color(140, 70, 120) }, { 0.60, 9, 1.3, 0.5, Color(90, 46, 110) }, { 0.68, 12, 1.7, 0.7, Color(52, 32, 92) },
		{ 0.78, 15, 2.1, 0.9, Color(26, 20, 64) }, { 0.89, 19, 2.6, 1.1, Color(10, 10, 36) },
	} or {
		{ 0.53, 6, 0.9, 0.35, Color(120, 200, 240) }, { 0.60, 9, 1.3, 0.5, Color(70, 170, 230) }, { 0.68, 12, 1.7, 0.7, Color(40, 140, 214) },
		{ 0.78, 15, 2.1, 0.9, Color(24, 110, 190) }, { 0.89, 19, 2.6, 1.1, Color(12, 76, 150) },
	}
	draw.NoTexture()
	local cols = 64
	local cw = w / cols
	for li, L in ipairs(layers) do
		local shift = px * S(4 + li * 5)
		surface.SetDrawColor(L[5])
		for k = 0, cols do
			local f = k / cols
			local yy = h * L[1] + w * L[2] / 437 * (math.sin(f * 6.3 * L[3] + t * L[4] + li * 1.3) * 0.7 + math.sin(f * 15 + t * L[4] * 1.7 + li) * 0.3) + py * S(3 + li * 2)
			surface.DrawRect(x + k * cw + shift - cw, y + yy, cw + 1, h - yy)
		end
	end
	-- блиск на воді під сонцем
	Additive(true)
	for i = 1, 14 do
		local f = R(i, 7)
		local yy = h * (0.55 + f * 0.3)
		local a = 140 * math.max(0, math.sin(t * (1.5 + R(i, 8) * 2) + i * 2.1)) * (1 - f)
		local half = w * (0.009 + R(i, 9) * 0.032) * (1 - f * 0.6)
		surface.SetDrawColor(255, 230, 190, a)
		surface.DrawRect(sx - half + (R(i, 6) - 0.5) * w * 0.137 * (1 + f), y + yy, half * 2, math.max(1, w * 0.0034))
	end
	Additive(false)
end

-- ===== Реєстрація після звичайних шпалер =====
local ORDER = { { "aurora", "Aurora" }, { "bokeh", "Bokeh" }, { "night", "Night Sky" }, { "waves", "Waves" } }
-- нерухома шпалера-замінник: там, де потрібна саме текстура (екран, що відкривається в Duo)
local STILL = { aurora = 2, bokeh = 6, night = 5, waves = 10 }

UI.LiveWalls = UI.LiveWalls or {}
local base = UI.StaticWallCount or UI.WallCount
UI.StaticWallCount = base

-- Малює будь-яку шпалеру в прямокутник. px, py - паралакс від -1 до 1.
function UI.DrawWall(i, x, y, w, h, dark, px, py)
	px, py = px or 0, py or 0
	local live = UI.LiveWalls[i]
	if live then
		local old = DisableClipping(true)
		LIVE[live](x, y, w, h, px, py, dark, RealTime())
		DisableClipping(old)
		return
	end
	surface.SetMaterial(UI.WallMat(i, dark))
	surface.SetDrawColor(255, 255, 255, 255)
	local u0, v0, u1, v1 = UI.WallUV(w, h)
	if px ~= 0 or py ~= 0 then
		-- картинка трохи більша за екран і зсувається в межах запасу
		local zu, zv = (u1 - u0) * 0.04, (v1 - v0) * 0.04
		u0, u1 = u0 + zu + px * zu, u1 - zu + px * zu
		v0, v1 = v0 + zv + py * zv, v1 - zv + py * zv
	end
	surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- звичайні шпалери теж отримують паралакс
for i = 1, base do
	UI.Wallpapers[i] = function(w, h, px, py)
		UI.DrawWall(i, 0, 0, w, h, UI.ThemeName() == "dark", px, py)
	end
end

-- Обрізка прямокутником у координатах поточної панелі (scissor рахується в пікселях екрана телефона)
function UI.WithClip(x, y, w, h, fn)
	local px, py, ps = UI.PaintX or 0, UI.PaintY or 0, UI.PaintS or 1
	local x0, y0, x1, y1 = px + x * ps, py + y * ps, px + (x + w) * ps, py + (y + h) * ps
	local c = UI.Clip
	if c then x0, y0, x1, y1 = math.max(x0, c[1]), math.max(y0, c[2]), math.min(x1, c[3]), math.min(y1, c[4]) end
	if x1 <= x0 or y1 <= y0 then return end
	render.SetScissorRect(math.floor(x0), math.floor(y0), math.ceil(x1), math.ceil(y1), true)
	local ok, err = pcall(fn)
	if c then render.SetScissorRect(c[1], c[2], c[3], c[4], true) else render.SetScissorRect(0, 0, 0, 0, false) end
	if not ok then print("[ZPH] wallpaper preview: " .. tostring(err)) end
end

for n, e in ipairs(ORDER) do
	local i = base + n
	UI.LiveWalls[i] = e[1]
	UI.Wallpapers[i] = function(w, h, px, py)
		UI.DrawWall(i, 0, 0, w, h, UI.ThemeName() == "dark", px, py)
	end
end
UI.WallCount = base + #ORDER

-- текстура для живої шпалери: найближча за кольором звичайна
local wallMat = UI.WallMat
function UI.WallMat(i, dark)
	local live = UI.LiveWalls[i]
	if live then return wallMat(STILL[live] or 1, dark) end
	return wallMat(i, dark)
end

-- група "Live" першою в налаштуваннях
local has = false
for _, g in ipairs(UI.WallGroups) do
	if g[1] == "Live" then has = true end
end
if not has then
	local ids = {}
	for n in ipairs(ORDER) do ids[n] = base + n end
	table.insert(UI.WallGroups, 1, { "Live", ids })
end

-- ===== Паралакс: шпалера відстає від повороту погляду і пружиною повертається =====
local par = { x = 0, y = 0, vx = 0, vy = 0 }
local STIFF, DAMP = 38, 0.7

function UI.WallParallax()
	if not cv_par:GetBool() then return 0, 0 end
	local frame = FrameNumber()
	if par.frame == frame then return par.x, par.y end
	par.frame = frame
	local ply = LocalPlayer()
	if not IsValid(ply) then return 0, 0 end
	local dt = math.Clamp(RealTime() - (par.t or RealTime()), 0, 0.05)
	par.t = RealTime()
	local ang = ply:EyeAngles()
	local dyaw = par.yaw and math.AngleDifference(ang.y, par.yaw) or 0
	local dpitch = par.pitch and math.AngleDifference(ang.p, par.pitch) or 0
	par.yaw, par.pitch = ang.y, ang.p
	-- поворот штовхає шпалеру в протилежний бік, пружина тягне назад до центру
	par.vx = par.vx + dyaw * 0.045
	par.vy = par.vy - dpitch * 0.045
	if dt > 0 then
		local c = 2 * math.sqrt(STIFF) * DAMP
		par.vx = par.vx + (-STIFF * par.x - c * par.vx) * dt
		par.vy = par.vy + (-STIFF * par.y - c * par.vy) * dt
		par.x = math.Clamp(par.x + par.vx * dt, -1, 1)
		par.y = math.Clamp(par.y + par.vy * dt, -1, 1)
	end
	-- легке "дихання", щоб шпалера ніколи не стояла зовсім мертво
	local t = RealTime()
	return par.x + math.sin(t * 0.31) * 0.12, par.y + math.sin(t * 0.23 + 1) * 0.1
end

