-- oink.industries
-- lua source: lua/zph/cl_app_stocks.lua
-- Жекіч Phone: застосунок "Stocks" - акції Upgrader, Shop і Market
-- Усі панелі малюють живі дані з ZPH.Data.stocks у Paint, тому оновлення курсу
-- не перебудовує екран і не збиває введену кількість акцій.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local SC = ZPH.StockCfg

local BG = C.bg
local CARD = C.card
local CARD2 = C.card2

local function D() return ZPH.Data.stocks or { list = {}, hold = {} } end

local function Entry(id)
	for _, e in ipairs(D().list or {}) do
		if e.id == id then return e end
	end
end

local EMPTY_HOLD = { shares = 0, cost = 0, pending = 0, fresh = 0, freshLeft = 0, eff = 0 }
local function HoldOf(id)
	return (D().hold or {})[id] or EMPTY_HOLD
end

local function Price(id)
	local e = Entry(id)
	return e and tonumber(e.price) or 0
end

-- зміна у % відносно першої точки графіка
local function Change(e)
	if not e or not e.hist or not e.hist[1] or e.hist[1] <= 0 then return 0 end
	return (e.price - e.hist[1]) / e.hist[1] * 100
end

local function ChangeText(p)
	return (p >= 0 and "+" or "") .. string.format("%.2f%%", p)
end

local function Points(e)
	local pts = {}
	for i, v in ipairs(e and e.hist or {}) do pts[i] = v end
	if e then pts[#pts + 1] = e.price end
	return pts
end

local function Minutes(sec)
	sec = math.max(0, math.floor(sec or 0))
	if sec >= 60 then return math.ceil(sec / 60) .. "m" end
	return sec .. "s"
end

local function Money()
	local ply = LocalPlayer()
	return IsValid(ply) and ZPH.GetNetMoney(ply, "ZPH_Money") or 0
end

local function DrawChart(x, y, w, h, points, col)
	if #points < 2 then
		draw.SimpleText("Chart appears after the first market update", "ZPH.xs", x + w / 2, y + h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end
	local lo, hi = math.huge, -math.huge
	for _, p in ipairs(points) do lo = math.min(lo, p) hi = math.max(hi, p) end
	if hi - lo < hi * 1e-4 then hi = lo + math.max(lo * 0.01, 0.01) end
	local function P(i)
		return x + (i - 1) / (#points - 1) * w, y + h - (points[i] - lo) / (hi - lo) * h
	end
	draw.NoTexture()
	for i = 1, #points - 1 do
		local x1, y1 = P(i)
		local x2, y2 = P(i + 1)
		surface.SetDrawColor(col.r, col.g, col.b, 30)
		UI.PolyAny({ { x = x1, y = y1 }, { x = x2, y = y2 }, { x = x2, y = y + h }, { x = x1, y = y + h } })
	end
	for i = 1, #points - 1 do
		local x1, y1 = P(i)
		local x2, y2 = P(i + 1)
		UI.Line(x1, y1, x2, y2, S(2), col)
	end
	local lx, ly = P(#points)
	UI.Circle(lx, ly, S(4), col, 14)
	UI.Circle(lx, ly, S(2), color_white, 10)
	draw.SimpleText(ZPH.FmtPrice(hi), "ZPH.xs", x, y - S(2), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(ZPH.FmtPrice(lo), "ZPH.xs", x, y + h + S(2), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function Spark(x, y, w, h, points, col)
	if #points < 2 then return end
	local lo, hi = math.huge, -math.huge
	for _, p in ipairs(points) do lo = math.min(lo, p) hi = math.max(hi, p) end
	if hi - lo < hi * 1e-4 then hi = lo + math.max(lo * 0.01, 0.01) end
	for i = 1, #points - 1 do
		UI.Line(x + (i - 1) / (#points - 1) * w, y + h - (points[i] - lo) / (hi - lo) * h,
			x + i / (#points - 1) * w, y + h - (points[i + 1] - lo) / (hi - lo) * h, S(1.5), col)
	end
end

local function Badge(c, cx, cy, size)
	draw.RoundedBox(S(10), cx - size / 2, cy - size / 2, size, size, c.color)
	draw.SimpleText(string.sub(c.ticker, 1, 1), "ZPH.lg", cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Card(parent, h, mb)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(h)
	p:DockMargin(0, 0, S(4), mb or S(8))
	return p
end

local function Title(parent, text)
	local l = UI.Label(parent, text, "ZPH.mdb", C.text)
	l:Dock(TOP)
	l:SetTall(S(32))
	l:DockMargin(S(4), S(2), 0, S(2))
	return l
end

local function TextCard(parent, lines)
	local font = "ZPH.xs"
	local card = Card(parent, S(40))
	card.Paint = function(s, w, h)
		draw.RoundedBox(S(16), 0, 0, w, h, CARD)
		local y = S(12)
		for _, text in ipairs(lines) do
			UI.Circle(S(16), y + S(7), S(2), C.sub, 8)
			for _, line in ipairs(UI.Wrap(text, font, w - S(36))) do
				draw.SimpleText(line, font, S(26), y, C.sub)
				y = y + S(15)
			end
			y = y + S(5)
		end
		local want = y + S(6)
		if math.abs(h - want) > 1 then s:SetTall(want) end
	end
	return card
end

-- ===== Список компаній =====
local function BuildList(root, body)
	local scroll = UI.Scroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(S(12), S(8), S(8), S(6))

	local hero = Card(scroll, S(152), S(10))
	hero.Paint = function(s, w, h)
		draw.RoundedBox(S(18), 0, 0, w, h, CARD)
		
		local value, cost, pending = 0, 0, 0
		for _, c in ipairs(SC.Companies) do
			local hd = HoldOf(c.id)
			value = value + hd.shares * Price(c.id)
			cost = cost + hd.cost
			pending = pending + hd.pending
		end
		draw.SimpleText("Portfolio", "ZPH.sm", S(14), S(12), C.sub)
		draw.SimpleText(UI.Trunc(ZPH.Fmt(value), "ZPH.num", w - S(28)), "ZPH.num", S(14), S(28), C.text)
		local pl = value - cost
		if cost > 0 then
			local plPct = pl / cost * 100
			draw.SimpleText((pl >= 0 and "+" or "-") .. ZPH.Fmt(math.abs(pl)) .. "  (" .. ChangeText(plPct) .. ")", "ZPH.sm", S(14), S(78), pl >= 0 and C.green or C.red)
		else
			draw.SimpleText("Buy shares to get perks and dividends", "ZPH.sm", S(14), S(78), C.sub)
		end
		surface.SetDrawColor(255, 255, 255, 16)
		surface.DrawRect(S(14), h - S(46), w - S(28), 1)
		draw.SimpleText("Dividends", "ZPH.xs", S(14), h - S(36), C.sub)
		draw.SimpleText(ZPH.Fmt(pending), "ZPH.mdb", S(14), h - S(22), pending > 0 and Color(255, 204, 0) or C.text)
	end
	local collect = UI.Button(hero, "Collect", function() ZPH.Send("stocks_collect") end, C.green, "ZPH.sm")
	collect.PerformLayout = function(s) s:SetSize(S(116), S(42)) s:SetPos(hero:GetWide() - S(128), hero:GetTall() - S(50)) end
	collect.Think = function(s)
		local pending = 0
		for _, c in ipairs(SC.Companies) do pending = pending + HoldOf(c.id).pending end
		s:SetEnabled(pending > 0)
	end

	Title(scroll, "Companies")
	for _, c in ipairs(SC.Companies) do
		local company = c
		local row = vgui.Create("DButton", scroll)
		row:SetText("")
		row:Dock(TOP)
		row:SetTall(S(78))
		row:DockMargin(0, 0, S(4), S(6))
		row.Hov = 0
		row.Paint = function(s, w, h)
			local e = Entry(company.id)
			local hd = HoldOf(company.id)
			-- рядок як в Акціях iOS: тікер і назва, міні-графік, ціна і кольорова пігулка зі зміною
			if s:IsDown() then
				surface.SetDrawColor(C.fill)
				surface.DrawRect(0, 0, w, h)
			end
			surface.SetDrawColor(C.line)
			surface.DrawRect(S(4), h - 1, w - S(8), 1)
			draw.SimpleText(company.ticker, "ZPH.bold", S(4), S(10), C.text)
			draw.SimpleText(UI.Trunc(company.name .. (hd.shares > 0 and ("  ·  " .. string.Comma(hd.shares)) or ""), "ZPH.xs", w * 0.42), "ZPH.xs", S(4), S(34), C.sub)
			if not e then
				draw.SimpleText("Loading…", "ZPH.sm", w - S(4), S(14), C.sub, TEXT_ALIGN_RIGHT)
				return
			end
			local ch = Change(e)
			local col = ch >= 0 and C.green or C.red
			Spark(w * 0.46, S(14), w * 0.22, S(30), Points(e), col)
			draw.SimpleText(ZPH.FmtPrice(e.price), "ZPH.med", w - S(4), S(8), C.text, TEXT_ALIGN_RIGHT)
			local pill = ChangeText(ch)
			surface.SetFont("ZPH.xs")
			local pw = math.max(S(64), surface.GetTextSize(pill) + S(12))
			draw.RoundedBox(S(5), w - S(4) - pw, S(32), pw, S(22), col)
			draw.SimpleText(pill, "ZPH.xs", w - S(4) - S(6), S(43), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			local _, tier = ZPH.StockTier(hd.eff)
			if tier then
				draw.SimpleText(tier.name .. " · " .. ZPH.StockPerkText(company, tier.pct), "ZPH.xs", S(12), h - S(10), tier.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			else
				local first = SC.Tiers[1]
				draw.SimpleText("Hold " .. first.shares .. "+ shares: " .. ZPH.StockPerkText(company, first.pct), "ZPH.xs", S(12), h - S(10), Color(120, 126, 140), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end
		end
		row.DoClick = function()
			UI.Click()
			root.Sel = company.id
			root:Rebuild()
		end
	end

	Title(scroll, "How it works")
	TextCard(scroll, {
		"Prices go up when people buy in Shop and Market or bet in Upgrader, and slowly go down when nobody buys.",
		"Hold shares to get perks: discounts in Shop and Market, cashback on lost Upgrader bets.",
		SC.DividendPct .. "% of every company's revenue is paid to its shareholders as dividends.",
		"New shares give perks after " .. SC.HoldMinutes .. " minutes. Selling has a " .. SC.SellFee .. "% fee.",
	})
end

-- ===== Сторінка компанії =====
local function BuildDetail(root, body, id)
	local company = ZPH.StockCompany(id)
	if not company then root.Sel = nil return BuildList(root, body) end
	local scroll = UI.Scroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(S(12), S(8), S(8), S(6))

	local chart = Card(scroll, S(272), S(8))
	chart.Paint = function(s, w, h)
		draw.RoundedBox(S(18), 0, 0, w, h, CARD)
		local e = Entry(id)
		Badge(company, S(32), S(32), S(40))
		draw.SimpleText(company.name, "ZPH.mdb", S(62), S(14), C.text)
		draw.SimpleText(company.ticker .. " · " .. (company.perk == "cashback" and "Upgrader" or (id == "market" and "Market" or "Shop")), "ZPH.xs", S(62), S(36), C.sub)
		if not e then return end
		local ch = Change(e)
		local col = ch >= 0 and C.green or C.red
		draw.SimpleText(ZPH.FmtPrice(e.price), "ZPH.num", S(14), S(58), C.text)
		draw.SimpleText(ChangeText(ch) .. "  ·  last " .. math.max(1, #(e.hist or {}) - 1) .. " min", "ZPH.sm", S(14), S(106), col)
		DrawChart(S(14), S(150), w - S(28), h - S(172), Points(e), col)
	end

	local stats = Card(scroll, S(70), S(8))
	stats.Paint = function(s, w, h)
		draw.RoundedBox(S(16), 0, 0, w, h, CARD)
		local e = Entry(id) or {}
		local half = w / 2
		draw.SimpleText("Revenue last min", "ZPH.xs", S(14), S(12), C.sub)
		draw.SimpleText(ZPH.Fmt(e.lastRev or 0), "ZPH.mdb", S(14), S(30), C.text)
		draw.SimpleText("Next update", "ZPH.xs", half + S(6), S(12), C.sub)
		local left = math.max(0, (root.NextTickAt or CurTime()) - CurTime())
		draw.SimpleText(Minutes(left) .. "  ·  now " .. ZPH.Fmt(e.rev or 0), "ZPH.mdb", half + S(6), S(30), C.text)
	end

	local pos = Card(scroll, S(112), S(8))
	pos.Paint = function(s, w, h)
		draw.RoundedBox(S(16), 0, 0, w, h, CARD)
		local hd = HoldOf(id)
		local price = Price(id)
		draw.SimpleText("Your position", "ZPH.sm", S(14), S(12), C.sub)
		draw.SimpleText(string.Comma(hd.shares) .. " shares", "ZPH.lg", S(14), S(28), C.text)
		local value = hd.shares * price
		draw.SimpleText(ZPH.Fmt(value), "ZPH.lg", w - S(14), S(28), C.text, TEXT_ALIGN_RIGHT)
		if hd.shares > 0 then
			local avg = hd.cost / hd.shares
			local pl = value - hd.cost
			draw.SimpleText("Avg " .. ZPH.FmtPrice(avg), "ZPH.xs", S(14), S(58), C.sub)
			draw.SimpleText((pl >= 0 and "+" or "-") .. ZPH.Fmt(math.abs(pl)), "ZPH.sm", w - S(14), S(58), pl >= 0 and C.green or C.red, TEXT_ALIGN_RIGHT)
		else
			draw.SimpleText("You have no " .. company.ticker .. " yet", "ZPH.xs", S(14), S(58), C.sub)
		end
		if hd.fresh > 0 and hd.freshLeft > 0 then
			draw.SimpleText(hd.fresh .. " new shares count for perks in " .. Minutes(hd.freshLeft), "ZPH.xs", S(14), h - S(14), Color(255, 196, 64), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		elseif hd.pending > 0 then
			draw.SimpleText("Dividends waiting: " .. ZPH.Fmt(hd.pending), "ZPH.xs", S(14), h - S(14), Color(255, 204, 0), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end

	-- ===== Купівля / продаж =====
	local trade = Card(scroll, S(186), S(8))
	trade.Paint = function(s, w, h)
		draw.RoundedBox(S(16), 0, 0, w, h, CARD)
		draw.SimpleText("Trade", "ZPH.sm", S(14), S(12), C.sub)
		draw.SimpleText("Wallet " .. ZPH.Fmt(Money()), "ZPH.xs", w - S(14), S(12), C.sub, TEXT_ALIGN_RIGHT)
		local n = math.Clamp(math.floor(tonumber(s.Amount and s.Amount:GetText() or "") or 0), 0, SC.MaxTrade)
		local price = Price(id)
		if n > 0 and price > 0 then
			local hd = HoldOf(id)
			draw.SimpleText("Buy: " .. ZPH.Fmt(ZPH.StockBuyCost(price, n)), "ZPH.sm", S(14), S(106), C.green)
			local sellText = n <= hd.shares and ("Sell: " .. ZPH.Fmt(ZPH.StockSellValue(price, n))) or "Sell: not enough shares"
			draw.SimpleText(sellText, "ZPH.sm", w - S(14), S(106), n <= hd.shares and C.red or C.sub, TEXT_ALIGN_RIGHT)
		else
			draw.SimpleText("Max " .. SC.MaxTrade .. " shares per trade", "ZPH.xs", S(14), S(108), C.sub)
		end
	end
	local amount = UI.Entry(trade, "Shares", true)
	amount:SetText("10")
	trade.Amount = amount
	amount.PerformLayout = function(s) s:SetPos(S(14), S(32)) s:SetSize(trade:GetWide() * 0.36, S(36)) end

	local quick = { { "1", 1 }, { "10", 10 }, { "100", 100 }, { "All", -1 } }
	for i, q in ipairs(quick) do
		local label, value = q[1], q[2]
		local b = UI.Button(trade, label, function()
			local n = value
			if n < 0 then n = math.min(SC.MaxTrade, HoldOf(id).shares) end
			amount:SetText(tostring(math.max(0, n)))
		end, CARD2, "ZPH.sm")
		b.PerformLayout = function(s)
			local x0 = S(14) + trade:GetWide() * 0.36 + S(8)
			local bw = (trade:GetWide() - x0 - S(14) - S(6) * 3) / 4
			s:SetSize(bw, S(36))
			s:SetPos(x0 + (i - 1) * (bw + S(6)), S(32))
		end
	end
	local function ReadN()
		return math.floor(tonumber(amount:GetText() or "") or 0)
	end
	local buy = UI.Button(trade, "Buy", function()
		local n = ReadN()
		if n < 1 then ZPH.Notify("Enter how many shares", "", "err") return end
		ZPH.Send("stocks_buy", { id = id, n = n })
	end, C.green, "ZPH.mdb")
	buy.PerformLayout = function(s) s:SetSize((trade:GetWide() - S(34)) / 2, S(42)) s:SetPos(S(14), S(132)) end
	local sell = UI.Button(trade, "Sell", function()
		local n = ReadN()
		if n < 1 then ZPH.Notify("Enter how many shares", "", "err") return end
		ZPH.Send("stocks_sell", { id = id, n = n })
	end, C.red, "ZPH.mdb")
	sell.PerformLayout = function(s) s:SetSize((trade:GetWide() - S(34)) / 2, S(42)) s:SetPos(S(20) + (trade:GetWide() - S(34)) / 2, S(132)) end

	-- ===== Бонуси акціонерів =====
	Title(scroll, "Shareholder perks")
	for i, t in ipairs(SC.Tiers) do
		local tier, idx = t, i
		local row = Card(scroll, S(50), S(5))
		row.Paint = function(s, w, h)
			local hd = HoldOf(id)
			local cur = ZPH.StockTier(hd.eff)
			local on = cur >= idx
			draw.RoundedBox(S(14), 0, 0, w, h, on and Color(tier.color.r * 0.22, tier.color.g * 0.22, tier.color.b * 0.22) or CARD)
			if cur == idx then
				surface.SetDrawColor(tier.color.r, tier.color.g, tier.color.b, 160)
				surface.DrawOutlinedRect(0, 0, w, h, 1)
			end
			UI.Circle(S(22), h / 2, S(9), on and tier.color or Color(70, 74, 86), 18)
			if on then UI.Icon("check", S(22), h / 2, S(11), Color(20, 22, 28), S(2)) end
			draw.SimpleText(tier.name .. " · " .. tier.shares .. "+ shares", "ZPH.sm", S(40), S(8), on and C.text or C.sub)
			draw.SimpleText(ZPH.StockPerkText(company, tier.pct), "ZPH.xs", S(40), h - S(8), on and tier.color or C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			if not on then
				local need = tier.shares - hd.eff
				draw.SimpleText("+" .. string.Comma(need), "ZPH.sm", w - S(14), h / 2, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end
	local open = UI.Button(scroll, "Open " .. (company.perk == "cashback" and "Upgrader" or (id == "market" and "Market" or "Shop")), function()
		ZPH.OpenApp(company.app)
	end, CARD2, "ZPH.md")
	open:Dock(TOP)
	open:SetTall(S(44))
	open:DockMargin(0, S(6), S(4), S(10))
end

ZPH.RegisterApp("stocks", {
	name = "Stocks", icon = "stocks", asset = "", c1 = Color(52, 199, 89), c2 = Color(14, 58, 34),
	build = function(root)
		root.Paint = function(s, w, h) surface.SetDrawColor(BG) surface.DrawRect(0, 0, w, h) end
		local top = UI.TopBar(root, "Stocks")
		local header = UI.Header(root, "Stocks", function()
			root.Sel = nil
			root:Rebuild()
		end)
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		function root:Rebuild()
			if not IsValid(body) then return end
			body:Clear()
			local c = self.Sel and ZPH.StockCompany(self.Sel)
			header.Title = c and c.ticker or "Stocks"
			-- великий заголовок у списку, стрілка назад на сторінці компанії
			top:SetVisible(not c)
			header:SetVisible(c ~= nil)
			self:InvalidateLayout(true)
			if c then BuildDetail(self, body, self.Sel) else BuildList(self, body) end
		end

		-- свайп вправо на сторінці компанії = назад до списку
		function root:OnSwipe(dir)
			if dir == "right" and self.Sel then
				UI.Click()
				self.Sel = nil
				self:Rebuild()
				return true
			end
		end

		function root:OnData(action, data)
			if action == "stocks" and data then self.NextTickAt = CurTime() + (tonumber(data.nextTick) or SC.TickSeconds) end
		end

		root.NextPoll = CurTime() + 20
		root.Think = function(s)
			if CurTime() >= s.NextPoll then
				s.NextPoll = CurTime() + 20
				ZPH.Send("stocks_get")
			end
		end
		ZPH.Send("stocks_get")
		root:Rebuild()
	end,
})

