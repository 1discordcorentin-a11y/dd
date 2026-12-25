-- oink.industries
-- lua source: lua/zph/cl_app_bank.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function MoneyModal()
	local m = UI.Modal(ZPH.Screen, "Transfer Money", S(640))
	local b = m.Body

	local pl = UI.PlayerList(b, false, true)
	pl:Dock(TOP)
	pl:SetTall(S(190))
	pl:DockMargin(0, 0, 0, S(8))

	local amountValue = ""
	local amount = vgui.Create("DPanel", b)
	amount:Dock(TOP)
	amount:SetTall(S(42))
	amount:DockMargin(0, 0, 0, S(8))
	amount.Paint = function(s, w, h)
		draw.RoundedBox(S(12), 0, 0, w, h, C.card)
		draw.SimpleText("Amount", "ZPH.sm", S(12), h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local text = amountValue == "" and "Enter an amount" or ZPH.Fmt(tonumber(amountValue))
		draw.SimpleText(text, "ZPH.mdb", w - S(12), h / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local keypad = vgui.Create("DPanel", b)
	keypad:Dock(TOP)
	keypad:SetTall(S(120))
	keypad:DockMargin(0, 0, 0, S(8))
	keypad.Paint = UI.Nop
	local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "←" }
	local gap, keyH = S(4), S(27)
	local keyW = (b:GetWide() - gap * 2) / 3
	for i, key in ipairs(keys) do
		local index = i
		local keyValue = key
		local button = UI.Button(keypad, keyValue, function()
			if keyValue == "C" then
				amountValue = ""
			elseif keyValue == "←" then
				amountValue = string.sub(amountValue, 1, math.max(0, #amountValue - 1))
			elseif #amountValue < 12 then
				amountValue = amountValue .. keyValue
			end
		end, (keyValue == "C" or keyValue == "←") and C.card2 or C.accent, "ZPH.md")
		local col = (index - 1) % 3
		local row = math.floor((index - 1) / 3)
		button:SetPos(col * (keyW + gap), row * (keyH + gap))
		button:SetSize(keyW, keyH)
	end

	local btn = UI.Button(b, "Transfer", function()
		local sid = pl:GetFirst()
		if not sid then ZPH.Notify("Select a player", "", "err") return end
		local amt = tonumber(amountValue) or 0
		if amt < 1 then ZPH.Notify("Enter an amount", "", "err") return end
		ZPH.Send("bank_transfer", { target = sid, amount = amt })
		m:Close()
	end, C.accent)
	btn:Dock(BOTTOM)
	btn:SetTall(S(44))
end

-- ===== Remaster: Wallet =====
-- Картка JFT Pay з живим світінням, швидкі дії, підсумок і операції по днях зі значками.
local K = ZPH.AppKit
local SOFT = Material("zph/fx/soft.png", "smooth")
local MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }

-- м'яка кольорова пляма, обрізана формою картки (текстура тягнеться через вершини заокругленого прямокутника)
local function Blob(x, y, w, h, r, cx, cy, size, col)
	if SOFT:IsError() then return end
	surface.SetMaterial(SOFT)
	surface.SetDrawColor(col)
	surface.DrawPoly(UI.RoundPoly(x, y, w, h, r, function(vx, vy)
		return math.Clamp((vx - cx) / size + 0.5, 0, 1), math.Clamp((vy - cy) / size + 0.5, 0, 1)
	end))
end

-- що це за операція: значок, колір, заголовок і підпис
local function Describe(h)
	local t = tostring(h.text or "")
	local item = string.match(t, "^Purchase: (.*)$")
	if item then return "cart", C.orange, ZPH.NiceName(item), "Purchase" end
	local who = string.match(t, "^Transfer to (.*)$")
	if who then return "arrowup", C.accent, who, "Sent" end
	who = string.match(t, "^Transfer from (.*)$")
	if who then return "arrowdown", C.green, who, "Received" end
	local q = string.match(t, "^Quest: (.*)$")
	if q then return "star", C.yellow, q, "Quest reward" end
	if string.find(t, "uestion reward", 1, true) then return "quiz", C.purple, t, "Questions" end
	if string.find(t, "administrator", 1, true) or string.find(t, "^You granted") or string.find(t, "^You took") then return "shield", C.red, t, "Administration" end
	return "coin", C.green, t, "Wallet"
end

local function DayLabel(time)
	local now = os.time()
	local d, n = os.date("*t", time), os.date("*t", now)
	if d.year == n.year and d.yday == n.yday then return "Today" end
	local y = os.date("*t", now - 86400)
	if d.year == y.year and d.yday == y.yday then return "Yesterday" end
	return d.day .. " " .. MONTHS[d.month] .. (d.year ~= n.year and (" " .. d.year) or "")
end

ZPH.RegisterApp("bank", {
	name = "Wallet", icon = "coin", asset = "zph/apps/ios_wallet.png", c1 = Color(70, 220, 130), c2 = Color(20, 150, 80),
	build = function(root)
		UI.TopBar(root, "Wallet", { { "plus", function() MoneyModal() end } })

		local list = UI.Scroll(root)
		list:Dock(FILL)
		list:DockMargin(S(16), 0, S(16), S(4))

		local function Card()
			local bal = vgui.Create("DPanel", list)
			bal:Dock(TOP)
			bal:SetTall(S(214))
			bal:DockMargin(0, S(2), 0, S(16))
			bal.Paint = function(s, w, h)
				local d = ZPH.Data.bank
				local r = S(22)
				local t = RealTime()
				-- основа і дві плями, що повільно пливуть
				K.GradBox(r, 0, 0, w, h, Color(46, 34, 92), Color(12, 12, 24))
				Blob(0, 0, w, h, r, w * (0.86 + 0.05 * math.sin(t * 0.5)), h * (0.1 + 0.08 * math.cos(t * 0.4)), w * 0.95, Color(255, 62, 150, 150))
				Blob(0, 0, w, h, r, w * (0.1 + 0.06 * math.cos(t * 0.37)), h * (1.0 + 0.06 * math.sin(t * 0.45)), w * 0.9, Color(50, 120, 255, 140))
				-- назва
				surface.SetFont("ZPH.mdb")
				local jw = surface.GetTextSize("JFT")
				draw.SimpleText("JFT", "ZPH.mdb", S(20), S(16), Color(255, 96, 170))
				draw.SimpleText("Pay", "ZPH.mdb", S(20) + jw + S(1), S(16), color_white)
				draw.SimpleText("DEBIT", "ZPH.tab", w - S(20), S(21), Color(255, 255, 255, 150), TEXT_ALIGN_RIGHT)
				-- чип і хвилі безконтактної оплати
				local cx, cy, cw, ch = S(20), S(54), S(42), S(31)
				draw.RoundedBox(S(7), cx, cy, cw, ch, Color(226, 190, 110))
				draw.RoundedBox(S(6), cx + 1, cy + 1, cw - 2, ch / 2, Color(245, 218, 150))
				surface.SetDrawColor(120, 92, 40, 170)
				surface.DrawRect(cx + cw * 0.34, cy + S(3), 1, ch - S(6))
				surface.DrawRect(cx + cw * 0.66, cy + S(3), 1, ch - S(6))
				surface.DrawRect(cx + S(3), cy + ch / 2, cw - S(6), 1)
				for i = 1, 3 do
					UI.Ring(cx + cw + S(8), cy + ch / 2, S(4) + i * S(5), S(2), Color(255, 255, 255, 210 - i * 40), -45, 45, 8)
				end
				-- баланс: число добігає до нового значення
				local money = (d and d.balance) or 0
				if not root.BalShown then root.BalShown = money end
				root.BalShown = Lerp(math.min(1, FrameTime() * 7), root.BalShown, money)
				if math.abs(root.BalShown - money) < 1 then root.BalShown = money end
				draw.SimpleText("Balance", "ZPH.xs", S(20), S(102), Color(255, 255, 255, 170))
				draw.SimpleText(UI.Trunc(ZPH.Fmt(math.Round(root.BalShown)), "ZPH.xl", w - S(40)), "ZPH.xl", S(20), S(120), color_white)
				-- власник і номер
				local sid = tostring(LocalPlayer():SteamID64() or "0000")
				draw.SimpleText(UI.Trunc(LocalPlayer():Nick(), "ZPH.sm", w * 0.5), "ZPH.sm", S(20), h - S(34), Color(255, 255, 255, 225))
				draw.SimpleText("····  " .. string.sub(sid, -4), "ZPH.sm", w - S(20), h - S(34), Color(255, 255, 255, 190), TEXT_ALIGN_RIGHT)
			end
		end

		-- чотири круглі швидкі дії під карткою
		local function Actions()
			local row = vgui.Create("DPanel", list)
			row:Dock(TOP)
			row:SetTall(S(88))
			row:DockMargin(0, 0, 0, S(16))
			row.Paint = UI.Nop
			local acts = {
				{ "arrowup", "Send", C.accent, function() MoneyModal() end },
				{ "crypto", "Crypto", C.purple, function() ZPH.OpenApp("crypto") end },
				{ "stocks", "Stocks", C.green, function() ZPH.OpenApp("stocks") end },
				{ "bag", "Shop", C.orange, function() ZPH.OpenApp("shop") end },
			}
			local btns = {}
			for i, a in ipairs(acts) do
				local b = vgui.Create("DButton", row)
				b:SetText("")
				b.ZPH_Label = "Wallet" .. a[2]
				b.Paint = function(s, w, h)
					s.K = Lerp(math.min(1, FrameTime() * 16), s.K or 0, s:IsDown() and 1 or 0)
					local rr = S(27) * (1 - 0.08 * s.K)
					UI.Circle(w / 2, S(30), rr, K.Alpha(a[3], 46), 32)
					UI.Icon(a[1], w / 2, S(30), S(26), a[3], math.max(2, S(2.5)))
					draw.SimpleText(a[2], "ZPH.xs", w / 2, h - S(12), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				b.DoClick = function()
					UI.Click()
					a[4]()
				end
				btns[i] = b
			end
			row.PerformLayout = function(s, w, h)
				local bw = w / #btns
				for i, b in ipairs(btns) do
					b:SetPos(math.floor((i - 1) * bw), 0)
					b:SetSize(math.floor(bw), h)
				end
			end
		end

		-- підсумок останніх операцій: прийшло і пішло
		local function Summary(hist)
			local inc, out = 0, 0
			for _, h in ipairs(hist) do
				if h.amount > 0 then inc = inc + h.amount elseif h.amount < 0 then out = out - h.amount end
			end
			local box = vgui.Create("DPanel", list)
			box:Dock(TOP)
			box:SetTall(S(78))
			box:DockMargin(0, 0, 0, S(20))
			box.Paint = function(s, w, h)
				local gap = S(12)
				local tw = (w - gap) / 2
				local function Tile(x, icon, col, label, value)
					draw.RoundedBox(S(16), x, 0, tw, h, C.card)
					UI.Circle(x + S(28), h / 2, S(16), K.Alpha(col, 46), 24)
					UI.Icon(icon, x + S(28), h / 2, S(18), col, math.max(2, S(2)))
					draw.SimpleText(label, "ZPH.cap", x + S(54), h / 2 - S(11), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(UI.Trunc(value, "ZPH.head", tw - S(62)), "ZPH.head", x + S(54), h / 2 + S(9), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				Tile(0, "arrowdown", C.green, "Income", ZPH.Fmt(inc))
				Tile(tw + gap, "arrowup", C.red, "Spent", ZPH.Fmt(out))
			end
		end

		function root:Rebuild()
			local d = ZPH.Data.bank
			if not d then return end
			list:Clear()
			Card()
			Actions()
			if #d.hist == 0 then
				K.Empty(list, "coin", "No transactions yet", "Money you send, earn and spend will show up here.", C.green)
				return
			end
			Summary(d.hist)
			local day, group
			for _, h in ipairs(d.hist) do
				local label = DayLabel(h.time)
				if label ~= day then
					day = label
					UI.Caption(list, label):DockMargin(S(4), 0, 0, S(4))
					group = UI.Group(list)
				end
				local icon, col, title, kind = Describe(h)
				UI.Row(group, {
					label = title, sub = kind .. " · " .. os.date("%H:%M", h.time), reserve = S(118), tall = S(62),
					drawIcon = function(x, y, sz)
						UI.Circle(x + sz / 2, y + sz / 2, sz / 2 + S(2), K.Alpha(col, 46), 24)
						UI.Icon(icon, x + sz / 2, y + sz / 2, sz * 0.58, col, math.max(2, S(2)))
					end,
					value = h.amount ~= 0 and ((h.amount > 0 and "+" or "-") .. ZPH.Fmt(math.abs(h.amount))) or nil,
					valueCol = h.amount > 0 and C.green or C.text, valueFont = "ZPH.med",
				})
			end
		end

		function root:OnData(action)
			if action == "bank" then self:Rebuild() end
		end

		ZPH.Send("bank_get")
		if ZPH.Data.bank then root:Rebuild() end
	end,
})

