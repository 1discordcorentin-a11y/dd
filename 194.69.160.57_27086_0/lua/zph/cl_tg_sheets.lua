-- oink.industries
-- lua source: lua/zph/cl_tg_sheets.lua
-- Екрани подарунків, зроблені за Telegram Desktop (boxes/star_gift_*): обкладинка колекційного подарунка, покращення,
-- усі варіанти, сторінка подарунка, крафт. Тексти й таймінги взяті звідти, код написаний тут.
-- Значки zph/tg/ui узяті зі сховища Telegram Desktop: лише для власного сервера, у Workshop не публікувати.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local TG = ZPH.TG

local BLUE = Color(0, 122, 255)
local STAR = Color(255, 176, 32)
local WHITE70 = Color(255, 255, 255, 180)

local INSET = 0 -- сторінка Telegram і так починається під рядком стану
local COVER_SWITCH = 1 -- обкладинка міняється щосекунди
local COVER_FADE = 0.4
-- Барабани покращення: крок і момент зупинки
local SPIN = { back = { 0.3, 2.5 }, sym = { 0.6, 4 }, model = { 0.16, 5.5 } }
local SPIN_ITEMS = 6
local MODEL_SCALE_FROM = 0.7

-- Фони крафту за кількістю подарунків: 1-3 сині, 4 зелений, 5-й для невдачі
local CRAFT_BG = {
	{ c = { 0x2C, 0x43, 0x59 }, e = { 0x23, 0x2E, 0x3F }, p = { 0x04, 0x0C, 0x1A }, b1 = { 0x10, 0xA5, 0xDF }, b2 = { 0x20, 0x91, 0xE9 } },
	{ c = { 0x2C, 0x43, 0x59 }, e = { 0x23, 0x2E, 0x3F }, p = { 0x04, 0x0C, 0x1A }, b1 = { 0x10, 0xA5, 0xDF }, b2 = { 0x20, 0x91, 0xE9 } },
	{ c = { 0x2C, 0x43, 0x59 }, e = { 0x23, 0x2E, 0x3F }, p = { 0x04, 0x0C, 0x1A }, b1 = { 0x10, 0xA5, 0xDF }, b2 = { 0x20, 0x91, 0xE9 } },
	{ c = { 0x1C, 0x48, 0x43 }, e = { 0x1A, 0x2E, 0x37 }, p = { 0x04, 0x0C, 0x1A }, b1 = { 0x3A, 0xCA, 0x49 }, b2 = { 0x00, 0x7D, 0x9E } },
	{ c = { 0x5D, 0x2E, 0x16 }, e = { 0x37, 0x1B, 0x1A }, p = { 0x04, 0x0C, 0x1A }, b1 = { 0xE2, 0x75, 0x19 }, b2 = { 0xDD, 0x48, 0x19 } },
}
local FORGE_OVERLAY = Color(0xBA, 0xDF, 0xFF, 32)
local CUBE_FOCAL = 5.5 -- у половинах ребра куба

-- Де лежать символи на обкладинці: x, y у частках прямокутника, розмір, прозорість (Telegram: PatternBgPoints)
local SMALL, LARGE, FADED, OPAQUE = 0.7, 0.85, 0.2, 0.3
local PATTERN = {
	{ 0.5, 0.066, SMALL, FADED }, { 0.177, 0.168, SMALL, FADED }, { 0.822, 0.168, SMALL, FADED }, { 0.37, 0.168, LARGE, OPAQUE }, { 0.63, 0.168, LARGE, OPAQUE },
	{ 0.277, 0.308, SMALL, OPAQUE }, { 0.723, 0.308, SMALL, OPAQUE }, { 0.13, 0.42, SMALL, FADED }, { 0.87, 0.42, SMALL, FADED }, { 0.27, 0.533, LARGE, OPAQUE },
	{ 0.73, 0.533, LARGE, OPAQUE }, { 0.2, 0.73, SMALL, FADED }, { 0.8, 0.73, SMALL, FADED }, { 0.302, 0.825, LARGE, OPAQUE }, { 0.698, 0.825, LARGE, OPAQUE },
	{ 0.5, 0.876, LARGE, FADED }, { 0.144, 0.936, SMALL, FADED }, { 0.856, 0.936, SMALL, FADED },
}
local PATTERN_SIZE = 40
local PATTERN_ALPHA = 1.5

local mats = {}
local function Mat(path, flags)
	local m = mats[path]
	if not m then
		m = Material(path, flags or "smooth")
		mats[path] = m
	end
	return m
end

local function Ico(name, cx, cy, size, col)
	surface.SetMaterial(Mat("zph/tg/ui/" .. name .. ".png"))
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawTexturedRect(cx - size / 2, cy - size / 2, size, size)
end

local function Pct(pm)
	return string.format("%g%%", (pm or 0) / 10)
end

local function Pick(list)
	return list[math.random(#list)]
end

-- ===== Обкладинка =====
local function FillBack(c, e, x, y, w, h, cx, cy, side)
	surface.SetDrawColor(e[1], e[2], e[3], 255)
	surface.DrawRect(x, y, w, h)
	surface.SetMaterial(Mat("zph/tg/radial.png"))
	surface.SetDrawColor(c[1], c[2], c[3], 255)
	surface.DrawTexturedRect(cx - side / 2, cy - side / 2, side, side)
end

local function DrawBackdrop(backId, x, y, w, h, cx, cy, side)
	local b = TG.Backdrop(backId) or TG.Backdrops[1]
	FillBack(b.c, b.e, x, y, w, h, cx, cy, side)
end

local function DrawSpots(mat, col, x, y, w, h)
	surface.SetMaterial(mat)
	for _, p in ipairs(PATTERN) do
		local d = S(PATTERN_SIZE) * p[3]
		surface.SetDrawColor(col[1], col[2], col[3], 255 * p[4] * PATTERN_ALPHA)
		surface.DrawTexturedRect(x + p[1] * w - d / 2, y + p[2] * h - d / 2, d, d)
	end
end

local function DrawPattern(def, sFile, backId, x, y, w, h)
	if not sFile then return end
	local mat, white = ZPH.TgArt.Symbol(def.name, sFile)
	if not mat then return end
	local b = TG.Backdrop(backId) or TG.Backdrops[1]
	DrawSpots(mat, white and b.pc or { 0, 0, 0 }, x, y, w, h)
end

-- st: gift, backdrop, sFile, mFile, still
local function DrawState(st, x, y, w, h, cy, modelSize, scale)
	local def = TG.Gift(st.gift)
	if not def then return end
	local cx = x + w / 2
	local side = math.max(w, S(420)) * 1.3
	DrawBackdrop(st.backdrop, x, y, w, h, cx, cy, side)
	DrawPattern(def, st.sFile, st.backdrop, x, y, w, h)
	local ms = modelSize * (scale or 1)
	ZPH.TgDrawModel(st.gift, st.mFile, cx - ms / 2, cy - ms / 2, ms, nil, st.still)
end

local function WithAlpha(k, fn)
	local base = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(base * k)
	fn()
	surface.SetAlphaMultiplier(base)
end

-- Обкладинка перебирає випадкові варіанти. Показує лише те, що вже завантажилось: порожніх кадрів немає.
local function NewCycler(gift, attrs)
	local def = TG.Gift(gift)
	local c = { pool = {}, t = -100 }
	local function Fresh()
		return { gift = gift, backdrop = Pick(attrs.backdrops).id, sFile = Pick(attrs.symbols).file, mFile = Pick(attrs.models).file, still = true }
	end
	function c:Tick()
		local Art = ZPH.TgArt
		while #self.pool < 6 do self.pool[#self.pool + 1] = Fresh() end
		local ready
		for i, p in ipairs(self.pool) do
			local m = Art.Thumb(def.name, p.mFile)
			Art.Symbol(def.name, p.sFile)
			if m and not ready then ready = i end
		end
		if ready and RealTime() - self.t >= COVER_SWITCH then
			self.prev = self.cur
			self.cur = table.remove(self.pool, ready)
			self.t = RealTime()
		end
	end
	function c:Take(n)
		local out = {}
		for i = 1, n do
			out[i] = self.pool[i] or Fresh()
		end
		return out
	end
	function c:Draw(x, y, w, h, cy, ms)
		self:Tick()
		if not self.cur then
			DrawState({ gift = gift, backdrop = attrs.backdrops[1].id }, x, y, w, h, cy, 0)
			return
		end
		local k = math.Clamp((RealTime() - self.t) / COVER_FADE, 0, 1)
		if self.prev and k < 1 then
			DrawState(self.prev, x, y, w, h, cy, ms)
			WithAlpha(k, function() DrawState(self.cur, x, y, w, h, cy, ms) end)
		else
			DrawState(self.cur, x, y, w, h, cy, ms)
		end
	end
	return c
end

-- ===== Дрібні елементи =====
local function Base(host, col)
	local p = vgui.Create("DPanel", host)
	p:Dock(FILL)
	p.Paint = function(s, w, h)
		surface.SetDrawColor(col or C.bg)
		surface.DrawRect(0, 0, w, h)
	end
	return p
end

-- Обкладинка зверху, кнопка знизу, решта між ними
local function PageLayout(page, cover, coverH, body, go)
	page.PerformLayout = function(s, w, h)
		cover:SetPos(0, 0)
		cover:SetSize(w, coverH)
		local bottom = h
		if IsValid(go) then
			go:SetPos(S(16), h - S(84))
			go:SetSize(w - S(32), S(54))
			bottom = h - S(92)
		end
		body:SetPos(0, coverH + S(12))
		body:SetSize(w, bottom - coverH - S(12))
	end
end

-- Кругла кнопка закриття на обкладинці
local function CloseX(parent, fn)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(34), S(34))
	b:SetZPos(50)
	b.ZPH_Label = "SheetClose"
	b.Paint = function(s, w, h)
		UI.Circle(w / 2, h / 2, w / 2, Color(255, 255, 255, 40), 24)
		UI.Icon("close", w / 2, h / 2, S(16), color_white, S(2.4))
	end
	b.DoClick = function()
		UI.Click()
		fn()
	end
	b.Think = function(s)
		s:SetPos(parent:GetWide() - S(46), S(INSET) + S(8))
	end
	return b
end

local function Feature(parent, icon, title, about)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(74))
	p.Paint = function(s, w, h)
		if isfunction(icon) then
			icon(S(34), S(26), S(30), BLUE)
		else
			Ico(icon, S(34), S(26), S(30), BLUE)
		end
		draw.SimpleText(title, "ZPH.mdb", S(66), S(16), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		for i, l in ipairs(UI.Wrap(about, "ZPH.xs", w - S(82))) do
			draw.SimpleText(l, "ZPH.xs", S(66), S(22) + i * S(17), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	return p
end

-- Пілюля "три модельки + текст + стрілка" на обкладинці
local function DrawVariantsPill(def, picks, text, cx, y, h)
	surface.SetFont("ZPH.xs")
	local tw = surface.GetTextSize(text)
	local thumb = h - S(6)
	local n = #picks
	local total = n * (thumb - S(4)) + S(8) + tw + S(26)
	local x = cx - total / 2
	draw.RoundedBox(h / 2, x, y, total, h, FORGE_OVERLAY)
	for i, p in ipairs(picks) do
		local m = ZPH.TgArt.Thumb(def.name, p.mFile)
		if m then
			surface.SetMaterial(m)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(x + S(6) + (i - 1) * (thumb - S(4)), y + S(3), thumb, thumb)
		end
	end
	local tx = x + S(6) + n * (thumb - S(4)) + S(6)
	draw.SimpleText(text, "ZPH.xs", tx, y + h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local ax = tx + tw + S(8)
	UI.Line(ax, y + h / 2 - S(4), ax + S(4), y + h / 2, S(1.8), color_white)
	UI.Line(ax + S(4), y + h / 2, ax, y + h / 2 + S(4), S(1.8), color_white)
	return x, total
end

-- Кнопка з градієнтом на всю ширину
local gradR = Material("vgui/gradient-r")
local gradL = Material("vgui/gradient-l")
local function GradBox(x, y, w, h, c1, c2, glare)
	local r = h / 2
	draw.RoundedBox(r, x, y, w, h, Color(c1[1], c1[2], c1[3]))
	surface.SetMaterial(gradR)
	surface.SetDrawColor(c2[1], c2[2], c2[3], 255)
	surface.DrawPoly(UI.RoundPoly(x, y, w, h, r, function(vx, vy) return (vx - x) / w, (vy - y) / h end))
	if glare then
		-- відблиск проходить кнопкою
		local band = S(90)
		local px = x + r + ((RealTime() / 2.4) % 1) * (w - 2 * r - band)
		surface.SetMaterial(gradL)
		surface.SetDrawColor(255, 255, 255, 34)
		surface.DrawTexturedRect(px + band / 2, y, band / 2, h)
		surface.SetMaterial(gradR)
		surface.DrawTexturedRect(px, y, band / 2, h)
	end
end

local function LerpC(a, b, k)
	return { Lerp(k, a[1], b[1]), Lerp(k, a[2], b[2]), Lerp(k, a[3], b[3]) }
end

-- ===== Куб крафту =====
local VERT = { { -1, -1, -1 }, { 1, -1, -1 }, { 1, 1, -1 }, { -1, 1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { 1, 1, 1 }, { -1, 1, 1 } }
-- Кожна грань: лівий верхній, правий верхній, правий нижній, лівий нижній, якщо дивитись ззовні
local FACE = {
	{ 1, 2, 3, 4 }, -- перед
	{ 2, 6, 7, 3 }, -- праворуч
	{ 6, 5, 8, 7 }, -- ззаду
	{ 5, 1, 4, 8 }, -- ліворуч
	{ 5, 6, 2, 1 }, -- верх
	{ 4, 3, 7, 8 }, -- низ
}

local function QuadUV(q, u0, v0, u1, v1)
	local function P(u, v)
		local ax, ay = q[1].x + (q[2].x - q[1].x) * u, q[1].y + (q[2].y - q[1].y) * u
		local bx, by = q[4].x + (q[3].x - q[4].x) * u, q[4].y + (q[3].y - q[4].y) * u
		return ax + (bx - ax) * v, ay + (by - ay) * v
	end
	local x1, y1 = P(u0, v0)
	local x2, y2 = P(u1, v0)
	local x3, y3 = P(u1, v1)
	local x4, y4 = P(u0, v1)
	return { { x = x1, y = y1, u = 0, v = 0 }, { x = x2, y = y2, u = 1, v = 0 }, { x = x3, y = y3, u = 1, v = 1 }, { x = x4, y = y4, u = 0, v = 1 } }
end

-- faces[i]: подарунок на грані або nil
local function DrawCube(cx, cy, half, yaw, pitch, faces, tint)
	local cy1, sy1 = math.cos(yaw), math.sin(yaw)
	local cp, sp = math.cos(pitch), math.sin(pitch)
	local pts, depth = {}, {}
	for i, v in ipairs(VERT) do
		local x = v[1] * cy1 + v[3] * sy1
		local z = -v[1] * sy1 + v[3] * cy1
		local y = v[2] * cp - z * sp
		z = v[2] * sp + z * cp
		local k = CUBE_FOCAL / (CUBE_FOCAL + z)
		pts[i] = { x = cx + x * half * k, y = cy + y * half * k }
		depth[i] = z
	end
	draw.NoTexture()
	for fi, f in ipairs(FACE) do
		local a, b, c2, d = pts[f[1]], pts[f[2]], pts[f[3]], pts[f[4]]
		local area = (b.x - a.x) * (d.y - a.y) - (b.y - a.y) * (d.x - a.x)
		if area > 0 then
			local q = { a, b, c2, d }
			local gift = faces and faces[fi]
			local light = math.Clamp(area / (half * half * 4), 0, 1)
			draw.NoTexture()
			if gift then
				local bd = TG.Backdrop(gift.backdrop) or TG.Backdrops[1]
				surface.SetDrawColor(bd.c[1] * (0.55 + 0.45 * light), bd.c[2] * (0.55 + 0.45 * light), bd.c[3] * (0.55 + 0.45 * light), 255)
				surface.DrawPoly(QuadUV(q, 0, 0, 1, 1))
				local def = TG.Gift(gift.gift)
				local m = def and ZPH.TgArt.Thumb(def.name, gift.mFile)
				if m then
					surface.SetMaterial(m)
					local l = 150 + 105 * light
					surface.SetDrawColor(l, l, l, 255)
					surface.DrawPoly(QuadUV(q, 0.12, 0.12, 0.88, 0.88))
				end
			else
				local t = tint or { 60, 84, 110 }
				surface.SetDrawColor(t[1] * (0.6 + 0.4 * light), t[2] * (0.6 + 0.4 * light), t[3] * (0.6 + 0.4 * light), 255)
				surface.DrawPoly(QuadUV(q, 0, 0, 1, 1))
				surface.SetMaterial(Mat("zph/tg/ui/forge.png"))
				surface.SetDrawColor(255, 255, 255, 90 + 120 * light)
				surface.DrawPoly(QuadUV(q, 0.24, 0.24, 0.76, 0.76))
			end
		end
	end
end

-- Кадр анімації невдалого крафту: 32 кадри, програється один раз
local function DrawFailed(cx, cy, size, t)
	local n, cols, rows = 32, 8, 4
	local f = math.min(n - 1, math.floor(t / 3 * n))
	local u, v = (f % cols) / cols, math.floor(f / cols) / rows
	surface.SetMaterial(Mat("zph/tg/ui/craft_failed.png"))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(cx - size / 2, cy - size / 2, size, size, u, v, u + 1 / cols, v + 1 / rows)
end

-- ===== Сторінки =====
function ZPH.TgSheets(root, H)
	local GiftTitle, DrawStars, MyStars, Plural, WithAttrs, Confirm, PickPlayer, SellModal, Fit =
		H.GiftTitle, H.DrawStars, H.MyStars, H.Plural, H.WithAttrs, H.Confirm, H.PickPlayer, H.SellModal, H.Fit

	-- ===== Сторінка колекційного подарунка =====
	local function TableRow(group, label, value, pill, pillCol)
		local r = vgui.Create("DPanel", group)
		r:Dock(TOP)
		r:SetTall(S(50))
		group:SetTall(group:GetTall() + S(50))
		group.Rows[#group.Rows + 1] = r
		local index = #group.Rows
		r.Paint = function(s, w, h)
			draw.SimpleText(label, "ZPH.md", S(16), h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local right = w - S(14)
			if pill then
				surface.SetFont("ZPH.xs")
				local tw = surface.GetTextSize(pill)
				local pw = tw + S(16)
				local col = pillCol or BLUE
				draw.RoundedBox(S(9), right - pw, h / 2 - S(11), pw, S(22), Color(col.r, col.g, col.b, 46))
				draw.SimpleText(pill, "ZPH.xs", right - pw / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				right = right - pw - S(8)
			end
			draw.SimpleText(UI.Trunc(value, "ZPH.md", right - S(110)), "ZPH.md", right, h / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if index < #group.Rows then
				surface.SetDrawColor(C.sep or C.fill)
				surface.DrawRect(S(16), h - 1, w - S(16), 1)
			end
		end
	end

	local function ActionTile(parent, x, w, h, label, icon, fn, zlabel)
		local b = vgui.Create("DButton", parent)
		b:SetText("")
		b:SetPos(x, 0)
		b:SetSize(w, h)
		b.ZPH_Label = zlabel or label
		b.Paint = function(s, pw, ph)
			draw.RoundedBox(S(14), 0, 0, pw, ph, s:IsDown() and Color(255, 255, 255, 70) or Color(255, 255, 255, 38))
			icon(pw / 2, S(21), S(24))
			draw.SimpleText(label, "ZPH.cap", pw / 2, ph - S(14), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			UI.Click()
			fn()
		end
	end

	function root:UniqueView(host, g, opts)
		opts = opts or {}
		host:Clear()
		local def = TG.Gift(g.gift)
		local tier = g.tier ~= "" and TG.CraftModels[g.tier]
		local page = Base(host)
		local scroll = UI.Scroll(page)
		page.PerformLayout = function(s, w, h)
			scroll:SetPos(0, 0)
			scroll:SetSize(w, h)
		end
		local coverH = S(INSET) + S(276)
		local cover = vgui.Create("DPanel", scroll)
		cover:Dock(TOP)
		cover:SetTall(coverH)
		cover.Paint = function(s, w, h)
			local my = S(INSET) + S(72)
			DrawState(g, 0, 0, w, h, my, S(130))
			draw.SimpleText(UI.Trunc(def.name, "ZPH.lg", w - S(40)), "ZPH.lg", w / 2, S(INSET) + S(158), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local sub = "Collectible #" .. string.Comma(g.uniq)
			if tier then sub = sub .. "  ·  crafted" end
			draw.SimpleText(sub, "ZPH.sm", w / 2, S(INSET) + S(184), WHITE70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		CloseX(page, function() root:Pop() end)

		-- Дії лежать на обкладинці, як у Telegram
		if g.mine then
			local list = {}
			if g.price > 0 then
				list[#list + 1] = { "Unlist", function(cx, cy, s2) UI.Icon("close", cx, cy, s2 * 0.8, color_white, S(2.4)) end, function() ZPH.Send("tg_market_list", { id = g.id, price = 0 }) end, "GiftUnlist" }
			else
				list[#list + 1] = { "Transfer", function(cx, cy, s2) UI.Icon("send", cx, cy, s2, color_white, S(2.2)) end, function()
					PickPlayer("Transfer to", "Transfer", function(to) ZPH.Send("tg_gift_transfer", { id = g.id, to = to }) end)
				end, "GiftTransfer" }
				list[#list + 1] = { "Sell", function(cx, cy, s2) Ico("tradable", cx, cy, s2, color_white) end, function() SellModal(g) end, "GiftSell" }
				if def.craft and g.tier == "" then
					list[#list + 1] = { "Craft", function(cx, cy, s2) Ico("craft_start", cx, cy, s2, color_white) end, function()
						root:Push(function(h) root:CraftInfoPage(h, g) end)
					end, "GiftCraft" }
				end
			end
			list[#list + 1] = { g.hidden and "Show" or "Hide", function(cx, cy, s2) UI.Icon(g.hidden and "check" or "lock", cx, cy, s2 * 0.9, color_white, S(2.2)) end, function()
				ZPH.Send("tg_gift_hide", { id = g.id, on = not g.hidden })
			end, "GiftHide" }
			local row = vgui.Create("DPanel", cover)
			row.Paint = UI.Nop
			row.PerformLayout = function(s, w, h)
				local gap = S(8)
				local bw = (w - gap * (#list - 1)) / #list
				for i, b in ipairs(s:GetChildren()) do
					b:SetPos((i - 1) * (bw + gap), 0)
					b:SetSize(bw, h)
				end
			end
			cover.PerformLayout = function(s, w, h)
				row:SetPos(S(14), h - S(70))
				row:SetSize(w - S(28), S(58))
			end
			for _, e in ipairs(list) do ActionTile(row, 0, S(60), S(58), e[1], e[2], e[3], e[4]) end
		end

		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder:DockMargin(S(14), S(14), S(14), S(14))
		holder.Paint = UI.Nop
		local t = UI.Group(holder)
		t:DockMargin(0, 0, 0, S(12))
		TableRow(t, "Owner", g.owner)
		if g.from then TableRow(t, "From", g.from) end
		if tier then
			TableRow(t, "Model", g.mName or "?", tier.tier, Color(tier.glow[1], tier.glow[2], tier.glow[3]))
		else
			TableRow(t, "Model", g.mName or "?", Pct(g.mPm))
		end
		TableRow(t, "Backdrop", g.bName or "?", Pct(g.bPm))
		TableRow(t, "Symbol", g.sName or "?", Pct(g.sPm))
		if def.limit > 0 then
			local issued = g.issued or g.uniq
			TableRow(t, "Quantity", string.Comma(issued) .. " of " .. string.Comma(math.max(def.limit, issued)) .. " issued")
		end
		if g.offer and g.offer > 0 then TableRow(t, "Value", "~ " .. string.Comma(g.offer) .. " Stars") end
		if g.price > 0 then TableRow(t, "On Sale", string.Comma(g.price) .. " Stars") end
		if g.note and g.note ~= "" then
			local n = UI.Label(holder, g.note, "ZPH.sm", C.sub, 5)
			n:Dock(TOP)
			n:SetTall(S(30))
			n:DockMargin(0, 0, 0, S(10))
		end
		if not g.mine and g.price > 0 then
			local price = g.price
			local go = UI.Button(holder, "Buy for " .. string.Comma(price) .. " Stars", function()
				Confirm("Buy " .. GiftTitle(g) .. "?", string.Comma(price) .. " Stars. You have " .. string.Comma(MyStars()) .. ".", "Buy", BLUE, function()
					ZPH.Send("tg_market_buy", { id = g.id, price = price })
				end)
			end, BLUE)
			go:Dock(TOP)
			go:SetTall(S(52))
			go:DockMargin(0, 0, 0, S(12))
			go.ZPH_Label = "MarketBuy"
		end
		if opts.craftAgain then
			local go = UI.Button(holder, "Craft Another Gift", function()
				root:Pop()
				root:Push(function(h) root:CraftPage(h) end)
			end, BLUE)
			go:Dock(TOP)
			go:SetTall(S(52))
			go.ZPH_Label = "CraftAnother"
		end
		Fit(holder, scroll)
	end

	-- ===== Покращення =====
	function root:UpgradePage(host, g)
		local def = TG.Gift(g.gift)
		local page = Base(host)
		local attrs, cycler, spin, pillX, pillW, pillPicks
		local keep = true
		local sent = false

		local coverH = S(INSET) + S(232)
		local cover = vgui.Create("DPanel", page)
		local my = S(INSET) + S(72)
		cover.Paint = function(s, w, h)
			if spin then
				-- Три барабани: фон, символ, модель. Кожен зупиняється на своєму часі.
				local t = RealTime() - spin.t0
				local target = spin.target
				local function At(rule, key, stopped)
					if t >= rule[2] then return stopped end
					return spin.items[math.floor(t / rule[1]) % #spin.items + 1][key]
				end
				local st = { gift = g.gift, backdrop = At(SPIN.back, "backdrop", target.backdrop), sFile = At(SPIN.sym, "sFile", target.sFile), mFile = At(SPIN.model, "mFile", target.mFile), still = t < SPIN.model[2] }
				local scale = 1
				if t >= SPIN.model[2] then
					local k = math.Clamp((t - SPIN.model[2]) / 0.3, 0, 1)
					scale = MODEL_SCALE_FROM + (1 - MODEL_SCALE_FROM) * (1 - (1 - k) ^ 3)
				end
				DrawState(st, 0, 0, w, h, my, S(130), scale)
			elseif cycler then
				cycler:Draw(0, 0, w, h, my, S(130))
			else
				DrawState({ gift = g.gift, backdrop = TG.Backdrops[1].id }, 0, 0, w, h, my, 0)
			end
			local landed = spin and RealTime() - spin.t0 >= SPIN.model[2]
			draw.SimpleText(landed and def.name or "Upgrade Gift", "ZPH.lg", w / 2, S(INSET) + S(158), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if landed then
				draw.SimpleText("#" .. string.Comma(spin.target.uniq), "ZPH.md", w / 2, S(INSET) + S(186), WHITE70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			elseif not spin and pillPicks then
				pillX, pillW = DrawVariantsPill(def, pillPicks, "View all variants", w / 2, S(INSET) + S(176), S(30))
			end
		end
		local link = vgui.Create("DButton", cover)
		link:SetText("")
		link.Paint = UI.Nop
		link.ZPH_Label = "ViewVariants"
		link.Think = function(s)
			if pillX and not spin then
				s:SetPos(pillX, S(INSET) + S(176))
				s:SetSize(pillW, S(30))
			else
				s:SetSize(0, 0)
			end
		end
		link.DoClick = function()
			UI.Click()
			if attrs then root:Push(function(h) root:VariantsPage(h, g.gift) end) end
		end
		CloseX(page, function() root:Pop() end)

		local body = vgui.Create("DPanel", page)
		body.Paint = UI.Nop
		Feature(body, "unique", "Unique", "Get a unique number, model, backdrop and symbol for your gift.")
		Feature(body, "replace", "Transferable", "Send your upgraded gift to any of your friends on Telegram.")
		Feature(body, "tradable", "Tradable", "Sell your gift on the Gift Market.")

		if g.from then
			local line = vgui.Create("DPanel", body)
			line:Dock(TOP)
			line:SetTall(1)
			line:DockMargin(S(20), S(6), S(20), S(6))
			line.Paint = function(s, w, h)
				surface.SetDrawColor(C.fill)
				surface.DrawRect(0, 0, w, h)
			end
			local check = vgui.Create("DButton", body)
			check:SetText("")
			check:Dock(TOP)
			check:SetTall(S(44))
			check.ZPH_Label = "UpgradeKeep"
			check.Paint = function(s, w, h)
				local label = g.note ~= "" and "Add sender's name and comment" or "Add sender's name to the gift"
				surface.SetFont("ZPH.sm")
				local tw = surface.GetTextSize(label)
				local x = (w - tw - S(34)) / 2
				local box = S(22)
				draw.RoundedBox(S(6), x, h / 2 - box / 2, box, box, keep and BLUE or C.fill)
				if keep then UI.Icon("check", x + box / 2, h / 2, S(14), color_white, S(2.4)) end
				draw.SimpleText(label, "ZPH.sm", x + box + S(12), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			check.DoClick = function()
				UI.Click()
				keep = not keep
			end
		end

		local go = vgui.Create("DButton", page)
		go:SetText("")
		go.ZPH_Label = "UpgradeGo"
		PageLayout(page, cover, coverH, body, go)
		go.Paint = function(s, w, h)
			draw.RoundedBox(S(13), 0, 0, w, h, s:IsDown() and Color(0, 100, 215) or BLUE)
			if sent then
				local a = RealTime() * 360 % 360
				UI.Ring(w / 2, h / 2, S(11), S(2.6), color_white, a, a + 270, 18)
			elseif g.prepaid then
				draw.SimpleText("Upgrade for Free", "ZPH.mdb", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				local price = string.Comma(def.upgrade)
				surface.SetFont("ZPH.mdb")
				local a1 = surface.GetTextSize("Upgrade for ")
				local a2 = surface.GetTextSize(price)
				local star = S(20)
				local x = (w - a1 - a2 - star - S(4)) / 2
				draw.SimpleText("Upgrade for ", "ZPH.mdb", x, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				UI.Icon("star", x + a1 + star / 2, h / 2, star, STAR, S(2))
				draw.SimpleText(price, "ZPH.mdb", x + a1 + star + S(4), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
		go.DoClick = function()
			if sent or spin then return end
			UI.Click()
			sent = true
			ZPH.Send("tg_gift_upgrade", { id = g.id, keep = keep })
			-- сервер міг відмовити: не вистачає зірок
			timer.Simple(1.5, function()
				if not spin then sent = false end
			end)
		end

		self.Handlers.tg_upgraded = function(v)
			if v.id ~= g.id or not IsValid(cover) then return end
			local items = cycler and cycler:Take(SPIN_ITEMS) or {}
			for i = #items + 1, SPIN_ITEMS do items[i] = { backdrop = v.backdrop, sFile = v.sFile, mFile = v.mFile } end
			spin = { t0 = RealTime(), target = v, items = items }
			root.SheetBusy = true
			body:SetVisible(false)
			go:SetVisible(false)
			timer.Simple(SPIN.model[2], function() UI.Sfx("gift_reveal") end)
			timer.Simple(SPIN.model[2] + 1, function()
				if not IsValid(root) or not IsValid(cover) then return end
				ZPH.Notify("Gift Upgraded", def.name .. " now has unique attributes and can be transferred", "ok")
				root:Pop()
				root:Pop()
				root:Push(function(h) root:GiftPage(h, v.id) end)
			end)
		end
		WithAttrs(self, g.gift, function(a)
			attrs = a
			cycler = NewCycler(g.gift, a)
			pillPicks = {}
			for i = 1, 3 do pillPicks[i] = { mFile = Pick(a.models).file } end
		end)
	end

	-- ===== Усі варіанти: моделі, фони, символи =====
	function root:VariantsPage(host, gift, startTab, crafted)
		local def = TG.Gift(gift)
		local page = Base(host)
		local tab = startTab or 1
		local attrs, cycler
		local chosen = { {}, {}, {} } -- вибране гравцем на кожній вкладці
		local showCrafted = crafted == true

		local coverH = S(INSET) + S(262)
		local cover = vgui.Create("DPanel", page)
		local my = S(INSET) + S(72)
		cover.Paint = function(s, w, h)
			if cycler then
				cycler:Draw(0, 0, w, h, my, S(130))
				-- вибраний атрибут поверх перебору
				if chosen[1].id or chosen[2].id or chosen[3].id then
					local cur = cycler.cur or {}
					DrawState({ gift = gift, mFile = chosen[1].file or cur.mFile, backdrop = chosen[2].id or cur.backdrop, sFile = chosen[3].file or cur.sFile }, 0, 0, w, h, my, S(130))
				end
			else
				DrawState({ gift = gift, backdrop = TG.Backdrops[1].id }, 0, 0, w, h, my, 0)
			end
			draw.SimpleText(def.name, "ZPH.lg", w / 2, S(INSET) + S(158), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		CloseX(page, function() root:Pop() end)

		local holder = UI.Scroll(page)
		page.PerformLayout = function(s, w, h)
			cover:SetPos(0, 0)
			cover:SetSize(w, coverH)
			holder:SetPos(S(12), coverH + S(8))
			holder:SetSize(w - S(24), h - coverH - S(30))
		end
		local Fill

		local tabs = vgui.Create("DPanel", cover)
		tabs.Paint = UI.Nop
		cover.PerformLayout = function(s, w, h)
			tabs:SetPos(S(14), h - S(66))
			tabs:SetSize(w - S(28), S(54))
		end
		local TABS = { { "Model", "unique", "models" }, { "Backdrop", "palette", "backdrops" }, { "Symbol", "all_media", "symbols" } }
		local btns = {}
		for i, t in ipairs(TABS) do
			local b = vgui.Create("DButton", tabs)
			b:SetText("")
			b.ZPH_Label = "VariantTab" .. t[1]
			b.Paint = function(s, w, h)
				local on = tab == i
				draw.RoundedBox(S(12), 0, 0, w, h, on and Color(255, 255, 255, 230) or Color(255, 255, 255, 40))
				local col = on and Color(20, 20, 26) or color_white
				Ico(t[2], w / 2, S(19), S(22), col)
				draw.SimpleText(t[1], "ZPH.cap", w / 2, h - S(12), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				UI.Click()
				tab = i
				Fill()
			end
			btns[i] = b
		end
		tabs.PerformLayout = function(s, w, h)
			local gap = S(8)
			local bw = (w - gap * 2) / 3
			for i, b in ipairs(btns) do
				b:SetPos((i - 1) * (bw + gap), 0)
				b:SetSize(bw, h)
			end
		end

		Fill = function()
			if not attrs or not IsValid(holder) then return end
			holder:Clear()
			local kind = TABS[tab][3]
			local list = attrs[kind]
			if tab == 1 and showCrafted then list = attrs.crafted end
			local sorted = {}
			for i, e in ipairs(list) do sorted[i] = e end
			table.sort(sorted, function(a, b)
				if a.permille ~= b.permille then return a.permille < b.permille end
				return a.name < b.name
			end)
			local aboutWord = ({ "models", "backdrops", "symbols" })[tab]
			local about = vgui.Create("DPanel", holder)
			about:Dock(TOP)
			about:SetTall(S(tab == 1 and #attrs.crafted > 0 and 58 or 32))
			about.Paint = function(s, w, h)
				local text = "This collectible features " .. #sorted .. (showCrafted and tab == 1 and " crafted " or " unique ") .. aboutWord .. "."
				draw.SimpleText(text, "ZPH.sm", w / 2, S(14), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			if tab == 1 and #attrs.crafted > 0 then
				local link = vgui.Create("DButton", about)
				link:SetText("")
				link:Dock(BOTTOM)
				link:SetTall(S(30))
				link.ZPH_Label = "ToggleCrafted"
				link.Paint = function(s, w, h)
					draw.SimpleText(showCrafted and "View primary models" or "View craftable models", "ZPH.sm", w / 2, h / 2, BLUE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				link.DoClick = function()
					UI.Click()
					showCrafted = not showCrafted
					chosen[1] = {}
					Fill()
				end
			end
			local cols = root.Wide and 5 or 3
			local cellH = S(142)
			local grid = vgui.Create("DPanel", holder)
			grid:Dock(TOP)
			grid:SetTall(math.ceil(#sorted / cols) * cellH)
			grid.Paint = UI.Nop
			for i, e in ipairs(sorted) do
				local b = vgui.Create("DButton", grid)
				b:SetText("")
				b.ZPH_Label = "variant_" .. e.id
				b.PerformLayout = function(s)
					local cw = grid:GetWide() / cols
					s:SetPos(((i - 1) % cols) * cw, math.floor((i - 1) / cols) * cellH)
					s:SetSize(cw, cellH)
				end
				b.Paint = function(s, w, h)
					local pad = S(4)
					local on = chosen[tab].id == e.id
					draw.RoundedBox(S(14), pad, pad, w - pad * 2, h - pad * 2, on and Color(BLUE.r, BLUE.g, BLUE.b, 70) or C.card)
					local size = S(78)
					local cx, cy = w / 2, S(50)
					if tab == 1 then
						ZPH.TgDrawModel(gift, e.file, cx - size / 2, cy - size / 2, size, nil, true)
					elseif tab == 2 then
						local bd = TG.Backdrop(e.id) or TG.Backdrops[1]
						UI.Circle(cx, cy, size / 2, Color(bd.e[1], bd.e[2], bd.e[3]), 36)
						UI.Circle(cx, cy, size * 0.3, Color(bd.c[1], bd.c[2], bd.c[3]), 32)
					else
						local mat = ZPH.TgArt.Symbol(def.name, e.file)
						if mat then
							surface.SetMaterial(mat)
							surface.SetDrawColor(C.text.r, C.text.g, C.text.b, 255)
							surface.DrawTexturedRect(cx - size * 0.32, cy - size * 0.32, size * 0.64, size * 0.64)
						end
					end
					draw.SimpleText(UI.Trunc(e.name, "ZPH.xs", w - S(14)), "ZPH.xs", w / 2, h - S(38), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					local label = e.tier and TG.CraftModels[e.tier].tier or Pct(e.permille)
					draw.SimpleText(label, "ZPH.cap", w / 2, h - S(20), e.tier and Color(TG.CraftModels[e.tier].glow[1], TG.CraftModels[e.tier].glow[2], TG.CraftModels[e.tier].glow[3]) or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				b.DoClick = function()
					UI.Click()
					chosen[tab] = chosen[tab].id == e.id and {} or e
				end
			end
			holder:InvalidateLayout(true)
		end

		WithAttrs(self, gift, function(a)
			attrs = a
			cycler = NewCycler(gift, a)
			Fill()
		end)
	end

	-- ===== Пояснення перед крафтом =====
	function root:CraftInfoPage(host, g)
		local def = TG.Gift(g.gift)
		local page = Base(host)
		local cover = vgui.Create("DPanel", page)
		cover.Paint = function(s, w, h)
			DrawState(g, 0, 0, w, h, S(INSET) + S(72), S(130))
			draw.SimpleText("Gift Crafting", "ZPH.lg", w / 2, S(INSET) + S(158), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Turn your gifts into rare, epic", "ZPH.sm", w / 2, S(INSET) + S(184), WHITE70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("and legendary versions.", "ZPH.sm", w / 2, S(INSET) + S(204), WHITE70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		CloseX(page, function() root:Pop() end)
		local body = vgui.Create("DPanel", page)
		body.Paint = UI.Nop
		Feature(body, "unique", "Get Rare Models", "Select up to 4 gifts to craft a new exclusive model.")
		Feature(body, "craft_random", "Maximize Chances", "Combine more gifts to increase your odds of success.")
		Feature(body, "craft_chance", "Affect the Result", "Use gifts with the same attribute to boost its chance.")
		local go = UI.Button(page, "Start Crafting", function()
			root:Pop()
			root:Push(function(h) root:CraftPage(h, g.id) end)
		end, BLUE)
		go.ZPH_Label = "CraftStart"
		PageLayout(page, cover, S(INSET) + S(232), body, go)
	end

	-- ===== Крафт =====
	function root:CraftPage(host, firstId)
		local chosen, all = {}, {}
		local attrs
		local anim -- крафт почався
		local bgK = 1 -- плавний перехід між кольорами
		local bgFrom, bgTo = CRAFT_BG[1], CRAFT_BG[1]
		local tooltip, tooltipAt

		local function Sum()
			local sum = 0
			for _, g in ipairs(chosen) do sum = sum + (g.chance or TG.CraftBase) end
			return sum
		end

		local function Colors()
			local k = bgK * bgK * (3 - 2 * bgK)
			return {
				c = LerpC(bgFrom.c, bgTo.c, k), e = LerpC(bgFrom.e, bgTo.e, k), p = LerpC(bgFrom.p, bgTo.p, k),
				b1 = LerpC(bgFrom.b1, bgTo.b1, k), b2 = LerpC(bgFrom.b2, bgTo.b2, k),
			}
		end

		local function SetBg(idx)
			local nextBg = CRAFT_BG[idx]
			if bgTo == nextBg then return end
			bgFrom, bgTo = Colors(), nextBg
			bgK = 0
		end

		-- Розміри як у Telegram: ширина вікна 380, плитка 72, відступи 24 і 40
		local function Geo(w)
			local cw = math.min(w, S(450))
			local f = cw / 380
			local x0 = (w - cw) / 2
			local T = 72 * f
			local rowPad = 8 * f
			local y0 = S(INSET) + S(52)
			local h = 2 * (rowPad * 2 + T)
			local leftW = (24 + 72 + 40) * f
			local side = cw - 2 * leftW
			return { cw = cw, f = f, x0 = x0, T = T, y0 = y0, h = h, side = side, cx = w / 2, cy = y0 + h / 2,
				corners = {
					{ x0 + 24 * f, y0 + rowPad }, { x0 + cw - 24 * f - T, y0 + rowPad },
					{ x0 + 24 * f, y0 + h - rowPad - T }, { x0 + cw - 24 * f - T, y0 + h - rowPad - T },
				} }
		end

		local page = vgui.Create("DPanel", host)
		page:Dock(FILL)
		page.Paint = function(s, w, h)
			bgK = math.min(1, bgK + FrameTime() / 0.3)
			local col = Colors()
			local g = Geo(w)
			FillBack(col.c, col.e, 0, 0, w, h, g.cx, g.cy, math.max(w, h) * 1.25)
			-- візерунок із ковадел лежить над кузнею
			DrawSpots(Mat("zph/tg/ui/forge.png"), col.p, 0, 0, w, g.y0 + g.h)
		end
		CloseX(page, function() if not anim or anim.finished then root:Pop() end end)

		local title = vgui.Create("DPanel", page)
		title.Paint = function(s, w, h)
			if anim then return end
			draw.SimpleText("Craft Gift", "ZPH.lg", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- Кузня в центрі: ковадло і дуга шансу
		local forge = vgui.Create("DPanel", page)
		forge.Paint = function(s, w, h)
			draw.RoundedBox(S(14), 0, 0, w, h, FORGE_OVERLAY)
			Ico("forge", w / 2, h / 2 - S(4), w * 0.42, color_white)
			local r = w / 2 - w * 0.1
			local pct = math.Clamp(Sum() / 1000, 0, 1)
			UI.Ring(w / 2, h / 2, r, S(4), Color(255, 255, 255, 64), 135, 405, 40)
			if pct > 0 then UI.Ring(w / 2, h / 2, r, S(4), color_white, 135, 135 + 270 * pct, 40) end
			draw.SimpleText(TG.CraftPercent(Sum()) .. "%", "ZPH.xs", w / 2, h - w * 0.17, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- Чотири кути
		local Refresh
		local function OpenSelect(index) end
		local tiles = {}
		for i = 1, TG.CraftSlots do
			local b = vgui.Create("DButton", page)
			b:SetText("")
			b.ZPH_Label = "CraftSlot" .. i
			b.Paint = function(s, w, h)
				local g = chosen[i]
				if g then
					ZPH.TgDrawGift(g, 0, 0, w, S(14))
					-- внесок подарунка в шанс
					local col = Colors()
					local text = TG.CraftPercent(g.chance or TG.CraftBase) .. "%"
					surface.SetFont("ZPH.cap")
					local tw = surface.GetTextSize(text)
					draw.RoundedBox(S(8), S(4), h - S(22), tw + S(12), S(18), Color(col.e[1], col.e[2], col.e[3], 235))
					draw.SimpleText(text, "ZPH.cap", S(10), h - S(13), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if #chosen > 1 then
						UI.Circle(w - S(13), S(13), S(10), Color(col.e[1], col.e[2], col.e[3], 235), 18)
						UI.Icon("close", w - S(13), S(13), S(10), color_white, S(2))
					end
				else
					draw.RoundedBox(S(14), 0, 0, w, h, FORGE_OVERLAY)
					Ico("plus", w / 2, h / 2, w * 0.36, color_white)
				end
			end
			b.DoClick = function(s)
				if anim then return end
				UI.Click()
				local g = chosen[i]
				if g then
					-- хрестик у куті прибирає, решта плитки міняє подарунок
					local ax, ay = 0, 0
					local p = s
					while IsValid(p) and p ~= ZPH.Screen do
						local px, py = p:GetPos()
						ax, ay = ax + px, ay + py
						p = p:GetParent()
					end
					local x, y = ZPH.Cur.x - ax, ZPH.Cur.y - ay
					if #chosen > 1 and x > s:GetWide() - S(26) and y < S(26) then
						table.remove(chosen, i)
						Refresh()
						return
					end
				end
				OpenSelect(i)
			end
			tiles[i] = b
		end

		-- Текст під кузнею
		local about = vgui.Create("DPanel", page)
		about.Paint = function(s, w, h)
			local g = chosen[1]
			local def = g and TG.Gift(g.gift)
			if not def then return end
			draw.SimpleText("Add up to 4 gifts to craft new", "ZPH.md", w / 2, S(12), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local name = GiftTitle(g) .. "."
			surface.SetFont("ZPH.mdb")
			local tw = surface.GetTextSize(name)
			local icon = S(22)
			local x = (w - tw - icon - S(4)) / 2
			ZPH.TgDrawModel(g.gift, g.mFile, x, S(36) - icon / 2, icon, nil, true)
			draw.SimpleText(name, "ZPH.mdb", x + icon + S(4), S(36), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("If crafting fails, all used gifts", "ZPH.md", w / 2, S(72), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("will be lost.", "ZPH.md", w / 2, S(96), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- Кружечки атрибутів: який шанс лишиться у фону й символу
		local attrRow = vgui.Create("DPanel", page)
		attrRow.Paint = UI.Nop
		local function Attrs()
			local n = #chosen
			local items, seen = {}, {}
			local function Add(kind, key, name, extra)
				local id = kind .. key
				if not seen[id] then
					seen[id] = { kind = kind, key = key, name = name, count = 0, extra = extra }
					items[#items + 1] = seen[id]
				end
				seen[id].count = seen[id].count + 1
			end
			for _, g in ipairs(chosen) do Add("b", g.backdrop, g.bName or "?") end
			for _, g in ipairs(chosen) do Add("s", g.sFile or "", g.sName or "?") end
			for _, it in ipairs(items) do it.permille = n > 0 and TG.CraftKeep[n][it.count] or 0 end
			return items
		end
		local function BuildAttrs()
			attrRow:Clear()
			local items = Attrs()
			local single, skip = S(50), S(10)
			local perRow = math.max(1, math.floor((attrRow:GetWide() + skip) / (single + skip)))
			local rows = math.ceil(#items / perRow)
			attrRow.Rows = rows
			for i, it in ipairs(items) do
				local rowIdx = math.ceil(i / perRow)
				local inRow = rowIdx < rows and perRow or (#items - (rows - 1) * perRow)
				local x0 = (attrRow:GetWide() - inRow * single - (inRow - 1) * skip) / 2
				local b = vgui.Create("DButton", attrRow)
				b:SetText("")
				b:SetPos(x0 + ((i - 1) % perRow) * (single + skip), (rowIdx - 1) * (single + S(8)))
				b:SetSize(single, single)
				b.ZPH_Label = "CraftAttr" .. i
				b.Paint = function(s, w, h)
					local r = w / 2 - S(4)
					if it.kind == "b" then
						local bd = TG.Backdrop(it.key) or TG.Backdrops[1]
						UI.Circle(w / 2, h / 2, r - S(3), Color(bd.e[1], bd.e[2], bd.e[3]), 28)
						UI.Circle(w / 2, h / 2, (r - S(3)) * 0.62, Color(bd.c[1], bd.c[2], bd.c[3]), 24)
					else
						local def = chosen[1] and TG.Gift(chosen[1].gift)
						local mat = def and it.key ~= "" and ZPH.TgArt.Symbol(def.name, it.key)
						if mat then
							surface.SetMaterial(mat)
							surface.SetDrawColor(255, 255, 255, 255)
							surface.DrawTexturedRect(w / 2 - r * 0.62, h / 2 - r * 0.62, r * 1.24, r * 1.24)
						end
					end
					UI.Ring(w / 2, h / 2, r, S(3), Color(255, 255, 255, 64), 135, 405, 28)
					UI.Ring(w / 2, h / 2, r, S(3), color_white, 135, 135 + 270 * it.permille / 1000, 28)
					draw.SimpleText(Pct(it.permille), "ZPH.cap", w / 2, h - S(6), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				b.DoClick = function()
					UI.Click()
					tooltip = Pct(it.permille) .. " chance the crafted gift will have " .. it.name .. (it.kind == "b" and " background." or " symbol.")
					tooltipAt = RealTime()
				end
			end
		end

		-- Пілюля "усі моделі крафту"
		local viewAll = vgui.Create("DButton", page)
		viewAll:SetText("")
		viewAll.ZPH_Label = "CraftViewAll"
		local pillPicks = {}
		viewAll.Paint = function(s, w, h)
			local g = chosen[1]
			local def = g and TG.Gift(g.gift)
			if def and #pillPicks > 0 then DrawVariantsPill(def, pillPicks, "View all craftable models", w / 2, 0, h) end
		end
		viewAll.DoClick = function()
			UI.Click()
			if chosen[1] then
				root:Push(function(h) root:VariantsPage(h, chosen[1].gift, 1, true) end)
			end
		end

		-- Кнопка з двома рядками
		local go = vgui.Create("DButton", page)
		go:SetText("")
		go.ZPH_Label = "CraftGo"
		go.Paint = function(s, w, h)
			local col = Colors()
			GradBox(0, 0, w, h, col.b1, col.b2, true)
			local g = chosen[1]
			if not g then return end
			draw.SimpleText("Craft " .. UI.Trunc(GiftTitle(g), "ZPH.mdb", w - S(100)), "ZPH.mdb", w / 2, h / 2 - S(10), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(TG.CraftPercent(Sum()) .. "% Success Chance", "ZPH.xs", w / 2, h / 2 + S(12), Color(255, 255, 255, 215), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- Підказка до кружечка
		local tip = vgui.Create("DPanel", page)
		tip:SetZPos(60)
		tip.Paint = function(s, w, h)
			if not tooltip or RealTime() - tooltipAt > 3.5 then return end
			draw.RoundedBox(S(12), 0, 0, w, h, Color(20, 24, 30, 240))
			for i, l in ipairs(UI.Wrap(tooltip, "ZPH.xs", w - S(24))) do
				draw.SimpleText(l, "ZPH.xs", w / 2, S(4) + i * S(16), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		tip:SetMouseInputEnabled(false)

		page.PerformLayout = function(s, w, h)
			local g = Geo(w)
			title:SetPos(0, S(INSET))
			title:SetSize(w, S(48))
			forge:SetPos(g.cx - g.side / 2, g.cy - g.side / 2)
			forge:SetSize(g.side, g.side)
			for i, b in ipairs(tiles) do
				b:SetPos(g.corners[i][1], g.corners[i][2])
				b:SetSize(g.T, g.T)
			end
			local ay = g.y0 + g.h + S(10)
			about:SetPos(g.x0, ay)
			about:SetSize(g.cw, S(112))
			attrRow:SetPos(g.x0 + S(16), ay + S(118))
			attrRow:SetSize(g.cw - S(32), S(120))
			go:SetPos(g.x0 + S(20), h - S(92))
			go:SetSize(g.cw - S(40), S(60))
			viewAll:SetPos(g.x0 + S(20), h - S(132))
			viewAll:SetSize(g.cw - S(40), S(30))
			tip:SetPos(g.x0 + S(30), ay + S(66))
			tip:SetSize(g.cw - S(60), S(46))
			BuildAttrs()
		end

		Refresh = function()
			SetBg(math.Clamp(#chosen, 1, 4))
			if IsValid(page) then BuildAttrs() end
			local shown = #Attrs() <= 5
			viewAll:SetVisible(shown)
		end

		local function Eligible(g)
			local def = TG.Gift(g.gift)
			return def and def.craft and g.uniq > 0 and g.tier == "" and g.price == 0
		end

		-- Вибір подарунка: свої і ті, що продаються
		local marketList, onMarket = {}, nil
		local pendingBuy, pendingSlot
		OpenSelect = function(index)
			local first = chosen[1]
			local m = UI.Modal(ZPH.Screen, "Select Gifts", S(640))
			local scroll = UI.Scroll(m.Body)
			scroll:Dock(FILL)
			local head = vgui.Create("DPanel", scroll)
			head:Dock(TOP)
			head:SetTall(S(54))
			head.Paint = function(s, w, h)
				for i, l in ipairs(UI.Wrap("You need to add up to " .. (TG.CraftSlots - 1) .. " gifts from the same collection for crafting.", "ZPH.sm", w)) do
					draw.SimpleText(l, "ZPH.sm", w / 2, i * S(20) - S(8), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			local function Label(text)
				local l = UI.Label(scroll, text, "ZPH.xs", C.sub)
				l:Dock(TOP)
				l:SetTall(S(26))
			end
			local function Assign(g)
				if chosen[index] then
					chosen[index] = g
				else
					chosen[#chosen + 1] = g
				end
				if #chosen == 1 then WithAttrs(root, g.gift, function(a)
					attrs = a
					pillPicks = {}
					for i = 1, math.min(3, #a.crafted) do pillPicks[i] = { mFile = a.crafted[math.random(#a.crafted)].file } end
				end) end
				Refresh()
			end
			local mine = {}
			for _, g in ipairs(all) do
				local used = false
				for _, c in ipairs(chosen) do if c.id == g.id then used = true end end
				if not used and Eligible(g) and (not first or first.gift == g.gift) then mine[#mine + 1] = g end
			end
			Label("Your gifts")
			if #mine == 0 then
				local e = vgui.Create("DPanel", scroll)
				e:Dock(TOP)
				e:SetTall(S(40))
				e.Paint = function(s, w, h)
					draw.SimpleText(first and "You don't have other gifts from this collection." or "You don't have gifts to craft.", "ZPH.xs", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			else
				H.GiftGrid(scroll, mine, 4, function(g)
					m:Close()
					Assign(g)
				end, function(g, w, y)
					draw.SimpleText("#" .. string.Comma(g.uniq), "ZPH.cap", w / 2, y + S(12), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
			end
			-- те, що продається на ринку, можна купити просто тут
			local market = vgui.Create("DPanel", scroll)
			market:Dock(TOP)
			market:SetTall(0)
			market.Paint = UI.Nop
			if first then
				onMarket = function(list)
					if not IsValid(market) then return end
					market:Clear()
					local suit = {}
					for _, g in ipairs(list) do
						if not g.mine and g.tier == "" then suit[#suit + 1] = g end
					end
					if #suit == 0 then return end
					local l = UI.Label(market, Plural(#suit, "suitable gift") .. " on sale", "ZPH.xs", C.sub)
					l:Dock(TOP)
					l:SetTall(S(30))
					local grid = H.GiftGrid(market, suit, 4, function(g)
						Confirm("Buy " .. GiftTitle(g) .. "?", string.Comma(g.price) .. " Stars. You have " .. string.Comma(MyStars()) .. ".", "Buy", BLUE, function()
							pendingBuy, pendingSlot = g.id, Assign
							ZPH.Send("tg_market_buy", { id = g.id, price = g.price })
							m:Close()
						end)
					end, function(g, w, y)
						DrawStars(g.price, "ZPH.cap", w / 2 - S(22), y + S(14), C.text)
					end)
					market:SetTall(S(30) + grid:GetTall())
					scroll:InvalidateLayout(true)
				end
				timer.Simple(0.05, function() ZPH.Send("tg_market", { gift = first.gift, sort = "low" }) end)
			end
			scroll:InvalidateLayout(true)
		end

		root.Handlers.tg_market = function(d)
			if onMarket then onMarket(d.list or {}) end
		end
		root.Handlers.tg_gift = function(g)
			if pendingBuy and g.id == pendingBuy and g.mine then
				pendingBuy = nil
				if pendingSlot then pendingSlot(g) end
			end
		end

		-- ===== Анімація крафту =====
		local fx = vgui.Create("DPanel", page)
		fx:SetZPos(40)
		fx:SetMouseInputEnabled(false)
		fx:Dock(FILL)
		fx:SetVisible(false)
		local FLIGHT, GAP = 0.4, 0.05
		local FIRST = 0.3
		fx.Paint = function(s, w, h)
			if not anim then return end
			local t = RealTime() - anim.t0
			local g = Geo(w)
			local cubeY = g.cy + S(40)
			local half = g.side * 0.42
			local n = #anim.gifts
			local landed = {}
			local flying
			for i = 1, n do
				local start = FIRST + (i - 1) * (FLIGHT + GAP)
				if t >= start + FLIGHT then
					landed[i] = true
				elseif t >= start then
					flying = { i = i, k = (t - start) / FLIGHT }
				end
			end
			local allLanded = t >= FIRST + n * (FLIGHT + GAP)

			if anim.failedAt then
				local tf = RealTime() - anim.failedAt
				DrawFailed(g.cx, cubeY - S(10), g.side * 1.15, tf)
				draw.SimpleText("Crafting Failed", "ZPH.lg", w / 2, cubeY + S(116), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("This crafting attempt was unsuccessful.", "ZPH.md", w / 2, cubeY + S(152), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(Plural(n, "gift") .. (n == 1 and " was lost." or " were lost."), "ZPH.mdb", w / 2, cubeY + S(176), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				-- втрачені подарунки
				local size = S(64)
				local x0 = w / 2 - (n * size + (n - 1) * S(10)) / 2
				for i, lost in ipairs(anim.gifts) do
					local x = x0 + (i - 1) * (size + S(10))
					ZPH.TgDrawGift(lost, x, cubeY + S(200), size, S(12))
					local num = "#" .. string.Comma(lost.uniq)
					surface.SetFont("ZPH.cap")
					local tw = surface.GetTextSize(num)
					draw.RoundedBox(S(7), x + size / 2 - tw / 2 - S(5), cubeY + S(200) + size - S(9), tw + S(10), S(16), Color(30, 16, 12, 230))
					draw.SimpleText(num, "ZPH.cap", x + size / 2, cubeY + S(200) + size - S(1), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end

			-- Куб: кожен подарунок лягає на свою грань, а потім куб крутиться
			local yaw, pitch
			if allLanded then
				local tl = t - (FIRST + n * (FLIGHT + GAP))
				yaw = (n - 1) * math.pi / 2 + tl * 2.4
				pitch = 0.32 * math.sin(tl * 1.7)
			else
				local idx = flying and flying.i or math.min(n, #table.GetKeys(landed) + 1)
				local from = (math.max(idx, 1) - 2) * math.pi / 2
				local to = (idx - 1) * math.pi / 2
				local k = flying and flying.k or 0
				yaw = idx <= 1 and 0 or Lerp(k * k * (3 - 2 * k), from, to)
				pitch = 0.1 * math.sin(t * 2)
			end
			-- Показуємо передню грань, що відповідає повороту: грань i повернута на -(i-1)*90 градусів
			local faces = {}
			for i = 1, n do
				if landed[i] then faces[i] = anim.gifts[i] end
			end
			local scale = 1
			if anim.okAt then
				local k = math.Clamp((RealTime() - anim.okAt) / 0.45, 0, 1)
				scale = 1 - k
			end
			if scale > 0.02 then DrawCube(g.cx, cubeY, half * scale, -yaw, pitch, faces, { 58, 84, 112 }) end

			-- Подарунки ще в кутах, той, що летить, поверх куба
			for i, lg in ipairs(anim.gifts) do
				if not landed[i] and not (flying and flying.i == i) then
					ZPH.TgDrawGift(lg, g.corners[i][1], g.corners[i][2], g.T, S(14))
				end
			end
			if flying then
				local lg = anim.gifts[flying.i]
				local k = flying.k * flying.k
				local c = g.corners[flying.i]
				local size = Lerp(k, g.T, half * 2 * 0.86)
				local x = Lerp(k, c[1], g.cx - size / 2)
				local y = Lerp(k, c[2], cubeY - size / 2)
				ZPH.TgDrawGift(lg, x, y, size, S(14) * (1 - k))
			end

			if anim.okAt then
				-- новий подарунок виростає з куба
				local k = math.Clamp((RealTime() - anim.okAt) / 0.45, 0, 1)
				local ease = 1 - (1 - k) ^ 3
				WithAlpha(k, function()
					DrawState(anim.result.gift, 0, 0, w, h, cubeY, S(150) * (0.6 + 0.4 * ease))
				end)
				return
			end
			draw.SimpleText("Crafting", "ZPH.lg", w / 2, S(INSET) + S(24), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local name = anim.title
			surface.SetFont("ZPH.mdb")
			local a1 = surface.GetTextSize("Crafting ")
			local a2 = surface.GetTextSize(name)
			local x = (w - a1 - a2) / 2
			local ty = cubeY + half + S(58)
			draw.SimpleText("Crafting ", "ZPH.md", x, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(name, "ZPH.mdb", x + a1, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(anim.percent .. "% success chance", "ZPH.sm", w / 2, ty + S(40), Color(255, 255, 255, 215), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("If crafting fails, all used", "ZPH.sm", w / 2, ty + S(74), Color(255, 255, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("gifts will be lost.", "ZPH.sm", w / 2, ty + S(94), Color(255, 255, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		fx.Think = function(s)
			if not anim or not anim.result or anim.okAt or anim.failedAt then return end
			local n = #anim.gifts
			local ready = FIRST + n * (FLIGHT + GAP) + 1.2
			if RealTime() - anim.t0 < ready then return end
			local d = anim.result
			if d.ok then
				anim.okAt = RealTime()
				UI.Sfx("craft_ok", 0.75)
				timer.Simple(0.8, function()
					if not IsValid(root) or not IsValid(page) then return end
					ZPH.Notify("You crafted a new gift", GiftTitle(d.gift), "ok")
					root:Pop()
					root:Push(function(h) root:UniqueResult(h, d.gift) end)
				end)
			else
				anim.failedAt = RealTime()
				anim.finished = true
				root.SheetBusy = false
				SetBg(5)
				UI.Sfx("craft_fail", 0.75)
				local again = vgui.Create("DButton", page)
				again:SetText("")
				again:SetZPos(70)
				again.ZPH_Label = "CraftNew"
				again.Paint = function(s2, w, h)
					local col = Colors()
					GradBox(0, 0, w, h, col.b1, col.b2, true)
					draw.SimpleText("Craft New Gift", "ZPH.mdb", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				local g = Geo(page:GetWide())
				again:SetPos(g.x0 + S(20), page:GetTall() - S(92))
				again:SetSize(g.cw - S(40), S(60))
				again.DoClick = function()
					UI.Click()
					root:Pop()
					root:Push(function(h) root:CraftPage(h) end)
				end
			end
		end

		go.DoClick = function()
			if anim or #chosen == 0 then return end
			UI.Click()
			local ids = {}
			for i, g in ipairs(chosen) do ids[i] = g.id end
			anim = { t0 = RealTime(), gifts = table.Copy(chosen), percent = TG.CraftPercent(Sum()), title = GiftTitle(chosen[1]) }
			root.SheetBusy = true
			root.CraftAnim = anim
			for _, p in ipairs({ forge, about, attrRow, viewAll, go, tip }) do p:SetVisible(false) end
			for _, b in ipairs(tiles) do b:SetVisible(false) end
			fx:SetVisible(true)
			ZPH.Send("tg_craft", { ids = ids })
		end

		self.Handlers.tg_craft_result = function(d)
			if anim then anim.result = d end
			root.CraftResult = d
		end
		self.Handlers.tg_gifts = function(d)
			if anim then return end
			all = d.list or {}
			local first
			if firstId then
				for _, g in ipairs(all) do
					if g.id == firstId and Eligible(g) then first = g end
				end
				firstId = nil
			elseif #chosen == 0 then
				for _, g in ipairs(all) do
					if Eligible(g) then first = g break end
				end
			end
			if first and #chosen == 0 then
				chosen[1] = first
				WithAttrs(root, first.gift, function(a)
					attrs = a
					pillPicks = {}
					for i = 1, math.min(3, #a.crafted) do pillPicks[i] = { mFile = a.crafted[math.random(#a.crafted)].file } end
				end, 0.1)
				Refresh()
			end
			if #chosen == 0 and IsValid(page) and not page.NoGifts then
				-- нічого крафтити: куди піти далі
				page.NoGifts = true
				for _, p in ipairs({ forge, about, attrRow, viewAll, go, tip, title }) do p:SetVisible(false) end
				for _, b in ipairs(tiles) do b:SetVisible(false) end
				local names = {}
				for _, def in ipairs(TG.Gifts) do
					if def.craft then names[#names + 1] = def.name end
				end
				local empty = vgui.Create("DPanel", page)
				empty:Dock(FILL)
				empty.Paint = function(s, w, h)
					Ico("forge", w / 2, h * 0.3, S(80), color_white)
					draw.SimpleText("Nothing to Craft Yet", "ZPH.lg", w / 2, h * 0.3 + S(70), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					for i, l in ipairs(UI.Wrap("Upgraded gifts from these collections can be crafted: " .. table.concat(names, ", ") .. ".", "ZPH.md", w - S(70))) do
						draw.SimpleText(l, "ZPH.md", w / 2, h * 0.3 + S(84) + i * S(26), Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				local g = Geo(page:GetWide())
				local b1 = UI.Button(page, "Buy One", function()
					root:Push(function(h) root:SendGiftPage(h, (ZPH.Data.tg_home or {}).sid, LocalPlayer():Nick()) end)
				end, BLUE)
				b1:SetZPos(70)
				b1.ZPH_Label = "CraftBuyOne"
				local b2 = UI.Button(page, "Market", function()
					root:Push(function(h) root:MarketPage(h) end)
				end, Color(88, 86, 214))
				b2:SetZPos(70)
				b2.ZPH_Label = "CraftMarket"
				page.PerformLayout = function(s, w, h)
					local gg = Geo(w)
					b1:SetPos(gg.x0 + S(20), h - S(92))
					b1:SetSize((gg.cw - S(50)) / 2, S(58))
					b2:SetPos(gg.x0 + S(30) + (gg.cw - S(50)) / 2, h - S(92))
					b2:SetSize((gg.cw - S(50)) / 2, S(58))
				end
				page:InvalidateLayout(true)
			end
		end
		timer.Simple(0.05, function() ZPH.Send("tg_gifts") end)
	end

	-- Новий скрафчений подарунок
	function root:UniqueResult(host, g)
		self:UniqueView(host, g, { craftAgain = true })
	end
end

