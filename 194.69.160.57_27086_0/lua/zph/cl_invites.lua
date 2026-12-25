-- oink.industries
-- lua source: lua/zph/cl_invites.lua
-- Запрошення: картки виїжджають зліва на екрані гри, навіть коли телефон у кишені.
-- F2 приймає верхню картку, F1 відхиляє (клавіші міняються в Key Binds). Кілька карток стоять у черзі.
-- Сервер шле їх через ZPH.Invite (sv_invites), клієнтські (дзвінки) - через ZPH.ShowInvite.
local UI = ZPH.UI

local cv_accept = CreateClientConVar("zph_invite_accept_key", tostring(KEY_F2), true, false, "key that accepts an invite card (KEY_* number, default F2)")
local cv_decline = CreateClientConVar("zph_invite_decline_key", tostring(KEY_F1), true, false, "key that declines an invite card (KEY_* number, default F1)")

function ZPH.InviteAcceptKey() return cv_accept:GetInt() end
function ZPH.InviteDeclineKey() return cv_decline:GetInt() end

ZPH.Invites = ZPH.Invites or {}
local LIST = ZPH.Invites
local MAX_SHOWN = 3

-- дані відповіді, які доповнює сам застосунок (напр. поза в Mog)
ZPH.InviteAugment = ZPH.InviteAugment or {}

local function Find(id)
	for i, inv in ipairs(LIST) do
		if inv.id == id then return i, inv end
	end
end

-- opts: id, title, sub, asset, seconds, onAccept, onDecline (клієнтські) або action/data/openApp (серверні)
function ZPH.ShowInvite(opts)
	local i = Find(opts.id)
	if i then table.remove(LIST, i) end
	opts.t0 = RealTime()
	opts.seconds = math.max(3, tonumber(opts.seconds) or 30)
	opts.mat = opts.asset and opts.asset ~= "" and Material(opts.asset, "smooth") or nil
	LIST[#LIST + 1] = opts
	UI.Sfx("msg_in", 0.8)
end

function ZPH.CloseInvite(id)
	local i, inv = Find(id)
	if not i then return end
	inv.closing = RealTime()
end

local function Answer(inv, accept)
	if inv.closing then return end
	inv.closing = RealTime()
	UI.Click()
	if inv.action then
		local data = table.Copy(inv.data or {})
		data.accept = accept
		local aug = ZPH.InviteAugment[inv.id]
		if aug then aug(data, accept) end
		ZPH.Send(inv.action, data)
	end
	local fn = accept and inv.onAccept or inv.onDecline
	if fn then fn() end
	if accept and (inv.openApp or inv.takePhone) then
		ZPH.TakeOutPhone(function()
			if inv.openApp then ZPH.OpenApp(inv.openApp) end
		end)
	end
end

ZPH.Handlers = ZPH.Handlers or {}
ZPH.Handlers.invite = function(d)
	ZPH.ShowInvite({ id = d.id, title = d.title, sub = d.sub, asset = d.asset, seconds = d.seconds,
		action = d.action, data = d.data, openApp = d.openApp, takePhone = d.takePhone })
end
ZPH.Handlers.invite_close = function(d) ZPH.CloseInvite(d.id) end

-- ===== Дістати телефон =====
-- Якщо телефон не в руці - вибирає його, чекає, поки він опиниться в руці, і відкриває. cb після відкриття.
function ZPH.TakeOutPhone(cb)
	local ply = LocalPlayer()
	if IsValid(ZPH.Phone) then if cb then cb() end return true end
	local w = ply:GetActiveWeapon()
	if IsValid(w) and w:GetClass() == "zph_phone" then
		ZPH.Open()
		if cb and IsValid(ZPH.Phone) then cb() end
		return true
	end
	local ph = ply:GetWeapon("zph_phone")
	if not IsValid(ph) then
		notification.AddLegacy("You have no phone", NOTIFY_ERROR, 3)
		return false
	end
	input.SelectWeapon(ph)
	timer.Create("ZPH_TakeOutPhone", 0.1, 30, function()
		local a = IsValid(ply) and ply:GetActiveWeapon()
		if IsValid(a) and a:GetClass() == "zph_phone" then
			timer.Remove("ZPH_TakeOutPhone")
			ZPH.Open()
			if cb and IsValid(ZPH.Phone) then timer.Simple(0.1, cb) end
		end
	end)
	return true
end

-- ===== Клавіші =====
local chatting = false
hook.Add("StartChat", "ZPH_InviteChat", function() chatting = true end)
hook.Add("FinishChat", "ZPH_InviteChat", function() chatting = false end)

local function Top()
	for _, inv in ipairs(LIST) do
		if not inv.closing then return inv end
	end
end

local wasA, wasD = false, false
hook.Add("Think", "ZPH_Invites", function()
	local now = RealTime()
	for i = #LIST, 1, -1 do
		local inv = LIST[i]
		if inv.closing and now - inv.closing > 0.35 then
			table.remove(LIST, i)
		elseif not inv.closing and now - inv.t0 > inv.seconds then
			inv.closing = now
			if inv.onTimeout then inv.onTimeout() end
		end
	end
	local ka, kd = cv_accept:GetInt(), cv_decline:GetInt()
	local a = ka > KEY_NONE and input.IsKeyDown(ka) or false
	local d = kd > KEY_NONE and input.IsKeyDown(kd) or false
	-- блокує лише текстове поле у фокусі (у грі фокус часто тримають звичайні панелі)
	local f = vgui.GetKeyboardFocus()
	local typing = IsValid(f) and (f:GetClassName() == "TextEntry" or f.ClassName == "DTextEntry")
	local blocked = chatting or gui.IsGameUIVisible() or typing or ZPH.CapturingKey
	ZPH.InviteDebug = { a = a, d = d, blocked = blocked, focus = IsValid(f) and (f.ClassName or f:GetClassName()) or "" }
	local top = Top()
	if top and not blocked then
		if a and not wasA then Answer(top, true)
		elseif d and not wasD then Answer(top, false) end
	end
	wasA, wasD = a, d
end)

-- поки картка видна, F1/F2 гри (довідка, вибір команди) не відкриваються
hook.Add("PlayerBindPress", "ZPH_Invites", function(_, bind, pressed)
	if not pressed or not Top() then return end
	for _, k in ipairs({ cv_accept:GetInt(), cv_decline:GetInt() }) do
		local b = k > KEY_NONE and input.LookupKeyBinding(k)
		if b and b ~= "" and string.find(bind, b, 1, true) then return true end
	end
end)

-- ===== Малювання =====
local fontsAt
local function Fonts()
	local h = ScrH()
	if fontsAt == h then return end
	fontsAt = h
	local k = h / 1080
	surface.CreateFont("ZPH.inv_t", { font = "ZPH SF Text Semibold", size = math.floor(22 * k), extended = true })
	surface.CreateFont("ZPH.inv_s", { font = "ZPH SF Text", size = math.floor(18 * k), extended = true })
	surface.CreateFont("ZPH.inv_k", { font = "ZPH SF Text Bold", size = math.floor(16 * k), extended = true })
end

local function KeyChip(x, y, key, label, col, k)
	surface.SetFont("ZPH.inv_k")
	local kt = ZPH.KeyTitle and ZPH.KeyTitle(key) or input.GetKeyName(key) or "?"
	local kw = math.max(math.floor(30 * k), surface.GetTextSize(kt) + math.floor(14 * k))
	local h = math.floor(28 * k)
	draw.RoundedBox(math.floor(7 * k), x, y, kw, h, col)
	draw.SimpleText(kt, "ZPH.inv_k", x + kw / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetFont("ZPH.inv_s")
	local lw = surface.GetTextSize(label)
	draw.SimpleText(label, "ZPH.inv_s", x + kw + math.floor(8 * k), y + h / 2, Color(235, 235, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return kw + lw + math.floor(24 * k)
end

local GREEN, RED = Color(52, 199, 89), Color(255, 69, 58)
hook.Add("HUDPaint", "ZPH_Invites", function()
	if #LIST == 0 then return end
	Fonts()
	local k = ScrH() / 1080
	local w, h = math.floor(400 * k), math.floor(128 * k)
	local x0, y = math.floor(24 * k), math.floor(ScrH() * 0.30)
	local now = RealTime()
	local shown = 0
	for _, inv in ipairs(LIST) do
		if shown >= MAX_SHOWN then break end
		shown = shown + 1
		-- виїзд зліва і від'їзд назад
		local inK = math.Clamp((now - inv.t0) / 0.3, 0, 1)
		inK = 1 - (1 - inK) ^ 3
		local outK = inv.closing and math.Clamp((now - inv.closing) / 0.3, 0, 1) or 0
		local x = Lerp(inK - outK, -w - 10, x0)
		local alpha = 255 * (1 - outK)
		local first = shown == 1

		draw.RoundedBox(math.floor(22 * k), x, y, w, h, Color(28, 28, 32, 235 * alpha / 255))
		local pad = math.floor(16 * k)
		local isz = math.floor(52 * k)
		if inv.mat and not inv.mat:IsError() then
			surface.SetMaterial(inv.mat)
			surface.SetDrawColor(255, 255, 255, alpha)
			surface.DrawTexturedRect(x + pad, y + pad, isz, isz)
		else
			draw.RoundedBox(math.floor(12 * k), x + pad, y + pad, isz, isz, Color(70, 70, 80, alpha))
		end
		local tx = x + pad * 2 + isz
		local tw = w - (tx - x) - pad
		draw.SimpleText(UI.Trunc(inv.title or "", "ZPH.inv_t", tw), "ZPH.inv_t", tx, y + pad, Color(255, 255, 255, alpha))
		draw.SimpleText(UI.Trunc(inv.sub or "", "ZPH.inv_s", tw), "ZPH.inv_s", tx, y + pad + math.floor(28 * k), Color(200, 200, 210, alpha))

		-- клавіші лише на верхній картці: вони діють саме на неї
		local ky = y + h - pad - math.floor(28 * k)
		if first and not inv.closing then
			local cx = x + pad
			cx = cx + KeyChip(cx, ky, cv_accept:GetInt(), "Accept", GREEN, k)
			KeyChip(cx, ky, cv_decline:GetInt(), "Decline", RED, k)
		else
			draw.SimpleText("Waiting...", "ZPH.inv_s", x + pad, ky + math.floor(14 * k), Color(160, 160, 170, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		-- скільки лишилось
		local left = math.Clamp(1 - (now - inv.t0) / inv.seconds, 0, 1)
		local bw = w - math.floor(44 * k)
		draw.RoundedBox(2, x + math.floor(22 * k), y + h - math.floor(7 * k), bw, math.max(2, math.floor(3 * k)), Color(255, 255, 255, 30 * alpha / 255))
		draw.RoundedBox(2, x + math.floor(22 * k), y + h - math.floor(7 * k), bw * left, math.max(2, math.floor(3 * k)), Color(255, 255, 255, 160 * alpha / 255))

		y = y + h + math.floor(12 * k)
	end
end)

