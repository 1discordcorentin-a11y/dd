-- oink.industries
-- lua source: lua/zph/cl_app_telegram.lua
-- Telegram: вигляд iOS-версії. Чати, групи, канали, секретні чати, реакції, стікери, зірки, подарунки, ринок, крафт.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local TG = ZPH.TG

local BLUE = Color(0, 122, 255)
local STAR = Color(255, 176, 32)

local Pal = {
	light = {
		bar = Color(247, 247, 249), wallA = Color(206, 226, 178), wallB = Color(174, 208, 156), pattern = Color(70, 110, 60, 46),
		mine = Color(225, 255, 199), theirs = Color(255, 255, 255), mineText = Color(0, 0, 0), theirsText = Color(0, 0, 0),
		mineTime = Color(72, 150, 72), theirsTime = Color(140, 140, 146), tick = Color(72, 165, 72), name = Color(0, 122, 255),
		service = Color(60, 96, 60, 130), quoteMine = Color(72, 150, 72), quoteTheirs = Color(0, 122, 255), chip = Color(0, 0, 0, 22),
	},
	dark = {
		bar = Color(28, 28, 30), wallA = Color(18, 28, 40), wallB = Color(10, 15, 24), pattern = Color(255, 255, 255, 16),
		mine = Color(43, 82, 120), theirs = Color(33, 44, 58), mineText = Color(255, 255, 255), theirsText = Color(255, 255, 255),
		mineTime = Color(170, 200, 230), theirsTime = Color(150, 160, 172), tick = Color(120, 200, 255), name = Color(100, 180, 255),
		service = Color(0, 0, 0, 110), quoteMine = Color(170, 210, 255), quoteTheirs = Color(100, 180, 255), chip = Color(255, 255, 255, 26),
	},
}
local function T() return Pal[UI.ThemeNow == "dark" and "dark" or "light"] end

-- ===== Картинки =====
local MATS = {}
local function Mat(path, flags)
	local m = MATS[path]
	if not m then
		m = Material(path, flags or "smooth")
		MATS[path] = m
	end
	return m
end

local function Emoji(code, x, y, size, a)
	surface.SetMaterial(Mat("zph/tg/e/" .. code .. ".png"))
	surface.SetDrawColor(255, 255, 255, a or 255)
	surface.DrawTexturedRect(x, y, size, size)
end

-- Модель подарунка (file = nil: подарунок до покращення). Анімація, а поки її немає - картинка. still: не просити анімацію.
function ZPH.TgDrawModel(gift, file, x, y, size, a, still)
	local def = TG.Gift(gift)
	if not def then return end
	local Art = ZPH.TgArt
	local key = def.art or def.name
	local sheet, dur = Art.Sheet(key, file, not still and size >= S(90))
	if sheet then
		local n, cols, rows, cell = TG.SheetFrames, TG.SheetCols, TG.SheetRows, TG.SheetCell
		local f = math.floor((RealTime() / dur) % 1 * n) % n
		local u, v = (f % cols) / cols, math.floor(f / cols) / rows
		local pu, pv = 0.5 / (cols * cell), 0.5 / (rows * cell)
		surface.SetMaterial(sheet)
		surface.SetDrawColor(255, 255, 255, a or 255)
		surface.DrawTexturedRectUV(x, y, size, size, u + pu, v + pv, u + 1 / cols - pu, v + 1 / rows - pv)
		return
	end
	local thumb = Art.Thumb(key, file)
	if thumb then
		surface.SetMaterial(thumb)
		surface.SetDrawColor(255, 255, 255, a or 255)
		surface.DrawTexturedRect(x, y, size, size)
	else
		local k = 0.5 + 0.5 * math.sin(RealTime() * 3)
		UI.Circle(x + size / 2, y + size / 2, size * 0.3, Color(255, 255, 255, (18 + 16 * k) * (a or 255) / 255), 24)
	end
end

-- Подарунок: звичайний або колекційний (справжні фон, символи й модель)
function ZPH.TgDrawGift(g, x, y, size, r)
	r = r or size * 0.16
	local def = TG.Gift(g.gift)
	if not def then return end
	if (g.uniq or 0) > 0 then
		local b = TG.Backdrop(g.backdrop) or TG.Backdrops[1]
		draw.RoundedBox(r, x, y, size, size, Color(b.e[1], b.e[2], b.e[3]))
		surface.SetMaterial(Mat("zph/tg/radial.png"))
		surface.SetDrawColor(b.c[1], b.c[2], b.c[3], 255)
		surface.DrawPoly(UI.RoundPoly(x, y, size, size, r, function(vx, vy) return (vx - x) / size, (vy - y) / size end))
		if g.sFile then
			local mat, white = ZPH.TgArt.Symbol(def.name, g.sFile)
			if mat then
				local pc = white and b.pc or { 0, 0, 0 }
				surface.SetMaterial(mat)
				for _, p in ipairs(TG.SymbolSpots) do
					local d = p[3] * size
					surface.SetDrawColor(pc[1], pc[2], pc[3], 56 * p[4]) -- на сторінках Telegram символи мають прозорість близько 0.2
					surface.DrawTexturedRect(x + p[1] * size - d / 2, y + p[2] * size - d / 2, d, d)
				end
			end
		end
		-- 63% картки: стільки подарунок займає в оригінальному файлі Telegram
		ZPH.TgDrawModel(g.gift, g.mFile, x + size * 0.185, y + size * 0.185, size * 0.63, nil, g.still)
	else
		draw.RoundedBox(r, x, y, size, size, C.fill)
		ZPH.TgDrawModel(g.gift, nil, x + size * 0.13, y + size * 0.13, size * 0.74, nil, g.still)
	end
end

-- Моделі, символи й фони колекції приходять із сервера лише коли потрібні. delay: ядро відкидає запити ближчі за 0.03 с.
local AttrCache = {}
local function WithAttrs(root, gift, fn, delay)
	local a = AttrCache[gift]
	if a then
		fn(a)
		return
	end
	root.AttrWait = root.AttrWait or {}
	root.AttrWait[gift] = fn
	timer.Simple(delay or 0.05, function() ZPH.Send("tg_attrs", { gift = gift }) end)
end

local AVATAR = {
	{ Color(255, 138, 106), Color(232, 80, 78) }, { Color(255, 196, 96), Color(240, 150, 40) }, { Color(170, 130, 245), Color(120, 90, 220) },
	{ Color(120, 215, 120), Color(70, 170, 80) }, { Color(100, 210, 220), Color(50, 160, 190) }, { Color(110, 180, 245), Color(60, 130, 225) },
	{ Color(245, 130, 180), Color(220, 80, 140) },
}
local AV_GRAD = Material("vgui/gradient-d")

local function Initials(name)
	name = string.Trim(tostring(name or ""))
	if name == "" then return "?" end
	local first = string.upper(utf8.sub and utf8.sub(name, 1, 1) or string.sub(name, 1, 1))
	local second = string.match(name, "%s(%S)")
	return first .. (second and string.upper(second) or "")
end

local function Avatar(cx, cy, r, name, seed, kind)
	if kind == nil and isstring(seed) and ZPH.TgAvatar and ZPH.TgAvatar.Draw(cx, cy, r, seed) then return end
	local n = (tonumber(util.CRC(tostring(seed or name or "x"))) or 0) % #AVATAR + 1
	local a = AVATAR[n]
	if kind == "saved" then a = AVATAR[6] end
	if kind == "anon" then a = { Color(110, 110, 118), Color(70, 70, 78) } end
	UI.Circle(cx, cy, r, a[1], 40)
	surface.SetMaterial(AV_GRAD)
	surface.SetDrawColor(a[2].r, a[2].g, a[2].b, 255)
	local poly = {}
	for i = 0, 39 do
		local t = i / 40 * math.pi * 2
		local px, py = cx + math.cos(t) * r, cy + math.sin(t) * r
		poly[i + 1] = { x = px, y = py, u = 0.5, v = (py - cy + r) / (2 * r) }
	end
	surface.DrawPoly(poly)
	if kind == "saved" then
		UI.Icon("bookmark", cx, cy, r * 1.05, color_white, S(2))
	elseif kind == "anon" then
		UI.Icon("lock", cx, cy, r * 0.95, color_white, S(2))
	else
		local font = r >= S(24) and "ZPH.lg" or (r >= S(16) and "ZPH.mdb" or "ZPH.xs")
		draw.SimpleText(Initials(name), font, cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function ShortTime(t)
	if not t or t <= 0 then return "" end
	if os.date("%Y%m%d", t) == os.date("%Y%m%d") then return os.date("%H:%M", t) end
	if os.time() - t < 6 * 86400 then return os.date("%a", t) end
	return os.date("%d.%m.%y", t)
end

local function LastSeen(sec)
	if not sec or sec <= 0 then return "last seen recently" end
	if os.date("%Y%m%d", sec) == os.date("%Y%m%d") then return "last seen at " .. os.date("%H:%M", sec) end
	return "last seen " .. os.date("%d.%m", sec)
end

local function DrawTicks(x, y, read, col)
	UI.Line(x - S(14), y, x - S(10), y + S(4), S(1.6), col)
	UI.Line(x - S(10), y + S(4), x - S(3), y - S(4), S(1.6), col)
	if read then
		UI.Line(x - S(7), y + S(2), x - S(5), y + S(4), S(1.6), col)
		UI.Line(x - S(5), y + S(4), x + S(2), y - S(4), S(1.6), col)
	end
end

-- Зірка поруч із числом
local function DrawStars(n, font, x, y, col, alignRight)
	local text = string.Comma(n)
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(text)
	local star = th * 0.82
	local x0 = alignRight and (x - tw - star - S(3)) or x
	UI.Icon("star", x0 + star / 2, y, star, STAR, S(2))
	draw.SimpleText(text, font, x0 + star + S(3), y, col or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function MyStars()
	local d = ZPH.Data.tg_home
	return d and d.stars or 0
end

-- Модальне вибрання гравця
local function PickPlayer(title, button, fn, col)
	local m = UI.Modal(ZPH.Screen, title, S(560))
	local pl = UI.PlayerList(m.Body, false, true)
	pl:Dock(FILL)
	pl:DockMargin(0, 0, 0, S(8))
	local go = UI.Button(m.Body, button, function()
		local sid = pl:GetFirst()
		if not sid then ZPH.Notify("Select a player", "", "err") return end
		m:Close()
		fn(sid)
	end, col or BLUE)
	go:Dock(BOTTOM)
	go:SetTall(S(48))
	go.ZPH_Label = "PickGo"
end

local function Confirm(title, text, button, col, fn)
	local m = UI.Modal(ZPH.Screen, title, S(250))
	local b = m.Body
	local lbl = vgui.Create("DPanel", b)
	lbl:Dock(FILL)
	lbl.Paint = function(s, w, h)
		for i, l in ipairs(UI.Wrap(text, "ZPH.md", w)) do
			draw.SimpleText(l, "ZPH.md", 0, (i - 1) * S(24), C.text)
		end
	end
	local go = UI.Button(b, button, function()
		m:Close()
		fn()
	end, col or BLUE)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
	go.ZPH_Label = "ConfirmGo"
end

-- Спільна сітка подарунків
local function GiftGrid(parent, list, cols, onClick, extra)
	local holder = vgui.Create("DPanel", parent)
	holder:Dock(TOP)
	holder.Paint = UI.Nop
	local cellH = S(extra and 172 or 128)
	local rows = math.ceil(#list / cols)
	holder:SetTall(rows * cellH)
	for i, g in ipairs(list) do
		local b = vgui.Create("DButton", holder)
		b:SetText("")
		b.ZPH_Label = "gift_" .. (g.id or g.gift or i)
		b.PerformLayout = function(s)
			local cw = holder:GetWide() / cols
			s:SetPos(((i - 1) % cols) * cw, math.floor((i - 1) / cols) * cellH)
			s:SetSize(cw, cellH)
		end
		b.Paint = function(s, bw, bh)
			local size = math.min(bw - S(10), S(116))
			local x = (bw - size) / 2
			ZPH.TgDrawGift(g, x, S(4), size)
			if s:IsDown() then draw.RoundedBox(size * 0.16, x, S(4), size, size, Color(0, 0, 0, 60)) end
			if extra then extra(g, bw, size + S(8), bh) end
		end
		b.DoClick = function()
			UI.Click()
			onClick(g)
		end
	end
	return holder
end

local function GiftTitle(g)
	local def = TG.Gift(g.gift)
	local name = def and def.name or "Gift"
	if (g.uniq or 0) > 0 then return name .. " #" .. g.uniq end
	return name
end

-- Смуга прокрутки дізнається новий розмір лише після розкладки, тому пробуємо двічі
local function ScrollToEnd(list)
	for _, delay in ipairs({ 0.03, 0.18 }) do
		timer.Simple(delay, function()
			if not IsValid(list) then return end
			local bar = list:GetVBar()
			bar:SetScroll(bar.CanvasSize or 0)
		end)
	end
end

local function Plural(n, word)
	return string.Comma(n) .. " " .. word .. (n == 1 and "" or "s")
end

local Tabs = {}

-- ===== Застосунок =====
ZPH.RegisterApp("telegram", {
	name = "Telegram", icon = "send", c1 = Color(80, 200, 250), c2 = Color(30, 140, 215),
	badge = function()
		local d = ZPH.Data.msg_unread
		return d and (d.tg or 0) or 0
	end,
	build = function(root)
		root.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
		end
		local wide = root:GetWide() > S(800)
		root.Wide = wide
		root.Stack = {}
		root.Handlers = {}
		root.TabHandlers = {}

		local left = vgui.Create("DPanel", root)
		left.Paint = function(s, w, h)
			surface.SetDrawColor(C.bg)
			surface.DrawRect(0, 0, w, h)
		end
		if wide then
			left:Dock(LEFT)
			left:SetWide(math.floor(root:GetWide() * 0.36))
		else
			left:Dock(FILL)
		end
		local right = vgui.Create("DPanel", root)
		right:Dock(FILL)
		right.Paint = UI.Nop
		root.Right = right

		local bar = UI.TabBar(left, { { "Contacts", "user" }, { "Calls", "phone" }, { "Chats", "chat" }, { "Settings", "gear" } }, root.Tab or 3, function(i)
			root:ShowTab(i)
		end)
		bar:Dock(BOTTOM)
		bar.ZPH_Label = "TgTabs"
		root.TabBarPanel = bar
		-- лічильник непрочитаних на вкладці Chats
		bar.PaintOver = function(s, w, h)
			local d = ZPH.Data.msg_unread
			local n = d and d.tg or 0
			if n <= 0 then return end
			local cw = (w - S(36)) / 4
			local x = S(18) + 2.5 * cw + S(14)
			UI.Circle(x, h / 2 - S(20), S(10), C.red, 20)
			draw.SimpleText(tostring(math.min(n, 99)), "ZPH.cap", x, h / 2 - S(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		local tabBody = vgui.Create("DPanel", left)
		tabBody:Dock(FILL)
		tabBody.Paint = UI.Nop

		local TAB_FN = { "contacts", "calls", "chats", "settings" }
		function root:ShowTab(i)
			self.Tab = i
			self.TabHandlers = {}
			tabBody:Clear()
			Tabs[TAB_FN[i]](self, tabBody)
			tabBody:InvalidateLayout(true)
		end

		-- Сторінки справа: на вузькому екрані закривають вкладки, на широкому стоять поруч
		function root:Render()
			self.Handlers = {}
			self.Open = nil
			self.SheetBusy = false
			right:Clear()
			local top = self.Stack[#self.Stack]
			if not wide then
				left:SetVisible(top == nil)
				right:SetVisible(top ~= nil)
			end
			if top then
				top(right)
			elseif wide then
				local empty = vgui.Create("DPanel", right)
				empty:Dock(FILL)
				empty.Paint = function(s, w, h)
					root.DrawWall(w, h)
					local text = "Select a chat to start messaging"
					surface.SetFont("ZPH.sm")
					local tw = surface.GetTextSize(text)
					draw.RoundedBox(S(13), w / 2 - tw / 2 - S(14), h / 2 - S(14), tw + S(28), S(28), T().service)
					draw.SimpleText(text, "ZPH.sm", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			self:InvalidateLayout(true)
		end

		function root:Push(fn)
			self.Stack[#self.Stack + 1] = fn
			self:Render()
		end

		function root:Reset(fn)
			self.Stack = fn and { fn } or {}
			self:Render()
		end

		function root:Pop()
			self.Stack[#self.Stack] = nil
			self:Render()
		end

		function root:OnBack()
			if self.SheetBusy then return true end
			if #self.Stack > 0 then
				self:Pop()
				return true
			end
		end

		function root:OnSwipe(dir)
			if self.SheetBusy then return true end
			if dir == "right" and #self.Stack > 0 then
				UI.Click()
				self:Pop()
				return true
			end
			if dir == "left" and #self.Stack == 0 and (self.Tab or 3) < 4 then
				return false
			end
		end

		function root:OnData(action, d)
			if action == "tg_attrs" then
				local a = TG.ParseAttrs(d.raw or "")
				AttrCache[d.gift] = a
				local fn = self.AttrWait and self.AttrWait[d.gift]
				if fn then
					self.AttrWait[d.gift] = nil
					fn(a)
				end
				return
			end
			local h = self.Handlers[action]
			if h then h(d) end
			local h2 = self.TabHandlers[action]
			if h2 then h2(d) end
			if action == "msg_new" or action == "tg_ping" then
				local open = self.Open
				if open and open.id and open.id > 0 and d.chat == open.id then
					timer.Simple(0.05, function()
						if IsValid(self) and self.Open == open then ZPH.Send("tg_open", { chat = open.id }) end
					end)
				end
				if (self.Tab or 3) == 3 then
					timer.Simple(0.1, function() if IsValid(self) then ZPH.Send("tg_home") end end)
				end
			end
		end

		-- Фон чату: градієнт і візерунок поверх нього
		function root.DrawWall(w, h)
			local t = T()
			UI.GradV(0, 0, w, h, t.wallA, t.wallB, 24)
			surface.SetMaterial(Mat("zph/tg/pattern.png", "noclamp smooth"))
			surface.SetDrawColor(t.pattern)
			local tile = S(420)
			surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, w / tile, h / tile)
		end

		root.NextPoll = CurTime() + 8
		root.Think = function(s)
			if CurTime() < s.NextPoll then return end
			s.NextPoll = CurTime() + 8
			if s.Open and s.Open.id and s.Open.id > 0 then
				ZPH.Send("tg_open", { chat = s.Open.id })
			elseif (s.Tab or 3) == 3 then
				ZPH.Send("tg_home")
			end
		end

		root:ShowTab(root.Tab or 3)
		root:Render()
		ZPH.Send("tg_home")
	end,
})

local function Page(root, host, title, opts)
	opts = opts or {}
	local h = UI.Header(host, title, function() root:Pop() end)
	h.Paint = function(s, w, hh)
		surface.SetDrawColor(T().bar)
		surface.DrawRect(0, 0, w, hh)
		draw.SimpleText(UI.Trunc(s.Title or "", "ZPH.title", w - S(200)), "ZPH.title", w / 2, hh / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	h.BackText = opts.back or "Back"
	local scroll
	if not opts.noScroll then
		local bg = vgui.Create("DPanel", host)
		bg:Dock(FILL)
		bg.Paint = function(s, w, hh)
			surface.SetDrawColor(C.bg)
			surface.DrawRect(0, 0, w, hh)
		end
		scroll = UI.Scroll(bg)
		scroll:Dock(FILL)
		scroll:DockMargin(S(16), S(10), S(16), S(4))
	end
	return h, scroll
end

-- ===== Вкладка Chats =====
local function ChatRow(root, parent, t)
	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row:Dock(TOP)
	row:SetTall(S(78))
	row.ZPH_Label = "chat_" .. t.title
	row.Paint = function(s, w, h)
		local open = root.Open and root.Open.id == t.id and root.Wide
		if open then
			surface.SetDrawColor(BLUE)
			surface.DrawRect(0, 0, w, h)
		elseif s:IsDown() then
			surface.SetDrawColor(C.fill)
			surface.DrawRect(0, 0, w, h)
		end
		local nameCol = open and color_white or C.text
		local subCol = open and Color(255, 255, 255, 210) or C.sub
		Avatar(S(44), h / 2, S(29), t.title, t.peer or t.id, t.kind == "saved" and "saved" or ((t.kind == "anon" and not t.iAmAnon) and "anon" or nil))
		if t.online then
			UI.Circle(S(64), h / 2 + S(21), S(8), C.bg, 16)
			UI.Circle(S(64), h / 2 + S(21), S(6), C.green, 16)
		end
		local x = S(86)
		local rightW = S(70)
		if t.kind == "anon" then
			UI.Icon("lock", x + S(7), S(24), S(15), open and color_white or C.green, S(2))
			x = x + S(18)
		elseif t.kind == "channel" then
			UI.Icon("megaphone", x + S(7), S(24), S(15), subCol, S(2))
			x = x + S(18)
		elseif t.kind == "group" then
			UI.Icon("people", x + S(8), S(24), S(16), subCol, S(2))
			x = x + S(20)
		end
		local name = UI.Trunc(t.title, "ZPH.mdb", w - x - rightW - S(20))
		draw.SimpleText(name, "ZPH.mdb", x, S(24), nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if t.premium then
			surface.SetFont("ZPH.mdb")
			UI.Icon("star", x + surface.GetTextSize(name) + S(10), S(24), S(14), STAR, S(2))
		end
		draw.SimpleText(ShortTime(t.time), "ZPH.xs", w - S(14), S(22), subCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		if t.lastMine then
			surface.SetFont("ZPH.xs")
			DrawTicks(w - S(18) - surface.GetTextSize(ShortTime(t.time)), S(22), t.read, open and color_white or C.green)
		end
		local preview = t.last or ""
		if t.lastMine then preview = "You: " .. preview elseif t.sender and t.sender ~= "" then preview = t.sender .. ": " .. preview end
		draw.SimpleText(UI.Trunc(preview, "ZPH.sm", w - S(86) - S(56)), "ZPH.sm", S(86), S(50), subCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if t.unread > 0 then
			local text = tostring(math.min(t.unread, 999))
			surface.SetFont("ZPH.xs")
			local bw = math.max(S(24), surface.GetTextSize(text) + S(14))
			draw.RoundedBox(S(12), w - S(14) - bw, S(38), bw, S(24), t.muted and C.sub or BLUE)
			draw.SimpleText(text, "ZPH.xs", w - S(14) - bw / 2, S(50), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		elseif t.pinned then
			UI.Icon("pin", w - S(26), S(50), S(16), subCol, S(2))
		end
		surface.SetDrawColor(C.line)
		surface.DrawRect(S(86), h - 1, w - S(86), 1)
	end
	row.DoClick = function()
		UI.Click()
		root:OpenChat({ chat = t.id, title = t.title })
	end
	return row
end

function Tabs.chats(root, body)
	UI.TopBar(body, "Chats", { { "edit", function() root:NewChat() end } })
	local search = UI.Entry(body, "Search")
	search:Dock(TOP)
	search:SetTall(S(40))
	search:DockMargin(S(16), 0, S(16), S(8))

	local list = UI.Scroll(body)
	list:Dock(FILL)

	local function Fill()
		if not IsValid(list) then return end
		local d = ZPH.Data.tg_home
		local keep = list:GetVBar():GetScroll()
		list:Clear()
		local q = string.lower(search:GetText() or "")
		if q == "" then
			-- закріплений рядок: канали з крипто-сигналами лишились тут
			local pin = vgui.Create("DButton", list)
			pin:SetText("")
			pin:Dock(TOP)
			pin:SetTall(S(60))
			pin.ZPH_Label = "InsiderRow"
			pin.Paint = function(s, w, h)
				if s:IsDown() then
					surface.SetDrawColor(C.fill)
					surface.DrawRect(0, 0, w, h)
				end
				UI.Circle(S(44), h / 2, S(22), Color(255, 196, 64), 32)
				UI.Icon("crypto", S(44), h / 2, S(24), Color(50, 36, 8), S(2))
				draw.SimpleText("Insider Channels", "ZPH.mdb", S(86), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText("Crypto signals, buy access", "ZPH.sm", S(86), S(42), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(S(86), h - 1, w - S(86), 1)
			end
			pin.DoClick = function()
				UI.Click()
				root:ShowInsider()
			end
		end
		if not d then return end
		local any = false
		for _, t in ipairs(d.list or {}) do
			if q == "" or string.find(string.lower(t.title), q, 1, true) then
				ChatRow(root, list, t)
				any = true
			end
		end
		if q == "" and not any then
			local e = vgui.Create("DPanel", list)
			e:Dock(TOP)
			e:SetTall(S(180))
			e.Paint = function(s, w, h)
				draw.SimpleText("No chats yet", "ZPH.lg", w / 2, h / 2 - S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Tap the pencil to start messaging", "ZPH.sm", w / 2, h / 2 + S(18), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		-- результати глобального пошуку
		local res = root.SearchRes
		if q ~= "" and res and string.lower(tostring(res.q or "")) == q then
			if #(res.people or {}) + #(res.chats or {}) > 0 then
				local cap = UI.Label(list, "Global Search", "ZPH.xs", C.sub)
				cap:Dock(TOP)
				cap:SetTall(S(28))
				cap:DockMargin(S(16), S(6), 0, 0)
			end
			for _, p in ipairs(res.people or {}) do
				local g = vgui.Create("DButton", list)
				g:SetText("")
				g:Dock(TOP)
				g:SetTall(S(60))
				g.ZPH_Label = "res_" .. p.name
				g.Paint = function(s, w, h)
					if s:IsDown() then
						surface.SetDrawColor(C.fill)
						surface.DrawRect(0, 0, w, h)
					end
					Avatar(S(44), h / 2, S(22), p.name, p.sid)
					draw.SimpleText(UI.Trunc(p.name, "ZPH.mdb", w - S(100)), "ZPH.mdb", S(86), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(p.username ~= "" and ("@" .. p.username) or (p.online and "online" or LastSeen(p.lastSeen)), "ZPH.sm", S(86), S(42), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				g.DoClick = function()
					UI.Click()
					root:OpenChat({ peer = p.sid, title = p.name })
				end
			end
			for _, c in ipairs(res.chats or {}) do
				local g = vgui.Create("DButton", list)
				g:SetText("")
				g:Dock(TOP)
				g:SetTall(S(60))
				g.ZPH_Label = "res_" .. c.title
				g.Paint = function(s, w, h)
					if s:IsDown() then
						surface.SetDrawColor(C.fill)
						surface.DrawRect(0, 0, w, h)
					end
					Avatar(S(44), h / 2, S(22), c.title, c.id)
					draw.SimpleText(UI.Trunc(c.title, "ZPH.mdb", w - S(100)), "ZPH.mdb", S(86), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText("@" .. c.username .. ", " .. Plural(c.members, c.kind == "channel" and "subscriber" or "member"), "ZPH.sm", S(86), S(42), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				g.DoClick = function()
					UI.Click()
					root:OpenChat({ chat = c.id, title = c.title })
				end
			end
		end
		list:InvalidateLayout(true)
		list:GetVBar():SetScroll(keep)
	end
	root.TabHandlers.tg_home = Fill
	root.TabHandlers.tg_search = function(d)
		root.SearchRes = d
		Fill()
	end
	local nextSearch
	search.OnChange = function()
		Fill()
		nextSearch = RealTime() + 0.35
	end
	search.Think = function(s)
		if nextSearch and RealTime() >= nextSearch then
			nextSearch = nil
			local q = string.Trim(s:GetText() or "")
			if #q >= 2 then ZPH.Send("tg_search", { q = q }) end
		end
	end
	Fill()
end

-- ===== Вкладка Contacts =====
function Tabs.contacts(root, body)
	UI.TopBar(body, "Contacts", { { "plus", function() root:NewChat() end } })
	local list = UI.Scroll(body)
	list:Dock(FILL)
	local function Fill(d)
		if not IsValid(list) then return end
		list:Clear()
		local rows = d and d.list or {}
		if #rows == 0 then
			local e = vgui.Create("DPanel", list)
			e:Dock(TOP)
			e:SetTall(S(180))
			e.Paint = function(s, w, h)
				draw.SimpleText("No Contacts", "ZPH.lg", w / 2, h / 2 - S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Other players will appear here.", "ZPH.sm", w / 2, h / 2 + S(18), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		for _, p in ipairs(rows) do
			local r = vgui.Create("DButton", list)
			r:SetText("")
			r:Dock(TOP)
			r:SetTall(S(60))
			r.ZPH_Label = "contact_" .. p.name
			r.Paint = function(s, w, h)
				if s:IsDown() then
					surface.SetDrawColor(C.fill)
					surface.DrawRect(0, 0, w, h)
				end
				Avatar(S(40), h / 2, S(22), p.name, p.sid)
				draw.SimpleText(UI.Trunc(p.name, "ZPH.mdb", w - S(100)), "ZPH.mdb", S(74), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(p.online and "online" or LastSeen(p.lastSeen), "ZPH.sm", S(74), S(42), p.online and BLUE or C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(C.line)
				surface.DrawRect(S(74), h - 1, w - S(74), 1)
			end
			r.DoClick = function()
				UI.Click()
				root:OpenChat({ peer = p.sid, title = p.name })
			end
		end
		list:InvalidateLayout(true)
	end
	root.TabHandlers.tg_contacts = Fill
	Fill(ZPH.Data.tg_contacts)
	timer.Simple(0.05, function() ZPH.Send("tg_contacts") end)
end

-- ===== Вкладка Calls: історія лежить на ПК гравця =====
local function CallLog() return ZPH.Store.Load("tg_calls", {}) end

local function CallPeer(sid, name, video)
	local ply = ZPH.FindBySID(sid)
	if not IsValid(ply) then
		ZPH.Notify("User is offline", name, "err")
		return
	end
	local log = CallLog()
	table.insert(log, 1, { sid = sid, name = name, time = os.time(), video = video == true })
	while #log > 40 do table.remove(log) end
	ZPH.Store.Save("tg_calls", log)
	if ZPH.CallPlayer(ply, video) ~= false then ZPH.OpenApp(video and "facetime" or "dialer") end
end

function Tabs.calls(root, body)
	UI.TopBar(body, "Calls", { { "phone", function()
		PickPlayer("New Call", "Call", function(sid)
			local d = ZPH.FindBySID(sid)
			CallPeer(sid, IsValid(d) and d:Nick() or "Player")
		end, C.green)
	end } })
	local list = UI.Scroll(body)
	list:Dock(FILL)
	local log = CallLog()
	if #log == 0 then
		local e = vgui.Create("DPanel", list)
		e:Dock(TOP)
		e:SetTall(S(180))
		e.Paint = function(s, w, h)
			draw.SimpleText("No Recent Calls", "ZPH.lg", w / 2, h / 2 - S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Your calls will appear here.", "ZPH.sm", w / 2, h / 2 + S(18), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	for _, entry in ipairs(log) do
		local c = entry
		local r = vgui.Create("DButton", list)
		r:SetText("")
		r:Dock(TOP)
		r:SetTall(S(60))
		r.Paint = function(s, w, h)
			if s:IsDown() then
				surface.SetDrawColor(C.fill)
				surface.DrawRect(0, 0, w, h)
			end
			Avatar(S(40), h / 2, S(22), c.name, c.sid)
			draw.SimpleText(UI.Trunc(c.name, "ZPH.mdb", w - S(130)), "ZPH.mdb", S(74), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(c.video and "Outgoing video" or "Outgoing", "ZPH.sm", S(74), S(42), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(ShortTime(c.time), "ZPH.xs", w - S(44), h / 2, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			UI.Icon(c.video and "video" or "phone", w - S(24), h / 2, S(22), BLUE, S(2))
			surface.SetDrawColor(C.line)
			surface.DrawRect(S(74), h - 1, w - S(74), 1)
		end
		r.DoClick = function()
			UI.Click()
			CallPeer(c.sid, c.name, c.video)
		end
	end
end

-- ===== Вкладка Settings =====
function Tabs.settings(root, body)
	UI.TopBar(body, "Settings")
	local scroll = UI.Scroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(S(16), 0, S(16), S(4))
	local function Fill()
		if not IsValid(scroll) then return end
		scroll:Clear()
		local d = ZPH.Data.tg_home or { stars = 0 }
		local me = LocalPlayer():Nick()
		local g = UI.Group(scroll)
		local top = UI.Row(g, {
			label = me, tall = S(84), chevron = true, reserve = S(50),
			sub = (d.username and d.username ~= "") and ("@" .. d.username) or "Set a username",
			onClick = function() root:Reset(function(host) root:EditProfile(host) end) end,
		})
		top.PaintOver = function(s, w, h)
			Avatar(S(34), h / 2, S(26), me, d.sid)
		end
		top.Paint = (function(old)
			return function(s, w, h)
				local name = UI.Trunc(me, "ZPH.mdb", w - S(120))
				draw.SimpleText(name, "ZPH.mdb", S(72), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if d.premium then
					surface.SetFont("ZPH.mdb")
					UI.Icon("star", S(72) + surface.GetTextSize(name) + S(12), h / 2 - S(11), S(16), STAR, S(2))
				end
				draw.SimpleText((d.username and d.username ~= "") and ("@" .. d.username) or "Set a username", "ZPH.xs", S(72), h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				UI.Line(w - S(24), h / 2 - S(7), w - S(17), h / 2, S(2), C.sub)
				UI.Line(w - S(17), h / 2, w - S(24), h / 2 + S(7), S(2), C.sub)
			end
		end)(top.Paint)

		local a = UI.Group(scroll)
		UI.Row(a, { label = "Saved Messages", icon = "bookmark", iconCol = BLUE, chevron = true, onClick = function() root:OpenChat({ saved = true, title = "Saved Messages" }) end })
		UI.Row(a, { label = "My Stars", icon = "star", iconCol = STAR, chevron = true, value = string.Comma(d.stars or 0), onClick = function() root:Reset(function(host) root:StarsPage(host) end) end })
		UI.Row(a, { label = "My Gifts", icon = "gift", iconCol = Color(255, 69, 58), chevron = true, onClick = function() root:Reset(function(host) root:GiftsPage(host, nil) end) end })
		UI.Row(a, { label = "Gift Market", icon = "bag", iconCol = Color(88, 86, 214), chevron = true, onClick = function() root:Reset(function(host) root:MarketPage(host) end) end })
		UI.Row(a, { label = "Telegram Premium", icon = "star", iconCol = Color(175, 82, 222), chevron = true,
			value = d.premium and "Active" or nil, onClick = function() root:Reset(function(host) root:PremiumPage(host) end) end })

		local b = UI.Group(scroll)
		UI.Row(b, { label = "Insider Channels", icon = "crypto", iconCol = Color(255, 149, 0), chevron = true, onClick = function() root:ShowInsider() end })
		UI.Row(b, { label = "Appearance", icon = "sun", iconCol = BLUE, chevron = true, onClick = function() ZPH.OpenApp("settings_display") end })
		scroll:InvalidateLayout(true)
	end
	root.TabHandlers.tg_home = Fill
	Fill()
end

-- ===== Нове повідомлення =====
local function NewChatMethods(root)
	function root:NewChat()
		self:Reset(function(host)
			local _, scroll = Page(self, host, "New Message", { back = "Chats" })
			local g = UI.Group(scroll)
			UI.Row(g, { label = "New Group", icon = "people", iconCol = BLUE, chevron = true, onClick = function() self:Push(function(h) self:CreatePage(h, "group") end) end })
			UI.Row(g, { label = "New Channel", icon = "megaphone", iconCol = BLUE, chevron = true, onClick = function() self:Push(function(h) self:CreatePage(h, "channel") end) end })
			UI.Row(g, { label = "New Secret Chat", icon = "lock", iconCol = C.green, chevron = true, sub = "They will not see your name", tall = S(62), reserve = S(60), onClick = function()
				PickPlayer("New Secret Chat", "Start", function(sid)
					local p = ZPH.FindBySID(sid)
					self:OpenChat({ anon = sid, title = IsValid(p) and p:Nick() or "Player" })
				end, C.green)
			end })
			local holder = vgui.Create("DPanel", scroll)
			holder:Dock(TOP)
			holder.Paint = UI.Nop
			self.Handlers.tg_contacts = function(d)
				holder:Clear()
				local n = 0
				local grp = UI.Group(holder)
				grp:DockMargin(0, 0, 0, 0)
				for _, p in ipairs(d.list or {}) do
					n = n + 1
					UI.Row(grp, { label = p.name, avatar = p.name, avatarSid = p.sid, tall = S(58), reserve = S(40), sub = p.online and "online" or LastSeen(p.lastSeen),
						onClick = function() self:OpenChat({ peer = p.sid, title = p.name }) end })
				end
				holder:SetTall(n * S(58))
				scroll:InvalidateLayout(true)
			end
			timer.Simple(0.05, function() ZPH.Send("tg_contacts") end)
		end)
	end

	function root:CreatePage(host, kind)
		local _, scroll = Page(self, host, kind == "group" and "New Group" or "New Channel")
		local name = UI.Entry(scroll, kind == "group" and "Group Name" or "Channel Name")
		name:Dock(TOP)
		name:SetTall(S(46))
		name:DockMargin(0, 0, 0, S(10))
		local about = UI.Entry(scroll, "Description (optional)")
		about:Dock(TOP)
		about:SetTall(S(46))
		about:DockMargin(0, 0, 0, S(10))
		local link = UI.Entry(scroll, "Public link, leave empty for private")
		link:Dock(TOP)
		link:SetTall(S(46))
		link:DockMargin(0, 0, 0, S(4))
		UI.Caption(scroll, "With a link anyone can find and join it."):DockMargin(S(4), 0, 0, S(10))
		local pl
		if kind == "group" then
			local cap = UI.Label(scroll, "Add members", "ZPH.xs", C.sub)
			cap:Dock(TOP)
			cap:SetTall(S(24))
			pl = UI.PlayerList(scroll, true, true)
			pl:Dock(TOP)
			pl:SetTall(S(280))
			pl:DockMargin(0, 0, 0, S(10))
		end
		local go = UI.Button(scroll, "Create", function()
			local members = {}
			if pl then
				for sid in pairs(pl:GetSelected()) do members[#members + 1] = sid end
			end
			ZPH.Send("tg_create", { kind = kind, title = name:GetText(), about = about:GetText(), username = link:GetText(), members = members })
		end, BLUE)
		go:Dock(TOP)
		go:SetTall(S(50))
		go.ZPH_Label = "CreateChat"
		self.Handlers.tg_created = function(d)
			self.Stack = {}
			self:OpenChat({ chat = d.chat })
		end
	end
end

-- ===== Меню повідомлення =====
local function Stickers(root, c, sendFn)
	local m = UI.Modal(ZPH.Screen, "Stickers", S(520))
	local list = UI.Scroll(m.Body)
	list:Dock(FILL)
	local lay = vgui.Create("DIconLayout", list)
	lay:Dock(TOP)
	local cols = 5
	local size = math.floor((m.Body:GetWide() - S(8)) / cols)
	for _, code in ipairs(TG.Stickers) do
		local b = vgui.Create("DButton", lay)
		b:SetText("")
		b:SetSize(size, size)
		b.ZPH_Label = "sticker_" .. code
		b.Paint = function(s, w, h)
			if s:IsDown() then draw.RoundedBox(S(10), 0, 0, w, h, C.fill) end
			Emoji(code, S(5), S(5), w - S(10))
		end
		b.DoClick = function()
			UI.Click()
			m:Close()
			sendFn(code)
		end
	end
end

local function ForwardPicker(msg)
	local m = UI.Modal(ZPH.Screen, "Forward to", S(560))
	local list = UI.Scroll(m.Body)
	list:Dock(FILL)
	local g = UI.Group(list)
	g.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
	for _, t in ipairs((ZPH.Data.tg_home or {}).list or {}) do
		UI.Row(g, { label = t.title .. (t.kind == "anon" and " (secret)" or ""), avatar = t.title, avatarSid = t.peer, tall = S(54), reserve = S(30), onClick = function()
			m:Close()
			ZPH.Send("tg_forward", { msg = msg.id, chat = t.id })
		end })
	end
end

local function MessageMenu(root, c, msg)
	local rows = {}
	local admin = (c.role or 0) >= 1
	local isDM = c.kind == "dm" or c.kind == "saved" or c.kind == "anon"
	if msg.kind ~= "service" and c.canPost then rows[#rows + 1] = { "Reply", "reply", function() root.SetReply(msg) end } end
	if msg.kind == "text" then
		rows[#rows + 1] = { "Copy", "copy", function()
			SetClipboardText(msg.text)
			ZPH.Notify("Copied to clipboard", "", "ok")
		end }
	end
	if msg.kind == "text" or msg.kind == "sticker" then rows[#rows + 1] = { "Forward", "send", function() ForwardPicker(msg) end } end
	if msg.kind ~= "service" and (isDM or admin) then
		rows[#rows + 1] = { msg.pinned and "Unpin" or "Pin", "pin", function() ZPH.Send("tg_pin", { msg = msg.id }) end }
	end
	if msg.mine and msg.kind == "text" then rows[#rows + 1] = { "Edit", "edit", function() root.SetEdit(msg) end } end
	if msg.mine or admin then rows[#rows + 1] = { "Delete", "trash", function() ZPH.Send("tg_delete", { msg = msg.id }) end, C.red } end
	local canReact = msg.kind ~= "service" and c.isMember
	local m = UI.Modal(ZPH.Screen, "Message", S(92) + (canReact and S(70) or 0) + #rows * S(52))
	local b = m.Body
	if canReact then
		local bar = vgui.Create("DPanel", b)
		bar:Dock(TOP)
		bar:SetTall(S(58))
		bar:DockMargin(0, 0, 0, S(8))
		bar.Paint = function(s, w, h) draw.RoundedBox(h / 2, 0, 0, w, h, C.card2) end
		for i, code in ipairs(TG.Reactions) do
			if i <= 8 then
				local r = vgui.Create("DButton", bar)
				r:SetText("")
				r.ZPH_Label = "react_" .. code
				r.PerformLayout = function(s)
					local cw = (bar:GetWide() - S(12)) / 8
					s:SetPos(S(6) + (i - 1) * cw, 0)
					s:SetSize(cw, bar:GetTall())
				end
				r.Paint = function(s, w, h)
					local size = math.min(w, h) * (s:IsDown() and 0.8 or 0.68)
					Emoji(code, (w - size) / 2, (h - size) / 2, size)
				end
				r.DoClick = function()
					UI.Click()
					m:Close()
					ZPH.Send("tg_react", { msg = msg.id, emoji = code })
				end
			end
		end
	end
	local g = UI.Group(b)
	g:DockMargin(0, 0, 0, 0)
	g.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
	for _, r in ipairs(rows) do
		local row = UI.Row(g, { label = r[1], labelCol = r[4], reserve = S(60), tall = S(50), onClick = function()
			m:Close()
			r[3]()
		end })
		row.ZPH_Label = "msg_" .. r[1]
		local icon, col = r[2], r[4]
		row.PaintOver = (function(old)
			return function(s, w, h)
				UI.Icon(icon, w - S(28), h / 2, S(22), col or C.text, S(2))
				if old then old(s, w, h) end
			end
		end)(row.PaintOver)
	end
end

-- ===== Чат =====
local function ChatMethods(root)
	function root:OpenChat(target)
		local fn = function(host) self:ChatPage(host, target) end
		if self.Wide then
			self:Reset(fn)
		else
			self:Push(fn)
		end
		ZPH.Send("tg_home")
	end

	function root:ChatPage(host, target)
		local c = { id = target.chat or 0, title = target.title or "…", kind = "dm", target = target, canPost = true, isMember = true, msgs = {} }
		self.Open = c
		local wide = self.Wide
		local reply, editing

		-- шапка
		local head = vgui.Create("DPanel", host)
		head:Dock(TOP)
		head:SetTall(S(56))
		head.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
			local name = UI.Trunc(c.title or "", "ZPH.mdb", w - S(180))
			draw.SimpleText(name, "ZPH.mdb", w / 2, h / 2 - S(10), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if c.premium then
				surface.SetFont("ZPH.mdb")
				UI.Icon("star", w / 2 + surface.GetTextSize(name) / 2 + S(12), h / 2 - S(10), S(14), STAR, S(2))
			end
			local status, col = "", C.sub
			local typing = root.Typing and root.Typing[c.id]
			if typing and typing.t > RealTime() then
				status, col = c.kind == "group" and (typing.name .. " is typing…") or "typing…", BLUE
			elseif c.kind == "saved" then
				status = ""
			elseif c.kind == "group" then
				status = Plural(c.members or 0, "member")
			elseif c.kind == "channel" then
				status = Plural(c.members or 0, "subscriber")
			elseif c.kind == "anon" then
				status, col = "secret chat, name hidden", C.green
			elseif c.online then
				status, col = "online", BLUE
			else
				status = LastSeen(c.lastSeen)
			end
			draw.SimpleText(UI.Trunc(status, "ZPH.xs", w - S(180)), "ZPH.xs", w / 2, h / 2 + S(12), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, h - 1, w, 1)
		end
		local back = vgui.Create("DButton", head)
		back:SetText("")
		back:SetPos(S(4), S(6))
		back:SetSize(S(84), S(44))
		back:SetVisible(not wide)
		back.ZPH_Label = "ChatBack"
		back.Paint = function(s, w, h)
			local a = s:IsDown() and 120 or 255
			UI.Icon("back", S(16), h / 2, S(30), Color(BLUE.r, BLUE.g, BLUE.b, a), S(3))
			draw.SimpleText("Chats", "ZPH.md", S(30), h / 2, Color(BLUE.r, BLUE.g, BLUE.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		back.DoClick = function()
			UI.Click()
			root:Pop()
		end
		local av = vgui.Create("DButton", head)
		av:SetText("")
		av:SetSize(S(44), S(44))
		av.ZPH_Label = "ChatAvatar"
		av.PerformLayout = function(s) s:SetPos(head:GetWide() - S(54), S(6)) end
		av.Paint = function(s, w, h)
			Avatar(w / 2, h / 2, S(20), c.title, c.peer or c.id, c.kind == "saved" and "saved" or ((c.kind == "anon" and not c.iAmAnon) and "anon" or nil))
		end
		av.DoClick = function()
			UI.Click()
			if c.kind == "saved" then return end
			if c.kind == "group" or c.kind == "channel" then
				root:Push(function(h) root:ProfilePage(h, { chat = c.id, title = c.title }) end)
			elseif c.peer and not (c.kind == "anon" and not c.iAmAnon) then
				root:Push(function(h) root:ProfilePage(h, { sid = c.peer, title = c.title }) end)
			end
		end

		-- закріплене повідомлення
		local pinBar = vgui.Create("DButton", host)
		pinBar:SetText("")
		pinBar:Dock(TOP)
		pinBar:SetTall(S(44))
		pinBar:SetVisible(false)
		pinBar.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(BLUE)
			surface.DrawRect(S(12), S(8), S(3), h - S(16))
			draw.SimpleText("Pinned Message", "ZPH.xs", S(24), S(14), BLUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.Trunc(c.pinned and c.pinned.text or "", "ZPH.xs", w - S(40)), "ZPH.xs", S(24), S(31), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, h - 1, w, 1)
		end

		-- низ: поле вводу, або кнопка для каналів
		local bottom = vgui.Create("DPanel", host)
		bottom:Dock(BOTTOM)
		bottom:SetTall(S(58))
		bottom.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(C.line)
			surface.DrawRect(0, 0, w, 1)
		end

		local replyBar = vgui.Create("DPanel", host)
		replyBar:Dock(BOTTOM)
		replyBar:SetTall(S(48))
		replyBar:SetVisible(false)
		replyBar.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
			UI.Icon(editing and "edit" or "reply", S(24), h / 2, S(20), BLUE, S(2))
			surface.SetDrawColor(BLUE)
			surface.DrawRect(S(44), S(8), S(3), h - S(16))
			local who = editing and "Edit message" or ((reply and reply.from) or "")
			local what = editing and editing.text or (reply and (reply.kind == "text" and reply.text or reply.kind) or "")
			draw.SimpleText(UI.Trunc(who, "ZPH.xs", w - S(120)), "ZPH.xs", S(54), S(15), BLUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.Trunc(what, "ZPH.xs", w - S(120)), "ZPH.xs", S(54), S(33), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		local replyClose = vgui.Create("DButton", replyBar)
		replyClose:SetText("")
		replyClose:SetSize(S(44), S(44))
		replyClose.PerformLayout = function(s) s:SetPos(replyBar:GetWide() - S(48), S(2)) end
		replyClose.Paint = function(s, w, h) UI.Icon("close", w / 2, h / 2, S(18), C.sub, S(2)) end

		local entry

		local function ClearReply()
			reply, editing = nil, nil
			replyBar:SetVisible(false)
			host:InvalidateLayout(true)
		end
		replyClose.DoClick = function()
			UI.Click()
			ClearReply()
			if IsValid(entry) then entry:SetText("") end
		end
		root.SetReply = function(msg)
			reply, editing = msg, nil
			replyBar:SetVisible(true)
			host:InvalidateLayout(true)
			if IsValid(entry) then entry:RequestFocus() end
		end
		root.SetEdit = function(msg)
			editing, reply = msg, nil
			replyBar:SetVisible(true)
			host:InvalidateLayout(true)
			if IsValid(entry) then
				entry:SetText(msg.text)
				entry:SetCaretPos(utf8.len(msg.text) or #msg.text)
				entry:RequestFocus()
			end
		end

		local function Dest()
			if c.id > 0 then return { chat = c.id } end
			return { peer = target.peer, anon = target.anon, saved = target.saved }
		end

		local function SendSticker(code)
			local d = Dest()
			d.sticker = code
			if d.saved then d.peer = (ZPH.Data.tg_home or {}).sid end
			ZPH.Send("tg_send", d)
		end

		local function BuildBottom()
			bottom:Clear()
			bottom:DockPadding(S(8), S(8), S(8), S(8))
			if c.blocked then
				local b = UI.Button(bottom, "Unblock", function()
					ZPH.Send("tg_block", { sid = c.peer, on = false })
					timer.Simple(0.1, function() ZPH.Send("tg_open", Dest()) end)
				end, C.fill, "ZPH.mdb")
				b:Dock(FILL)
				return
			end
			if not c.isMember then
				local b = UI.Button(bottom, c.kind == "channel" and "Join Channel" or "Join Group", function() ZPH.Send("tg_join", { chat = c.id }) end, BLUE, "ZPH.mdb")
				b:Dock(FILL)
				b.ZPH_Label = "JoinChat"
				return
			end
			if not c.canPost then
				local b = UI.Button(bottom, c.muted and "Unmute" or "Mute", function()
					c.muted = not c.muted
					ZPH.Send("tg_mute", { chat = c.id, on = c.muted })
					BuildBottom()
				end, C.fill, "ZPH.mdb")
				b:Dock(FILL)
				return
			end
			local clip = vgui.Create("DButton", bottom)
			clip:SetText("")
			clip:Dock(LEFT)
			clip:SetWide(S(38))
			clip.ZPH_Label = "AttachBtn"
			clip.Paint = function(s, w, h) UI.Icon("clip", w / 2, h / 2, S(26), s:IsDown() and C.sub or BLUE, S(2)) end
			clip.DoClick = function()
				UI.Click()
				local m = UI.Modal(ZPH.Screen, "Attach", c.kind == "dm" and S(200) or S(150))
				local g = UI.Group(m.Body)
				g:DockMargin(0, 0, 0, 0)
				g.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
				UI.Row(g, { label = "Sticker", icon = "smile", iconCol = STAR, onClick = function()
					m:Close()
					Stickers(root, c, SendSticker)
				end })
				if c.kind == "dm" and c.peer then
					UI.Row(g, { label = "Gift", icon = "gift", iconCol = C.red, onClick = function()
						m:Close()
						root:Push(function(h) root:SendGiftPage(h, c.peer, c.title) end)
					end }).ZPH_Label = "AttachGift"
				end
			end

			local send = vgui.Create("DButton", bottom)
			send:SetText("")
			send:Dock(RIGHT)
			send:SetWide(S(40))
			send:DockMargin(S(4), 0, 0, 0)
			send.ZPH_Label = "SendBtn"

			local smile = vgui.Create("DButton", bottom)
			smile:SetText("")
			smile:Dock(RIGHT)
			smile:SetWide(S(38))
			smile.ZPH_Label = "StickerBtn"
			smile.Paint = function(s, w, h) UI.Icon("smile", w / 2, h / 2, S(26), s:IsDown() and C.sub or C.sub, S(2)) end
			smile.DoClick = function()
				UI.Click()
				Stickers(root, c, SendSticker)
			end

			entry = UI.Entry(bottom, c.kind == "anon" and "Secret message" or (c.kind == "channel" and "Broadcast" or "Message"))
			entry:Dock(FILL)
			local nextTyping = 0
			entry.OnChange = function()
				if c.id > 0 and RealTime() >= nextTyping then
					nextTyping = RealTime() + 3
					ZPH.Send("tg_typing", { chat = c.id })
				end
			end
			local function Send()
				local text = string.Trim(entry:GetText() or "")
				if text == "" then return end
				if editing then
					ZPH.Send("tg_edit", { msg = editing.id, text = text })
				else
					local d = Dest()
					d.text = text
					d.reply = reply and reply.id or 0
					if d.saved then d.peer = (ZPH.Data.tg_home or {}).sid end
					ZPH.Send("tg_send", d)
				end
				entry:SetText("")
				ClearReply()
				entry:RequestFocus()
			end
			entry.OnEnter = Send
			send.DoClick = function()
				UI.Click()
				Send()
			end
			send.Paint = function(s, w, h)
				local has = IsValid(entry) and string.Trim(entry:GetText() or "") ~= ""
				UI.Circle(w / 2, h / 2, S(17), has and BLUE or C.fill, 28)
				UI.Icon(editing and "check" or "arrowup", w / 2, h / 2, S(20), has and color_white or C.sub, S(2.5))
			end
		end

		-- ===== Стрічка =====
		local wall = vgui.Create("DPanel", host)
		wall:Dock(FILL)
		wall.Paint = function(s, w, h) root.DrawWall(w, h) end
		local list = UI.Scroll(wall)
		list:Dock(FILL)
		list:DockMargin(S(6), S(4), S(6), S(2))

		local lastHash
		local function Fill(d)
			if not IsValid(list) then return end
			local hash = util.CRC(util.TableToJSON(d.msgs or {}) .. tostring(d.readUpTo))
			if hash == lastHash then return end
			lastHash = hash
			local bar = list:GetVBar()
			local atEnd = bar:GetScroll() >= (bar.CanvasSize or 0) - S(120)
			-- вперше і після власного повідомлення завжди показуємо кінець чату
			local newest = (d.msgs or {})[#(d.msgs or {})]
			if not c.filled or (newest and newest.mine and newest.id ~= c.lastId) then atEnd = true end
			c.filled = true
			c.lastId = newest and newest.id or 0
			list:Clear()
			local maxW = math.floor((host:GetWide() - S(12)) * (wide and 0.62 or 0.8))
			local lineH = S(23)
			local msgs = d.msgs or {}
			if #msgs == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(240))
				e.Paint = function(s, w, h)
					local text = c.kind == "anon" and "Your name is hidden in this chat." or "No messages here yet"
					surface.SetFont("ZPH.sm")
					local tw = surface.GetTextSize(text)
					draw.RoundedBox(S(14), w / 2 - tw / 2 - S(16), h / 2 - S(16), tw + S(32), S(32), T().service)
					draw.SimpleText(text, "ZPH.sm", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			local prevDay, prevFrom
			for i, msg in ipairs(msgs) do
				local day = os.date("%Y%m%d", msg.time)
				if day ~= prevDay then
					prevDay = day
					prevFrom = nil
					local stamp = vgui.Create("DPanel", list)
					stamp:Dock(TOP)
					stamp:SetTall(S(34))
					local text = day == os.date("%Y%m%d") and "Today" or os.date("%d %B", msg.time)
					stamp.Paint = function(s, w, h)
						surface.SetFont("ZPH.xs")
						local tw = surface.GetTextSize(text)
						draw.RoundedBox(S(11), w / 2 - tw / 2 - S(10), h / 2 - S(11), tw + S(20), S(22), T().service)
						draw.SimpleText(text, "ZPH.xs", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				local nextMsg = msgs[i + 1]
				local lastInGroup = not nextMsg or nextMsg.mine ~= msg.mine or nextMsg.from ~= msg.from or nextMsg.kind == "service"
				local showAvatar = c.kind == "group" and not msg.mine
				local showName = c.kind == "group" and not msg.mine and prevFrom ~= msg.from
				prevFrom = msg.kind == "service" and nil or msg.from
				local timeText = (msg.edited and "edited " or "") .. os.date("%H:%M", msg.time)

				if msg.kind == "service" then
					local row = vgui.Create("DPanel", list)
					row:Dock(TOP)
					row:SetTall(S(32))
					row.Paint = function(s, w, h)
						surface.SetFont("ZPH.xs")
						local tw = surface.GetTextSize(msg.text)
						draw.RoundedBox(S(11), w / 2 - tw / 2 - S(10), h / 2 - S(11), tw + S(20), S(22), T().service)
						draw.SimpleText(msg.text, "ZPH.xs", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				elseif msg.kind == "gift" then
					local row = vgui.Create("DButton", list)
					row:SetText("")
					row:Dock(TOP)
					local data = msg.data or {}
					local noteLines = (data.note and data.note ~= "") and UI.Wrap(data.note, "ZPH.xs", S(220)) or {}
					row:SetTall(S(248) + #noteLines * S(18))
					row:DockMargin(0, S(4), 0, S(4))
					row.ZPH_Label = "giftmsg_" .. msg.id
					row.Paint = function(s, w, h)
						local cw = S(250)
						local x = (w - cw) / 2
						draw.RoundedBox(S(20), x, 0, cw, h, T().service)
						local g = TG.Gift(data.art)
						if g then ZPH.TgDrawModel(g.id, data.mFile, x + cw / 2 - S(50), S(12), S(100)) end
						local anon = (tonumber(data.anon) or 0) == 1 and not msg.mine
						local count = tonumber(data.count) or 1
						local what = count > 1 and (count .. " gifts") or "a gift"
						local title = msg.mine and ("You sent " .. what) or ((anon and "Someone" or msg.from) .. " sent you " .. what)
						if data.transfer then title = msg.mine and "You transferred a gift" or ((msg.from or "") .. " transferred a gift") end
						draw.SimpleText(UI.Trunc(title, "ZPH.mdb", cw - S(20)), "ZPH.mdb", x + cw / 2, S(130), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						draw.SimpleText(msg.text, "ZPH.sm", x + cw / 2, S(156), Color(255, 255, 255, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						for n, l in ipairs(noteLines) do
							draw.SimpleText(l, "ZPH.xs", x + cw / 2, S(176) + (n - 1) * S(18), Color(255, 255, 255, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						draw.RoundedBox(S(17), x + cw / 2 - S(50), h - S(50), S(100), S(34), Color(255, 255, 255, 60))
						draw.SimpleText("View", "ZPH.mdb", x + cw / 2, h - S(33), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					row.DoClick = function()
						UI.Click()
						if data.gift then root:Push(function(h) root:GiftPage(h, data.gift) end) end
					end
				else
					-- текст або стікер
					local isSticker = msg.kind == "sticker"
					local lines = isSticker and {} or UI.Wrap(msg.text, "ZPH.md", maxW - S(26))
					if not isSticker and #lines == 0 then lines = { "" } end
					surface.SetFont("ZPH.md")
					local textW, lastW = 0, 0
					for _, l in ipairs(lines) do
						lastW = surface.GetTextSize(l)
						textW = math.max(textW, lastW)
					end
					surface.SetFont("ZPH.cap")
					local tickW = (msg.mine and c.kind ~= "channel" and c.kind ~= "saved") and S(20) or 0
					local timeW = surface.GetTextSize(timeText) + tickW
					local head2 = S(7)
					local nameH = showName and S(22) or 0
					local fwdH = msg.fwd and S(38) or 0
					local quoteH = msg.reply and S(46) or 0
					local bw, extraLine
					if isSticker then
						bw = S(150)
					else
						extraLine = lastW + timeW + S(40) > maxW
						bw = extraLine and math.max(textW + S(26), timeW + S(26)) or math.max(textW + timeW + S(36), S(60))
						if msg.reply then bw = math.max(bw, S(170)) end
						if msg.fwd or showName then bw = math.max(bw, S(170)) end
						bw = math.min(bw, maxW)
					end
					local bodyH = isSticker and S(150) or (#lines * lineH + (extraLine and S(16) or 0))
					local reactH = msg.reacts and S(34) or 0
					local bh = head2 + nameH + fwdH + quoteH + bodyH + reactH + S(9)
					local row = vgui.Create("DButton", list)
					row:SetText("")
					row:Dock(TOP)
					row:SetTall(bh)
					row:DockMargin(0, 0, 0, lastInGroup and S(8) or S(2))
					row.ZPH_Label = "m_" .. msg.id
					row.Paint = function(s, w, h)
						local t = T()
						local left = showAvatar and S(40) or S(4)
						local x = msg.mine and (w - bw - S(8)) or left
						local fg = msg.mine and t.mineText or t.theirsText
						local tcol = msg.mine and t.mineTime or t.theirsTime
						if showAvatar and lastInGroup then Avatar(S(18), h - S(16), S(15), msg.from, msg.sid) end
						if not isSticker then
							draw.RoundedBox(S(17), x, 0, bw, h, msg.mine and t.mine or t.theirs)
							if lastInGroup then
								draw.NoTexture()
								surface.SetDrawColor(msg.mine and t.mine or t.theirs)
								if msg.mine then
									UI.PolyAny({ { x = x + bw - S(14), y = h - S(14) }, { x = x + bw + S(7), y = h }, { x = x + bw - S(14), y = h } })
								else
									UI.PolyAny({ { x = x + S(14), y = h - S(14) }, { x = x + S(14), y = h }, { x = x - S(7), y = h } })
								end
							end
						end
						local y = head2
						if showName then
							draw.SimpleText(UI.Trunc(msg.from, "ZPH.xs", bw - S(26)), "ZPH.xs", x + S(13), y + S(9), t.name, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							y = y + nameH
						end
						if msg.fwd then
							draw.SimpleText("Forwarded from", "ZPH.cap", x + S(13), y + S(8), t.name, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							draw.SimpleText(UI.Trunc(msg.fwd, "ZPH.xs", bw - S(26)), "ZPH.xs", x + S(13), y + S(25), t.name, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							y = y + fwdH
						end
						if msg.reply then
							local q = msg.mine and t.quoteMine or t.quoteTheirs
							draw.RoundedBox(S(6), x + S(8), y, bw - S(16), S(40), Color(q.r, q.g, q.b, 36))
							surface.SetDrawColor(q)
							surface.DrawRect(x + S(8), y + S(3), S(3), S(34))
							draw.SimpleText(UI.Trunc(msg.reply.name, "ZPH.xs", bw - S(40)), "ZPH.xs", x + S(18), y + S(12), q, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							draw.SimpleText(UI.Trunc(msg.reply.text, "ZPH.xs", bw - S(40)), "ZPH.xs", x + S(18), y + S(29), fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							y = y + quoteH
						end
						if isSticker then
							local code = msg.data and msg.data.e
							if code then Emoji(code, x, y, S(140)) end
						else
							for n, l in ipairs(lines) do
								draw.SimpleText(l, "ZPH.md", x + S(13), y + (n - 1) * lineH, fg)
							end
						end
						-- час і галочки
						local timeY = h - S(13) - reactH
						if isSticker then
							surface.SetFont("ZPH.cap")
							local tw2 = surface.GetTextSize(timeText)
							draw.RoundedBox(S(9), x + bw - tw2 - S(18), timeY - S(9), tw2 + S(14), S(18), t.service)
							draw.SimpleText(timeText, "ZPH.cap", x + bw - S(11), timeY, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						else
							local rx = x + bw - S(10)
							if tickW > 0 then
								DrawTicks(rx - S(2), timeY, msg.id <= (c.readUpTo or 0), t.tick)
								rx = rx - S(18)
							end
							draw.SimpleText(timeText, "ZPH.cap", rx, timeY, tcol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						end
						if msg.pinned then UI.Icon("pin", x + S(13), timeY, S(12), tcol, S(1.5)) end
					end
					row.DoClick = function()
						UI.Click()
						MessageMenu(root, c, msg)
					end
					-- реакції
					for ri, re in ipairs(msg.reacts or {}) do
						local chip = vgui.Create("DButton", row)
						chip:SetText("")
						chip.ZPH_Label = "chip_" .. msg.id .. "_" .. re.e
						chip.PerformLayout = function(s)
							local left = showAvatar and S(40) or S(4)
							local x = msg.mine and (row:GetWide() - bw - S(8)) or left
							s:SetPos(x + S(8) + (ri - 1) * S(58), row:GetTall() - reactH - S(2))
							s:SetSize(S(54), S(30))
						end
						chip.Paint = function(s, w, h)
							local t = T()
							draw.RoundedBox(h / 2, 0, 0, w, h, re.me and BLUE or t.chip)
							Emoji(re.e, S(6), S(5), S(20))
							draw.SimpleText(tostring(re.n), "ZPH.xs", S(32), h / 2, re.me and color_white or (msg.mine and t.mineText or t.theirsText), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						end
						chip.DoClick = function()
							UI.Click()
							ZPH.Send("tg_react", { msg = msg.id, emoji = re.e })
						end
					end
				end
			end
			list:InvalidateLayout(true)
			if atEnd then ScrollToEnd(list) end
		end

		self.Handlers.tg_chat = function(d)
			local match
			if c.id > 0 then
				match = d.id == c.id
			else
				match = (target.peer and (d.peer == target.peer or d.newPeer == target.peer)) or (target.anon and (d.newAnon == target.anon or (d.iAmAnon and d.peer == target.anon))) or (target.saved and d.kind == "saved")
			end
			if not match then return end
			local rebuild = c.canPost ~= d.canPost or c.isMember ~= d.isMember or c.blocked ~= d.blocked or not c.built
			c.id = d.id
			c.title, c.kind, c.online, c.lastSeen, c.premium, c.members = d.title, d.kind, d.online, d.lastSeen, d.premium, d.members
			c.canPost, c.isMember, c.role, c.peer, c.iAmAnon, c.muted, c.pinned, c.readUpTo, c.blocked, c.about = d.canPost, d.isMember, d.role, d.peer, d.iAmAnon, d.muted, d.pinned, d.readUpTo, d.blocked, d.about
			if rebuild then
				c.built = true
				BuildBottom()
			end
			pinBar:SetVisible(d.pinned ~= nil)
			host:InvalidateLayout(true)
			Fill(d)
		end
		root.Typing = root.Typing or {}
		self.Handlers.tg_typing = function(d)
			root.Typing[d.chat] = { t = RealTime() + 4, name = d.name }
		end
		BuildBottom()
		timer.Simple(0.05, function()
			if not IsValid(host) then return end
			local q = c.id > 0 and { chat = c.id } or { peer = target.peer, anon = target.anon, saved = target.saved }
			ZPH.Send("tg_open", q)
		end)
	end
end

-- ===== Профіль =====
local function ProfileMethods(root)
	function root:EditProfile(host)
		local _, scroll = Page(self, host, "Edit Profile", { back = "Settings" })
		local d = ZPH.Data.tg_home or {}
		local top = vgui.Create("DPanel", scroll)
		top:Dock(TOP)
		top:SetTall(S(130))
		top.Paint = function(s, w, h)
			local me = LocalPlayer():Nick()
			Avatar(w / 2, S(52), S(46), me, d.sid)
			draw.SimpleText(UI.Trunc(me, "ZPH.title", w - S(40)), "ZPH.title", w / 2, S(116), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		local photo = UI.Group(scroll)
		photo:DockMargin(0, 0, 0, S(12))
		UI.Row(photo, { label = "Set New Photo", labelCol = BLUE, reserve = S(24), onClick = function()
			root:Push(function(h) root:AvatarPicker(h) end)
		end }).ZPH_Label = "AvatarSet"
		if d.sid and ZPH.TgAvatar.Has(d.sid) then
			UI.Row(photo, { label = "Remove Photo", labelCol = C.red, reserve = S(24), onClick = function()
				Confirm("Remove your photo?", "Everyone will see your initials again.", "Remove", C.red, function()
					ZPH.Send("tg_avatar_clear", {})
					timer.Simple(0.2, function() if IsValid(root) then root:Render() end end)
				end)
			end }).ZPH_Label = "AvatarRemove"
		end
		local user = UI.Entry(scroll, "Username")
		user:Dock(TOP)
		user:SetTall(S(46))
		user:DockMargin(0, 0, 0, S(6))
		user:SetText(d.username or "")
		UI.Caption(scroll, "4-24 letters, digits or _. Others can find you by it."):DockMargin(S(4), 0, 0, S(10))
		local bio = UI.Entry(scroll, "Bio")
		bio:Dock(TOP)
		bio:SetTall(S(46))
		bio:DockMargin(0, 0, 0, S(6))
		bio:SetText(d.bio or "")
		UI.Caption(scroll, "A few words about yourself."):DockMargin(S(4), 0, 0, S(14))
		local save = UI.Button(scroll, "Save", function()
			ZPH.Send("tg_profile_set", { username = user:GetText(), bio = bio:GetText() })
		end, BLUE)
		save:Dock(TOP)
		save:SetTall(S(50))
		save.ZPH_Label = "SaveProfile"
	end

	function root:ProfilePage(host, target)
		local _, scroll = Page(self, host, target.title or "Info")
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop

		local function ActionBtn(row, i, count, icon, label, fn, col)
			local b = vgui.Create("DButton", row)
			b:SetText("")
			b.ZPH_Label = "act_" .. label
			b.PerformLayout = function(s)
				local cw = row:GetWide() / count
				s:SetPos((i - 1) * cw + S(3), 0)
				s:SetSize(cw - S(6), row:GetTall())
			end
			b.Paint = function(s, w, h)
				draw.RoundedBox(S(12), 0, 0, w, h, s:IsDown() and C.card2 or C.card)
				UI.Icon(icon, w / 2, h / 2 - S(9), S(24), col or BLUE, S(2))
				draw.SimpleText(label, "ZPH.cap", w / 2, h / 2 + S(16), col or BLUE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				UI.Click()
				fn()
			end
		end

		self.Handlers.tg_profile = function(d)
			if not IsValid(holder) then return end
			holder:Clear()
			local total = 0
			local function Add(p, h)
				p:Dock(TOP)
				p:SetTall(h)
				total = total + h + select(4, p:GetDockMargin())
			end
			if d.chat and d.chat > 0 and d.kind and (d.kind == "group" or d.kind == "channel") then
				local head = vgui.Create("DPanel", holder)
				head.Paint = function(s, w, h)
					Avatar(w / 2, S(54), S(48), d.title, d.chat)
					draw.SimpleText(UI.Trunc(d.title, "ZPH.title", w - S(40)), "ZPH.title", w / 2, S(122), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText(Plural(d.memberCount, d.kind == "group" and "member" or "subscriber"), "ZPH.sm", w / 2, S(146), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				Add(head, S(166))
				local actions = vgui.Create("DPanel", holder)
				actions.Paint = UI.Nop
				actions:DockMargin(0, 0, 0, S(14))
				Add(actions, S(64))
				local acts = {}
				if d.isMember then
					acts[#acts + 1] = { d.muted and "speaker" or "mute", d.muted and "Unmute" or "Mute", function()
						ZPH.Send("tg_mute", { chat = d.chat, on = not d.muted })
						timer.Simple(0.1, function() ZPH.Send("tg_profile", { chat = d.chat }) end)
					end }
					if d.kind == "group" or d.role >= 1 then
						acts[#acts + 1] = { "plus", "Add", function()
							PickPlayer("Add Member", "Add", function(sid)
								ZPH.Send("tg_add_member", { chat = d.chat, sid = sid })
								timer.Simple(0.15, function() ZPH.Send("tg_profile", { chat = d.chat }) end)
							end)
						end }
					end
					acts[#acts + 1] = { "close", d.role == 2 and "Delete" or "Leave", function()
						Confirm(d.role == 2 and "Delete this chat?" or "Leave this chat?", d.role == 2 and "It disappears for all members." or "You can join again if it has a public link.", d.role == 2 and "Delete" or "Leave", C.red, function()
							ZPH.Send("tg_leave", { chat = d.chat })
							root:Reset()
						end)
					end, C.red }
				else
					acts[#acts + 1] = { "plus", "Join", function() ZPH.Send("tg_join", { chat = d.chat }) end }
				end
				for i, a in ipairs(acts) do ActionBtn(actions, i, #acts, a[1], a[2], a[3], a[4]) end
				if d.about ~= "" or d.username ~= "" then
					local g = UI.Group(holder)
					g:DockMargin(0, 0, 0, S(14))
					if d.about ~= "" then UI.Row(g, { label = d.about, reserve = S(24), tall = S(50) }) end
					if d.username ~= "" then UI.Row(g, { label = "t.me/" .. d.username, labelCol = BLUE, reserve = S(24) }) end
					total = total + g:GetTall() + S(14)
				end
				if d.role >= 1 then
					local edit = UI.Group(holder)
					edit:DockMargin(0, 0, 0, S(14))
					UI.Row(edit, { label = "Edit Name, Description, Link", labelCol = BLUE, reserve = S(24), onClick = function()
						local m = UI.Modal(ZPH.Screen, "Edit", S(330))
						local function Input(ph, val)
							local e = UI.Entry(m.Body, ph)
							e:Dock(TOP)
							e:SetTall(S(46))
							e:DockMargin(0, 0, 0, S(8))
							e:SetText(val or "")
							return e
						end
						local nm, ab, ln = Input("Name", d.title), Input("Description", d.about), Input("Public link", d.username)
						local go = UI.Button(m.Body, "Save", function()
							ZPH.Send("tg_chat_edit", { chat = d.chat, title = nm:GetText(), about = ab:GetText(), username = ln:GetText() })
							m:Close()
							timer.Simple(0.15, function() ZPH.Send("tg_profile", { chat = d.chat }) end)
						end, BLUE)
						go:Dock(BOTTOM)
						go:SetTall(S(50))
					end })
					total = total + edit:GetTall() + S(14)
				end
				if d.kind == "group" or d.role >= 1 then
					local g = UI.Group(holder)
					g:DockMargin(0, 0, 0, S(14))
					for _, p in ipairs(d.members or {}) do
						UI.Row(g, { label = p.name, avatar = p.name, avatarSid = p.sid, tall = S(58), reserve = S(90),
							sub = p.online and "online" or LastSeen(p.lastSeen),
							value = p.role == 2 and "owner" or (p.role == 1 and "admin" or nil),
							onClick = function()
								if p.sid == (ZPH.Data.tg_home or {}).sid then return end
								if d.role < 1 then
									root:Push(function(h) root:ProfilePage(h, { sid = p.sid, title = p.name }) end)
									return
								end
								local m = UI.Modal(ZPH.Screen, p.name, S(240))
								local mg = UI.Group(m.Body)
								mg:DockMargin(0, 0, 0, 0)
								mg.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
								UI.Row(mg, { label = "Open Profile", onClick = function()
									m:Close()
									root:Push(function(h) root:ProfilePage(h, { sid = p.sid, title = p.name }) end)
								end })
								if d.role == 2 then
									UI.Row(mg, { label = p.role == 1 and "Remove Admin" or "Make Admin", onClick = function()
										m:Close()
										ZPH.Send("tg_promote", { chat = d.chat, sid = p.sid, on = p.role ~= 1 })
										timer.Simple(0.15, function() ZPH.Send("tg_profile", { chat = d.chat }) end)
									end })
								end
								UI.Row(mg, { label = "Remove", labelCol = C.red, onClick = function()
									m:Close()
									ZPH.Send("tg_kick", { chat = d.chat, sid = p.sid })
									timer.Simple(0.15, function() ZPH.Send("tg_profile", { chat = d.chat }) end)
								end })
							end })
					end
					total = total + g:GetTall() + S(14)
				end
			elseif d.sid then
				local head = vgui.Create("DPanel", holder)
				head.Paint = function(s, w, h)
					Avatar(w / 2, S(54), S(48), d.name, d.sid)
					local name = UI.Trunc(d.name, "ZPH.title", w - S(60))
					draw.SimpleText(name, "ZPH.title", w / 2, S(122), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					if d.premium then
						surface.SetFont("ZPH.title")
						UI.Icon("star", w / 2 + surface.GetTextSize(name) / 2 + S(14), S(122), S(18), STAR, S(2))
					end
					draw.SimpleText(d.online and "online" or LastSeen(d.lastSeen), "ZPH.sm", w / 2, S(146), d.online and BLUE or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				Add(head, S(166))
				if not d.self then
					local actions = vgui.Create("DPanel", holder)
					actions.Paint = UI.Nop
					actions:DockMargin(0, 0, 0, S(14))
					Add(actions, S(64))
					local acts = {
						{ "chat", "Message", function() root:OpenChat({ peer = d.sid, title = d.name }) end },
						{ "phone", "Call", function() CallPeer(d.sid, d.name) end },
						{ "video", "Video", function() CallPeer(d.sid, d.name, true) end },
						{ "gift", "Gift", function() root:Push(function(h) root:SendGiftPage(h, d.sid, d.name) end) end },
					}
					for i, a in ipairs(acts) do ActionBtn(actions, i, #acts, a[1], a[2], a[3]) end
					if ZPH.Level(LocalPlayer()) >= 4 and ZPH.TgAvatar.Has(d.sid) then
						local g = UI.Group(holder)
						g:DockMargin(0, 0, 0, S(14))
						UI.Row(g, { label = "Remove Photo (Admin)", labelCol = C.red, reserve = S(24), onClick = function()
							ZPH.Send("tg_avatar_clear", { sid = d.sid })
						end }).ZPH_Label = "AvatarAdminRemove"
						total = total + g:GetTall() + S(14)
					end
				end
				if d.username ~= "" or d.bio ~= "" then
					local g = UI.Group(holder)
					g:DockMargin(0, 0, 0, S(14))
					if d.bio ~= "" then UI.Row(g, { label = d.bio, reserve = S(24), tall = S(50) }) end
					if d.username ~= "" then UI.Row(g, { label = "@" .. d.username, labelCol = BLUE, reserve = S(24) }) end
					total = total + g:GetTall() + S(14)
				end
				local gifts = d.gifts or {}
				if #gifts > 0 then
					local cap = UI.Label(holder, "Gifts", "ZPH.xs", C.sub)
					cap:DockMargin(S(4), 0, 0, S(4))
					Add(cap, S(22))
					local gg = GiftGrid(holder, gifts, self.Wide and 5 or 3, function(g)
						root:Push(function(h) root:GiftPage(h, g.id) end)
					end)
					total = total + gg:GetTall()
				end
				if not d.self then
					local g = UI.Group(holder)
					g:DockMargin(0, S(10), 0, S(14))
					if d.chat and d.chat > 0 then
						UI.Row(g, { label = d.muted and "Unmute Notifications" or "Mute Notifications", labelCol = BLUE, reserve = S(24), onClick = function()
							ZPH.Send("tg_mute", { chat = d.chat, on = not d.muted })
							timer.Simple(0.1, function() ZPH.Send("tg_profile", { sid = d.sid }) end)
						end })
						UI.Row(g, { label = "Clear Chat", labelCol = C.red, reserve = S(24), onClick = function()
							Confirm("Clear this chat?", "All messages disappear for both of you.", "Clear", C.red, function() ZPH.Send("tg_clear", { chat = d.chat }) end)
						end })
					end
					UI.Row(g, { label = d.blocked and "Unblock" or "Block", labelCol = C.red, reserve = S(24), onClick = function()
						ZPH.Send("tg_block", { sid = d.sid, on = not d.blocked })
						timer.Simple(0.1, function() ZPH.Send("tg_profile", { sid = d.sid }) end)
					end })
					total = total + g:GetTall() + S(24)
					if ZPH.Level(LocalPlayer()) >= 4 then
						local ag = UI.Group(holder)
						ag:DockMargin(0, 0, 0, S(14))
						UI.Row(ag, { label = "Admin: Give 1,000 Stars", labelCol = BLUE, reserve = S(24), onClick = function()
							ZPH.Send("tg_admin_stars", { sid = d.sid, amount = 1000 })
						end })
						total = total + ag:GetTall() + S(14)
					end
				end
			end
			holder:SetTall(total)
			scroll:InvalidateLayout(true)
		end
		timer.Simple(0.05, function()
			if target.chat then ZPH.Send("tg_profile", { chat = target.chat }) else ZPH.Send("tg_profile", { sid = target.sid }) end
		end)
	end
end

-- ===== Зірки і Premium =====
local function StarMethods(root)
	function root:StarsPage(host)
		local back = self.Stack and #self.Stack > 1 and "Back" or "Settings"
		local _, scroll = Page(self, host, "Telegram Stars", { back = back })
		local head = vgui.Create("DPanel", scroll)
		head:Dock(TOP)
		head:SetTall(S(150))
		local balance = MyStars()
		head.Paint = function(s, w, h)
			UI.Icon("star", w / 2, S(50), S(80), STAR, S(3))
			surface.SetFont("ZPH.xl")
			draw.SimpleText(string.Comma(balance), "ZPH.xl", w / 2, S(108), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Your balance", "ZPH.sm", w / 2, S(136), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		local cap = UI.Label(scroll, "Buy Stars", "ZPH.xs", C.sub)
		cap:Dock(TOP)
		cap:SetTall(S(24))
		cap:DockMargin(S(4), 0, 0, S(2))
		local packs = UI.Group(scroll)
		for _, n in ipairs(TG.Packs) do
			local cost = n * TG.StarPrice
			local r = UI.Row(packs, { label = string.Comma(n) .. " Stars", value = ZPH.Fmt(cost), reserve = S(150), onClick = function()
				Confirm("Buy " .. string.Comma(n) .. " Stars?", ZPH.Fmt(cost) .. " from your Wallet.", "Buy", BLUE, function()
					ZPH.Send("tg_stars_buy", { amount = n })
				end)
			end })
			r.ZPH_Label = "pack_" .. n
		end
		local out = UI.Group(scroll)
		local w = UI.Row(out, { label = "Withdraw to Wallet", labelCol = BLUE, sub = "1 Star = " .. ZPH.Fmt(TG.StarSell) .. ", from 100 Stars", tall = S(62), reserve = S(30), onClick = function()
			local m = UI.Modal(ZPH.Screen, "Withdraw Stars", S(250))
			local e = UI.Entry(m.Body, "How many Stars", true)
			e:Dock(TOP)
			e:SetTall(S(46))
			local go = UI.Button(m.Body, "Withdraw", function()
				ZPH.Send("tg_stars_sell", { amount = tonumber(e:GetText()) or 0 })
				m:Close()
			end, BLUE)
			go:Dock(BOTTOM)
			go:SetTall(S(50))
		end })
		local cap2 = UI.Label(scroll, "History", "ZPH.xs", C.sub)
		cap2:Dock(TOP)
		cap2:SetTall(S(24))
		cap2:DockMargin(S(4), 0, 0, S(2))
		local hist = vgui.Create("DPanel", scroll)
		hist:Dock(TOP)
		hist.Paint = UI.Nop
		self.Handlers.tg_stars = function(d)
			balance = d.stars or balance
			if not IsValid(hist) then return end
			hist:Clear()
			local list = d.hist or {}
			if #list == 0 then
				hist:SetTall(S(40))
				return
			end
			local g = UI.Group(hist)
			g:DockMargin(0, 0, 0, 0)
			for _, h in ipairs(list) do
				UI.Row(g, { label = h.text, sub = os.date("%d.%m %H:%M", h.time), tall = S(58), reserve = S(110),
					value = (h.amount > 0 and "+" or "") .. string.Comma(h.amount), valueCol = h.amount > 0 and C.green or C.text, valueFont = "ZPH.med" })
			end
			hist:SetTall(g:GetTall())
			scroll:InvalidateLayout(true)
		end
		timer.Simple(0.05, function() ZPH.Send("tg_stars") end)
	end

	function root:PremiumPage(host)
		local _, scroll = Page(self, host, "Telegram Premium", { back = "Settings" })
		local head = vgui.Create("DPanel", scroll)
		head:Dock(TOP)
		head:SetTall(S(170))
		head.Paint = function(s, w, h)
			UI.Icon("star", w / 2, S(60), S(96), Color(175, 82, 222), S(3))
			draw.SimpleText("Telegram Premium", "ZPH.xl", w / 2, S(130), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		local g = UI.Group(scroll)
		UI.Row(g, { label = "Star badge next to your name", icon = "star", iconCol = Color(175, 82, 222), reserve = S(24) })
		UI.Row(g, { label = "Seen in chats and on your profile", icon = "user", iconCol = BLUE, reserve = S(24) })
		local status = vgui.Create("DPanel", scroll)
		status:Dock(TOP)
		status:SetTall(S(40))
		local d = ZPH.Data.tg_home or {}
		status.Paint = function(s, w, h)
			local cur = ZPH.Data.tg_home or {}
			local text = cur.premium and ("Active until " .. os.date("%d.%m.%Y", cur.premiumUntil or 0)) or (TG.PremiumDays .. " days of Premium")
			draw.SimpleText(text, "ZPH.sm", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		local go = UI.Button(scroll, (d.premium and "Extend for " or "Subscribe for ") .. string.Comma(TG.PremiumPrice) .. " Stars", function()
			ZPH.Send("tg_premium")
		end, Color(175, 82, 222))
		go:Dock(TOP)
		go:SetTall(S(52))
		go.ZPH_Label = "BuyPremium"
	end
end

-- ===== Подарунки =====
local PURPLE = Color(88, 86, 214)

local function Pct(pm)
	return string.format("%g%%", (pm or 0) / 10)
end

-- Висота контейнера за його дітьми: розкладка всередині прокрутки сама її не знає
local function Fit(holder, scroll)
	local total = 0
	for _, c in ipairs(holder:GetChildren()) do
		local _, top, _, bottom = c:GetDockMargin()
		total = total + c:GetTall() + top + bottom
	end
	holder:SetTall(total)
	if IsValid(scroll) then scroll:InvalidateLayout(true) end
end

local function EmptyState(parent, title, text)
	local e = vgui.Create("DPanel", parent)
	e:Dock(TOP)
	e:SetTall(S(150))
	e.Paint = function(s, w, h)
		draw.SimpleText(title, "ZPH.lg", w / 2, S(50), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		for i, l in ipairs(UI.Wrap(text, "ZPH.sm", w - S(24))) do
			draw.SimpleText(l, "ZPH.sm", w / 2, S(62) + i * S(22), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	return e
end

local function Credit(parent)
	UI.Caption(parent, TG.Credit):DockMargin(S(4), S(14), 0, S(8))
end

-- Кілька кнопок одним рядком
local function ButtonRow(parent, list)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(50))
	p:DockMargin(0, 0, 0, S(12))
	p.Paint = UI.Nop
	local btns = {}
	for i, o in ipairs(list) do
		local b = UI.Button(p, o[1], o[2], o[3] or BLUE)
		b.ZPH_Label = o[4] or o[1]
		btns[i] = b
	end
	p.PerformLayout = function(s, w, h)
		local gap = S(8)
		local bw = (w - gap * (#btns - 1)) / #btns
		for i, b in ipairs(btns) do
			b:SetPos((i - 1) * (bw + gap), 0)
			b:SetSize(bw, h)
		end
	end
	return p, btns
end

-- Ціна для ринку: скільки отримає продавець видно одразу
local function SellModal(g)
	local m = UI.Modal(ZPH.Screen, "Sell " .. GiftTitle(g), S(320))
	local e = UI.Entry(m.Body, "Price in Stars", true)
	e:Dock(TOP)
	e:SetTall(S(50))
	e:DockMargin(0, 0, 0, S(8))
	e.ZPH_Label = "ListPrice"
	local hint = vgui.Create("DPanel", m.Body)
	hint:Dock(TOP)
	hint:SetTall(S(76))
	hint.Paint = function(s, w, h)
		local price = tonumber(e:GetText()) or 0
		if price >= TG.MarketMin and price <= TG.MarketMax then
			DrawStars(math.floor(price * (1 - TG.MarketFee)), "ZPH.mdb", 0, S(14), C.text)
			draw.SimpleText("you receive after the " .. math.floor(TG.MarketFee * 100) .. "% fee", "ZPH.xs", 0, S(38), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(string.Comma(TG.MarketMin) .. " to " .. string.Comma(TG.MarketMax) .. " Stars", "ZPH.md", 0, S(14), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("You receive " .. math.floor((1 - TG.MarketFee) * 100) .. "% of the price", "ZPH.xs", 0, S(38), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if g.offer and g.offer > 0 then
			draw.SimpleText("Buyers pay up to " .. string.Comma(g.offer) .. " Stars for this gift", "ZPH.xs", 0, S(62), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	local go = UI.Button(m.Body, "List for Sale", function()
		local price = tonumber(e:GetText()) or 0
		if price < TG.MarketMin or price > TG.MarketMax then
			ZPH.Notify("Price: " .. string.Comma(TG.MarketMin) .. " to " .. string.Comma(TG.MarketMax) .. " Stars", "", "err")
			return
		end
		ZPH.Send("tg_market_list", { id = g.id, price = price })
		m:Close()
	end, BLUE)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
	go.ZPH_Label = "ListGo"
end

-- Кількість у вікні подарунка: мінус, число, плюс і швидкий вибір
local function QtyRow(group, get, set, def)
	local r = vgui.Create("DPanel", group)
	r:Dock(TOP)
	r:SetTall(S(96))
	group:SetTall(group:GetTall() + S(96))
	r.Paint = function(s, w, h)
		draw.SimpleText("Quantity", "ZPH.md", S(16), S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(get()), "ZPH.mdb", w - S(66), S(24), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(C.fill)
		surface.DrawRect(S(16), h - 1, w - S(16), 1)
	end
	local function Step(text, x, delta, label)
		local b = vgui.Create("DButton", r)
		b:SetText("")
		b:SetSize(S(34), S(34))
		b.ZPH_Label = label
		b.PerformLayout = function(s) s:SetPos(r:GetWide() - x, S(7)) end
		b.Paint = function(s, w, h)
			UI.Circle(w / 2, h / 2, w / 2, C.fill, 20)
			draw.SimpleText(text, "ZPH.mdb", w / 2, h / 2 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			UI.Click()
			set(math.Clamp(get() + delta, 1, TG.BuyMax))
		end
	end
	Step("-", S(112), -1, "QtyMinus")
	Step("+", S(54), 1, "QtyPlus")
	local PRESETS = { 1, 4, 10, 25, 50 }
	for i, n in ipairs(PRESETS) do
		local b = vgui.Create("DButton", r)
		b:SetText("")
		b.ZPH_Label = "Qty" .. n
		b.PerformLayout = function(s)
			local bw = (r:GetWide() - S(32) - S(6) * (#PRESETS - 1)) / #PRESETS
			s:SetPos(S(16) + (i - 1) * (bw + S(6)), S(50))
			s:SetSize(bw, S(34))
		end
		b.Paint = function(s, w, h)
			local on = get() == n
			draw.RoundedBox(S(10), 0, 0, w, h, on and BLUE or C.fill)
			draw.SimpleText(tostring(n), "ZPH.sm", w / 2, h / 2, on and color_white or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			UI.Click()
			set(n)
		end
	end
end

local function GiftMethods(root)
	-- Вибір подарунка для людини
	function root:SendGiftPage(host, sid, name)
		local _, scroll = Page(self, host, "Send a Gift")
		local top = vgui.Create("DPanel", scroll)
		top:Dock(TOP)
		top:SetTall(S(70))
		local sold = {}
		local stars = MyStars()
		top.Paint = function(s, w, h)
			draw.SimpleText("Gift for " .. UI.Trunc(name or "", "ZPH.mdb", w - S(150)), "ZPH.mdb", 0, S(20), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			DrawStars(stars, "ZPH.sm", 0, S(48), C.sub)
			draw.SimpleText("Buy Stars", "ZPH.sm", w, S(48), BLUE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		local buyBtn = vgui.Create("DButton", top)
		buyBtn:SetText("")
		buyBtn:SetSize(S(100), S(36))
		buyBtn.ZPH_Label = "GiftBuyStars"
		buyBtn.Paint = UI.Nop
		buyBtn.PerformLayout = function(s) s:SetPos(top:GetWide() - S(100), S(30)) end
		buyBtn.DoClick = function()
			UI.Click()
			root:Push(function(h) root:StarsPage(h) end)
		end

		local search = UI.Entry(scroll, "Search " .. #TG.Gifts .. " gifts")
		search:Dock(TOP)
		search:SetTall(S(44))
		search:DockMargin(0, 0, 0, S(8))
		search.ZPH_Label = "GiftSearch"
		local catTab = 1
		local Fill
		local catSeg = UI.Segment(scroll, { "All Gifts", "Limited", "Regular" }, 1, function(i)
			catTab = i
			Fill()
		end)
		catSeg:Dock(TOP)
		catSeg:SetTall(S(36))
		catSeg:DockMargin(0, 0, 0, S(10))
		catSeg.ZPH_Label = "GiftTabs"

		-- Кошик: кілька різних подарунків однією покупкою
		local cart = {}
		local cartBar
		local function CartCount()
			local n = 0
			for _, it in ipairs(cart) do n = n + it.count end
			return n
		end
		local function CartCost()
			local n = 0
			for _, it in ipairs(cart) do n = n + it.count * (it.def.stars + (it.prepay and it.def.upgrade or 0)) end
			return n
		end
		local function RefreshCart()
			if IsValid(cartBar) then cartBar:SetVisible(#cart > 0) end
			if IsValid(host) then host:InvalidateLayout(true) end
		end
		local function AddToCart(def, count, prepay)
			for _, it in ipairs(cart) do
				if it.def == def and it.prepay == prepay then
					it.count = math.min(TG.BuyMax, it.count + count)
					RefreshCart()
					return
				end
			end
			cart[#cart + 1] = { def = def, count = count, prepay = prepay }
			RefreshCart()
		end
		local forSelfPage = sid == (ZPH.Data.tg_home or {}).sid
		local function OpenCart()
			local m = UI.Modal(ZPH.Screen, "Cart", S(640))
			local b = m.Body
			local anon = false
			local go = UI.Button(b, "", function()
				local items = {}
				for i, it in ipairs(cart) do items[i] = { gift = it.def.id, count = it.count, prepay = it.prepay } end
				if #items == 0 then return end
				ZPH.Send("tg_gift_send", { to = sid, items = items, note = "", anon = anon })
				m:Close()
				root:Pop()
			end, BLUE)
			go:Dock(BOTTOM)
			go:SetTall(S(50))
			go.ZPH_Label = "CartSend"
			go.Think = function(s)
				local n = CartCount()
				s.Label = (forSelfPage and "Buy " or "Send ") .. n .. (n == 1 and " gift" or " gifts") .. " for " .. string.Comma(CartCost()) .. " Stars"
			end
			if not forSelfPage then
				local g2 = UI.Group(b)
				g2:Dock(BOTTOM)
				g2:DockMargin(0, 0, 0, S(10))
				g2.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
				UI.Row(g2, { label = "Hide My Name", toggle = false, onToggle = function(v) anon = v end })
			end
			local list = UI.Scroll(b)
			list:Dock(FILL)
			list:DockMargin(0, 0, 0, S(10))
			local Build
			Build = function()
				list:Clear()
				for i, it in ipairs(cart) do
					local r = vgui.Create("DPanel", list)
					r:Dock(TOP)
					r:SetTall(S(70))
					r.Paint = function(s, w, h)
						ZPH.TgDrawModel(it.def.id, nil, S(4), S(9), S(52), nil, true)
						draw.SimpleText(UI.Trunc(it.def.name, "ZPH.mdb", w - S(210)), "ZPH.mdb", S(66), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						DrawStars(it.count * (it.def.stars + (it.prepay and it.def.upgrade or 0)), "ZPH.xs", S(66), h / 2 + S(12), C.sub)
						draw.SimpleText(tostring(it.count), "ZPH.mdb", w - S(66), h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					local function Btn(text, x, fn, label)
						local bb = vgui.Create("DButton", r)
						bb:SetText("")
						bb:SetSize(S(34), S(34))
						bb.ZPH_Label = label
						bb.PerformLayout = function(s) s:SetPos(r:GetWide() - x, S(18)) end
						bb.Paint = function(s, w, h)
							UI.Circle(w / 2, h / 2, w / 2, C.fill, 20)
							draw.SimpleText(text, "ZPH.mdb", w / 2, h / 2 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						bb.DoClick = function()
							UI.Click()
							fn()
						end
					end
					Btn("-", S(112), function()
						it.count = it.count - 1
						if it.count <= 0 then table.remove(cart, i) end
						RefreshCart()
						if #cart == 0 then m:Close() else Build() end
					end, "CartMinus" .. i)
					Btn("+", S(54), function()
						if CartCount() >= TG.BuyMax then return end
						it.count = it.count + 1
					end, "CartPlus" .. i)
				end
				list:InvalidateLayout(true)
			end
			Build()
		end
		cartBar = vgui.Create("DButton", host)
		cartBar:SetText("")
		cartBar:Dock(BOTTOM)
		cartBar:SetTall(S(58))
		cartBar:DockMargin(S(16), S(4), S(16), S(10))
		cartBar:SetVisible(false)
		cartBar.ZPH_Label = "CartBar"
		cartBar.Paint = function(s, w, h)
			draw.RoundedBox(S(14), 0, 0, w, h, s:IsDown() and Color(0, 100, 215) or BLUE)
			local n = CartCount()
			draw.SimpleText(n .. (n == 1 and " gift in cart" or " gifts in cart"), "ZPH.mdb", S(18), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			DrawStars(CartCost(), "ZPH.mdb", w - S(18), h / 2, color_white, true)
		end
		cartBar.DoClick = function()
			UI.Click()
			OpenCart()
		end

		local function OpenSend(item)
			local def = TG.Gift(item.gift)
			local prepay, anon = false, false
			local qty = 1
			local m = UI.Modal(ZPH.Screen, def.name, S(def.upgrade > 0 and 650 or 590))
			local b = m.Body
			local pic = vgui.Create("DPanel", b)
			pic:Dock(TOP)
			pic:SetTall(S(140))
			pic.Paint = function(s, w, h) ZPH.TgDrawGift(item, w / 2 - S(66), S(4), S(132)) end
			local note = UI.Entry(b, "Add a message (optional)")
			note:Dock(TOP)
			note:SetTall(S(46))
			note:DockMargin(0, S(6), 0, S(10))
			local g = UI.Group(b)
			g:DockMargin(0, 0, 0, S(10))
			g.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card2) end
			UI.Row(g, { label = "Hide My Name", toggle = false, onToggle = function(v) anon = v end })
			local go
			local forSelf = sid == (ZPH.Data.tg_home or {}).sid
			local function Label()
				return (forSelf and "Buy " or "Send ") .. (qty > 1 and (qty .. " ") or "") .. "for " .. string.Comma(qty * (def.stars + (prepay and def.upgrade or 0))) .. " Stars"
			end
			QtyRow(g, function() return qty end, function(v)
				qty = v
				if IsValid(go) then go.Label = Label() end
			end, def)
			if def.upgrade > 0 then
				UI.Row(g, { label = "Make Unique", sub = "+" .. string.Comma(def.upgrade) .. " Stars, they upgrade it for free", toggle = false, reserve = S(80), onToggle = function(v)
					prepay = v
					if IsValid(go) then go.Label = Label() end
				end }).ZPH_Label = "GiftPrepay"
			end
			go = UI.Button(b, Label(), function()
				ZPH.Send("tg_gift_send", { to = sid, items = { { gift = def.id, count = qty, prepay = prepay } }, note = note:GetText(), anon = anon })
				m:Close()
				root:Pop()
			end, BLUE)
			go:Dock(BOTTOM)
			go:SetTall(S(50))
			go.ZPH_Label = "GiftSend"
			local add = UI.Button(b, "Add to Cart", function()
				AddToCart(def, qty, prepay)
				m:Close()
			end, C.fill)
			add:Dock(BOTTOM)
			add:SetTall(S(46))
			add:DockMargin(0, 0, 0, S(8))
			add.ZPH_Label = "GiftAddCart"
		end

		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		Fill = function()
			if not IsValid(holder) then return end
			holder:Clear()
			local q = string.lower(string.Trim(search:GetText() or ""))
			local list = {}
			for _, g in ipairs(TG.Gifts) do
				local isLimited = g.limit > 0 or g.ltd
				local inTab = catTab == 1 or (catTab == 2 and isLimited) or (catTab == 3 and not isLimited)
				if inTab and (q == "" or string.find(string.lower(g.name), q, 1, true)) then list[#list + 1] = { gift = g.id, uniq = 0, id = g.id } end
			end
			if #list == 0 then
				EmptyState(holder, "Nothing Found", "Try another name.")
			else
				GiftGrid(holder, list, self.Wide and 5 or 3, OpenSend, function(g, w, y)
					local def = TG.Gift(g.gift)
					DrawStars(def.stars, "ZPH.xs", w / 2 - S(22), y + S(14), C.text)
					if def.limit > 0 then
						local left = math.max(0, def.limit - (sold[def.id] or 0))
						draw.SimpleText(left > 0 and (string.Comma(left) .. " left") or "Sold out", "ZPH.cap", w / 2, y + S(34), C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					elseif def.ltd then
						draw.SimpleText("limited", "ZPH.cap", w / 2, y + S(34), C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end)
			end
			Fit(holder, scroll)
		end
		search.OnChange = Fill
		Fill()
		Credit(scroll)
		self.Handlers.tg_catalog = function(d)
			sold = d.sold or {}
			stars = d.stars or stars
		end
		timer.Simple(0.05, function() ZPH.Send("tg_catalog") end)
	end

	-- Подарунки гравця
	function root:GiftsPage(host, sid)
		local _, scroll = Page(self, host, "My Gifts", { back = "Settings" })
		ButtonRow(scroll, {
			{ "Market", function() root:Push(function(h) root:MarketPage(h) end) end, BLUE, "OpenMarket" },
			{ "Craft", function() root:Push(function(h) root:CraftPage(h) end) end, PURPLE, "OpenCraft" },
			{ "Buy", function() root:Push(function(h) root:SendGiftPage(h, (ZPH.Data.tg_home or {}).sid, LocalPlayer():Nick()) end) end, Color(52, 199, 89), "OpenBuy" },
		})
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		self.Handlers.tg_gifts = function(d)
			if not IsValid(holder) then return end
			holder:Clear()
			local list = d.list or {}
			if #list == 0 then
				EmptyState(holder, "No Gifts Yet", "Tap Buy to get your first gift.")
			else
				GiftGrid(holder, list, self.Wide and 5 or 3, function(g)
					root:Push(function(h) root:GiftPage(h, g.id) end)
				end, function(g, w, y)
					draw.SimpleText(UI.Trunc(GiftTitle(g), "ZPH.xs", w - S(6)), "ZPH.xs", w / 2, y + S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					if g.price > 0 then
						DrawStars(g.price, "ZPH.cap", w / 2 - S(20), y + S(32), C.orange)
					elseif g.hidden then
						draw.SimpleText("Hidden", "ZPH.cap", w / 2, y + S(32), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					elseif g.uniq == 0 and TG.Gift(g.gift) and TG.Gift(g.gift).upgrade > 0 then
						draw.SimpleText(g.prepaid and "Free upgrade" or "Can upgrade", "ZPH.cap", w / 2, y + S(32), BLUE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end)
			end
			Fit(holder, scroll)
		end
		timer.Simple(0.05, function() ZPH.Send("tg_gifts", { sid = sid }) end)
	end

	-- Один подарунок
	function root:GiftPage(host, id)
		local _, scroll = Page(self, host, "Gift")
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		self.Handlers.tg_gift = function(g)
			if g.id ~= id then return end
			if not g.gone and g.uniq > 0 then
				root:UniqueView(host, g)
				return
			end
			if not IsValid(holder) then return end
			holder:Clear()
			if g.gone then
				EmptyState(holder, "Gift Is Gone", "This gift no longer exists.")
				Fit(holder, scroll)
				return
			end
			local def = TG.Gift(g.gift)
			local pic = vgui.Create("DPanel", holder)
			pic:Dock(TOP)
			pic:SetTall(S(310))
			pic.Paint = function(s, w, h)
				local size = math.min(w, S(240))
				ZPH.TgDrawGift(g, (w - size) / 2, S(4), size, S(30))
				draw.SimpleText(GiftTitle(g), "ZPH.lg", w / 2, size + S(28), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				local tierModel = g.tier ~= "" and TG.CraftModels[g.tier]
				local sub = tierModel and (tierModel.tier .. " Crafted Gift") or (g.uniq > 0 and "Collectible Gift" or (string.Comma(def.stars) .. " Stars"))
				draw.SimpleText(sub, "ZPH.sm", w / 2, size + S(54), tierModel and Color(tierModel.glow[1], tierModel.glow[2], tierModel.glow[3]) or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local info = UI.Group(holder)
			info:DockMargin(0, 0, 0, S(12))
			UI.Row(info, { label = "Owner", value = g.owner, reserve = S(180) })
			if g.from then UI.Row(info, { label = "From", value = g.from, reserve = S(180) }) end
			if g.note and g.note ~= "" then UI.Row(info, { label = g.note, reserve = S(24) }) end
			if g.uniq > 0 then
				local tierModel = g.tier ~= "" and TG.CraftModels[g.tier]
				UI.Row(info, { label = "Model", value = (g.mName or "?") .. "  " .. (tierModel and tierModel.tier or Pct(g.mPm)), reserve = S(120) })
				UI.Row(info, { label = "Backdrop", value = (g.bName or "?") .. "  " .. Pct(g.bPm), reserve = S(120) })
				UI.Row(info, { label = "Symbol", value = (g.sName or "?") .. "  " .. Pct(g.sPm), reserve = S(120) })
				if def.limit > 0 then
					local issued = g.issued or g.uniq
					UI.Row(info, { label = "Quantity", value = string.Comma(issued) .. "/" .. string.Comma(math.max(def.limit, issued)) .. " issued", reserve = S(120) })
				end
			end
			if g.mine then
				local a = UI.Group(holder)
				a:DockMargin(0, 0, 0, S(12))
				if g.uniq == 0 then
					if def.upgrade > 0 then
						UI.Row(a, { label = "Upgrade to Collectible", labelCol = BLUE, value = g.prepaid and "Free" or (string.Comma(def.upgrade) .. " Stars"), reserve = S(130), chevron = true, onClick = function()
							root:Push(function(h) root:UpgradePage(h, g) end)
						end }).ZPH_Label = "GiftUpgrade"
					end
					if os.time() - g.time <= TG.ConvertDays * 86400 then
						local value = math.floor(def.stars * TG.ConvertRate)
						UI.Row(a, { label = "Convert to Stars", labelCol = BLUE, value = "+" .. string.Comma(value), reserve = S(130), onClick = function()
							Confirm("Convert this gift?", "You get " .. string.Comma(value) .. " Stars and the gift disappears.", "Convert", BLUE, function()
								ZPH.Send("tg_gift_convert", { id = g.id })
							end)
						end }).ZPH_Label = "GiftConvert"
					end
				elseif g.price > 0 then
					UI.Row(a, { label = "Remove from Sale", labelCol = C.red, value = string.Comma(g.price) .. " Stars", reserve = S(130), onClick = function()
						ZPH.Send("tg_market_list", { id = g.id, price = 0 })
					end }).ZPH_Label = "GiftUnlist"
				else
					UI.Row(a, { label = "Sell on Market", labelCol = BLUE, reserve = S(60), chevron = true, onClick = function() SellModal(g) end }).ZPH_Label = "GiftSell"
					UI.Row(a, { label = "Transfer", labelCol = BLUE, value = string.Comma(TG.TransferFee) .. " Stars", reserve = S(130), onClick = function()
						PickPlayer("Transfer to", "Transfer", function(to)
							ZPH.Send("tg_gift_transfer", { id = g.id, to = to })
						end)
					end }).ZPH_Label = "GiftTransfer"
					if def.craft and g.tier == "" then
						UI.Row(a, { label = "Craft", labelCol = BLUE, reserve = S(60), chevron = true, onClick = function()
							root:Push(function(h) root:CraftPage(h, g.id) end)
						end }).ZPH_Label = "GiftCraft"
					end
				end
				UI.Row(a, { label = g.hidden and "Show on Profile" or "Hide from Profile", labelCol = BLUE, reserve = S(60), onClick = function()
					ZPH.Send("tg_gift_hide", { id = g.id, on = not g.hidden })
				end })
			elseif g.price > 0 then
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
			Fit(holder, scroll)
		end
		timer.Simple(0.05, function() ZPH.Send("tg_gift_get", { id = id }) end)
	end

	-- Ринок: колекції в продажу, усі лоти, мої лоти
	function root:MarketPage(host)
		local _, scroll = Page(self, host, "Gift Market", { back = "Settings" })
		local stars, tab = MyStars(), 1
		local top = vgui.Create("DPanel", scroll)
		top:Dock(TOP)
		top:SetTall(S(50))
		top:DockMargin(0, 0, 0, S(8))
		top.Paint = function(s, w, h) DrawStars(stars, "ZPH.md", 0, h / 2, C.text) end
		local sell = UI.Button(top, "Sell a Gift", function() root:Push(function(h) root:SellPage(h) end) end, BLUE)
		sell.ZPH_Label = "MarketSell"
		top.PerformLayout = function(s, w, h)
			sell:SetSize(S(170), h)
			sell:SetPos(w - S(170), 0)
		end
		local holder
		local function Request()
			if tab == 1 then
				ZPH.Send("tg_market_home")
			else
				ZPH.Send("tg_market", { sort = "new", mine = tab == 3 or nil })
			end
		end
		local seg = UI.Segment(scroll, { "Collections", "All", "My Listings" }, 1, function(i)
			tab = i
			Request()
		end)
		seg:Dock(TOP)
		seg:SetTall(S(36))
		seg:DockMargin(0, 0, 0, S(12))
		holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		-- суперадмін вмикає чи вимикає ботів-продавців
		local botsPanel = vgui.Create("DPanel", scroll)
		botsPanel:Dock(TOP)
		botsPanel:SetTall(0)
		botsPanel.Paint = UI.Nop
		Credit(scroll)
		local botsBuilt

		self.Handlers.tg_market_home = function(d)
			stars = d.stars or stars
			if not botsBuilt and IsValid(botsPanel) and ZPH.Level(LocalPlayer()) >= 4 then
				botsBuilt = true
				local g = UI.Group(botsPanel)
				g:DockMargin(0, S(10), 0, 0)
				UI.Row(g, { label = "Market Bots", sub = "Admin: sellers and buyers", reserve = S(80), toggle = d.bots == true, onToggle = function(v)
					ZPH.Send("tg_bots_set", { on = v })
					timer.Simple(1.5, function() if tab == 1 and IsValid(holder) then Request() end end)
				end }).ZPH_Label = "MarketBots"
				Fit(botsPanel, scroll)
			end
			if tab ~= 1 or not IsValid(holder) then return end
			holder:Clear()
			local list = d.list or {}
			if #list == 0 then
				EmptyState(holder, "Nothing for Sale", "Upgrade a gift, then tap Sell a Gift to list it here.")
			else
				local g = UI.Group(holder)
				for _, c in ipairs(list) do
					local def = TG.Gift(c.gift)
					if def then
						local r = vgui.Create("DButton", g)
						r:SetText("")
						r:Dock(TOP)
						r:SetTall(S(72))
						g:SetTall(g:GetTall() + S(72))
						r.ZPH_Label = "market_" .. c.gift
						r.Paint = function(s, w, h)
							if s:IsDown() then draw.RoundedBox(S(14), 0, 0, w, h, C.fill) end
							ZPH.TgDrawModel(c.gift, nil, S(12), S(10), S(52))
							draw.SimpleText(UI.Trunc(def.name, "ZPH.md", w - S(210)), "ZPH.md", S(76), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							draw.SimpleText(Plural(c.n, "gift") .. " for sale", "ZPH.xs", S(76), h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							DrawStars(c.floor, "ZPH.sm", w - S(14), h / 2, C.text, true)
						end
						r.DoClick = function()
							UI.Click()
							root:Push(function(h) root:MarketList(h, c.gift) end)
						end
					end
				end
			end
			Fit(holder, scroll)
		end
		self.Handlers.tg_market = function(d)
			stars = d.stars or stars
			if tab == 1 or not IsValid(holder) then return end
			holder:Clear()
			local list = d.list or {}
			if #list == 0 then
				EmptyState(holder, tab == 3 and "No Listings Yet" or "Nothing for Sale", "Upgrade a gift, then tap Sell a Gift to list it here.")
			else
				GiftGrid(holder, list, self.Wide and 5 or 3, function(g)
					root:Push(function(h) root:GiftPage(h, g.id) end)
				end, function(g, w, y)
					draw.SimpleText(UI.Trunc(GiftTitle(g), "ZPH.xs", w - S(6)), "ZPH.xs", w / 2, y + S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					DrawStars(g.price, "ZPH.xs", w / 2 - S(26), y + S(32), C.text)
				end)
			end
			Fit(holder, scroll)
		end
		timer.Simple(0.05, Request)
	end

	-- Лоти однієї колекції: сортування і фільтри за моделлю, фоном і символом
	function root:MarketList(host, gift)
		local def = TG.Gift(gift)
		local _, scroll = Page(self, host, def.name, { back = "Market" })
		local filter = { gift = gift, sort = "low" }
		local counters = {}
		local attrs
		local function Request() ZPH.Send("tg_market", filter) end
		local seg = UI.Segment(scroll, { "Cheapest", "Priciest", "Number", "Newest" }, 1, function(i)
			filter.sort = ({ "low", "high", "num", "new" })[i]
			Request()
		end)
		seg:Dock(TOP)
		seg:SetTall(S(36))
		seg:DockMargin(0, 0, 0, S(8))

		local FIELDS = { { "model", "Model", "models" }, { "backdrop", "Backdrop", "backdrops" }, { "symbol", "Symbol", "symbols" } }
		local pills = vgui.Create("DPanel", scroll)
		pills:Dock(TOP)
		pills:SetTall(S(44))
		pills:DockMargin(0, 0, 0, S(12))
		pills.Paint = UI.Nop
		local btns = {}
		for i, f in ipairs(FIELDS) do
			local b = vgui.Create("DButton", pills)
			b:SetText("")
			b.ZPH_Label = "Filter" .. f[2]
			b.Paint = function(s, w, h)
				local on = filter[f[1]] ~= nil
				draw.RoundedBox(S(11), 0, 0, w, h, on and BLUE or C.fill)
				local text = f[2]
				if on and attrs then
					local e = attrs[f[3]]
					for _, x in ipairs(e) do
						if x.id == filter[f[1]] then text = x.name break end
					end
				end
				draw.SimpleText(UI.Trunc(text, "ZPH.sm", w - S(12)), "ZPH.sm", w / 2, h / 2, on and color_white or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				UI.Click()
				if not attrs then return end
				local m = UI.Modal(ZPH.Screen, f[2], S(560))
				local list = UI.Scroll(m.Body)
				list:Dock(FILL)
				local g = UI.Group(list)
				UI.Row(g, { label = "Any " .. f[2], labelCol = BLUE, reserve = S(60), onClick = function()
					filter[f[1]] = nil
					m:Close()
					Request()
				end })
				-- усі значення колекції: те, що продається, зверху
				local rows = {}
				for _, x in ipairs(attrs[f[3]]) do rows[#rows + 1] = { x = x, n = (counters[f[1]] or {})[x.id] or 0 } end
				if f[1] == "model" then
					for _, x in ipairs(attrs.crafted) do rows[#rows + 1] = { x = x, n = (counters.model or {})[x.id] or 0 } end
				end
				table.sort(rows, function(a, b)
					if (a.n > 0) ~= (b.n > 0) then return a.n > 0 end
					if a.n ~= b.n then return a.n > b.n end
					return a.x.name < b.x.name
				end)
				for _, e in ipairs(rows) do
					local x = e.x
					UI.Row(g, { label = x.name, labelCol = e.n > 0 and C.text or C.sub, value = e.n .. "  ·  " .. (x.tier and TG.CraftModels[x.tier].tier or Pct(x.permille)), reserve = S(150), onClick = function()
						filter[f[1]] = x.id
						m:Close()
						Request()
					end })
				end
				list:InvalidateLayout(true)
			end
			btns[i] = b
		end
		pills.PerformLayout = function(s, w, h)
			local gap = S(6)
			local bw = (w - gap * 2) / 3
			for i, b in ipairs(btns) do
				b:SetPos((i - 1) * (bw + gap), 0)
				b:SetSize(bw, h)
			end
		end

		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		self.Handlers.tg_market = function(d)
			if not IsValid(holder) then return end
			counters = d.counters or counters
			holder:Clear()
			local list = d.list or {}
			if #list == 0 then
				EmptyState(holder, "Nothing Found", "No gifts match these filters.")
			else
				GiftGrid(holder, list, self.Wide and 5 or 3, function(g)
					root:Push(function(h) root:GiftPage(h, g.id) end)
				end, function(g, w, y)
					draw.SimpleText("#" .. g.uniq, "ZPH.xs", w / 2, y + S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					DrawStars(g.price, "ZPH.xs", w / 2 - S(26), y + S(32), C.text)
				end)
			end
			Fit(holder, scroll)
		end
		timer.Simple(0.05, Request)
		WithAttrs(self, gift, function(a) attrs = a end, 0.12)
	end

	-- Що виставити: готові колекційні одразу, а звичайний подарунок спершу треба покращити
	function root:SellPage(host)
		local _, scroll = Page(self, host, "Sell a Gift", { back = "Market" })
		UI.Caption(scroll, "Only upgraded gifts can be sold."):DockMargin(S(4), 0, 0, S(8))
		local holder = vgui.Create("DPanel", scroll)
		holder:Dock(TOP)
		holder.Paint = UI.Nop
		self.Handlers.tg_gifts = function(d)
			if not IsValid(holder) then return end
			holder:Clear()
			local ready, plain = {}, {}
			for _, g in ipairs(d.list or {}) do
				if g.uniq > 0 and g.price == 0 then ready[#ready + 1] = g end
				if g.uniq == 0 and TG.Gift(g.gift) and TG.Gift(g.gift).upgrade > 0 then plain[#plain + 1] = g end
			end
			if #ready == 0 and #plain == 0 then
				EmptyState(holder, "No Gifts to Sell", "Buy a gift and upgrade it first.")
				local b = UI.Button(holder, "Buy a Gift", function()
					root:Push(function(h) root:SendGiftPage(h, (ZPH.Data.tg_home or {}).sid, LocalPlayer():Nick()) end)
				end, BLUE)
				b:Dock(TOP)
				b:SetTall(S(50))
			end
			local function Head(text)
				local l = UI.Label(holder, text, "ZPH.sm", C.sub)
				l:Dock(TOP)
				l:SetTall(S(28))
			end
			if #ready > 0 then
				Head("READY TO SELL")
				GiftGrid(holder, ready, self.Wide and 5 or 3, SellModal, function(g, w, y)
					draw.SimpleText(UI.Trunc(GiftTitle(g), "ZPH.xs", w - S(6)), "ZPH.xs", w / 2, y + S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
			end
			if #plain > 0 then
				Head("UPGRADE FIRST")
				GiftGrid(holder, plain, self.Wide and 5 or 3, function(g)
					root:Push(function(h) root:UpgradePage(h, g) end)
				end, function(g, w, y)
					draw.SimpleText(UI.Trunc(GiftTitle(g), "ZPH.xs", w - S(6)), "ZPH.xs", w / 2, y + S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText(g.prepaid and "Free upgrade" or "Upgrade", "ZPH.cap", w / 2, y + S(32), BLUE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
			end
			Fit(holder, scroll)
		end
		timer.Simple(0.05, function() ZPH.Send("tg_gifts") end)
	end

	-- Обкладинка, покращення, варіанти, сторінка колекційного подарунка і крафт
	ZPH.TgAvatarPages(root, { Page = Page })
	ZPH.TgSheets(root, {
		GiftTitle = GiftTitle, DrawStars = DrawStars, MyStars = MyStars, Plural = Plural, WithAttrs = WithAttrs, Confirm = Confirm,
		PickPlayer = PickPlayer, SellModal = SellModal, Fit = Fit, GiftGrid = GiftGrid,
	})
end

-- ===== Інсайдерські канали =====
local function InsiderMethods(root)
	function root:ShowInsider()
		local fn = function(host) self:InsiderList(host) end
		if self.Wide then self:Reset(fn) else self:Push(fn) end
	end

	function root:InsiderList(host)
		local _, scroll = Page(self, host, "Insider Channels", { back = "Chats" })
		local function Fill()
			if not IsValid(scroll) then return end
			local d = ZPH.Data.ins_list
			if not d then return end
			scroll:Clear()
			local g = UI.Group(scroll)
			for _, ch in ipairs(d.list or {}) do
				local c = ch
				local r = UI.Row(g, { label = c.name, tall = S(72), reserve = S(130),
					sub = c.owned and (c.last ~= "" and c.last or "No signals yet") or c.desc,
					value = c.owned and ShortTime(c.time) or ZPH.Fmt(c.price), valueCol = c.owned and C.sub or C.orange, valueFont = "ZPH.sm",
					avatar = c.name,
					onClick = function() root:Push(function(h) root:InsiderChat(h, c.id) end) end })
				r.ZPH_Label = "ins_" .. c.id
			end
			scroll:InvalidateLayout(true)
		end
		self.Handlers.ins_list = Fill
		Fill()
		timer.Simple(0.05, function() ZPH.Send("ins_list") end)
	end

	function root:InsiderChat(host, id)
		local name = "…"
		local head = Page(self, host, "", { noScroll = true })
		head.Think = function(s) s.Title = name end
		local bottom = vgui.Create("DPanel", host)
		bottom:Dock(BOTTOM)
		bottom:SetTall(0)
		bottom:DockPadding(S(12), S(6), S(12), S(6))
		bottom.Paint = function(s, w, h)
			surface.SetDrawColor(T().bar)
			surface.DrawRect(0, 0, w, h)
		end
		local wall = vgui.Create("DPanel", host)
		wall:Dock(FILL)
		wall.Paint = function(s, w, h) root.DrawWall(w, h) end
		local list = UI.Scroll(wall)
		list:Dock(FILL)
		list:DockMargin(S(8), S(6), S(8), S(2))
		local lastId, lastOwned
		self.Handlers.ins_chat = function(d)
			if d.id ~= id or not IsValid(list) then return end
			name = d.name or name
			local top = #d.posts > 0 and d.posts[#d.posts].id or 0
			if lastId == top and lastOwned == d.owned then return end
			lastId, lastOwned = top, d.owned
			bottom:Clear()
			if d.owned then
				bottom:SetTall(0)
			else
				bottom:SetTall(S(60))
				local buy = UI.Button(bottom, "Buy Access · " .. ZPH.Fmt(d.price), function() ZPH.Send("ins_buy", { id = d.id }) end, BLUE)
				buy:Dock(FILL)
			end
			host:InvalidateLayout(true)
			list:Clear()
			if not d.owned or #d.posts == 0 then
				local e = vgui.Create("DPanel", list)
				e:Dock(TOP)
				e:SetTall(S(150))
				e.Paint = function(s, w, h)
					draw.RoundedBox(S(16), S(20), S(10), w - S(40), h - S(10), T().service)
					draw.SimpleText(d.owned and "No signals yet" or "Private channel", "ZPH.mdb", w / 2, S(42), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					local lines = UI.Wrap(d.owned and "Signals arrive after every market update" or d.desc, "ZPH.sm", w - S(70))
					for i, l in ipairs(lines) do
						draw.SimpleText(l, "ZPH.sm", w / 2, S(66) + (i - 1) * S(18), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
				return
			end
			local maxW = math.floor((host:GetWide() - S(20)) * (root.Wide and 0.62 or 0.86))
			for _, post in ipairs(d.posts) do
				local lines = UI.Wrap(post.text, "ZPH.md", maxW - S(24))
				local row = vgui.Create("DPanel", list)
				row:Dock(TOP)
				row:SetTall(#lines * S(22) + S(30))
				row:DockMargin(0, 0, 0, S(6))
				row.Paint = function(s, w, h)
					local t = T()
					draw.RoundedBox(S(16), S(2), 0, maxW, h, t.theirs)
					for i, l in ipairs(lines) do
						draw.SimpleText(l, "ZPH.md", S(14), S(7) + (i - 1) * S(22), t.theirsText)
					end
					draw.SimpleText(os.date("%d.%m %H:%M", post.time), "ZPH.cap", maxW - S(8), h - S(6), t.theirsTime, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
				end
			end
			list:InvalidateLayout(true)
			ScrollToEnd(list)
		end
		self.Handlers.ins_bought = function(d)
			if d.id == id then ZPH.Send("ins_open", { id = id }) end
		end
		timer.Simple(0.05, function() ZPH.Send("ins_open", { id = id }) end)
	end
end

-- Методи вішаємо перед першою побудовою
local baseBuild = ZPH.Apps.telegram.build
ZPH.Apps.telegram.build = function(root)
	NewChatMethods(root)
	ChatMethods(root)
	ProfileMethods(root)
	StarMethods(root)
	GiftMethods(root)
	InsiderMethods(root)
	baseBuild(root)
end

-- спливаюче сповіщення не показуємо для чату, який відкритий просто зараз
function ZPH.TgIsOpen(d)
	local app = ZPH.App
	if not IsValid(app) or app.AppId ~= "telegram" then return false end
	return app.Open ~= nil and d.chat ~= nil and app.Open.id == d.chat
end

