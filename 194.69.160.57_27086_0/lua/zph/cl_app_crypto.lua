-- oink.industries
-- lua source: lua/zph/cl_app_crypto.lua
-- Trust Wallet: Home / Market / Futures і окремий екран монети. Логіка та сама, що й у старому Crypto.
-- Курси приходять з crypto_market (основні монети + мемкоїни), гаманець - з crypto.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local CFG = ZPH.Cfg

local UNIT = 10000
-- Фірмові кольори: синій у світлій темі, бірюзовий у темній. Об'єкт один, тож кнопки змінюються разом із темою.
local TW = Color(5, 0, 255)
local PURPLE = TW
local VIOLET = Color(142, 142, 147)
local GOLD = Color(255, 149, 0)

local function SyncAccent()
	local dark = UI.ThemeName() == "dark"
	TW.r, TW.g, TW.b = dark and 72 or 5, dark and 255 or 0, dark and 145 or 255
end

local COINDEF = {}
for _, def in ipairs(CFG.CryptoCoins or {}) do COINDEF[def.ticker] = def end

-- сервер відкидає запити частіше ніж раз на 0.03 с, тому кілька запитів підряд рознесені в часі
local function SendSoon(delay, action, data)
	if delay <= 0 then ZPH.Send(action, data) return end
	timer.Simple(delay, function() ZPH.Send(action, data) end)
end

local function D() return ZPH.Data.crypto or {} end
local function M() return ZPH.Data.crypto_market or {} end

local function FindCoin(ticker)
	local m = M()
	for _, e in ipairs(m.main or {}) do if e.ticker == ticker then return e end end
	for _, e in ipairs(m.meme or {}) do if e.ticker == ticker then return e end end
end

local function Price(ticker)
	local e = FindCoin(ticker)
	return e and e.price or 0
end

local function Held(ticker)
	for _, h in ipairs(D().holdings or {}) do
		if h.coin == ticker then return h.units end
	end
	return 0
end

local function CoinColor(e)
	if not e then return PURPLE end
	if e.kind == "meme" then return (CFG.MemeColors or {})[e.color or 1] or PURPLE end
	local def = COINDEF[e.ticker]
	return def and def.col or PURPLE
end

local function Usd(ticker, units) return math.floor((units or 0) / UNIT * Price(ticker)) end

local function Pill(text, x, y, col, alignRight)
	surface.SetFont("ZPH.xs")
	local pw = surface.GetTextSize(text) + S(14)
	local px = alignRight and (x - pw) or x
	draw.RoundedBox(S(9), px, y, pw, S(20), Color(col.r, col.g, col.b, 45))
	draw.SimpleText(text, "ZPH.xs", px + pw / 2, y + S(10), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return pw
end

local function ChangeText(change)
	return string.format("%s%.2f%%", change >= 0 and "+" or "", change)
end

-- ===== Картинки монет за посиланням (cl_images.lua) =====
local function RemoteMat(url)
	return ZPH.RemoteMaterial(url)
end

-- фото монети: посилання з інтернету або матеріал з аддона (фото Мідекса)
local function CoinMat(img)
	if not isstring(img) or img == "" then return end
	if string.match(string.lower(img), "^https?://") then return RemoteMat(img) end
	return UI.Photo(img)
end

local function CoinIcon(e, x, y, r)
	local col = CoinColor(e)
	UI.Circle(x, y, r, col, 32)
	local mat = e and CoinMat(e.image)
	if mat then
		UI.TexCircle(x, y, r - math.max(1, S(1.5)), mat, 32)
		return
	end
	if e and e.kind == "meme" then
		UI.Icon(e.icon or "coin", x, y, r * 1.05, color_white, math.max(2, r * 0.14))
		return
	end
	local ticker = e and e.ticker or "?"
	local label = utf8.len(ticker) and string.sub(ticker, 1, r >= S(18) and 3 or 1) or "?"
	draw.SimpleText(label, r >= S(18) and "ZPH.xs" or "ZPH.sm", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- "12.5" -> 125000 units без похибок float
local function ParseCoins(text)
	text = tostring(text or "")
	local whole, frac = string.match(text, "^(%d*)%.?(%d*)$")
	if not whole then return 0 end
	frac = string.sub(frac .. "0000", 1, 4)
	return (tonumber(whole) or 0) * UNIT + (tonumber(frac) or 0)
end

local function UnitsToInput(units)
	local whole = math.floor(units / UNIT)
	local frac = units % UNIT
	if frac == 0 then return string.format("%.0f", whole) end
	return string.format("%.0f", whole) .. "." .. string.gsub(string.format("%04d", frac), "0+$", "")
end

-- ===== Спільні елементи модалок =====
local function Field(parent, title, getValue, isActive, onClick)
	local f = vgui.Create("DButton", parent)
	f:SetText("")
	f:Dock(TOP)
	f:SetTall(S(58))
	f:DockMargin(0, 0, 0, S(6))
	f.Paint = function(s, w, h)
		local active = isActive and isActive()
		-- модалка має колір C.card: неактивне поле напівпрозоре, щоб не зливалося з нею
		draw.RoundedBox(S(12), 0, 0, w, h, active and C.card2 or Color(C.card2.r, C.card2.g, C.card2.b, 110))
		if active then draw.RoundedBox(S(2), S(6), h / 2 - S(10), S(3), S(20), PURPLE) end
		draw.SimpleText(isfunction(title) and title() or title, "ZPH.xs", S(14), S(8), C.sub)
		local value, col = getValue()
		draw.SimpleText(UI.Trunc(value, "ZPH.mdb", w - S(28)), "ZPH.mdb", S(14), h - S(7), col or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
	f.DoClick = function()
		UI.Click()
		if onClick then onClick() end
	end
	return f
end

local function Keypad(parent, allowDot, onKey)
	local keypad = vgui.Create("DPanel", parent)
	keypad:Dock(TOP)
	keypad:SetTall(S(4 * 32 + 3 * 5))
	keypad:DockMargin(0, 0, 0, S(8))
	keypad.Paint = UI.Nop
	local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", allowDot and "." or "C", "0", "←" }
	local gap, keyH = S(5), S(32)
	local keyW = (parent:GetWide() - gap * 2) / 3
	for i, key in ipairs(keys) do
		local k = key
		local b = UI.Button(keypad, k, function() onKey(k) end, (k == "C" or k == "←" or k == ".") and C.fill or C.card2, "ZPH.md")
		b.Radius = S(10)
		b:SetPos(((i - 1) % 3) * (keyW + gap), math.floor((i - 1) / 3) * (keyH + gap))
		b:SetSize(keyW, keyH)
	end
	return keypad
end

local function EditValue(value, key, allowDot, maxLen)
	if key == "C" then return "" end
	if key == "←" then return string.sub(value, 1, math.max(0, #value - 1)) end
	if key == "." then
		if not allowDot or string.find(value, ".", 1, true) then return value end
		return (value == "" and "0" or value) .. "."
	end
	if #value >= (maxLen or 12) then return value end
	local dot = string.find(value, ".", 1, true)
	if dot and #value - dot >= 4 then return value end
	if value == "0" then return key end
	return value .. key
end

local function QuickRow(parent, items, tall)
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:SetTall(tall or S(30))
	row:DockMargin(0, 0, 0, S(8))
	row.Paint = UI.Nop
	local gap = S(5)
	local bw = (parent:GetWide() - gap * (#items - 1)) / #items
	local buttons = {}
	for i, it in ipairs(items) do
		local b = UI.Button(row, it[1], it[2], it[3] or C.card2, it[4] or "ZPH.xs")
		b.Radius = S(10)
		b:SetPos((i - 1) * (bw + gap), 0)
		b:SetSize(bw, tall or S(30))
		buttons[i] = b
	end
	return row, buttons
end

local function Confirm(title, text, button, col, fn)
	local m = UI.Modal(ZPH.Screen, title, S(240))
	local b = m.Body
	local lbl = vgui.Create("DPanel", b)
	lbl:Dock(FILL)
	lbl.Paint = function(s, w, h)
		for i, l in ipairs(UI.Wrap(text, "ZPH.md", w)) do
			draw.SimpleText(l, "ZPH.md", 0, (i - 1) * S(22), C.text)
		end
	end
	local go = UI.Button(b, button, function() fn() m:Close() end, col)
	go:Dock(BOTTOM)
	go:SetTall(S(44))
end

-- вибір монети зі списку
local function CoinPicker(title, filter, onPick)
	local m = UI.Modal(ZPH.Screen, title, S(640))
	local list = UI.Scroll(m.Body)
	list:Dock(FILL)
	local all = {}
	for _, e in ipairs(M().main or {}) do all[#all + 1] = e end
	for _, e in ipairs(M().meme or {}) do all[#all + 1] = e end
	for _, coin in ipairs(all) do
		if not filter or filter(coin) then
			local e = coin
			local row = vgui.Create("DButton", list)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(50))
			row:DockMargin(0, 0, 0, S(5))
			row.Hov = 0
			row.Paint = function(s, w, h)
				s.Hov = Lerp(FrameTime() * 12, s.Hov, s:IsHovered() and 1 or 0)
				draw.RoundedBox(S(12), 0, 0, w, h, Color(C.card.r + 12 * s.Hov, C.card.g + 12 * s.Hov, C.card.b + 16 * s.Hov))
				CoinIcon(e, S(25), h / 2, S(16))
				draw.SimpleText(UI.Trunc(e.name, "ZPH.md", w * 0.5), "ZPH.md", S(50), S(8), C.text)
				draw.SimpleText(e.ticker, "ZPH.xs", S(50), h - S(8), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
				draw.SimpleText(ZPH.FmtPrice(e.price), "ZPH.sm", w - S(12), h / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			row.DoClick = function()
				UI.Click()
				m:Close()
				onPick(e)
			end
		end
	end
end

-- ===== Надіслати =====
local function ContactsModal(onPick)
	local m = UI.Modal(ZPH.Screen, "Choose recipient", S(640))
	local b = m.Body
	local search = UI.Entry(b, "Name or wallet number…")
	search:Dock(TOP)
	search:SetTall(S(38))
	search:DockMargin(0, 0, 0, S(8))
	local hint = UI.Label(b, "Offline players can receive coins too", "ZPH.xs", C.sub)
	hint:Dock(TOP)
	hint:SetTall(S(18))
	hint:DockMargin(S(2), 0, 0, S(6))
	local list = UI.Scroll(b)
	list:Dock(FILL)

	m.OnData = function(d)
		list:Clear()
		if #(d.list or {}) == 0 then
			local e = vgui.Create("DPanel", list)
			e:Dock(TOP)
			e:SetTall(S(70))
			e.Paint = function(s, w, h) draw.SimpleText("No wallets found", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		end
		for _, it in ipairs(d.list or {}) do
			local entry = it
			local row = vgui.Create("DButton", list)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(52))
			row:DockMargin(0, 0, 0, S(5))
			row.Hov = 0
			row.Paint = function(s, w, h)
				s.Hov = Lerp(FrameTime() * 12, s.Hov, s:IsHovered() and 1 or 0)
				draw.RoundedBox(S(12), 0, 0, w, h, Color(C.card.r + 12 * s.Hov, C.card.g + 12 * s.Hov, C.card.b + 16 * s.Hov))
				UI.Circle(S(25), h / 2, S(17), VIOLET, 24)
				local first = utf8.len(entry.name) and utf8.len(entry.name) > 0 and string.sub(entry.name, 1, utf8.offset(entry.name, 2) - 1) or "?"
				draw.SimpleText(string.upper(first), "ZPH.mdb", S(25), h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(entry.name, "ZPH.md", w - S(120)), "ZPH.md", S(52), S(9), C.text)
				draw.SimpleText(entry.addressFmt, "ZPH.xs", S(52), h - S(9), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
				UI.Circle(w - S(52), h / 2, S(4), entry.online and C.green or C.card2, 10)
				draw.SimpleText(entry.online and "online" or "offline", "ZPH.xs", w - S(12), h / 2, entry.online and C.green or C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			row.DoClick = function()
				UI.Click()
				if onPick then onPick(entry) end
				m:Close()
			end
		end
	end
	ZPH.CryptoContacts = m
	local nextSearch
	search.OnChange = function() nextSearch = RealTime() + 0.35 end
	m.Think = function()
		if nextSearch and RealTime() >= nextSearch then
			nextSearch = nil
			ZPH.Send("crypto_search", { q = search:GetText() })
		end
	end
	ZPH.Send("crypto_search", { q = "" })
end

local function SendModal(ticker)
	local m = UI.Modal(ZPH.Screen, "Send " .. ticker, S(700))
	local b = m.Body
	local address, amount = "", ""
	local focus = "address"
	local lookup
	-- суму можна вводити в доларах або в монетах; Half і Max пам'ятають точну кількість монет
	local inUsd = true
	local exact

	local function Units()
		if exact then return exact end
		if inUsd then return math.floor((tonumber(amount) or 0) / math.max(Price(ticker), 1e-12) * UNIT) end
		return ParseCoins(amount)
	end

	local function ShowUnits(units)
		if inUsd then
			amount = tostring(Usd(ticker, units))
		else
			amount = UnitsToInput(units)
		end
		if amount == "0" then amount = "" end
	end

	local unit = UI.Segment(b, { "USD", ticker }, 1, function(i)
		local units = Units()
		inUsd = i == 1
		focus = "amount"
		ShowUnits(units)
	end)
	unit:Dock(TOP)
	unit:SetTall(S(32))
	unit:DockMargin(0, 0, 0, S(8))

	Field(b, "TO WALLET NUMBER", function()
		if address == "" then return "Enter 12 digits", C.sub end
		return string.Trim(string.sub(address, 1, 4) .. " " .. string.sub(address, 5, 8) .. " " .. string.sub(address, 9, 12))
	end, function() return focus == "address" end, function() focus = "address" end)

	local who = vgui.Create("DPanel", b)
	who:Dock(TOP)
	who:SetTall(S(20))
	who:DockMargin(S(4), 0, 0, S(6))
	who.Paint = function(s, w, h)
		local text, col = "Wallet number has 12 digits", C.sub
		if #address == 12 then
			if not lookup or lookup.address ~= address then text, col = "Checking wallet…", C.sub
			elseif lookup.self then text, col = "This is your own wallet", C.red
			elseif not lookup.found then text, col = "Wallet not found", C.red
			else text, col = "→ " .. lookup.name .. (lookup.online and "  · online" or "  · offline, gets it on join"), C.green end
		end
		draw.SimpleText(UI.Trunc(text, "ZPH.xs", w), "ZPH.xs", 0, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	Field(b, "AMOUNT", function()
		if inUsd then
			if amount == "" then return "$0", C.sub end
			return ZPH.Fmt(tonumber(amount) or 0) .. "   ≈ " .. ZPH.FmtCoins(Units()) .. " " .. ticker
		end
		if amount == "" then return "0 " .. ticker, C.sub end
		return amount .. " " .. ticker .. "   ≈ " .. ZPH.Fmt(Usd(ticker, ParseCoins(amount)))
	end, function() return focus == "amount" end, function() focus = "amount" end)

	local function Part(units)
		focus = "amount"
		exact = units
		ShowUnits(units)
		if amount == "" then exact = nil end
	end

	QuickRow(b, {
		{ "Contacts", function()
			ContactsModal(function(entry)
				address = entry.address
				lookup = { address = entry.address, found = true, name = entry.name, online = entry.online }
				focus = "amount"
			end)
		end },
		{ "Half", function() Part(math.floor(Held(ticker) / 2)) end },
		{ "Max", function() Part(Held(ticker)) end },
	})

	Keypad(b, true, function(key)
		if focus == "address" then
			if key == "." then return end
			address = EditValue(address, key, false, 12)
			if #address == 12 then
				lookup = nil
				ZPH.Send("crypto_lookup", { address = address })
				focus = "amount"
			end
		else
			exact = nil
			amount = EditValue(amount, key, not inUsd, inUsd and 12 or 16)
		end
	end)

	m.OnLookup = function(d)
		if d.address == address then lookup = d end
	end

	local send = UI.Button(b, "Send", function()
		local units = Units()
		if #address ~= 12 then ZPH.Notify("Enter a 12-digit wallet number", "", "err") return end
		if lookup and lookup.address == address and (lookup.self or not lookup.found) then
			ZPH.Notify(lookup.self and "This is your own wallet" or "Wallet not found", "", "err")
			return
		end
		if units < 1 then ZPH.Notify("Enter an amount", "", "err") return end
		if units > Held(ticker) then ZPH.Notify("Not enough " .. ticker, "", "err") return end
		ZPH.Send("crypto_send", { coin = ticker, address = address, units = units })
		m:Close()
	end, PURPLE)
	send:Dock(BOTTOM)
	send:SetTall(S(44))
	ZPH.CryptoModal = m
end

-- ===== Купити / продати =====
local function ExchangeModal(mode, ticker)
	local buying = mode == "buy"
	local m = UI.Modal(ZPH.Screen, (buying and "Buy " or "Sell ") .. ticker, S(610))
	local b = m.Body
	local value = ""
	local fee = (D().fee or 1) / 100
	-- продаж: вводимо, скільки доларів хочемо отримати, або скільки монет віддати. 25%, 50% і Max продають точну кількість монет.
	local inUsd = not buying
	local exact

	local function NetPrice() return math.max(Price(ticker), 1e-12) * (1 - fee) end

	local function SellUnits()
		if exact then return exact end
		if inUsd then return math.ceil((tonumber(value) or 0) / NetPrice() * UNIT) end
		return ParseCoins(value)
	end

	local function ShowUnits(units)
		if inUsd then
			value = tostring(math.floor(units / UNIT * NetPrice()))
		else
			value = UnitsToInput(units)
		end
		if value == "0" then value = "" end
	end

	if not buying then
		local unit = UI.Segment(b, { "USD", ticker }, 1, function(i)
			local units = SellUnits()
			inUsd = i == 1
			ShowUnits(units)
		end)
		unit:Dock(TOP)
		unit:SetTall(S(32))
		unit:DockMargin(0, 0, 0, S(8))
	end

	local rate = vgui.Create("DPanel", b)
	rate:Dock(TOP)
	rate:SetTall(S(30))
	rate:DockMargin(0, 0, 0, S(6))
	rate.Paint = function(s, w, h)
		draw.RoundedBox(h / 2, 0, 0, w, h, Color(PURPLE.r, PURPLE.g, PURPLE.b, 40))
		draw.SimpleText("1 " .. ticker .. " = " .. ZPH.FmtPrice(Price(ticker)) .. "   ·   fee " .. (D().fee or 1) .. "%", "ZPH.xs", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	Field(b, function()
		if buying then return "YOU PAY FROM WALLET" end
		return inUsd and "YOU GET, USD" or ("YOU SELL, " .. ticker)
	end, function()
		if buying or inUsd then
			if value == "" then return "$0", C.sub end
			return ZPH.Fmt(tonumber(value) or 0)
		end
		if value == "" then return "0 " .. ticker, C.sub end
		return value .. " " .. ticker
	end, function() return true end)

	Field(b, function()
		return (not buying and inUsd) and "YOU SELL (≈)" or "YOU GET (≈)"
	end, function()
		local p = math.max(Price(ticker), 1e-12)
		if buying then
			local units = math.floor((tonumber(value) or 0) * (1 - fee) / p * UNIT)
			return ZPH.FmtCoins(units) .. " " .. ticker, GOLD
		end
		if inUsd then
			local units = SellUnits()
			return ZPH.FmtCoins(units) .. " " .. ticker, units > Held(ticker) and C.red or GOLD
		end
		return ZPH.Fmt(math.floor(SellUnits() / UNIT * NetPrice())), C.green
	end)

	local function Part(k)
		if buying then
			value = tostring(math.floor((D().balance or 0) * k))
			if value == "0" then value = "" end
		else
			local units = math.floor(Held(ticker) * k)
			exact = units
			ShowUnits(units)
			if value == "" then exact = nil end
		end
	end
	QuickRow(b, { { "25%", function() Part(0.25) end }, { "50%", function() Part(0.5) end }, { "Max", function() Part(1) end } })

	Keypad(b, not buying, function(key)
		exact = nil
		local coins = not buying and not inUsd
		value = EditValue(value, key, coins, coins and 16 or 12)
	end)

	local go = UI.Button(b, buying and "Buy" or "Sell", function()
		if buying then
			local usd = math.floor(tonumber(value) or 0)
			if usd < 1 then ZPH.Notify("Enter an amount", "", "err") return end
			ZPH.Send("crypto_buy", { coin = ticker, usd = usd })
		elseif inUsd and not exact then
			local usd = math.floor(tonumber(value) or 0)
			if usd < 1 then ZPH.Notify("Enter an amount", "", "err") return end
			-- кількість монет рахує сервер за курсом на момент продажу, тож приходить саме ця сума
			ZPH.Send("crypto_sell", { coin = ticker, usd = usd })
		else
			local units = SellUnits()
			if units < 1 then ZPH.Notify("Enter an amount", "", "err") return end
			ZPH.Send("crypto_sell", { coin = ticker, units = units })
		end
		m:Close()
	end, buying and C.green or C.orange)
	go:Dock(BOTTOM)
	go:SetTall(S(44))
	ZPH.CryptoLastModal = m
end
ZPH.CryptoExchange = ExchangeModal
ZPH.CryptoSendCoins = SendModal

-- ===== Позиція з плечем =====
local function PositionModal(ticker, side)
	local d = D()
	local levs = d.leverages or { 2, 5, 10 }
	local m = UI.Modal(ZPH.Screen, (side > 0 and "Long " or "Short ") .. ticker, S(640))
	local b = m.Body
	local lev = levs[#levs]
	local value = ""

	local levOpts = {}
	for i, l in ipairs(levs) do levOpts[i] = "x" .. l end
	local seg = UI.Segment(b, levOpts, #levs, function(i) lev = levs[i] end)
	seg:Dock(TOP)
	seg:SetTall(S(32))
	seg:DockMargin(0, 0, 0, S(8))

	Field(b, "MARGIN FROM WALLET", function()
		if value == "" then return "$0", C.sub end
		return ZPH.Fmt(tonumber(value) or 0)
	end, function() return true end)

	local info = vgui.Create("DPanel", b)
	info:Dock(TOP)
	info:SetTall(S(64))
	info:DockMargin(0, 0, 0, S(8))
	info.Paint = function(s, w, h)
		local margin = tonumber(value) or 0
		local p = Price(ticker)
		local liq = D().liq or 0.9
		local liqPrice = p * (1 - side * liq / lev)
		local fee = math.floor(margin * lev * (D().fee or 1) / 100)
		draw.RoundedBox(S(12), 0, 0, w, h, C.card)
		draw.SimpleText("Size " .. ZPH.Fmt(margin * lev) .. "  ·  fee " .. ZPH.Fmt(fee), "ZPH.xs", S(12), S(10), C.text)
		draw.SimpleText("Entry ≈ " .. ZPH.FmtPrice(p), "ZPH.xs", S(12), S(28), C.sub)
		draw.SimpleText("Liquidation ≈ " .. ZPH.FmtPrice(math.max(0, liqPrice)), "ZPH.xs", S(12), S(46), C.red)
	end

	local function Part(k)
		local fee = (D().fee or 1) / 100
		value = tostring(math.floor((D().balance or 0) * k / (1 + lev * fee)))
		if value == "0" then value = "" end
	end
	QuickRow(b, { { "25%", function() Part(0.25) end }, { "50%", function() Part(0.5) end }, { "Max", function() Part(1) end } })
	Keypad(b, false, function(key) value = EditValue(value, key, false, 12) end)

	local go = UI.Button(b, side > 0 and "Open LONG" or "Open SHORT", function()
		local margin = math.floor(tonumber(value) or 0)
		if margin < 1 then ZPH.Notify("Enter margin", "", "err") return end
		ZPH.Send("crypto_pos_open", { coin = ticker, side = side, lev = lev, margin = margin })
		m:Close()
	end, side > 0 and C.green or C.red)
	go:Dock(BOTTOM)
	go:SetTall(S(44))
end

-- ===== Створити мемкоїн =====
local function MemeCreateModal()
	local m = UI.Modal(ZPH.Screen, "Create a meme coin", S(640))
	local b = m.Body
	local icons = CFG.MemeIcons or { "coin" }
	local colors = CFG.MemeColors or { PURPLE }
	local icon, color = icons[1], 1

	local function Input(placeholder)
		local e = UI.Entry(b, placeholder)
		e:Dock(TOP)
		e:SetTall(S(38))
		e:DockMargin(0, 0, 0, S(6))
		return e
	end
	local name = Input("Name (2-24 chars)")
	local ticker = Input("Ticker (3-5 letters, e.g. DOGE)")
	local desc = Input("Description (optional)")
	local image = Input("Image link https://….png / .jpg (optional)")

	local preview = vgui.Create("DPanel", b)
	preview:Dock(TOP)
	preview:SetTall(S(56))
	preview:DockMargin(0, 0, 0, S(6))
	preview.Paint = function(s, w, h)
		draw.RoundedBox(S(12), 0, 0, w, h, C.card)
		local e = { kind = "meme", icon = icon, color = color, image = string.Trim(image:GetText() or "") }
		CoinIcon(e, S(30), h / 2, S(20))
		local nm = string.Trim(name:GetText() or "")
		draw.SimpleText(nm ~= "" and nm or "Your coin", "ZPH.mdb", S(60), S(10), C.text)
		draw.SimpleText(string.upper(string.Trim(ticker:GetText() or "")), "ZPH.xs", S(60), h - S(10), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	local cyc = UI.Cycle(b, icons, 1, function(_, v) icon = v end)
	cyc:Dock(TOP)
	cyc:SetTall(S(36))
	cyc:DockMargin(0, 0, 0, S(6))

	local palette = vgui.Create("DPanel", b)
	palette:Dock(TOP)
	palette:SetTall(S(30))
	palette:DockMargin(0, 0, 0, S(8))
	palette.Paint = UI.Nop
	palette.PerformLayout = function(s, w, h)
		local n = #s:GetChildren()
		local size = math.min(h, (w - S(4) * (n - 1)) / n)
		for i, child in ipairs(s:GetChildren()) do
			child:SetPos((i - 1) * (size + S(4)), 0)
			child:SetSize(size, size)
		end
	end
	for i, col in ipairs(colors) do
		local idx, c = i, col
		local dot = vgui.Create("DButton", palette)
		dot:SetText("")
		dot.Paint = function(s, w, h)
			if color == idx then UI.Circle(w / 2, h / 2, w / 2, color_white, 20) end
			UI.Circle(w / 2, h / 2, w / 2 - S(3), c, 20)
		end
		dot.DoClick = function() UI.Click() color = idx end
	end

	local go = UI.Button(b, "Create · " .. ZPH.Fmt(D().memePrice or 200000), function()
		ZPH.Send("meme_create", {
			name = name:GetText(), ticker = string.upper(string.Trim(ticker:GetText() or "")), desc = desc:GetText(),
			image = string.Trim(image:GetText() or ""), icon = icon, color = color,
		})
		m:Close()
	end, GOLD)
	go:Dock(BOTTOM)
	go:SetTall(S(44))
	local note = UI.Label(b, "Half of the supply is yours (locked). Rug pull takes all the money buyers put in.", "ZPH.xs", C.sub)
	note:Dock(BOTTOM)
	note:SetTall(S(30))
	note:SetWrap(true)
end

-- ===== Графік курсу =====
local function DrawChart(x, y, w, h, points, col)
	if #points < 2 then return end
	local lo, hi = math.huge, -math.huge
	for _, p in ipairs(points) do lo = math.min(lo, p) hi = math.max(hi, p) end
	if hi - lo < hi * 1e-6 + 1e-15 then hi = lo + math.max(lo * 0.01, 1e-12) end
	local function P(i)
		return x + (i - 1) / (#points - 1) * w, y + h - (points[i] - lo) / (hi - lo) * h
	end
	draw.NoTexture()
	for i = 1, #points - 1 do
		local x1, y1 = P(i)
		local x2, y2 = P(i + 1)
		surface.SetDrawColor(col.r, col.g, col.b, 28)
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
end

local function Spark(x, y, w, h, points, col)
	if not points or #points < 2 then return end
	local lo, hi = math.huge, -math.huge
	for _, p in ipairs(points) do lo = math.min(lo, p) hi = math.max(hi, p) end
	if hi - lo < hi * 1e-6 + 1e-15 then hi = lo + math.max(lo * 0.01, 1e-12) end
	for i = 1, #points - 1 do
		UI.Line(x + (i - 1) / (#points - 1) * w, y + h - (points[i] - lo) / (hi - lo) * h,
			x + i / (#points - 1) * w, y + h - (points[i + 1] - lo) / (hi - lo) * h, S(1.5), col)
	end
end

local function Clock(sec)
	sec = math.max(0, math.floor(sec or 0))
	return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

-- ===== Рядки списків =====
local function Card(parent, h, mb)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(h)
	p:DockMargin(0, 0, S(4), mb or S(8))
	return p
end

local function Title(parent, text)
	local l = UI.Label(parent, text, "ZPH.mdb", C.sub)
	l:Dock(TOP)
	l:SetTall(S(26))
	l:DockMargin(S(4), S(2), 0, S(4))
	return l
end

local function CoinRow(parent, root, e)
	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row:Dock(TOP)
	row:SetTall(S(64))
	row:DockMargin(0, 0, S(4), 0)
	row.ZPH_Label = e.ticker
	row.Paint = function(s, w, h)
		local cur = FindCoin(e.ticker) or e
		if s:IsDown() then
			surface.SetDrawColor(C.fill)
			surface.DrawRect(0, 0, w, h)
		end
		surface.SetDrawColor(C.line)
		surface.DrawRect(S(52), h - 1, w - S(52), 1)
		CoinIcon(cur, S(22), h / 2, S(20))
		local dead = cur.kind == "meme" and cur.status ~= "live"
		draw.SimpleText(UI.Trunc(cur.name, "ZPH.sm", w * 0.34), "ZPH.sm", S(52), S(10), C.text)
		draw.SimpleText(cur.ticker, "ZPH.xs", S(52), h - S(10), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		local col = (cur.change or 0) >= 0 and C.green or C.red
		if not dead then Spark(w * 0.45, S(14), w * 0.17, h - S(28), cur.spark, col) end
		draw.SimpleText(ZPH.FmtPrice(cur.price), "ZPH.sm", w - S(12), S(10), C.text, TEXT_ALIGN_RIGHT)
		if dead then
			draw.SimpleText("RUGGED", "ZPH.xs", w - S(12), h - S(10), C.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		else
			draw.SimpleText(ChangeText(cur.change or 0), "ZPH.xs", w - S(12), h - S(10), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
	end
	row.DoClick = function()
		UI.Click()
		root:OpenCoin(e.ticker)
	end
end

-- ===== Вкладки =====
local Views = {}

-- Отримати: показує номер гаманця
local function ReceiveModal()
	local m = UI.Modal(ZPH.Screen, "Receive", S(300))
	local b = m.Body
	local box = vgui.Create("DPanel", b)
	box:Dock(TOP)
	box:SetTall(S(104))
	box:DockMargin(0, 0, 0, S(10))
	box.Paint = function(s, w, h)
		draw.RoundedBox(S(14), 0, 0, w, h, C.card2)
		draw.SimpleText("YOUR WALLET NUMBER", "ZPH.cap", w / 2, S(26), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(D().addressFmt or "···· ···· ····", "ZPH.lg", w / 2, S(62), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local go = UI.Button(b, "Copy", function()
		if D().address then SetClipboardText(D().address) end
		ZPH.Notify("Wallet number copied", "", "ok")
		m:Close()
	end, TW)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
end

-- Круглі кнопки під балансом, як у Trust Wallet
local function ActionRow(scroll, actions)
	local row = vgui.Create("DPanel", scroll)
	row:Dock(TOP)
	row:SetTall(S(88))
	row:DockMargin(0, 0, S(4), S(10))
	row.Paint = UI.Nop
	for i, a in ipairs(actions) do
		local b = vgui.Create("DButton", row)
		b:SetText("")
		b.ZPH_Label = a[2]
		b.PerformLayout = function(s)
			local cw = row:GetWide() / #actions
			s:SetPos((i - 1) * cw, 0)
			s:SetSize(cw, row:GetTall())
		end
		b.Paint = function(s, w, h)
			UI.Circle(w / 2, S(30), S(28), Color(TW.r, TW.g, TW.b, s:IsDown() and 60 or 30), 36)
			UI.Icon(a[1], w / 2, S(30), S(28), TW, S(2.5))
			draw.SimpleText(a[2], "ZPH.xs", w / 2, S(72), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			UI.Click()
			a[3]()
		end
	end
end

local function HeldFilter(e) return Held(e.ticker) > 0 end

function Views.wallet(root, scroll)
	local head = vgui.Create("DButton", scroll)
	head:SetText("")
	head:Dock(TOP)
	head:SetTall(S(168))
	head:DockMargin(0, 0, S(4), S(6))
	head.ZPH_Label = "WalletHead"
	head.Paint = function(s, w, h)
		local d = D()
		local total, day = 0, 0
		for _, hd in ipairs(d.holdings or {}) do
			local usd = hd.units / UNIT * Price(hd.coin)
			total = total + usd
			local e = FindCoin(hd.coin)
			if e and e.change then day = day + usd * e.change / 100 end
		end
		for _, p in ipairs(d.positions or {}) do
			local price = Price(p.coin)
			if p.entry > 0 then total = total + math.max(0, p.margin + p.margin * p.lev * p.side * (price / p.entry - 1)) end
		end
		draw.RoundedBox(S(15), w / 2 - S(66), S(6), S(132), S(30), C.fill)
		draw.SimpleText("Main Wallet", "ZPH.sm", w / 2, S(21), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local money = ZPH.Fmt(total)
		surface.SetFont("ZPH.xxl")
		local font = surface.GetTextSize(money) > w - S(20) and "ZPH.xl" or "ZPH.xxl"
		draw.SimpleText(money, font, w / 2, S(76), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local pct = total > 0 and day / total * 100 or 0
		local col = day >= 0 and C.green or C.red
		draw.SimpleText((day >= 0 and "+" or "-") .. ZPH.Fmt(math.abs(day)) .. "  (" .. ChangeText(pct) .. ")", "ZPH.sm", w / 2, S(116), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local copied = (s.CopiedAt or 0) > RealTime()
		draw.SimpleText(copied and "Copied!" or (d.addressFmt or "···· ···· ····"), "ZPH.xs", w / 2, S(144), copied and TW or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	head.DoClick = function(s)
		local d = D()
		if not d.address then return end
		UI.Click()
		SetClipboardText(d.address)
		s.CopiedAt = RealTime() + 1.6
	end

	ActionRow(scroll, {
		{ "arrowup", "Send", function()
			CoinPicker("Send", HeldFilter, function(e) SendModal(e.ticker) end)
		end },
		{ "arrowdown", "Receive", ReceiveModal },
		{ "plus", "Buy", function()
			CoinPicker("Buy", function(e) return e.kind ~= "meme" or e.status == "live" end, function(e) ExchangeModal("buy", e.ticker) end)
		end },
		{ "coin", "Sell", function()
			CoinPicker("Sell", HeldFilter, function(e) ExchangeModal("sell", e.ticker) end)
		end },
	})

	if (D().unseenCount or 0) > 0 then
		local banner = Card(scroll, S(50), S(10))
		banner.Paint = function(s, w, h)
			draw.RoundedBox(S(16), 0, 0, w, h, Color(52, 199, 89, 40))
			UI.Icon("bell", S(26), h / 2, S(20), C.green, S(2))
			draw.SimpleText((D().unseenCount or 0) .. " new incoming transfer(s)", "ZPH.mdb", S(48), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local sub = UI.Segment(scroll, { "Crypto", "Activity" }, root.WalletSub or 1, function(i)
		root.WalletSub = i
		root:Show()
	end)
	sub:Dock(TOP)
	sub:SetTall(S(36))
	sub:DockMargin(0, 0, S(4), S(8))

	if (root.WalletSub or 1) == 1 then
		local holdings = D().holdings or {}
		if #holdings == 0 then
			local e = Card(scroll, S(100))
			e.Paint = function(s, w, h)
				draw.SimpleText("No coins yet", "ZPH.md", w / 2, h / 2 - S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Tap Buy to get your first coin", "ZPH.xs", w / 2, h / 2 + S(14), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		for _, hd in ipairs(holdings) do
			local item = hd
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(66))
			row:DockMargin(0, 0, S(4), 0)
			row.ZPH_Label = item.coin
			row.Paint = function(s, w, h)
				local e = FindCoin(item.coin) or { ticker = item.coin, name = item.coin }
				if s:IsDown() then
					surface.SetDrawColor(C.fill)
					surface.DrawRect(0, 0, w, h)
				end
				surface.SetDrawColor(C.line)
				surface.DrawRect(S(54), h - 1, w - S(54), 1)
				CoinIcon(e, S(24), h / 2, S(21))
				draw.SimpleText(item.coin, "ZPH.mdb", S(56), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local price = ZPH.FmtPrice(Price(item.coin))
				draw.SimpleText(price, "ZPH.xs", S(56), h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				surface.SetFont("ZPH.xs")
				local pw = surface.GetTextSize(price)
				local ch = e.change or 0
				draw.SimpleText(ChangeText(ch), "ZPH.xs", S(62) + pw, h / 2 + S(12), ch >= 0 and C.green or C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(ZPH.FmtCoins(item.units), "ZPH.mdb", w * 0.4), "ZPH.mdb", w - S(8), h / 2 - S(11), C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText(ZPH.Fmt(Usd(item.coin, item.units)), "ZPH.xs", w - S(8), h / 2 + S(12), C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			row.DoClick = function()
				UI.Click()
				root:OpenCoin(item.coin)
			end
		end
	else
		local txs = D().txs or {}
		if #txs == 0 then
			local e = Card(scroll, S(100))
			e.Paint = function(s, w, h)
				draw.SimpleText("No transactions yet", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		for _, tx in ipairs(txs) do
			local t = tx
			local row = Card(scroll, S(62), 0)
			row.Paint = function(s, w, h)
				surface.SetDrawColor(C.line)
				surface.DrawRect(S(48), h - 1, w - S(48), 1)
				local title, icon, col
				if t.kind == "send" then
					title = t.dir > 0 and ("From " .. (t.who or "?")) or ("To " .. (t.who or "?"))
					icon, col = t.dir > 0 and "arrowdown" or "arrowup", t.dir > 0 and C.green or TW
				elseif t.kind == "buy" then
					title, icon, col = "Bought for " .. ZPH.Fmt(t.usd), "plus", C.green
				elseif t.kind == "sell" then
					title, icon, col = "Sold for " .. ZPH.Fmt(t.usd), "coin", C.orange
				elseif t.kind == "grant" then
					title, icon, col = "Granted by the administration", "star", GOLD
				elseif t.kind == "take" then
					title, icon, col = "Taken by the administration", "warning", C.red
				elseif t.kind == "kombat" then
					title, icon, col = "MidexKombat exchange", "swords", GOLD
				elseif t.kind == "mint" then
					title, icon, col = "Created meme coin", "star", GOLD
				else
					title, icon, col = t.kind, "coin", C.sub
				end
				UI.Circle(S(22), h / 2, S(18), Color(col.r, col.g, col.b, 45), 24)
				UI.Icon(icon, S(22), h / 2, S(18), col, S(2))
				draw.SimpleText(UI.Trunc(title, "ZPH.sm", w - S(170)), "ZPH.sm", S(50), h / 2 - S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local line = os.date("%d.%m %H:%M", t.time) .. (t.addr and t.addr ~= "" and ("  ·  " .. string.sub(t.addr, 1, 4) .. "…" .. string.sub(t.addr, 9, 12)) or "")
				draw.SimpleText(line, "ZPH.xs", S(50), h / 2 + S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if t.isNew then draw.SimpleText("NEW", "ZPH.xs", w - S(8), h / 2 - S(11), C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
				draw.SimpleText(UI.Trunc((t.dir > 0 and "+" or "-") .. ZPH.FmtCoins(t.units) .. " " .. t.coin, "ZPH.sm", S(150)), "ZPH.sm", w - S(8), h / 2 + (t.isNew and S(12) or 0),
					t.dir > 0 and C.green or C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end

	-- показувати портфель у Forbes
	local g = UI.Group(scroll)
	g:DockMargin(0, S(16), S(4), S(10))
	UI.Row(g, { label = "Show my portfolio publicly", sub = "Visible in Forbes · Crypto", reserve = S(84), toggle = D().public == true, onToggle = function(on)
		ZPH.Send("crypto_public", { on = on })
	end })
end

function Views.market(root, scroll)
	local sub = UI.Segment(scroll, { "Coins", "Meme coins" }, root.MarketSub or 1, function(i)
		root.MarketSub = i
		root:Show()
	end)
	sub:Dock(TOP)
	sub:SetTall(S(30))
	sub:DockMargin(0, 0, S(4), S(8))

	local news = Card(scroll, S(62))
	news.Paint = function(s, w, h)
		local m = M()
		draw.RoundedBox(S(14), 0, 0, w, h, C.card)
		draw.SimpleText("Next market update in " .. Clock((m.nextStep or 0) - (RealTime() - (root.MarketAt or RealTime()))), "ZPH.xs", S(12), S(10), GOLD)
		local last = (m.news or {})[1]
		draw.SimpleText(UI.Trunc(last and last.text or "No news yet. Calm before the storm…", "ZPH.sm", w - S(24)), "ZPH.sm", S(12), h - S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	if (root.MarketSub or 1) == 1 then
		for _, e in ipairs(M().main or {}) do CoinRow(scroll, root, e) end
		return
	end

	local create = UI.Button(scroll, "Create a meme coin · " .. ZPH.Fmt(D().memePrice or 200000), MemeCreateModal, GOLD)
	create:Dock(TOP)
	create:SetTall(S(42))
	create:DockMargin(0, 0, S(4), S(8))
	-- свої монети (їх може бути кілька)
	for _, mine in ipairs(D().myMemes or (D().myMeme and { D().myMeme } or {})) do
		local t = mine
		local own = UI.Button(scroll, "Your coin: " .. t, function() root:OpenCoin(t) end, C.card2)
		own:Dock(TOP)
		own:SetTall(S(36))
		own:DockMargin(0, 0, S(4), S(6))
	end
	local memes = M().meme or {}
	if #memes == 0 then
		local e = Card(scroll, S(70))
		e.Paint = function(s, w, h)
			draw.SimpleText("No meme coins yet. Be the first!", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	for _, e in ipairs(memes) do CoinRow(scroll, root, e) end
end

function Views.futures(root, scroll)
	local intro = Card(scroll, S(74))
	intro.Paint = function(s, w, h)
		local d = D()
		draw.RoundedBox(S(14), 0, 0, w, h, C.card)
		local levs = {}
		for _, l in ipairs(d.leverages or { 2, 5, 10 }) do levs[#levs + 1] = "x" .. l end
		draw.SimpleText("Long or short with leverage " .. table.concat(levs, "/"), "ZPH.sm", S(12), S(10), C.text)
		draw.SimpleText("Liquidated at -" .. math.floor((d.liq or 0.9) * 100) .. "% of margin, even offline", "ZPH.xs", S(12), S(32), C.sub)
		draw.SimpleText("Open: " .. #(d.positions or {}) .. " / " .. (d.maxPositions or 5), "ZPH.xs", S(12), S(50), C.sub)
	end
	local open = UI.Button(scroll, "Open position", function()
		CoinPicker("Choose a coin", function(e) return e.kind == "main" and not e.stable end, function(e)
			root:OpenCoin(e.ticker)
		end)
	end, PURPLE)
	open:Dock(TOP)
	open:SetTall(S(42))
	open:DockMargin(0, 0, S(4), S(10))

	Title(scroll, "Positions")
	local positions = D().positions or {}
	if #positions == 0 then
		local e = Card(scroll, S(60))
		e.Paint = function(s, w, h)
			draw.SimpleText("No open positions", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	for _, pos in ipairs(positions) do
		local p = pos
		local row = Card(scroll, S(96), S(6))
		row.Paint = function(s, w, h)
			local price = Price(p.coin)
			local pnl = p.entry > 0 and p.margin * p.lev * p.side * (price / p.entry - 1) or 0
			local liqPrice = p.entry * (1 - p.side * (D().liq or 0.9) / p.lev)
			local col = pnl >= 0 and C.green or C.red
			draw.RoundedBox(S(14), 0, 0, w, h, C.card)
			CoinIcon(FindCoin(p.coin) or { ticker = p.coin }, S(24), S(24), S(15))
			draw.SimpleText(p.coin, "ZPH.mdb", S(46), S(12), C.text)
			Pill((p.side > 0 and "LONG x" or "SHORT x") .. p.lev, S(46) + S(60), S(12), p.side > 0 and C.green or C.red)
			draw.SimpleText((pnl >= 0 and "+" or "-") .. ZPH.Fmt(math.abs(pnl)), "ZPH.mdb", w - S(12), S(12), col, TEXT_ALIGN_RIGHT)
			draw.SimpleText(string.format("%+.1f%%", pnl / math.max(1, p.margin) * 100), "ZPH.xs", w - S(12), S(34), col, TEXT_ALIGN_RIGHT)
			draw.SimpleText("Margin " .. ZPH.Fmt(p.margin) .. "  ·  entry " .. ZPH.FmtPrice(p.entry), "ZPH.xs", S(12), S(50), C.sub)
			draw.SimpleText("Now " .. ZPH.FmtPrice(price) .. "  ·  liq " .. ZPH.FmtPrice(math.max(0, liqPrice)), "ZPH.xs", S(12), S(70), C.sub)
		end
		local close = UI.Button(row, "Close", function()
			ZPH.Send("crypto_pos_close", { id = p.id })
		end, C.card2, "ZPH.sm")
		close.Radius = S(10)
		row.PerformLayout = function(s, w, h)
			close:SetSize(S(70), S(30))
			close:SetPos(w - S(82), h - S(40))
		end
	end
end

-- ===== Екран монети =====
function Views.coin(root, scroll)
	local ticker = root.Coin
	local function CD()
		local cd = ZPH.Data.crypto_coin
		if cd and cd.ticker == ticker then return cd end
	end
	local function E() return FindCoin(ticker) or CD() or { ticker = ticker, name = ticker, price = 0, change = 0 } end

	local top = Card(scroll, S(250), S(10))
	top.Paint = function(s, w, h)
		local e, cd = E(), CD()
		local col = (e.change or 0) >= 0 and C.green or C.red
		draw.RoundedBox(S(18), 0, 0, w, h, C.card)
		CoinIcon(e, S(30), S(30), S(18))
		draw.SimpleText(UI.Trunc(e.name or ticker, "ZPH.mdb", w * 0.55), "ZPH.mdb", S(56), S(14), C.text)
		draw.SimpleText(ticker .. " / USD", "ZPH.xs", S(56), S(36), C.sub)
		local dead = e.kind == "meme" and e.status ~= "live"
		if dead then
			Pill("RUG PULLED", w - S(12), S(16), C.red, true)
		else
			Pill(ChangeText(e.change or 0), w - S(12), S(16), col, true)
		end
		draw.SimpleText(ZPH.FmtPrice(e.price), "ZPH.xl", S(14), S(56), C.text)
		local note
		if e.kind == "main" and not e.stable then note = "Next market update in " .. Clock(((cd and cd.nextStep) or 0) - (RealTime() - (root.CoinAt or RealTime())))
		elseif e.stable then note = "Stablecoin · pegged to $1"
		elseif e.kind == "meme" then note = "Price moves only with buys and sells" end
		if note then draw.SimpleText(note, "ZPH.xs", S(14), S(94), GOLD) end
		local hist = {}
		for _, p in ipairs(cd and cd.hist or e.spark or {}) do hist[#hist + 1] = p end
		hist[#hist + 1] = e.price
		DrawChart(S(14), S(118), w - S(28), h - S(132), hist, col)
	end

	local hold = Card(scroll, S(52), S(10))
	hold.Paint = function(s, w, h)
		local units = Held(ticker)
		draw.RoundedBox(S(14), 0, 0, w, h, C.card)
		draw.SimpleText("You have", "ZPH.xs", S(14), S(9), C.sub)
		draw.SimpleText(UI.Trunc(ZPH.FmtCoins(units) .. " " .. ticker, "ZPH.mdb", w * 0.6), "ZPH.mdb", S(14), h - S(8), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("≈ " .. ZPH.Fmt(Usd(ticker, units)), "ZPH.md", w - S(14), h / 2, C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local e = E()
	local function Row(items)
		local r = Card(scroll, S(44), S(8))
		r.Paint = UI.Nop
		local btns = {}
		for i, it in ipairs(items) do
			btns[i] = UI.Button(r, it[1], it[2], it[3], "ZPH.mdb")
		end
		r.PerformLayout = function(s, w, h)
			local gap = S(8)
			local bw = (w - gap * (#btns - 1)) / #btns
			for i, b in ipairs(btns) do
				b:SetPos((i - 1) * (bw + gap), 0)
				b:SetSize(bw, h)
			end
		end
	end
	Row({
		{ "Buy", function() ExchangeModal("buy", ticker) end, C.green },
		{ "Sell", function() ExchangeModal("sell", ticker) end, C.orange },
		{ "Send", function() SendModal(ticker) end, PURPLE },
	})
	if e.kind == "main" and not e.stable then
		Row({
			{ "Long", function() PositionModal(ticker, 1) end, Color(30, 150, 80) },
			{ "Short", function() PositionModal(ticker, -1) end, Color(200, 50, 50) },
		})
	end

	if e.kind == "meme" then
		local info = Card(scroll, S(118), S(10))
		info.Paint = function(s, w, h)
			local cur, cd = E(), CD()
			draw.RoundedBox(S(14), 0, 0, w, h, C.card)
			draw.SimpleText("Created by " .. (cur.creator or "?"), "ZPH.sm", S(14), S(10), C.text)
			local lines = UI.Wrap(cur.desc ~= "" and cur.desc or "No description", "ZPH.xs", w - S(28))
			for i = 1, math.min(2, #lines) do draw.SimpleText(lines[i], "ZPH.xs", S(14), S(32) + (i - 1) * S(16), C.sub) end
			draw.SimpleText("Holders: " .. (cd and cd.holders or "…") .. "   ·   Pool money: " .. (cd and ZPH.Fmt(cd.reserve or 0) or "…"), "ZPH.xs", S(14), S(72), C.text)
			draw.SimpleText("Market cap ≈ " .. ZPH.Fmt(cur.cap or 0), "ZPH.xs", S(14), S(92), C.sub)
		end
		if (table.HasValue(D().myMemes or {}, ticker) or D().myMeme == ticker) and e.status == "live" then
			local rug = UI.Button(scroll, "RUG PULL", function()
				Confirm("Rug pull " .. ticker .. "?", "You take all the money buyers put into " .. ticker .. ". The coin dies and everyone will see your name.", "Do it", C.red, function()
					ZPH.Send("meme_rug", { ticker = ticker })
				end)
			end, C.red)
			rug:Dock(TOP)
			rug:SetTall(S(44))
			rug:DockMargin(0, 0, S(4), S(8))
		end
	end
end

-- ===== Застосунок =====
ZPH.RegisterApp("crypto", {
	name = "Trust Wallet", icon = "crypto", asset = "zph/apps/ic_trust.png", c1 = Color(255, 255, 255), c2 = Color(235, 235, 255),
	badge = function()
		local ply = LocalPlayer()
		return IsValid(ply) and ply:GetNWInt("ZPH_CryptoUnseen", 0) or 0
	end,
	build = function(root)
		SyncAccent()
		root.Tab = root.Tab or "wallet"
		local header = UI.Header(root, "", function() root:CloseCoin() end)
		header.BackCol = TW
		header.Think = function(s)
			local e = root.Coin and FindCoin(root.Coin)
			s.Title = root.Coin and (e and e.ticker or root.Coin) or ""
		end
		local top = UI.TopBar(root, "Market")

		local tabs = { "wallet", "market", "futures" }
		local current = 1
		for i, t in ipairs(tabs) do
			if t == root.Tab then current = i end
		end
		local bar = UI.TabBar(root, { { "Home", "home" }, { "Market", "stocks" }, { "Futures", "swap" } }, current, function(i)
			root.Tab = tabs[i]
			root.Coin = nil
			root:Show()
		end)
		bar:Dock(BOTTOM)
		bar.ActiveCol = TW
		root.TabBarPanel = bar

		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop

		function root:Show()
			local old = self.Scroll
			local keep = IsValid(old) and old:GetVBar():GetScroll() or 0
			local sameView = self.LastView == (self.Coin and ("coin:" .. self.Coin) or self.Tab)
			body:Clear()
			header:SetVisible(self.Coin ~= nil)
			top:SetVisible(self.Coin == nil and self.Tab ~= "wallet")
			top.Title = self.Tab == "futures" and "Futures" or "Market"
			bar:SetVisible(self.Coin == nil)
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(14), 0, S(10), S(4))
			self.Scroll = scroll
			local view = self.Coin and Views.coin or Views[self.Tab] or Views.wallet
			view(self, scroll)
			self.LastView = self.Coin and ("coin:" .. self.Coin) or self.Tab
			scroll:InvalidateLayout(true)
			if sameView then scroll:GetVBar():SetScroll(keep) end
			self:InvalidateLayout(true)
		end

		function root:OpenCoin(ticker)
			self.Coin = ticker
			self.CoinAt = RealTime()
			self.CoinBuilt = nil
			ZPH.Send("crypto_coin", { ticker = ticker })
			self:Show()
		end

		function root:CloseCoin()
			self.Coin = nil
			self:Show()
		end

		function root:OnSwipe(dir)
			if dir == "right" and self.Coin then
				UI.Click()
				self:CloseCoin()
				return true
			end
		end

		function root:OnBack()
			if self.Coin then
				self:CloseCoin()
				return true
			end
		end

		function root:OnData(action, d)
			if action == "crypto" then
				if not self.Coin and (self.Tab == "wallet" or self.Tab == "futures") then self:Show() end
				if (d.unseenCount or 0) > 0 and not self.SeenSent then
					self.SeenSent = true
					timer.Simple(0.4, function() ZPH.Send("crypto_seen") end)
				end
			elseif action == "crypto_market" then
				self.MarketAt = RealTime()
				if not self.Coin and self.Tab == "market" and self.MarketCount ~= #(d.meme or {}) .. ":" .. (self.MarketSub or 1) then
					self:Show()
				end
				self.MarketCount = #(d.meme or {}) .. ":" .. (self.MarketSub or 1)
			elseif action == "crypto_coin" then
				if self.Coin == d.ticker then
					self.CoinAt = RealTime()
					if not self.CoinBuilt or self.CoinBuilt ~= d.ticker then
						self.CoinBuilt = d.ticker
						self:Show()
					end
				end
			elseif action == "meme_created" then
				ZPH.Send("crypto_market")
				timer.Simple(0.3, function() if IsValid(self) then self:OpenCoin(d.ticker) end end)
			elseif action == "crypto_lookup" and IsValid(ZPH.CryptoModal) and ZPH.CryptoModal.OnLookup then
				ZPH.CryptoModal.OnLookup(d)
			elseif action == "crypto_search" and IsValid(ZPH.CryptoContacts) and ZPH.CryptoContacts.OnData then
				ZPH.CryptoContacts.OnData(d)
			end
		end

		root.NextPoll = CurTime() + 10
		root.Think = function(s)
			SyncAccent()
			if CurTime() < s.NextPoll then return end
			s.NextPoll = CurTime() + 10
			SendSoon(0, "crypto_market")
			SendSoon(0.1, "crypto_get")
			if s.Coin then SendSoon(0.2, "crypto_coin", { ticker = s.Coin }) end
		end

		root:Show()
		SendSoon(0, "crypto_market")
		SendSoon(0.1, "crypto_get")
	end,
})

