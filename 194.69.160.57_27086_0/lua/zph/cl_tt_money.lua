-- oink.industries
-- lua source: lua/zph/cl_tt_money.lua
-- TikTok: подарунки за монети і поповнення монет (1 монета = $100). Creator Fund рахує сервер (sv_tt_money).
local UI = ZPH.UI
local S = ZPH.S

ZPH.TTWallet = ZPH.TTWallet or { coins = 0, gifts = {}, packs = {}, price = 100 }

ZPH.Handlers = ZPH.Handlers or {}
ZPH.Handlers.tt_wallet = function(d)
	ZPH.TTWallet = d
	if IsValid(ZPH.TTGiftSheet) and ZPH.TTGiftSheet.Fill then ZPH.TTGiftSheet:Fill() end
end
ZPH.Handlers.tt_gift_sent = function(d)
	ZPH.TTGiftFx = { id = d.id, e = d.e, t0 = RealTime() }
	UI.Sfx("ui_ok")
end

local function Btn(parent, paint, click)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = paint
	b.DoClick = function(s) UI.Click() click(s) end
	return b
end

local GOLD = Color(255, 196, 0)

local function Recharge(root)
	local W = ZPH.TTWallet
	local m = UI.Modal(root, "Get Coins", S(120) + math.ceil(#W.packs / 2) * S(70))
	for i, n in ipairs(W.packs) do
		local b = Btn(m.Body, function(s, w, h)
			draw.RoundedBox(S(10), 0, 0, w, h, Color(46, 46, 50))
			draw.SimpleText("🪙 " .. n, "ZPH.mdb", w / 2, S(18), GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(ZPH.Fmt(n * (W.price or 100)), "ZPH.xs", w / 2, S(42), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, function() ZPH.Send("tt_buy_coins", { n = n }) m:Close() end)
		b.PerformLayout = function(s)
			local cw = (m.Body:GetWide() - S(8)) / 2
			s:SetSize(cw, S(60))
			s:SetPos(((i - 1) % 2) * (cw + S(8)), math.floor((i - 1) / 2) * S(68))
		end
	end
end

function ZPH.TTOpenGifts(root, post)
	if post.mine then ZPH.Notify("This is your video", "Gifts go to other creators", "info") return end
	local K = ZPH.TTColors
	local ov = vgui.Create("DPanel", root)
	ov:SetSize(root:GetWide(), root:GetTall())
	ov:SetZPos(800)
	ov.ZPH_NoSwipe = true
	ov.ZPH_Modal = true
	ov.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0, 90) surface.DrawRect(0, 0, w, h) end
	ZPH.TTGiftSheet = ov
	local h = S(380)
	local close = Btn(ov, UI.Nop, function() ov:Remove() end)
	close:SetSize(ov:GetWide(), ov:GetTall() - h)
	local card = vgui.Create("DPanel", ov)
	card:SetSize(ov:GetWide(), h)
	card:SetPos(0, ov:GetTall() - h)
	local sel
	card.Paint = function(s, w, hh)
		draw.RoundedBoxEx(S(14), 0, 0, w, hh, K.sheet, true, true, false, false)
		draw.SimpleText("Send a gift to @" .. post.handle, "ZPH.head", S(16), S(22), K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("🪙 " .. (ZPH.TTWallet.coins or 0), "ZPH.mdb", S(16), hh - S(32), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Creator gets 50%", "ZPH.cap", S(16), hh - S(12), K.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local grid = vgui.Create("DPanel", card)
	grid:SetPos(S(8), S(44))
	grid.Paint = UI.Nop
	local recharge = Btn(card, function(s, w, hh)
		draw.RoundedBox(S(6), 0, 0, w, hh, Color(46, 46, 50))
		draw.SimpleText("Recharge", "ZPH.mdb", w / 2, hh / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, function() Recharge(root) end)
	local send = Btn(card, function(s, w, hh)
		draw.RoundedBox(S(6), 0, 0, w, hh, sel and K.red or Color(80, 80, 86))
		draw.SimpleText(sel and ("Send " .. sel.name) or "Pick a gift", "ZPH.mdb", w / 2, hh / 2, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, function()
		if not sel then return end
		if (ZPH.TTWallet.coins or 0) < sel.coins then Recharge(root) return end
		ZPH.Send("tt_gift", { id = post.id, gift = sel.id })
		ov:Remove()
	end)
	card.PerformLayout = function(s, w, hh)
		grid:SetSize(w - S(16), hh - S(110))
		recharge:SetPos(w - S(250), hh - S(52)) recharge:SetSize(S(110), S(42))
		send:SetPos(w - S(132), hh - S(52)) send:SetSize(S(120), S(42))
	end
	function ov:Fill()
		grid:Clear()
		for i, g in ipairs(ZPH.TTWallet.gifts or {}) do
			local mat = Material("zph/tg/e/" .. g.e .. ".png", "smooth")
			local b = Btn(grid, function(s, w, hh)
				if sel == g then draw.RoundedBox(S(8), 0, 0, w, hh, Color(70, 70, 76)) end
				surface.SetMaterial(mat) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(w / 2 - S(20), S(6), S(40), S(40))
				draw.SimpleText(g.name, "ZPH.cap", w / 2, S(54), K.text, TEXT_ALIGN_CENTER)
				draw.SimpleText("🪙 " .. g.coins, "ZPH.cap", w / 2, S(70), GOLD, TEXT_ALIGN_CENTER)
			end, function() sel = g end)
			b.PerformLayout = function(s)
				local cw = grid:GetWide() / 4
				s:SetSize(cw - S(4), S(88))
				s:SetPos(((i - 1) % 4) * cw, math.floor((i - 1) / 4) * S(90))
			end
		end
	end
	ov:Fill()
	ZPH.Send("tt_wallet")
end

