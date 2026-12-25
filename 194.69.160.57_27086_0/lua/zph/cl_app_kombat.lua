-- oink.industries
-- lua source: lua/zph/cl_app_kombat.lua
-- MidexKombat 2.0: тапалка за мотивами Hamster Kombat. Вкладки: Exchange (монета), Mine (картки з прибутком
-- за годину), Earn (щоденна нагорода, обмін на MDX), Boost (бустери), Top (ліги й рейтинг).
-- Тапи рахуються локально для плавності і йдуть на сервер пачками разом з інтервалами (сервер ловить автоклікер).
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local K = ZPH.Kombat

-- палітра тапалки: майже чорне тло, графітові картки, золото
local BG = Color(0, 0, 0)
local SHEET = Color(28, 31, 36)
local CARD = Color(39, 42, 48)
local CARD2 = Color(52, 56, 63)
local LINE = Color(255, 255, 255, 18)
local TXT = Color(255, 255, 255)
local SUB = Color(142, 146, 156)
local GOLD = Color(255, 210, 76)
local GOLD2 = Color(240, 160, 30)
local GREEN = Color(104, 214, 120)
local RED = Color(255, 84, 84)

local function Mat(path)
	return UI.Photo(path)
end

local function Pic(path, x, y, s, r)
	local m = Mat(path)
	if not m then
		draw.RoundedBox(r or 0, x, y, s, s, CARD2)
		return
	end
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, 255)
	if r and r > 0 then
		surface.DrawPoly(UI.RoundPoly(x, y, s, s, r, function(vx, vy) return (vx - x) / s, (vy - y) / s end))
	else
		surface.DrawTexturedRect(x, y, s, s)
	end
end

local function Tint(path, x, y, s, col)
	local m = Mat(path)
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawTexturedRect(x, y, s, s)
end

local function Coin(x, y, s) Pic("zph/kombat/coin_small.png", x - s / 2, y - s / 2, s) end

-- Аркуш із тонким золотим краєм, як у тапалки: золото видно лише 2 px уздовж заокругленого верху,
-- під ним легкий золотий серпанок, що тане донизу
local function GoldEdge(w, h, r)
	draw.RoundedBoxEx(r, 0, 0, w, h, Color(GOLD.r, GOLD.g, GOLD.b, 210), true, true, false, false)
	draw.RoundedBoxEx(r, 0, math.max(2, S(2)), w, h, SHEET, true, true, false, false)
	for i = 0, 7 do
		local a = 20 * (1 - i / 8)
		surface.SetDrawColor(GOLD.r, GOLD.g, GOLD.b, a)
		surface.DrawRect(r * 0.6, S(2) + i * S(3), w - r * 1.2, S(3))
	end
end

-- сума з монеткою: x, y - лівий край і центр по висоті; повертає ширину
local function Amount(n, font, x, y, col, coinS, align)
	local txt = isstring(n) and n or K.Fmt(n)
	surface.SetFont(font)
	local tw = surface.GetTextSize(txt)
	local cs = coinS or S(16)
	local total = cs + S(5) + tw
	if align == TEXT_ALIGN_CENTER then x = x - total / 2 elseif align == TEXT_ALIGN_RIGHT then x = x - total end
	Coin(x + cs / 2, y, cs)
	draw.SimpleText(txt, font, x + cs + S(5), y, col or TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return total
end

local function Clock(sec)
	sec = math.max(0, math.floor(sec))
	return string.format("%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60))
end

local function Fonts()
	local function mk(name, size, face) surface.CreateFont("ZPH.kb_" .. name, { font = face, size = S(size), weight = 400, extended = true, antialias = true }) end
	mk("card", 14, "ZPH SF Text Semibold")
	mk("small", 12, "ZPH SF Text Medium")
	mk("tiny", 11, "ZPH SF Text Medium")
	mk("bal", 46, "ZPH SF Display Bold")
	mk("mid", 22, "ZPH SF Display Bold")
	mk("float", 30, "ZPH SF Display Bold")
end

-- ===== Нижня шторка (купівля, нагорода, бустер) =====
local function Sheet(root, o)
	if IsValid(root.SheetPnl) then root.SheetPnl:Remove() end
	local ov = vgui.Create("DPanel", root)
	ov:SetPos(0, 0)
	ov:SetSize(root:GetWide(), root:GetTall())
	ov:SetZPos(300)
	ov.ZPH_Modal = true
	ov.ZPH_NoSwipe = true
	ov.T0 = RealTime()
	local H = o.h or S(420)
	local function K0() return 1 - (1 - math.Clamp((RealTime() - ov.T0) / 0.28, 0, 1)) ^ 3 end
	ov.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 150 * K0())
		surface.DrawRect(0, 0, w, h)
	end
	-- тап по затемненню закриває
	ov.OnMousePressed = function() ov:Remove() end
	local sh = vgui.Create("DPanel", ov)
	sh:SetSize(root:GetWide(), H)
	sh.OnMousePressed = UI.Nop
	sh.Think = function(s) s:SetPos(0, root:GetTall() - H * K0()) end
	sh:SetPos(0, root:GetTall())
	sh.Paint = function(s, w, h)
		GoldEdge(w, h + S(30), S(28))
		local cy = S(22)
		if o.pic then
			local ps = S(112)
			surface.SetMaterial(Mat("zph/fx/soft.png") or Material("vgui/white"))
			surface.SetDrawColor(GOLD.r, GOLD.g, GOLD.b, 70)
			surface.DrawTexturedRect(w / 2 - ps * 1.1, cy + ps / 2 - ps * 1.1, ps * 2.2, ps * 2.2)
			Pic(o.pic, w / 2 - ps / 2, cy + S(8), ps, o.round and S(26) or 0)
			cy = cy + ps + S(26)
		end
		draw.SimpleText(o.title or "", "ZPH.xl", w / 2, cy, TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		cy = cy + S(42)
		for _, line in ipairs(UI.Wrap(o.text or "", "ZPH.sm", w - S(60))) do
			draw.SimpleText(line, "ZPH.sm", w / 2, cy, SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			cy = cy + S(20)
		end
		cy = cy + S(10)
		if o.stat then
			local st, col = o.stat()
			if st then
				draw.SimpleText(st, "ZPH.kb_small", w / 2, cy, col or SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				cy = cy + S(24)
			end
		end
		if o.cost then
			local c = o.cost()
			if c then Amount(c, "ZPH.kb_mid", w / 2, cy + S(14), TXT, S(26), TEXT_ALIGN_CENTER) end
		end
	end
	local close = vgui.Create("DButton", sh)
	close:SetText("")
	close:SetSize(S(34), S(34))
	close:SetPos(root:GetWide() - S(48), S(14))
	close.Paint = function(s, w, h)
		UI.Circle(w / 2, h / 2, w / 2, CARD2, 24)
		UI.Icon("close", w / 2, h / 2, S(14), SUB, S(2))
	end
	close.DoClick = function() UI.Click() ov:Remove() end
	local btn = vgui.Create("DButton", sh)
	btn:SetText("")
	btn.ZPH_Label = "KombatSheetGo"
	btn:SetSize(root:GetWide() - S(40), S(58))
	btn:SetPos(S(20), H - S(58) - S(26))
	btn.Paint = function(s, w, h)
		local label, enabled = o.button()
		local col = enabled and Color(86, 124, 255) or CARD2
		if s:IsDown() and enabled then col = Color(70, 100, 220) end
		draw.RoundedBox(S(16), 0, 0, w, h, col)
		draw.SimpleText(label, "ZPH.mdb", w / 2, h / 2, enabled and TXT or SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	btn.DoClick = function()
		local _, enabled = o.button()
		if not enabled then return end
		UI.Click()
		o.go()
		if not o.keep then ov:Remove() end
	end
	root.SheetPnl = ov
	return ov
end

-- ===== Обмін на MDX =====
local function ExchangeSheet(root)
	local function MaxUsd()
		local d = root.St
		if not d then return 0 end
		return math.max(0, math.min(math.floor(d.coins / math.max(1, d.rate)), d.daily - d.exToday))
	end
	Sheet(root, {
		pic = "zph/kombat/cash_out.png", round = true, title = "Cash out to MDX", h = S(470),
		text = "Kombats turn into real MidexCoin in your Trust Wallet. The daily limit resets at midnight.",
		stat = function()
			local d = root.St
			if not d then return end
			return K.Fmt(d.rate) .. " kombats = $1  ·  today " .. ZPH.Fmt(d.exToday) .. " / " .. ZPH.Fmt(d.daily), SUB
		end,
		cost = function()
			local d = root.St
			if not d then return end
			local usd = MaxUsd()
			return ZPH.Fmt(usd) .. ((d.mdxPrice or 0) > 0 and string.format("  ≈ %.4f MDX", usd / d.mdxPrice) or "")
		end,
		button = function()
			local usd = MaxUsd()
			return usd >= 1 and ("Exchange " .. ZPH.Fmt(usd)) or "Nothing to exchange", usd >= 1
		end,
		go = function() root:Act("kombat_exchange", { usd = MaxUsd() }) end,
	})
end

-- ===== Капча (як і була: кнопки у випадкових місцях) =====
local function CaptchaOverlay(root, cap)
	if IsValid(root.Captcha) then root.Captcha:Remove() end
	local ov = vgui.Create("DPanel", root)
	ov:SetSize(root:GetWide(), root:GetTall())
	ov:SetPos(0, 0)
	ov:SetZPos(400)
	ov.ZPH_NoSwipe = true
	ov.Ends = cap.strict and (RealTime() + (cap.left or 20)) or nil
	ov.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 235)
		surface.DrawRect(0, 0, w, h)
		draw.SimpleText("Are you human?", "ZPH.xl", w / 2, S(120), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Tap the number " .. cap.target, "ZPH.lg", w / 2, S(160), GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if s.Ends then
			draw.SimpleText(math.max(0, math.ceil(s.Ends - RealTime())) .. " s left", "ZPH.sm", w / 2, S(188), RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText("Random check · tapping is paused", "ZPH.sm", w / 2, S(188), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	ov.OnMousePressed = UI.Nop
	local size = S(64)
	local placed = {}
	for _, v in ipairs(cap.opts or {}) do
		local num = v
		local x, y
		for _ = 1, 40 do
			x = math.random(S(20), ov:GetWide() - size - S(20))
			y = math.random(S(220), ov:GetTall() - size - S(60))
			local ok = true
			for _, p in ipairs(placed) do
				if math.abs(p[1] - x) < size + S(8) and math.abs(p[2] - y) < size + S(8) then ok = false break end
			end
			if ok then break end
		end
		placed[#placed + 1] = { x, y }
		local btn = UI.Button(ov, tostring(num), function()
			root:Act("kombat_answer", { pick = num })
			ov:Remove()
		end, CARD2, "ZPH.xl")
		btn.Radius = size / 2
		btn:SetPos(x, y)
		btn:SetSize(size, size)
	end
	root.Captcha = ov
end

-- ===== Вкладка Exchange: монета =====
local function Tile(parent, pic, title, status, dot, fn, label)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.ZPH_Label = label
	b.Paint = function(s, w, h)
		draw.RoundedBox(S(14), 0, 0, w, h, s:IsDown() and CARD2 or CARD)
		Pic(pic, w / 2 - S(22), S(8), S(44), S(10))
		if dot() then UI.Circle(w - S(12), S(12), S(4), RED, 12) end
		draw.SimpleText(title, "ZPH.kb_tiny", w / 2, h - S(30), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(status(), "ZPH.kb_tiny", w / 2, h - S(14), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function() UI.Click() fn() end
	return b
end

-- монета, що нахиляється до місця тапу: коло з UV, кожна вершина повертається в 3D і проектується
local function DrawTiltCoin(cx, cy, r, tx, ty, a, mat)
	local seg = 48
	local ax, ay = ty * a, -tx * a
	local cX, sX, cY, sY = math.cos(ax), math.sin(ax), math.cos(ay), math.sin(ay)
	local D = r * 3.2
	local pts = {}
	for i = 0, seg - 1 do
		local t = i / seg * math.pi * 2
		local x, y = math.cos(t) * r, math.sin(t) * r
		local y1, z1 = y * cX, y * sX
		local x2, z2 = x * cY + z1 * sY, -x * sY + z1 * cY
		local k = D / (D + z2)
		pts[#pts + 1] = { x = cx + x2 * k, y = cy + y1 * k, u = 0.5 + math.cos(t) * 0.5, v = 0.5 + math.sin(t) * 0.5 }
	end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(pts)
end

local function BuildExchange(root, page)
	local tiles = vgui.Create("DPanel", page)
	tiles:Dock(TOP)
	tiles:SetTall(S(92))
	tiles:DockMargin(S(14), S(14), S(14), 0)
	tiles.Paint = UI.Nop
	local function St() return root.St or {} end
	local t1 = Tile(tiles, "zph/kombat/daily_gift.png", "Daily reward", function()
		local d = St()
		if d.dailyReady then return "Claim" end
		return Clock(d.resetIn and (d.resetIn - (RealTime() - root.StAt)) or 0)
	end, function() return St().dailyReady end, function() root:Tab("earn") root:DailySheet() end, "KombatDaily")
	local t2 = Tile(tiles, "zph/kombat/daily_combo.png", "Daily combo", function()
		return #(St().comboGot or {}) .. " / 3"
	end, function() return #(St().comboGot or {}) < 3 end, function() root:Tab("mine") end, "KombatCombo")
	local t3 = Tile(tiles, "zph/kombat/boost_full.png", "Full energy", function()
		local d = St()
		return (d.feLeft or 0) .. " / " .. K.FullEnergyPerDay
	end, function() return (St().feLeft or 0) > 0 end, function() root:Tab("boost") end, "KombatFull")
	tiles.PerformLayout = function(s, w, h)
		local gap = S(8)
		local bw = (w - gap * 2) / 3
		for i, b in ipairs({ t1, t2, t3 }) do
			b:SetPos((i - 1) * (bw + gap), 0)
			b:SetSize(bw, h)
		end
	end

	local bal = vgui.Create("DPanel", page)
	bal:Dock(TOP)
	bal:SetTall(S(66))
	bal:DockMargin(0, S(10), 0, 0)
	bal.Paint = function(s, w, h)
		local d = root.St
		Amount(d and d.coins or 0, "ZPH.kb_bal", w / 2, h / 2, TXT, S(44), TEXT_ALIGN_CENTER)
	end

	local lg = vgui.Create("DButton", page)
	lg:SetText("")
	lg:Dock(TOP)
	lg:SetTall(S(34))
	lg:DockMargin(S(28), 0, S(28), 0)
	lg.Paint = function(s, w, h)
		local d = root.St
		local idx, cur, nxt = K.League(d and d.earned or 0)
		draw.SimpleText(cur.name .. "  ›", "ZPH.kb_card", 0, S(10), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(idx .. " / " .. #K.Leagues, "ZPH.kb_card", w, S(10), SUB, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		local k = nxt and math.Clamp(((d and d.earned or 0) - cur.need) / (nxt.need - cur.need), 0, 1) or 1
		draw.RoundedBox(S(4), 0, h - S(10), w, S(8), CARD2)
		if k > 0 then
			draw.RoundedBox(S(4), 0, h - S(10), math.max(S(8), w * k), S(8), cur.col)
		end
	end
	lg.DoClick = function() UI.Click() root:Tab("top") end

	local en = vgui.Create("DPanel", page)
	en:Dock(BOTTOM)
	en:SetTall(S(54))
	en:DockMargin(S(18), 0, S(18), S(8))
	en.Paint = function(s, w, h)
		local d = root.St
		Pic("zph/kombat/bolt.png", 0, h / 2 - S(16), S(32))
		draw.SimpleText(d and (math.floor(d.energy) .. " / " .. d.maxEnergy) or "…", "ZPH.mdb", S(36), h / 2, TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local boost = vgui.Create("DButton", en)
	boost:SetText("")
	boost.ZPH_Label = "KombatBoostBtn"
	boost.PerformLayout = function(s) s:SetSize(S(112), S(40)) s:SetPos(en:GetWide() - S(112), (en:GetTall() - S(40)) / 2) end
	boost.Paint = function(s, w, h)
		draw.RoundedBox(h / 2, 0, 0, w, h, s:IsDown() and CARD2 or CARD)
		Tint("zph/kombat/tab_boost.png", S(12), h / 2 - S(11), S(22), GOLD)
		draw.SimpleText("Boost", "ZPH.mdb", S(42), h / 2, TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	boost.DoClick = function() UI.Click() root:Tab("boost") end

	local area = vgui.Create("DPanel", page)
	area:Dock(FILL)
	area.Paint = UI.Nop
	local coin = vgui.Create("DButton", area)
	coin:SetText("")
	coin.ZPH_NoSwipe = true
	coin.ZPH_Label = "KombatCoin"
	coin.Sc, coin.Tilt, coin.Tx, coin.Ty = 1, 0, 0, 0
	area.PerformLayout = function(s, w, h)
		local size = math.min(w - S(70), h - S(10))
		coin:SetSize(size, size)
		coin:SetPos((w - size) / 2, (h - size) / 2)
	end
	local big = Material("zph/kombat/coin_big.png", "smooth mips")
	local soft = Material("zph/fx/soft.png", "smooth")
	coin.Paint = function(s, w, h)
		local dt = math.min(FrameTime(), 0.05)
		s.Sc = Lerp(1 - math.exp(-dt * 16), s.Sc, 1)
		s.Tilt = s.Tilt * math.exp(-dt * 9)
		local d = root.St
		local blocked = d and ((d.banLeft or 0) > 0 or d.captcha)
		local r = w / 2 * 0.98 * s.Sc
		if blocked then
			surface.SetMaterial(big)
			surface.SetDrawColor(110, 110, 120, 255)
			surface.DrawTexturedRect(w / 2 - r, h / 2 - r, r * 2, r * 2)
		else
			DrawTiltCoin(w / 2, h / 2, r, s.Tx, s.Ty, s.Tilt, big)
		end
		if d and (d.banLeft or 0) > 0 then
			local left = math.max(0, math.ceil((root.BanEnds or 0) - RealTime()))
			draw.SimpleText("BLOCKED", "ZPH.lg", w / 2, h / 2 - S(28), RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("%d:%02d", math.floor(left / 60), left % 60), "ZPH.lg", w / 2, h / 2 + S(30), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		for i = #root.Floaters, 1, -1 do
			local f = root.Floaters[i]
			local age = RealTime() - f.t
			if age > 0.9 then
				table.remove(root.Floaters, i)
			else
				local a = 255 * (1 - age / 0.9)
				local y = f.y - age * S(110)
				draw.SimpleText(f.text, "ZPH.kb_float", f.x + 1, y + 2, Color(0, 0, 0, a * 0.5), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(f.text, "ZPH.kb_float", f.x, y, Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
	-- світіння кольору ліги за монетою малює вся сторінка: у самої монети воно обрізалося б квадратом
	page.Paint = function(pg, pw, ph)
		if not IsValid(coin) then return end
		local d = root.St
		local blocked = d and ((d.banLeft or 0) > 0 or d.captcha)
		local _, cur = K.League(d and d.earned or 0)
		local ax, ay = area:GetPos()
		local cx, cy = coin:GetPos()
		local cw = coin:GetWide()
		local gx, gy, gr = ax + cx + cw / 2, ay + cy + cw / 2, cw * 0.78
		surface.SetMaterial(soft)
		surface.SetDrawColor(cur.col.r, cur.col.g, cur.col.b, blocked and 20 or 75)
		surface.DrawTexturedRect(gx - gr, gy - gr, gr * 2, gr * 2)
	end
	coin.DoClick = function(s)
		local d = root.St
		if not d or d.captcha or (d.banLeft or 0) > 0 then return end
		if d.energy < 1 then ZPH.Notify("No energy", "Wait for it to recharge or use Boost", "err") return end
		local now = SysTime()
		if root.LastTap then root.Ivs[#root.Ivs + 1] = math.floor((now - root.LastTap) * 1000) end
		root.LastTap = now
		root.Pending = root.Pending + 1
		local gain = K.TapValue(d.tap)
		d.coins = d.coins + gain
		d.earned = (d.earned or 0) + gain
		d.energy = d.energy - 1
		local mx, my = s:CursorPos()
		local w, h = s:GetSize()
		-- нахил туди, де тапнули
		s.Tx = math.Clamp((mx - w / 2) / (w / 2), -1, 1)
		s.Ty = math.Clamp((my - h / 2) / (h / 2), -1, 1)
		s.Tilt = math.rad(16) * math.min(1, math.sqrt(s.Tx * s.Tx + s.Ty * s.Ty) + 0.3)
		s.Sc = 0.965
		root.Floaters[#root.Floaters + 1] = { x = mx, y = my, t = RealTime(), text = "+" .. K.Fmt(gain) }
	end
end

-- ===== Вкладка Mine: картки =====
local function CardLevel(d, id) return d and d.cards and d.cards[id] or 0 end

local function Locked(d, c)
	return c.req and CardLevel(d, c.req[1]) < c.req[2]
end

local function CardSheet(root, c)
	Sheet(root, {
		pic = c.img, round = true, title = c.name, text = c.desc, h = S(480),
		stat = function()
			local d = root.St
			local l = CardLevel(d, c.id)
			if l >= K.CardMax then return "Max level reached", GOLD end
			return "Profit per hour  +" .. K.Fmt(K.CardGain(c, l)) .. "   ·   level " .. l .. " → " .. (l + 1), SUB
		end,
		cost = function()
			local l = CardLevel(root.St, c.id)
			if l >= K.CardMax then return end
			return K.CardCost(c, l)
		end,
		button = function()
			local d = root.St
			local l = CardLevel(d, c.id)
			if l >= K.CardMax then return "Max level", false end
			if Locked(d, c) then
				local rc = K.CardById[c.req[1]]
				return (rc and rc.name or "") .. " lvl " .. c.req[2], false
			end
			local cost = K.CardCost(c, l)
			if not d or d.coins < cost then return "Insufficient funds", false end
			return "Go ahead", true
		end,
		go = function() root:Act("kombat_card", { id = c.id }) end,
	})
end

local function CardTile(parent, root, c)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.ZPH_Label = "card_" .. c.id
	b.Paint = function(s, w, h)
		local d = root.St
		local l = CardLevel(d, c.id)
		local locked = Locked(d, c)
		draw.RoundedBox(S(14), 0, 0, w, h, s:IsDown() and CARD2 or CARD)
		local ps = S(54)
		Pic(c.img, S(10), S(10), ps, S(12))
		local tx = S(10) + ps + S(8)
		local lines = UI.Wrap(c.name, "ZPH.kb_card", w - tx - S(6))
		for i = 1, math.min(2, #lines) do
			draw.SimpleText(lines[i], "ZPH.kb_card", tx, S(10) + (i - 1) * S(17), locked and SUB or TXT)
		end
		if locked then
			-- замкнена: картинка притемнена, замість цифр замок і умова
			draw.RoundedBox(S(12), S(10), S(10), ps, ps, Color(20, 22, 26, 170))
			UI.Icon("lock", S(10) + ps / 2, S(10) + ps / 2, S(22), TXT, S(2))
			local rc = K.CardById[c.req[1]]
			local by = h - S(30)
			surface.SetDrawColor(LINE)
			surface.DrawRect(S(10), by, w - S(20), 1)
			draw.SimpleText("Needs", "ZPH.kb_tiny", S(12), S(80), SUB)
			draw.SimpleText(UI.Trunc((rc and rc.name or "") .. " lvl " .. c.req[2], "ZPH.kb_small", w - S(24)), "ZPH.kb_small", S(12), S(96), TXT)
			draw.SimpleText("Locked", "ZPH.kb_small", S(14), by + S(15), SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end
		draw.SimpleText("Profit per hour", "ZPH.kb_tiny", tx, S(46), SUB)
		Amount(K.CardGain(c, l), "ZPH.kb_small", tx, S(64), TXT, S(13))
		-- нижня смуга: рівень | ціна
		local by = h - S(30)
		surface.SetDrawColor(LINE)
		surface.DrawRect(S(10), by, w - S(20), 1)
		surface.DrawRect(S(62), by + S(6), 1, S(18))
		draw.SimpleText("lvl " .. l, "ZPH.kb_small", S(14), by + S(15), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if l >= K.CardMax then
			draw.SimpleText("MAX", "ZPH.kb_card", S(72), by + S(15), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			local cost = K.CardCost(c, l)
			Amount(cost, "ZPH.kb_small", S(72), by + S(15), (d and d.coins >= cost) and TXT or SUB, S(14))
		end
	end
	b.DoClick = function() UI.Click() CardSheet(root, c) end
	return b
end

local function BuildMine(root, page)
	-- комбо дня
	local combo = vgui.Create("DPanel", page)
	combo:Dock(TOP)
	combo:SetTall(S(138))
	combo:DockMargin(S(14), S(14), S(14), 0)
	combo.Paint = function(s, w, h)
		local d = root.St or {}
		draw.RoundedBox(S(16), 0, 0, w, h, CARD)
		draw.SimpleText("Daily combo", "ZPH.mdb", S(14), S(20), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local resetLeft = (d.resetIn or 0) - (RealTime() - (root.StAt or RealTime()))
		draw.SimpleText(Clock(resetLeft), "ZPH.kb_small", S(14), S(40), SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local got = d.comboGot or {}
		local pillW = S(130)
		draw.RoundedBox(S(13), w - pillW - S(12), S(14), pillW, S(26), #got >= 3 and Color(40, 90, 50) or CARD2)
		Amount(#got >= 3 and "Claimed" or ("+" .. K.Fmt(K.ComboReward)), "ZPH.kb_small", w - pillW / 2 - S(12), S(27), #got >= 3 and GREEN or GOLD, S(14), TEXT_ALIGN_CENTER)
		local gap = S(10)
		local cw = (w - S(28) - gap * 2) / 3
		for i = 1, 3 do
			local x, y, ch = S(14) + (i - 1) * (cw + gap), S(56), h - S(68)
			local id = got[i]
			local c = id and K.CardById[id]
			draw.RoundedBox(S(12), x, y, cw, ch, c and Color(46, 52, 46) or CARD2)
			if c then
				local ps = math.min(cw, ch) - S(14)
				Pic(c.img, x + cw / 2 - ps / 2, y + ch / 2 - ps / 2, ps, S(10))
			else
				draw.SimpleText("?", "ZPH.xl", x + cw / 2, y + ch / 2, SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	root.MineCat = root.MineCat or "markets"
	local cats = vgui.Create("DPanel", page)
	cats:Dock(TOP)
	cats:SetTall(S(40))
	cats:DockMargin(S(14), S(12), S(14), S(4))
	cats.Paint = function(s, w, h) draw.RoundedBox(S(12), 0, 0, w, h, CARD) end
	local catBtns = {}
	for i, cat in ipairs(K.Cats) do
		local b = vgui.Create("DButton", cats)
		b:SetText("")
		b.ZPH_Label = "cat_" .. cat.id
		b.Paint = function(s, w, h)
			local on = root.MineCat == cat.id
			if on then draw.RoundedBox(S(10), S(3), S(3), w - S(6), h - S(6), CARD2) end
			draw.SimpleText(cat.name, "ZPH.kb_small", w / 2, h / 2, on and TXT or SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			UI.Click()
			root.MineCat = cat.id
			root:FillMine()
		end
		catBtns[i] = b
	end
	cats.PerformLayout = function(s, w, h)
		local bw = w / #catBtns
		for i, b in ipairs(catBtns) do
			b:SetPos((i - 1) * bw, 0)
			b:SetSize(bw, h)
		end
	end

	local scroll = UI.Scroll(page)
	scroll:Dock(FILL)
	scroll:DockMargin(S(14), S(6), S(14), 0)
	local grid = vgui.Create("DPanel", scroll)
	grid:Dock(TOP)
	grid.Paint = UI.Nop
	function root:FillMine()
		grid:Clear()
		local list = {}
		for _, c in ipairs(K.Cards) do
			if c.cat == self.MineCat then list[#list + 1] = c end
		end
		local cellH, gap = S(146), S(8)
		grid:SetTall(math.ceil(#list / 2) * (cellH + gap))
		local tiles = {}
		for _, c in ipairs(list) do tiles[#tiles + 1] = CardTile(grid, self, c) end
		grid.PerformLayout = function(s, w)
			local cw = (w - gap) / 2
			for i, t in ipairs(tiles) do
				t:SetPos(((i - 1) % 2) * (cw + gap), math.floor((i - 1) / 2) * (cellH + gap))
				t:SetSize(cw, cellH)
			end
		end
		grid:InvalidateLayout()
		scroll:InvalidateLayout()
	end
	root:FillMine()
end

-- ===== Рядок списку (Earn, Boost) =====
local function Row(parent, pic, title, sub, right, fn, label)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:Dock(TOP)
	b:SetTall(S(70))
	b:DockMargin(0, 0, 0, S(8))
	b.ZPH_Label = label
	b.Paint = function(s, w, h)
		draw.RoundedBox(S(14), 0, 0, w, h, s:IsDown() and CARD2 or CARD)
		Pic(pic, S(12), h / 2 - S(23), S(46), S(10))
		draw.SimpleText(title, "ZPH.mdb", S(70), h / 2 - S(11), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local st, col = sub()
		if istable(st) then
			Amount(st[1], "ZPH.kb_small", S(70), h / 2 + S(12), col or SUB, S(14))
		else
			draw.SimpleText(st or "", "ZPH.kb_small", S(70), h / 2 + S(12), col or SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		local r = right and right()
		if r == "check" then
			UI.Circle(w - S(28), h / 2, S(12), GREEN, 20)
			UI.Icon("check", w - S(28), h / 2, S(14), Color(0, 0, 0), S(2.5))
		elseif r == "dot" then
			UI.Circle(w - S(28), h / 2, S(5), RED, 12)
		else
			UI.Icon("forward", w - S(24), h / 2, S(16), SUB, S(2))
		end
	end
	b.DoClick = function() UI.Click() fn() end
	return b
end

local function Section(parent, text)
	local l = vgui.Create("DPanel", parent)
	l:Dock(TOP)
	l:SetTall(S(36))
	l.Paint = function(s, w, h) draw.SimpleText(text, "ZPH.mdb", 0, h / 2 + S(2), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
end

local function BuildEarn(root, page)
	local scroll = UI.Scroll(page)
	scroll:Dock(FILL)
	scroll:DockMargin(S(14), S(10), S(14), 0)
	local hero = vgui.Create("DPanel", scroll)
	hero:Dock(TOP)
	hero:SetTall(S(176))
	local soft = Material("zph/fx/soft.png", "smooth")
	hero.Paint = function(s, w, h)
		surface.SetMaterial(soft)
		surface.SetDrawColor(GOLD.r, GOLD.g, GOLD.b, 60)
		surface.DrawTexturedRect(w / 2 - S(110), S(-30), S(220), S(220))
		local bob = math.sin(RealTime() * 2) * S(4)
		Pic("zph/kombat/coin_big.png", w / 2 - S(56), S(14) + bob, S(112))
		draw.SimpleText("Earn more coins", "ZPH.xl", w / 2, S(150), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	Section(scroll, "Daily tasks")
	Row(scroll, "zph/kombat/daily_gift.png", "Daily reward", function()
		local d = root.St or {}
		return { "+" .. K.Fmt(K.DailyAmount(d.dailyNext or 1)) }, GOLD
	end, function()
		local d = root.St or {}
		return d.dailyReady and "dot" or "check"
	end, function() root:DailySheet() end, "KombatEarnDaily")
	Row(scroll, "zph/kombat/daily_combo.png", "Daily combo", function()
		local d = root.St or {}
		return { "+" .. K.Fmt(K.ComboReward) .. "  ·  " .. #(d.comboGot or {}) .. " / 3 found" }, GOLD
	end, function()
		local d = root.St or {}
		return #(d.comboGot or {}) >= 3 and "check" or nil
	end, function() root:Tab("mine") end, "KombatEarnCombo")
	Section(scroll, "Cash out")
	Row(scroll, "zph/kombat/cash_out.png", "Exchange to MDX", function()
		local d = root.St or {}
		return K.Fmt(d.rate or 1000) .. " kombats = $1  ·  " .. ZPH.Fmt(d.exToday or 0) .. " / " .. ZPH.Fmt(d.daily or 0) .. " today", SUB
	end, nil, function() ExchangeSheet(root) end, "KombatEarnExchange")
end

-- ===== Щоденна нагорода: 10 днів =====
local function DailySheet(root)
	local ov = Sheet(root, {
		pic = "zph/kombat/daily_gift.png", round = true, title = "Daily reward", h = S(560),
		text = "Come back every day. Miss a day and the streak starts again from day 1.",
		button = function()
			local d = root.St or {}
			if d.dailyReady then return "Claim", true end
			return "Come back tomorrow", false
		end,
		go = function() root:Act("kombat_daily") end,
	})
	local sh = ov:GetChildren()[1]
	local grid = vgui.Create("DPanel", sh)
	grid:SetPos(S(18), S(262))
	grid:SetSize(root:GetWide() - S(36), S(180))
	grid.Paint = function(s, w, h)
		local d = root.St or {}
		local cur = d.dailyReady and (d.dailyNext or 1) or (d.dailyStreak or 0)
		local cols, gap = 5, S(8)
		local cw = (w - gap * (cols - 1)) / cols
		local ch = (h - gap) / 2
		for i = 1, #K.DailyRewards do
			local x = ((i - 1) % cols) * (cw + gap)
			local y = math.floor((i - 1) / cols) * (ch + gap)
			local done = i < cur or (i == cur and not d.dailyReady)
			local today = i == cur and d.dailyReady
			local bg = done and Color(40, 90, 50) or (today and Color(70, 90, 170) or CARD)
			draw.RoundedBox(S(12), x, y, cw, ch, bg)
			if today then UI.Ring(x + cw / 2, y + ch / 2, math.min(cw, ch) / 2 + S(1), S(2), GOLD, 0, 360, 24) end
			draw.SimpleText("Day " .. i, "ZPH.kb_tiny", x + cw / 2, y + S(14), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			Coin(x + cw / 2, y + ch / 2 + S(2), S(22))
			draw.SimpleText(K.Fmt(K.DailyRewards[i]), "ZPH.kb_small", x + cw / 2, y + ch - S(14), done and GREEN or TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

-- ===== Вкладка Boost =====
local BOOSTERS = {
	{ kind = "tap", field = "tap", pic = "zph/kombat/boost_multitap.png", name = "Multitap", max = K.MaxLevel,
		desc = "More kombats for every tap.", gain = function(d) return "+" .. K.Fmt(K.TapValue(d.tap + 1) - K.TapValue(d.tap)) .. " per tap" end,
		cost = function(d) return K.Cost("tap", d.tap) end },
	{ kind = "energy", field = "en", pic = "zph/kombat/boost_limit.png", name = "Energy limit", max = K.MaxLevel,
		desc = "A bigger energy tank for longer tapping.", gain = function(d) return "+" .. K.MaxEnergy(d.en + 1) - K.MaxEnergy(d.en) .. " energy" end,
		cost = function(d) return K.Cost("energy", d.en) end },
	{ kind = "regen", field = "rs", pic = "zph/kombat/boost_speed.png", name = "Recharging speed", max = K.RegenMax,
		desc = "Energy comes back faster.", gain = function() return "+1.5 energy per second" end,
		cost = function(d) return K.Cost("regen", d.rs or 0) end },
}

local function BoosterSheet(root, b)
	Sheet(root, {
		pic = b.pic, round = true, title = b.name, text = b.desc, h = S(470),
		stat = function()
			local d = root.St
			if not d then return end
			local l = d[b.field] or 0
			if l >= b.max then return "Max level reached", GOLD end
			return b.gain(d) .. "   ·   level " .. l .. " → " .. (l + 1), SUB
		end,
		cost = function()
			local d = root.St
			if not d or (d[b.field] or 0) >= b.max then return end
			return b.cost(d)
		end,
		button = function()
			local d = root.St
			if not d then return "…", false end
			if (d[b.field] or 0) >= b.max then return "Max level", false end
			if d.coins < b.cost(d) then return "Insufficient funds", false end
			return "Go ahead", true
		end,
		go = function() root:Act("kombat_upgrade", { kind = b.kind }) end,
	})
end

local function BuildBoost(root, page)
	local scroll = UI.Scroll(page)
	scroll:Dock(FILL)
	scroll:DockMargin(S(14), S(10), S(14), 0)
	local top = vgui.Create("DPanel", scroll)
	top:Dock(TOP)
	top:SetTall(S(96))
	top.Paint = function(s, w, h)
		local d = root.St
		draw.SimpleText("Your balance", "ZPH.kb_small", w / 2, S(20), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		Amount(d and d.coins or 0, "ZPH.kb_bal", w / 2, S(60), TXT, S(40), TEXT_ALIGN_CENTER)
	end
	Section(scroll, "Free daily boosters")
	Row(scroll, "zph/kombat/boost_full.png", "Full energy", function()
		local d = root.St or {}
		local wait = (d.feWait or 0) - (RealTime() - (root.StAt or RealTime()))
		if (d.feLeft or 0) <= 0 then return "None left today", SUB end
		if wait > 0 then return string.format("%d/%d · ready in %d:%02d", d.feLeft, K.FullEnergyPerDay, math.floor(wait / 60), math.floor(wait % 60)), SUB end
		return d.feLeft .. "/" .. K.FullEnergyPerDay .. " available", GREEN
	end, nil, function()
		Sheet(root, {
			pic = "zph/kombat/boost_full.png", round = true, title = "Full energy", h = S(420),
			text = "Fill your energy tank right now. 6 times a day.",
			button = function()
				local d = root.St or {}
				local wait = (d.feWait or 0) - (RealTime() - (root.StAt or RealTime()))
				if (d.feLeft or 0) <= 0 then return "None left today", false end
				if wait > 0 then return string.format("Ready in %d:%02d", math.floor(wait / 60), math.floor(wait % 60)), false end
				return "Get it!", true
			end,
			go = function() root:Act("kombat_fullenergy") end,
		})
	end, "KombatFullEnergy")
	Section(scroll, "Boosters")
	for _, b in ipairs(BOOSTERS) do
		Row(scroll, b.pic, b.name, function()
			local d = root.St
			if not d then return "…" end
			local l = d[b.field] or 0
			if l >= b.max then return "Max level", GOLD end
			return { K.Fmt(b.cost(d)) .. "   ·   " .. l .. " lvl" }, TXT
		end, nil, function() BoosterSheet(root, b) end, "boost_" .. b.kind)
	end
end

-- ===== Вкладка Top: ліги й рейтинг =====
local function BuildTop(root, page)
	root.TopLeague = nil
	local head = vgui.Create("DPanel", page)
	head:Dock(TOP)
	head:SetTall(S(232))
	local soft = Material("zph/fx/soft.png", "smooth")
	head.Paint = function(s, w, h)
		local d = root.St or {}
		local myIdx = K.League(d.earned or 0)
		local idx = root.TopLeague or myIdx
		local L = K.Leagues[idx]
		surface.SetMaterial(soft)
		surface.SetDrawColor(L.col.r, L.col.g, L.col.b, 80)
		surface.DrawTexturedRect(w / 2 - S(120), S(-10), S(240), S(220))
		Pic("zph/kombat/league_" .. L.id .. ".png", w / 2 - S(70), S(8), S(140))
		draw.SimpleText(L.name .. " League", "ZPH.xl", w / 2, S(166), TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local nxt = K.Leagues[idx + 1]
		if idx == myIdx then
			local k = nxt and math.Clamp(((d.earned or 0) - L.need) / (nxt.need - L.need), 0, 1) or 1
			draw.SimpleText(nxt and (K.Fmt(d.earned or 0) .. " / " .. K.Fmt(nxt.need)) or "Top league", "ZPH.kb_small", w / 2, S(192), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.RoundedBox(S(4), S(40), S(208), w - S(80), S(8), CARD2)
			if k > 0 then draw.RoundedBox(S(4), S(40), S(208), math.max(S(8), (w - S(80)) * k), S(8), L.col) end
		else
			draw.SimpleText("From " .. K.Fmt(L.need) .. " earned", "ZPH.kb_small", w / 2, S(192), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	for _, dir in ipairs({ -1, 1 }) do
		local b = vgui.Create("DButton", head)
		b:SetText("")
		b.ZPH_Label = dir < 0 and "LeaguePrev" or "LeagueNext"
		b.PerformLayout = function(s) s:SetSize(S(44), S(44)) s:SetPos(dir < 0 and S(14) or head:GetWide() - S(58), S(64)) end
		b.Paint = function(s, w, h)
			UI.Circle(w / 2, h / 2, w / 2, s:IsDown() and CARD2 or CARD, 24)
			UI.Icon(dir < 0 and "back" or "forward", w / 2, h / 2, S(18), TXT, S(2.5))
		end
		b.DoClick = function()
			UI.Click()
			local myIdx = K.League((root.St or {}).earned or 0)
			root.TopLeague = math.Clamp((root.TopLeague or myIdx) + dir, 1, #K.Leagues)
		end
	end

	local scroll = UI.Scroll(page)
	scroll:Dock(FILL)
	scroll:DockMargin(S(14), S(8), S(14), 0)
	local list = vgui.Create("DPanel", scroll)
	list:Dock(TOP)
	list:SetTall(S(60))
	list.Paint = function(s, w, h)
		local t = root.Top
		if not t then
			draw.SimpleText("Loading…", "ZPH.sm", w / 2, S(24), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		local rowH = S(60)
		if #(t.list or {}) == 0 then
			draw.SimpleText("Nobody has earned anything yet", "ZPH.sm", w / 2, S(24), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		for i, r in ipairs(t.list or {}) do
			local y = (i - 1) * (rowH + S(6))
			draw.RoundedBox(S(14), 0, y, w, rowH, r.me and Color(46, 56, 90) or CARD)
			local medal = ({ Color(255, 204, 60), Color(200, 206, 216), Color(222, 146, 84) })[i]
			if medal then
				UI.Circle(S(24), y + rowH / 2, S(13), medal, 20)
				draw.SimpleText(i, "ZPH.kb_card", S(24), y + rowH / 2, Color(30, 30, 30), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(i, "ZPH.kb_card", S(24), y + rowH / 2, SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			UI.Avatar(S(66), y + rowH / 2, S(19), r.name)
			local li, L = K.League(r.earned)
			draw.SimpleText(UI.Trunc(r.name, "ZPH.kb_card", w - S(230)), "ZPH.kb_card", S(94), y + rowH / 2 - S(9), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Pic("zph/kombat/league_" .. L.id .. ".png", S(92), y + rowH / 2 + S(2), S(18))
			draw.SimpleText(L.name, "ZPH.kb_tiny", S(112), y + rowH / 2 + S(11), SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Amount(r.earned, "ZPH.kb_card", w - S(14), y + rowH / 2, TXT, S(16), TEXT_ALIGN_RIGHT)
		end
	end
	list.Think = function(s)
		local n = root.Top and #(root.Top.list or {}) or 0
		local want = math.max(S(60), n * (S(60) + S(6)))
		if s:GetTall() ~= want then
			s:SetTall(want)
			scroll:InvalidateLayout()
		end
	end
end

-- ===== Застосунок =====
local TABS = {
	{ id = "exchange", name = "Exchange", build = BuildExchange },
	{ id = "mine", name = "Mine", build = BuildMine },
	{ id = "earn", name = "Earn", build = BuildEarn },
	{ id = "boost", name = "Boost", build = BuildBoost },
	{ id = "top", name = "Top", build = BuildTop },
}

ZPH.RegisterApp("kombat", {
	name = "MidexKombat", icon = "swords", asset = ZPH.Cfg.MidexPhoto, c1 = Color(255, 210, 90), c2 = Color(200, 90, 20),
	build = function(root)
		Fonts()
		root.Paint = function(s, w, h)
			surface.SetDrawColor(BG)
			surface.DrawRect(0, 0, w, h)
		end
		root.Pending, root.Ivs, root.Floaters = 0, {}, {}
		root.NextFlush, root.StAt, root.LastSend = 0, RealTime(), 0

		-- запити не частіше ніж раз на 0.05 с: ядро відкидає ті, що йдуть ближче ніж 0.03 с
		function root:Act(action, data)
			local wait = 0.05 - (RealTime() - self.LastSend)
			if self.Pending > 0 and action ~= "kombat_tap" then self:Flush() wait = 0.06 end
			if wait > 0 then
				self.LastSend = RealTime() + wait
				timer.Simple(wait, function() if IsValid(self) then ZPH.Send(action, data) end end)
				return
			end
			self.LastSend = RealTime()
			ZPH.Send(action, data)
		end

		-- шапка: гравець і ліга зліва, прибуток за годину справа
		local head = vgui.Create("DPanel", root)
		head:Dock(TOP)
		head:SetTall(S(60))
		head:DockMargin(S(14), S(4), S(14), S(8))
		head.Paint = function(s, w, h)
			local d = root.St
			local nick = LocalPlayer():Nick()
			UI.Avatar(S(20), h / 2, S(19), nick)
			draw.SimpleText(UI.Trunc(nick, "ZPH.kb_card", w * 0.42), "ZPH.kb_card", S(48), h / 2 - S(10), TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local _, L = K.League(d and d.earned or 0)
			Pic("zph/kombat/league_" .. L.id .. ".png", S(46), h / 2 + S(2), S(18))
			draw.SimpleText(L.name, "ZPH.kb_tiny", S(66), h / 2 + S(11), SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			-- прибуток за годину
			local pw = S(150)
			draw.RoundedBox(S(14), w - pw, S(6), pw, h - S(12), CARD)
			draw.SimpleText("Profit per hour", "ZPH.kb_tiny", w - pw / 2, S(19), SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			Amount("+" .. K.Fmt(d and d.perHour or 0), "ZPH.kb_card", w - pw / 2, h - S(20), TXT, S(15), TEXT_ALIGN_CENTER)
		end

		-- нижня навігація
		local nav = vgui.Create("DPanel", root)
		nav:Dock(BOTTOM)
		nav:SetTall(S(64))
		nav:DockMargin(S(10), S(6), S(10), S(4))
		nav.Paint = function(s, w, h) draw.RoundedBox(S(18), 0, 0, w, h, Color(24, 26, 30)) end
		local navBtns = {}
		for i, t in ipairs(TABS) do
			local b = vgui.Create("DButton", nav)
			b:SetText("")
			b.ZPH_Label = "tab_" .. t.id
			b.Paint = function(s, w, h)
				local on = root.TabId == t.id
				if on then draw.RoundedBox(S(14), S(3), S(4), w - S(6), h - S(8), CARD) end
				Tint("zph/kombat/tab_" .. t.id .. ".png", w / 2 - S(12), S(11), S(24), on and TXT or SUB)
				draw.SimpleText(t.name, "ZPH.kb_tiny", w / 2, h - S(15), on and TXT or SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if t.id == "earn" and root.St and root.St.dailyReady then UI.Circle(w / 2 + S(14), S(12), S(4), RED, 12) end
			end
			b.DoClick = function() UI.Click() root:Tab(t.id) end
			navBtns[i] = b
		end
		nav.PerformLayout = function(s, w, h)
			local bw = w / #navBtns
			for i, b in ipairs(navBtns) do
				b:SetPos((i - 1) * bw, 0)
				b:SetSize(bw, h)
			end
		end

		-- аркуш із золотим краєм, на ньому вкладки
		local sheet = vgui.Create("DPanel", root)
		sheet:Dock(FILL)
		sheet.Paint = function(s, w, h) GoldEdge(w, h, S(30)) end
		root.Pages = {}
		function root:Tab(id)
			if self.TabId == id then return end
			if IsValid(self.SheetPnl) then self.SheetPnl:Remove() end
			self.TabId = id
			for pid, p in pairs(self.Pages) do p:SetVisible(pid == id) end
			if not self.Pages[id] then
				local p = vgui.Create("DPanel", sheet)
				p:Dock(FILL)
				p.Paint = UI.Nop
				for _, t in ipairs(TABS) do
					if t.id == id then t.build(self, p) end
				end
				self.Pages[id] = p
			end
			if id == "top" then self:Act("kombat_top") end
		end
		root.DailySheet = DailySheet

		function root:Flush()
			if self.Pending < 1 then return end
			self.LastSend = RealTime()
			ZPH.Send("kombat_tap", { n = self.Pending, iv = self.Ivs })
			self.Pending, self.Ivs = 0, {}
		end

		root.Think = function(s)
			local d = s.St
			if d then
				local dt = FrameTime()
				if (d.banLeft or 0) > 0 and RealTime() >= (s.BanEnds or 0) then d.banLeft = 0 end
				d.energy = math.min(d.maxEnergy, d.energy + d.regen * dt)
				s.PassiveAcc = (s.PassiveAcc or 0) + (d.perHour or 0) / 3600 * dt
				if s.PassiveAcc >= 1 then
					local add = math.floor(s.PassiveAcc)
					d.coins = d.coins + add
					d.earned = (d.earned or 0) + add
					s.PassiveAcc = s.PassiveAcc % 1
				end
			end
			if RealTime() >= s.NextFlush then
				s.NextFlush = RealTime() + 0.25
				if s.Pending > 0 and RealTime() - s.LastSend > 0.05 then
					s:Flush()
					return
				end
			end
			-- перерва в тапах: наступний інтервал не рахуємо (інакше пауза зіпсує статистику)
			if s.LastTap and SysTime() - s.LastTap > 2 then s.LastTap = nil end
			if (s.NextPoll or 0) < CurTime() then
				s.NextPoll = CurTime() + 20
				if s.Pending < 1 then s:Act("kombat_get") end
			end
		end

		function root:OnClose()
			self:Flush()
		end

		function root:OnData(action, d)
			if action == "kombat" then
				self.St = table.Copy(d)
				self.StAt = RealTime()
				self.BanEnds = RealTime() + (d.banLeft or 0)
				if d.captcha then
					if not IsValid(self.Captcha) then CaptchaOverlay(self, d.captcha) end
				elseif IsValid(self.Captcha) then
					self.Captcha:Remove()
				end
			elseif action == "kombat_t" and self.St then
				local gain = K.TapValue(self.St.tap)
				self.St.coins = d.coins + self.Pending * gain
				self.St.energy = d.energy - self.Pending
			elseif action == "kombat_top" then
				self.Top = d
			end
		end

		root:Tab("exchange")
		ZPH.Send("kombat_get")
	end,
})

