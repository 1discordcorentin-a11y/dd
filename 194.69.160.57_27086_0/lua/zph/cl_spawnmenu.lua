-- oink.industries
-- lua source: lua/zph/cl_spawnmenu.lua
-- Q menu:
--  * правий клік по іконці (admin+) - додати в магазин телефона або на Marketplace, з вибором іконки
--    (стандартна іконка Garry's Mod, своє фото за посиланням або фото Мідекса);
--  * предмети, які продаються в телефоні, мають бейдж з ціною і підказку "You can buy this in the phone";
--    клік гравця (нижче admin) по такому предмету відкриває телефон одразу в Shop на цьому товарі.
local KIND_BY_TYPE = { weapon = "weapon", entity = "entity", npc = "npc", vehicle = "vehicle", model = "prop" }

local function IconPath(value)
	if not isstring(value) and value ~= nil then
		local getter = value.GetName
		if isfunction(getter) then
			local ok, name = pcall(getter, value)
			if ok then value = name end
		end
	end
	if not isstring(value) then return "" end
	value = string.Trim(value)
	value = string.gsub(value, "^materials/", "")
	return value
end

-- ===== Товари магазину телефона =====
local function Norm(class) return string.lower(string.gsub(tostring(class or ""), "\\", "/")) end

-- найдешевший товар магазину для цього предмета Q-меню
local function FindShopItem(kind, class)
	local d = ZPH.Data and ZPH.Data.shop
	if not d or not d.list then return end
	class = Norm(class)
	local best
	for _, it in ipairs(d.list) do
		if it.kind == kind and Norm(it.class) == class and (it.price or 0) > 0 and (not best or it.price < best.price) then best = it end
	end
	return best
end
ZPH.FindShopItem = FindShopItem

local lastShopRequest = 0
local function RequestShop()
	if RealTime() - lastShopRequest < 15 then return end
	lastShopRequest = RealTime()
	ZPH.Send("shop_get")
end
hook.Add("OnSpawnMenuOpen", "ZPH_ShopPrices", RequestShop)

-- відкрити телефон одразу в Shop на потрібному товарі
function ZPH.OpenShopItem(it)
	ZPH.ShopFocus = it and it.id or nil
	ZPH.ShopFocusUntil = RealTime() + 5
	if IsValid(g_SpawnMenu) then g_SpawnMenu:Close() end
	local ply = LocalPlayer()
	local function Go()
		if IsValid(ZPH.Screen) then
			ZPH.OpenApp("shop")
			return true
		end
	end
	if Go() then return end
	local wep = ply:GetWeapon("zph_phone")
	if not IsValid(wep) then
		chat.AddText(Color(0, 122, 255), "[Phone] ", color_white, "You can buy this in the phone for " .. ZPH.Fmt(it and it.price or 0))
		return
	end
	if ply:GetActiveWeapon() ~= wep then input.SelectWeapon(wep) end
	timer.Create("ZPH_OpenShopItem", 0.1, 40, function()
		if Go() then timer.Remove("ZPH_OpenShopItem") return end
		if IsValid(ply) and ply:GetActiveWeapon() == wep and not IsValid(ZPH.Phone) and ZPH_TryOpen then ZPH_TryOpen() end
	end)
end

-- ===== Діалог додавання =====
local ICON_MODES = { "Standard Garry's Mod icon", "My own photo (link)", "Midex photo" }

local function Dialog(kind, class, name, icon, market)
	local f = vgui.Create("DFrame")
	f:SetTitle(market and "Phone Marketplace" or "Phone Shop")
	f:SetSize(380, market and 360 or 330)
	f:Center()
	f:MakePopup()

	local function Lbl(text, y)
		local l = vgui.Create("DLabel", f)
		l:SetText(text)
		l:SetPos(14, y)
		l:SizeToContents()
		return l
	end
	local function Ent(y, text, numeric, w)
		local e = vgui.Create("DTextEntry", f)
		e:SetPos(14, y)
		e:SetSize(w or 352, 24)
		e:SetText(text)
		e:SetNumeric(numeric or false)
		return e
	end

	Lbl("Class: " .. class .. "  (" .. kind .. ")", 32)
	Lbl("Shop Name", 56)
	local en = Ent(74, name or class, false, 270)
	Lbl("Price", 104)
	local ep = Ent(122, "1000", true, 270)
	local y = 152
	local es, ec
	if market then
		Lbl("Quantity", y)
		es = Ent(y + 18, "10", true, 270)
		y = y + 48
	else
		Lbl("Category (blank = use item type)", y)
		ec = Ent(y + 18, "", false, 270)
		y = y + 48
	end

	-- іконка: стандартна / своє фото / фото Мідекса
	local standard = (isstring(icon) and string.sub(string.lower(icon), 1, 8) ~= "https://") and icon or ""
	-- "entities/<class>.png" може не існувати (старі аддони мають vgui/entities/<class>) - беремо робочий шлях
	if kind ~= "prop" then standard = ZPH.GameIconPath(standard, class) end
	local mode = (isstring(icon) and string.sub(string.lower(icon), 1, 8) == "https://") and 2 or 1
	Lbl("Icon", y)
	local combo = vgui.Create("DComboBox", f)
	combo:SetPos(14, y + 18)
	combo:SetSize(270, 24)
	for i, text in ipairs(ICON_MODES) do combo:AddChoice(text, i, i == mode) end
	local eu = Ent(y + 48, mode == 2 and icon or "https://", false, 270)
	eu:SetEnabled(mode == 2)
	y = y + 80

	-- превʼю праворуч
	local preview = vgui.Create("DPanel", f)
	preview:SetPos(296, 56)
	preview:SetSize(70, 70)
	local function Refresh()
		preview:Clear()
		local path = mode == 3 and ZPH.Cfg.MidexPhoto or (mode == 1 and standard or "")
		if path ~= "" and string.sub(string.lower(path), -4) == ".mdl" then
			local mi = vgui.Create("ModelImage", preview)
			mi:Dock(FILL)
			mi:SetModel(path)
		elseif path ~= "" then
			local img = vgui.Create("DImage", preview)
			img:Dock(FILL)
			img:SetImage(path)
		else
			local l = vgui.Create("DLabel", preview)
			l:Dock(FILL)
			l:SetContentAlignment(5)
			l:SetText(mode == 2 and "photo\nfrom link" or "no icon")
			l:SetTextColor(Color(60, 60, 60))
		end
	end
	combo.OnSelect = function(_, _, _, value)
		mode = value
		eu:SetEnabled(mode == 2)
		Refresh()
	end
	Refresh()

	local b = vgui.Create("DButton", f)
	b:SetPos(14, y + 4)
	b:SetSize(352, 30)
	b:SetText(market and "List on Marketplace" or "Add to Shop")
	b.DoClick = function()
		local chosen = standard
		if mode == 2 then
			chosen = string.Trim(eu:GetText() or "")
			if string.sub(string.lower(chosen), 1, 8) ~= "https://" or #chosen < 12 then
				Derma_Message("Paste a direct HTTPS link to a PNG/JPG photo.", "Phone Shop", "OK")
				return
			end
		elseif mode == 3 then
			chosen = ZPH.Cfg.MidexPhoto or ""
		end
		local data = { kind = kind, class = class, name = en:GetText(), price = tonumber(ep:GetText()) or 0, icon = chosen }
		if market then
			data.stock = tonumber(es:GetText()) or 0
			ZPH.Send("market_add", data)
		else
			data.category = ec:GetText()
			ZPH.Send("shop_add", data)
		end
		lastShopRequest = 0
		timer.Simple(0.5, RequestShop)
		f:Close()
	end
end

local function AddOptions(menu, kind, class, name, icon)
	if not IsValid(menu) or menu.ZPH_Added or not class or class == "" then return end
	local lvl = ZPH.Level(LocalPlayer())
	if lvl < 3 then return end
	menu.ZPH_Added = true
	menu:AddSpacer()
	menu:AddOption("Add to Phone Shop", function() Dialog(kind, class, name, icon, false) end):SetIcon("icon16/cart_add.png")
	if lvl >= 4 then
		menu:AddOption("List on Marketplace", function() Dialog(kind, class, name, icon, true) end):SetIcon("icon16/star.png")
	end
end

-- Preferred context-menu hook, when available in this GMod version.
hook.Add("SpawnmenuIconMenuOpen", "ZPH_ShopAdd", function(menu, icon, ctype)
	local kind = KIND_BY_TYPE[ctype]
	if not kind then return end
	local class, name, mat
	if ctype == "model" then
		class = icon.GetModelName and icon:GetModelName() or icon.Model
		mat = class
	else
		class = icon.GetSpawnName and icon:GetSpawnName()
		mat = icon.GetMaterial and icon:GetMaterial()
	end
	name = icon.GetName and icon:GetName() or class
	mat = IconPath(mat)
	if mat ~= "" and not string.find(string.lower(mat), "%.png$") and not string.find(string.lower(mat), "%.jpg$") and not string.find(string.lower(mat), "%.jpeg$") and not string.find(string.lower(mat), "%.mdl$") then mat = "" end
	AddOptions(menu, kind, class, name, mat)
end)

-- ===== Бейдж ціни, підказка і клік -> телефон =====
local function Decorate(icon, kind, class, nicename)
	if not IsValid(icon) or icon.ZPH_Decorated then return end
	icon.ZPH_Decorated = true
	local function Redirect()
		local it = FindShopItem(kind, class)
		if it and ZPH.Level(LocalPlayer()) < 3 then
			surface.PlaySound("zph/ui_ok.wav")
			ZPH.OpenShopItem(it)
			return true
		end
	end
	local prevClick = icon.DoClick
	icon.DoClick = function(s, ...)
		if Redirect() then return end
		if prevClick then return prevClick(s, ...) end
	end
	local prevMiddle = icon.DoMiddleClick
	icon.DoMiddleClick = function(s, ...)
		if Redirect() then return end
		if prevMiddle then return prevMiddle(s, ...) end
	end
	local prevOver = icon.PaintOver
	icon.PaintOver = function(s, w, h)
		if prevOver then prevOver(s, w, h) end
		local it = FindShopItem(kind, class)
		local tip
		if it then
			local text = ZPH.Fmt(it.price)
			surface.SetFont("DermaDefaultBold")
			local tw = surface.GetTextSize(text) + 8
			draw.RoundedBox(4, w - tw - 3, 3, tw, 16, Color(0, 122, 255, 235))
			draw.SimpleText(text, "DermaDefaultBold", w - 3 - tw / 2, 11, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			tip = (nicename or class) .. "\nYou can buy this in the phone for " .. ZPH.Fmt(it.price)
				.. (ZPH.Level(LocalPlayer()) < 3 and "\nClick to open the phone Shop" or "\n(admin: click spawns as usual)")
		end
		if s.ZPH_Tip ~= tip then
			s.ZPH_Tip = tip
			s:SetTooltip(tip or (s.ZPH_OrigTip ~= nil and s.ZPH_OrigTip or false))
		end
	end
end

-- обгортаємо типи вмісту спавнменю, щоб кожна іконка отримала меню, бейдж і перехоплення кліку
local function Wrap()
	if ZPH.Wrapped then return end
	for ctype, kind in pairs(KIND_BY_TYPE) do
		local orig = spawnmenu.GetContentType(ctype)
		if orig then
			spawnmenu.AddContentType(ctype, function(container, obj)
				local icon = orig(container, obj)
				if IsValid(icon) then
					local class = obj.spawnname or obj.model
					local prev = icon.OpenMenuExtra
					icon.OpenMenuExtra = function(self, menu)
						if prev then prev(self, menu) end
						local mat = obj.material
						if ctype == "model" then mat = obj.model end
						mat = IconPath(mat)
						AddOptions(menu, kind, class, obj.nicename or class, mat)
					end
					icon.ZPH_OrigTip = obj.nicename
					Decorate(icon, kind, class, obj.nicename)
				end
				return icon
			end)
		end
	end
	ZPH.Wrapped = true
	-- спавнменю могло вже побудуватись до обгортки - перебудовуємо, щоб бейджі з'явились усюди
	if IsValid(g_SpawnMenu) then RunConsoleCommand("spawnmenu_reload") end
end

hook.Add("InitPostEntity", "ZPH_WrapSpawnmenu", function()
	timer.Simple(2, function() pcall(Wrap) end)
	timer.Simple(6, RequestShop)
end)

