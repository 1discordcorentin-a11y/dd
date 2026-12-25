-- oink.industries
-- lua source: lua/zph/cl_app_hitman.lua
-- Кілер: дошка замовлень, власні замовлення, нове замовлення на гравця
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local RED = Color(200, 40, 50)
local STATUS = {
	open = { "Waiting for a hitman", C.orange },
	taken = { "Hitman is on it", C.accent },
	done = { "Completed", C.green },
	cancelled = { "Cancelled · refunded", C.sub },
	expired = { "Expired · refunded", C.sub },
}

local function Mins(sec)
	sec = math.max(0, math.floor(sec))
	return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function OrderModal()
	local d = ZPH.Data.hits or {}
	local m = UI.Modal(ZPH.Screen, "Order a Hit", S(660))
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
		draw.SimpleText("Reward", "ZPH.sm", S(12), h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local text = amountValue == "" and ("min " .. ZPH.Fmt(d.min or 0)) or ZPH.Fmt(tonumber(amountValue))
		draw.SimpleText(text, "ZPH.mdb", w - S(12), h / 2, amountValue == "" and C.sub or C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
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
		local button = UI.Button(keypad, key, function()
			if key == "C" then
				amountValue = ""
			elseif key == "←" then
				amountValue = string.sub(amountValue, 1, math.max(0, #amountValue - 1))
			elseif #amountValue < 10 then
				amountValue = amountValue .. key
			end
		end, (key == "C" or key == "←") and C.card2 or RED, "ZPH.md")
		button:SetPos(((i - 1) % 3) * (keyW + gap), math.floor((i - 1) / 3) * (keyH + gap))
		button:SetSize(keyW, keyH)
	end

	local note = UI.Entry(b, "Note for the hitman (optional)")
	note:Dock(TOP)
	note:SetTall(S(36))
	note:DockMargin(0, 0, 0, S(6))

	local btn = UI.Button(b, "Place contract", function()
		local sid = pl:GetFirst()
		if not sid then ZPH.Notify("Select a target", "", "err") return end
		local amt = tonumber(amountValue) or 0
		if amt < (d.min or 1) then ZPH.Notify("Minimum reward is " .. ZPH.Fmt(d.min or 1), "", "err") return end
		ZPH.Send("hit_order", { target = sid, reward = amt, note = note:GetText() })
		m:Close()
	end, RED)
	btn:Dock(BOTTOM)
	btn:SetTall(S(44))
end

-- Приціл, що повільно ходить по колу
local function ScopeArt(x, y, w, h)
	local s = math.min(w, h)
	local cx, cy = x + w * 0.56, y + h * 0.5
	local t = RealTime()
	local ox, oy = math.cos(t * 0.9) * s * 0.06, math.sin(t * 1.3) * s * 0.05
	UI.Circle(cx, cy, s * 0.46, Color(255, 255, 255, 20), 40)
	-- силует цілі
	UI.Circle(cx, cy - s * 0.1, s * 0.11, Color(0, 0, 0, 140), 24)
	draw.RoundedBoxEx(s * 0.12, cx - s * 0.2, cy + s * 0.04, s * 0.4, s * 0.3, Color(0, 0, 0, 140), true, true, false, false)
	local px, py = cx + ox, cy - s * 0.04 + oy
	local th = math.max(2, S(3))
	UI.Ring(px, py, s * 0.3, th, color_white, 0, 360, 48)
	UI.Ring(px, py, s * 0.12, math.max(1, S(2)), Color(255, 255, 255, 160), 0, 360, 32)
	UI.Line(px - s * 0.38, py, px - s * 0.06, py, th, color_white)
	UI.Line(px + s * 0.06, py, px + s * 0.38, py, th, color_white)
	UI.Line(px, py - s * 0.38, px, py - s * 0.06, th, color_white)
	UI.Line(px, py + s * 0.06, px, py + s * 0.38, th, color_white)
	UI.Circle(px, py, S(3), Color(255, 60, 60), 12)
end

ZPH.RegisterApp("hitman", {
	name = "Hitman", icon = "target", c1 = Color(90, 20, 26), c2 = Color(20, 8, 10),
	badge = function()
		local d = ZPH.Data.hits
		return d and #d.jobs or 0
	end,
	build = function(root)
		local K = ZPH.AppKit
		local CFG = ZPH.Cfg
		root.Tab = 1
		root.NextPoll = CurTime() + 4
		root.Recv = CurTime()

		local hd = UI.Header(root, "Hitman", ZPH.Home)
		local plus = UI.IconButton(hd, "plus", function() OrderModal() end, color_white, RED)
		plus:SetSize(S(34), S(34))
		hd.PerformLayout = function(s, w, h) plus:SetPos(w - S(48), S(8)) end

		local list = UI.Scroll(root)
		list:Dock(FILL)
		list:DockMargin(S(16), S(4), S(16), S(6))
		local age = function() return CurTime() - root.Recv end

		-- кнопка на всю ширину внизу картки
		local function CardButton(card, text, col, fn)
			local b = UI.Button(card, text, fn, col, "ZPH.mdb")
			b.Radius = S(10)
			b.PerformLayout = function(s) s:SetSize(card:GetWide() - S(28), S(38)) s:SetPos(S(14), card:GetTall() - S(52)) end
			return b
		end

		local function Avatar(cx, cy, r, name, online, ring)
			if ring then UI.Circle(cx, cy, r + S(3), ring, 28) end
			UI.Avatar(cx, cy, r, name)
			if online then
				UI.Circle(cx + r * 0.72, cy + r * 0.72, S(6), C.card, 12)
				UI.Circle(cx + r * 0.72, cy + r * 0.72, S(4), C.green, 12)
			end
		end

		function root:Rebuild()
			local d = ZPH.Data.hits
			if not d then return end
			local scroll = list:GetVBar():GetScroll()
			list:Clear()

			K.Hero(list, {
				c1 = Color(150, 28, 40), c2 = Color(26, 8, 12), label = "HITMAN", art = ScopeArt,
				value = function()
					if #d.jobs > 0 then return "On a job" end
					return #d.board == 1 and "1 contract" or (#d.board .. " contracts")
				end,
				sub = function()
					if #d.jobs > 0 then return "Find " .. (d.jobs[1].target or "the target") .. " before the time runs out." end
					return "Take a contract and get paid, or tap + to put a price on someone."
				end,
			})

			local segWrap = vgui.Create("DPanel", list)
			segWrap:Dock(TOP)
			segWrap:SetTall(S(48))
			segWrap:DockMargin(0, 0, 0, S(14))
			segWrap.Paint = UI.Nop
			local seg = UI.Segment(segWrap, { "Contracts", "My orders" }, root.Tab, function(i)
				root.Tab = i
				root:Rebuild()
			end)
			seg.PerformLayout = function(s) s:SetPos(0, 0) s:SetSize(segWrap:GetWide(), segWrap:GetTall()) end
			segWrap.PerformLayout = function() seg:InvalidateLayout(true) end

			if self.Tab == 1 then
				-- активне замовлення кілера: плакат "розшукується"
				for _, j in ipairs(d.jobs) do
					K.Section(list, "Your target")
					local card = UI.Card(list, j.note ~= "" and S(206) or S(184))
					card:Dock(TOP)
					card:DockMargin(0, 0, 0, S(14))
					card.Paint = function(s, w, h)
						K.FlatBox(S(20), 0, 0, w, h, Color(110, 24, 34), Color(48, 10, 16))
						Avatar(S(44), S(46), S(28), j.target, j.online, Color(255, 80, 80))
						draw.SimpleText(UI.Trunc(j.target, "ZPH.lg", w - S(190)), "ZPH.lg", S(86), S(30), color_white)
						draw.SimpleText(j.online and "Online now" or "Offline", "ZPH.xs", S(86), S(62), j.online and Color(120, 255, 150) or Color(255, 200, 200))
						draw.SimpleText("+" .. ZPH.Fmt(j.reward), "ZPH.lg", w - S(16), S(30), Color(120, 255, 150), TEXT_ALIGN_RIGHT)
						local left = j.timeLeft - age()
						local total = (CFG.HitTakeMinutes or 10) * 60
						K.Bar(S(16), S(92), w - S(32), S(8), left / total, left < 60 and Color(255, 80, 80) or color_white, Color(255, 255, 255, 40))
						draw.SimpleText(Mins(left) .. " left", "ZPH.xs", S(16), S(110), Color(255, 255, 255, 210))
						if j.note ~= "" then draw.SimpleText(UI.Trunc("\"" .. j.note .. "\"", "ZPH.xs", w - S(32)), "ZPH.xs", S(16), S(132), Color(255, 220, 220)) end
					end
					CardButton(card, "Give up", Color(255, 255, 255, 40), function() ZPH.Send("hit_abandon", { id = j.id }) end)
				end

				K.Section(list, "Open contracts")
				if #d.board == 0 then
					K.Empty(list, "target", "No contracts right now", "Check back later, or order one yourself with +.", RED)
				end
				for _, h in ipairs(d.board) do
					local card = UI.Card(list, h.note ~= "" and S(150) or S(128))
					card:Dock(TOP)
					card:DockMargin(0, 0, 0, S(12))
					card.Paint = function(s, w, hh)
						draw.RoundedBox(S(14), 0, 0, w, hh, C.card)
						Avatar(S(36), S(36), S(22), h.target, h.online)
						draw.SimpleText(UI.Trunc(h.target, "ZPH.mdb", w - S(190)), "ZPH.mdb", S(70), S(26), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						draw.SimpleText((h.online and "Online" or "Offline") .. "  ·  " .. Mins(h.expiresIn - age()) .. " to take it", "ZPH.xs", S(70), S(48), h.online and C.sub or C.orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						draw.SimpleText("+" .. ZPH.Fmt(h.reward), "ZPH.lg", w - S(16), S(36), C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						if h.note ~= "" then draw.SimpleText(UI.Trunc("\"" .. h.note .. "\"", "ZPH.xs", w - S(32)), "ZPH.xs", S(16), S(68), C.sub) end
					end
					local b = CardButton(card, "Take the contract", RED, function() ZPH.Send("hit_accept", { id = h.id }) end)
					b.Think = function(s)
						local busy = #d.jobs > 0
						s:SetEnabled(not busy)
						s.Label = busy and "Finish your job first" or "Take the contract"
					end
				end
			else
				K.Section(list, "Hits you ordered")
				if #d.mine == 0 then
					K.Empty(list, "target", "You have no orders", "Tap + to put a price on someone's head.", RED)
				else
					local g = UI.Group(list)
					g:DockMargin(0, 0, 0, S(14))
					for _, o in ipairs(d.mine) do
						local st = STATUS[o.status] or { o.status, C.sub }
						local row = UI.Row(g, { label = o.target, sub = st[1] .. "  ·  " .. os.date("%d.%m %H:%M", o.time), avatar = o.target,
							value = ZPH.Fmt(o.reward), valueCol = st[2], valueFont = "ZPH.mdb", reserve = o.status == "open" and S(200) or S(120), tall = S(64) })
						if o.status == "open" then
							local b = UI.Button(row, "Cancel", function() ZPH.Send("hit_cancel", { id = o.id }) end, C.fill, "ZPH.xs")
							b.Radius = S(8)
							b.PerformLayout = function(s) s:SetSize(S(70), S(28)) s:SetPos(row:GetWide() - S(84) - S(104), (row:GetTall() - S(28)) / 2) end
						end
					end
				end
			end

			K.Section(list, "How it works")
			K.HowCard(list, "Take a contract", "Accept one and you have " .. (CFG.HitTakeMinutes or 10) .. " minutes to kill the target. Do it and the reward goes to your wallet. One job at a time.")
			K.HowCard(list, "Order a hit", "Tap +, pick a player and the reward (at least " .. ZPH.Fmt(CFG.HitMinReward or 1000) .. "). The money is held until the job is done. If nobody does it within " .. (CFG.HitExpireMinutes or 60) .. " minutes, you get it back.")

			list:InvalidateLayout(true)
			list:GetVBar():SetScroll(scroll)
		end

		function root:OnData(action)
			if action == "hits" then
				self.Recv = CurTime()
				self:Rebuild()
			elseif action == "hit_new" then
				ZPH.Send("hit_get")
			end
		end

		root.Think = function(s)
			if CurTime() > s.NextPoll then
				s.NextPoll = CurTime() + 4
				ZPH.Send("hit_get")
			end
		end

		ZPH.Send("hit_get")
		if ZPH.Data.hits then root:Rebuild() end
	end,
})

