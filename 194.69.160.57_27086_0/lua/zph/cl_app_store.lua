-- oink.industries
-- lua source: lua/zph/cl_app_store.lua
-- Apple Store: купити iPhone, вибрати колір, змінити телефон. Суперадмін міняє ціни, видає й забирає телефони.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function D() return ZPH.Data.phones or { owned = {}, active = "pro13", prices = {}, colorPrice = 20000 } end

local function Price(id)
	local p = D().prices[id]
	if p then return p end
	return ZPH.Phones[id].price
end

local function ImageName(id, colorId)
	if id == "pro18" then return "zph/store/pm_" .. colorId .. ".png" end
	if id == "duo" then return "zph/store/duo_" .. colorId .. ".png" end
end

local MATS = {}
local function ProductMat(id, colorId)
	local name = ImageName(id, colorId)
	if not name then return end
	if not MATS[name] then MATS[name] = Material(name, "smooth") end
	return MATS[name]
end

-- Товар на картинці; у 13 Pro немає рендера, тому намальований телефон
local function DrawProduct(id, colorId, x, y, size)
	local mat = ProductMat(id, colorId)
	if mat and not mat:IsError() then
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x, y, size, size)
		return
	end
	local h = size * 0.78
	local w = h * 0.48
	local px, py = x + (size - w) / 2, y + (size - h) / 2
	draw.RoundedBox(w * 0.18, px, py, w, h, Color(40, 40, 44))
	local b = math.max(2, S(3))
	surface.SetMaterial(UI.WallMat(1, UI.ThemeNow == "dark"))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(UI.RoundPoly(px + b, py + b, w - b * 2, h - b * 2, w * 0.15, function(vx, vy)
		return (vx - px) / w, (vy - py) / h
	end))
	draw.RoundedBox(S(5), px + w / 2 - w * 0.2, py + S(7), w * 0.4, S(8), color_black)
end

local function Dots(parent, def, cur, fn)
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:SetTall(S(46))
	row.Paint = UI.Nop
	row.Cur = cur
	for i, c in ipairs(def.colors) do
		local dot = vgui.Create("DButton", row)
		dot:SetText("")
		dot.ZPH_Label = "color_" .. c.id
		dot.PerformLayout = function(s)
			local total = #def.colors * S(46)
			s:SetPos((row:GetWide() - total) / 2 + (i - 1) * S(46), 0)
			s:SetSize(S(46), S(46))
		end
		dot.Paint = function(s, w, h)
			if row.Cur == c.id then UI.Ring(w / 2, h / 2, S(19), S(2), C.accent, 0, 360, 40) end
			UI.Circle(w / 2, h / 2, S(14), c.dot, 32)
			UI.Ring(w / 2, h / 2, S(14), 1, Color(128, 128, 128, 120), 0, 360, 32)
		end
		dot.DoClick = function()
			UI.Click()
			row.Cur = c.id
			fn(c.id)
		end
	end
	return row
end

local function Confirm(title, text, button, fn)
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
	end, C.accent)
	go:Dock(BOTTOM)
	go:SetTall(S(50))
	go.ZPH_Label = "ConfirmBuy"
end

ZPH.RegisterApp("applestore", {
	name = "Apple Store", icon = "bag", asset = "zph/apps/ic_applestore.png",
	c1 = Color(60, 150, 255), c2 = Color(10, 90, 230),
	build = function(root)
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body.Paint = UI.Nop
		local super = ZPH.Level(LocalPlayer()) >= 4

		function root:ShowHome()
			self.Product = nil
			self.Page = "home"
			body:Clear()
			UI.TopBar(body, "Store", super and { { "shield", function() root:ShowAdmin() end } } or nil)
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), 0, S(16), S(4))

			local cap = UI.Label(scroll, "The latest iPhones. Yours forever once you buy.", "ZPH.sm", C.sub)
			cap:Dock(TOP)
			cap:SetTall(S(28))
			cap:DockMargin(S(4), 0, 0, S(8))

			for _, id in ipairs(ZPH.PhoneOrder) do
				local def = ZPH.Phones[id]
				local card = vgui.Create("DButton", scroll)
				card:SetText("")
				card:Dock(TOP)
				card:SetTall(S(300))
				card:DockMargin(0, 0, 0, S(14))
				card.ZPH_Label = "product_" .. id
				card.Paint = function(s, w, h)
					draw.RoundedBox(S(20), 0, 0, w, h, s:IsDown() and C.card2 or C.card)
					local owned = D().owned[id]
					local col = owned or def.colors[1].id
					DrawProduct(id, col, w / 2 - S(112), S(62), S(224))
					draw.SimpleText(def.tag, "ZPH.cap", S(20), S(20), C.orange)
					draw.SimpleText(def.name, "ZPH.lg", S(20), S(34), C.text)
					local text
					if D().active == id then
						text = "In use"
					elseif def.free or owned then
						text = "Owned"
					else
						text = "From " .. ZPH.Fmt(Price(id))
					end
					draw.SimpleText(text, "ZPH.md", S(20), h - S(30), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.RoundedBox(S(16), w - S(92), h - S(46), S(76), S(32), C.accent)
					draw.SimpleText((def.free or owned) and "View" or "Buy", "ZPH.mdb", w - S(54), h - S(30), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				card.DoClick = function()
					UI.Click()
					root:ShowProduct(id)
				end
			end
			self:InvalidateLayout(true)
		end

		function root:ShowProduct(id)
			self.Product = id
			self.Page = "product"
			local def = ZPH.Phones[id]
			local owned = D().owned[id]
			self.ColorPick = self.ColorPick or {}
			local pick = owned or self.ColorPick[id] or def.colors[1].id
			if self.ColorPick[id] then pick = self.ColorPick[id] end
			body:Clear()

			local h = UI.Header(body, def.name, function() root:ShowHome() end)
			h.BackText = "Store"
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), 0, S(16), S(4))

			local hero = vgui.Create("DPanel", scroll)
			hero:Dock(TOP)
			hero:SetTall(S(340))
			hero.Paint = function(s, w, hh)
				DrawProduct(id, pick, w / 2 - S(165), S(5), S(330))
			end

			local colorName = vgui.Create("DPanel", scroll)
			colorName:Dock(TOP)
			colorName:SetTall(S(26))
			colorName.Paint = function(s, w, hh)
				draw.SimpleText(ZPH.PhoneColor(def, pick).name, "ZPH.md", w / 2, hh / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			if #def.colors > 1 then
				local action
				Dots(scroll, def, pick, function(c)
					pick = c
					self.ColorPick[id] = c
					if action then action() end
				end)

				-- дія залежить від вибраного кольору, тому панель перебудовується
				local holder = vgui.Create("DPanel", scroll)
				holder:Dock(TOP)
				holder:SetTall(S(120))
				holder:DockMargin(0, S(8), 0, S(8))
				holder.Paint = UI.Nop
				action = function()
					holder:Clear()
					local function Big(text, col, fn, label)
						local b = UI.Button(holder, text, fn, col)
						b:Dock(TOP)
						b:SetTall(S(52))
						b:DockMargin(0, 0, 0, S(8))
						b.ZPH_Label = label
						return b
					end
					owned = D().owned[id]
					if not owned then
						Big("Buy · " .. ZPH.Fmt(Price(id)), C.accent, function()
							Confirm("Buy " .. def.name .. "?", ZPH.PhoneColor(def, pick).name .. " for " .. ZPH.Fmt(Price(id)) .. ". You keep it forever and cannot sell it back. It changes only how your phone looks.", "Buy", function()
								ZPH.Send("phones_buy", { model = id, color = pick })
							end)
						end, "BuyPhone")
					else
						if owned ~= pick then
							Big("Change Color · " .. ZPH.Fmt(D().colorPrice), C.accent, function()
								Confirm("Change color?", "Repaint your " .. def.name .. " to " .. ZPH.PhoneColor(def, pick).name .. " for " .. ZPH.Fmt(D().colorPrice) .. ".", "Change", function()
									ZPH.Send("phones_color", { model = id, color = pick })
								end)
							end, "ChangeColor")
						end
						if D().active == id then
							Big("In Use", C.fill, function() end, "InUse")
						else
							Big("Use This iPhone", C.fill, function() ZPH.Send("phones_use", { model = id }) end, "UsePhone")
						end
					end
				end
				action()
				root.RefreshAction = action
			else
				local b = UI.Button(scroll, D().active == id and "In Use" or "Use This iPhone", function()
					ZPH.Send("phones_use", { model = id })
				end, C.fill)
				b:Dock(TOP)
				b:SetTall(S(52))
				b:DockMargin(0, S(8), 0, S(16))
				b.ZPH_Label = "UsePhone"
				root.RefreshAction = function()
					if IsValid(b) then b.Label = D().active == id and "In Use" or "Use This iPhone" end
				end
			end

			local g = UI.Group(scroll)
			for _, line in ipairs(def.about or {}) do
				UI.Row(g, { label = line, reserve = S(24) })
			end
			self:InvalidateLayout(true)
		end

		-- ===== Суперадмін =====
		function root:ShowAdmin()
			self.Page = "admin"
			body:Clear()
			local h = UI.Header(body, "Store Admin", function() root:ShowHome() end)
			h.BackText = "Store"
			local scroll = UI.Scroll(body)
			scroll:Dock(FILL)
			scroll:DockMargin(S(16), S(4), S(16), S(4))

			local function PriceRow(title, key, value)
				local row = vgui.Create("DPanel", scroll)
				row:Dock(TOP)
				row:SetTall(S(60))
				row:DockMargin(0, 0, 0, S(8))
				row.Paint = function(s, w, hh)
					draw.RoundedBox(S(14), 0, 0, w, hh, C.card)
					draw.SimpleText(title, "ZPH.sm", S(14), hh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				local entry = UI.Entry(row, "Price", true)
				entry:SetText(tostring(value))
				local save = UI.Button(row, "Save", function()
					ZPH.Send("phones_price", { model = key, price = tonumber(entry:GetText()) or 0 })
				end, C.accent, "ZPH.sm")
				row.PerformLayout = function(s, w, hh)
					save:SetSize(S(68), S(40))
					save:SetPos(w - S(78), S(10))
					entry:SetSize(S(120), S(40))
					entry:SetPos(w - S(206), S(10))
				end
			end

			UI.Caption(scroll, "PRICES"):DockMargin(S(4), 0, 0, S(6))
			PriceRow("18 Pro Max", "pro18", Price("pro18"))
			PriceRow("Duo", "duo", Price("duo"))
			PriceRow("Color change", "color", D().colorPrice)

			UI.Caption(scroll, "GIVE OR TAKE A PHONE"):DockMargin(S(4), S(10), 0, S(6))
			local phone = "pro18"
			local seg = UI.Segment(scroll, { "18 Pro Max", "Duo" }, 1, function(i) phone = i == 1 and "pro18" or "duo" end)
			seg:Dock(TOP)
			seg:SetTall(S(38))
			seg:DockMargin(0, 0, 0, S(8))

			local pl = UI.PlayerList(scroll, false, false)
			pl:Dock(TOP)
			pl:SetTall(S(280))
			pl:DockMargin(0, 0, 0, S(8))

			local row = vgui.Create("DPanel", scroll)
			row:Dock(TOP)
			row:SetTall(S(50))
			row.Paint = UI.Nop
			local give = UI.Button(row, "Give", function()
				local sid = pl:GetFirst()
				if not sid then ZPH.Notify("Select a player", "", "err") return end
				ZPH.Send("phones_give", { sid = sid, model = phone })
			end, C.green)
			local take = UI.Button(row, "Take", function()
				local sid = pl:GetFirst()
				if not sid then ZPH.Notify("Select a player", "", "err") return end
				ZPH.Send("phones_take", { sid = sid, model = phone })
			end, C.red)
			row.PerformLayout = function(s, w, hh)
				give:SetPos(0, 0)
				give:SetSize(w / 2 - S(4), hh)
				take:SetPos(w / 2 + S(4), 0)
				take:SetSize(w / 2 - S(4), hh)
			end
			self:InvalidateLayout(true)
		end

		function root:OnData(action)
			if action ~= "phones" then return end
			if self.Page == "product" and self.Product then
				self:ShowProduct(self.Product)
			end
		end

		function root:OnBack()
			if self.Page ~= "home" then
				self:ShowHome()
				return true
			end
		end

		function root:OnSwipe(dir)
			if dir == "right" and self.Page ~= "home" then
				UI.Click()
				self:ShowHome()
				return true
			end
		end

		root:ShowHome()
		timer.Simple(0.05, function() ZPH.Send("phones_get") end)
	end,
})

