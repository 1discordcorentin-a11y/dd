-- oink.industries
-- lua source: lua/zph/cl_app_forbes.lua
-- Forbes: найбагатші гравці (гаманець телефона) і крипто-багатії (лише відкриті портфелі).
-- Подіум для трійки, далі список, як у Wheelie Top.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local RED = Color(220, 35, 45)
local MONEY = Color(52, 199, 89)

-- Зливок і монети
local function GoldArt(x, y, w, h)
	local s = math.min(w, h)
	local cx, cy = x + w * 0.56, y + h * 0.54
	UI.Circle(cx, cy - s * 0.04, s * 0.46, Color(255, 255, 255, 22), 40)
	local gold, edge = Color(255, 210, 90), Color(214, 150, 40)
	local function Bar(bx, by, bw, bh)
		draw.NoTexture()
		surface.SetDrawColor(edge)
		UI.PolyAny({ { x = bx, y = by + bh }, { x = bx + bw, y = by + bh }, { x = bx + bw * 0.86, y = by }, { x = bx + bw * 0.14, y = by } })
		surface.SetDrawColor(gold)
		UI.PolyAny({ { x = bx + bw * 0.1, y = by + bh * 0.82 }, { x = bx + bw * 0.9, y = by + bh * 0.82 }, { x = bx + bw * 0.8, y = by + bh * 0.12 }, { x = bx + bw * 0.2, y = by + bh * 0.12 } })
	end
	local bw, bh = s * 0.4, s * 0.16
	Bar(cx - bw - S(2), cy + s * 0.12, bw, bh)
	Bar(cx + S(2), cy + s * 0.12, bw, bh)
	Bar(cx - bw / 2, cy + s * 0.12 - bh - S(2), bw, bh)
	for i = 0, 2 do
		local k = (RealTime() * 0.6 + i / 3) % 1
		local px, py = cx - s * 0.3 + i * s * 0.3, cy - s * 0.1 - k * s * 0.3
		UI.Circle(px, py, s * 0.07, Color(255, 222, 110, 255 * (1 - k)), 20)
		draw.SimpleText("$", "ZPH.head", px, py, Color(150, 100, 20, 255 * (1 - k)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

ZPH.RegisterApp("forbes", {
	name = "Forbes", icon = "forbes", asset = "", c1 = Color(220, 35, 45), c2 = Color(18, 20, 26),
	build = function(root)
		local K = ZPH.AppKit
		local scroll = K.Page(root, "Forbes")
		root.Tab = 1
		local function Key() return root.Tab == 2 and "forbes_crypto" or "forbes" end
		local function Request() ZPH.Send(root.Tab == 2 and "forbes_crypto" or "forbes_get") end
		local function List()
			local d = ZPH.Data[Key()]
			return d and d.list
		end

		K.Hero(scroll, {
			c1 = Color(232, 52, 60), c2 = Color(24, 18, 22), art = GoldArt,
			label = "FORBES TOP 20",
			value = function() return root.Tab == 2 and "Crypto rich" or "Richest players" end,
			sub = function()
				local l = List()
				local top = l and l[1]
				if root.Tab == 2 then return "Only public portfolios count. " .. (top and ("#1 is " .. top.name .. ".") or "") end
				return "By the money in the phone wallet. " .. (top and ("#1 is " .. top.name .. ".") or "")
			end,
		})

		local segWrap = vgui.Create("DPanel", scroll)
		segWrap:Dock(TOP)
		segWrap:SetTall(S(48))
		segWrap:DockMargin(0, 0, 0, S(14))
		segWrap.Paint = UI.Nop
		local seg = UI.Segment(segWrap, { "Cash", "Crypto" }, 1, function(i)
			root.Tab = i
			Request()
		end)
		seg.PerformLayout = function(s) s:SetPos(0, 0) s:SetSize(segWrap:GetWide(), segWrap:GetTall()) end
		segWrap.PerformLayout = function() seg:InvalidateLayout(true) end

		local function Money(e) return ZPH.Fmt(e.cash or 0) end
		local me = LocalPlayer():Nick()
		K.Podium(scroll, List, { value = Money, col = MONEY, icon = "forbes",
			empty = "No wallets yet" })
		K.RankList(scroll, List, 4, { value = Money, col = MONEY,
			sub = function(e) return e.online and "Online" or "Offline" end,
			mine = function(e) return e.name == me end })

		K.Note(scroll, function()
			if root.Tab == 2 then return "Your crypto shows here only if your portfolio is public in Trust Wallet." end
			return "Updates every 30 seconds. Earn more with jobs, the shop, stocks and crypto."
		end)

		root.NextPoll = CurTime() + 30
		root.Think = function(s)
			if CurTime() >= s.NextPoll then
				s.NextPoll = CurTime() + 30
				Request()
			end
		end
		Request()
	end,
})

