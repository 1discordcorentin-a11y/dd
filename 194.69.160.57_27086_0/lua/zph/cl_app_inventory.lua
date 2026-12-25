-- oink.industries
-- lua source: lua/zph/cl_app_inventory.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function TimeText(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local minutes = math.floor(seconds / 60)
	local remainder = seconds % 60
	if minutes >= 60 then return math.floor(minutes / 60) .. "h " .. (minutes % 60) .. "m " .. remainder .. "s" end
	return minutes .. "m " .. remainder .. "s"
end

local KIND_ICON = {
	hp = "plus", armor = "check", ammo = "star", weapon = "flag", entity = "box",
	prop = "hammer", npc = "user", vehicle = "car", noclip = "wind",
}

local function Text(parent, value, font, color)
	local label = UI.Label(parent, value, font or "ZPH.sm", color or C.text)
	label:Dock(TOP)
	label:SetTall(S(22))
	return label
end

local function SellItem(item)
	local modal = UI.Modal(ZPH.Screen, "List Item for Auction", S(380))
	local body = modal.Body
	Text(body, ZPH.NiceName(item.name) .. (item.kind == "noclip" and (" · " .. item.amount .. " minutes") or ""), "ZPH.sm", C.text)
	Text(body, "Starting bid", "ZPH.xs", C.sub)
	local price = UI.Entry(body, "1000", true)
	price:Dock(TOP)
	price:SetTall(S(38))
	price:DockMargin(0, 0, 0, S(5))
	price:SetText("1000")
	Text(body, "Auction length in minutes · 1–10080", "ZPH.xs", C.sub)
	local duration = UI.Entry(body, "60", true)
	duration:Dock(TOP)
	duration:SetTall(S(38))
	duration:DockMargin(0, 0, 0, S(5))
	duration:SetText("60")
	Text(body, "Your item will be returned if the auction is cancelled.", "ZPH.xs", C.sub)
	local submit = UI.Button(body, "List Item", function()
		ZPH.Send("auction_resell", {
			inventoryID = item.id,
			price = tonumber(price:GetText()) or 0,
			auctionMinutes = tonumber(duration:GetText()) or 0,
		})
		modal:Close()
	end, C.purple)
	submit:Dock(BOTTOM)
	submit:SetTall(S(44))
end

local function ConfirmDelete(title, line, buttonText, onYes)
	local modal = UI.Modal(ZPH.Screen, title, S(230))
	local body = modal.Body
	Text(body, line, "ZPH.sm", C.text)
	Text(body, "This cannot be undone. Money is not refunded.", "ZPH.xs", C.sub)
	local row = vgui.Create("DPanel", body)
	row:Dock(BOTTOM)
	row:SetTall(S(44))
	row.Paint = function() end
	local half = math.floor((body:GetWide() - S(8)) / 2)
	local cancel = UI.Button(row, "Cancel", function() modal:Close() end, C.card2)
	cancel:Dock(LEFT)
	cancel:SetWide(half)
	local yes = UI.Button(row, buttonText, function()
		onYes()
		modal:Close()
	end, C.red)
	yes:Dock(RIGHT)
	yes:SetWide(half)
end

local KIND_COLOR = {
	hp = Color(255, 75, 105), armor = Color(0, 170, 155), ammo = Color(255, 170, 35),
	weapon = Color(245, 75, 70), entity = Color(45, 145, 255), prop = Color(60, 185, 115),
	npc = Color(165, 95, 230), vehicle = Color(20, 175, 200), noclip = Color(100, 210, 255),
}

local function ItemModel(item)
	if item.kind == "weapon" and weapons and weapons.GetStored then
		local definition = weapons.GetStored(item.class)
		if definition and isstring(definition.WorldModel) then return definition.WorldModel end
	end
	if item.kind == "prop" and isstring(item.class) and string.sub(string.lower(item.class), -4) == ".mdl" then return item.class end
	local listName = ({ entity = "SpawnableEntities", npc = "NPC", vehicle = "Vehicles" })[item.kind]
	if listName and list and list.Get then
		local definition = (list.Get(listName) or {})[item.class]
		if definition then
			local model = definition.Model
			if item.kind == "npc" and not model and istable(definition.Models) then model = definition.Models[1] end
			if isstring(model) and model ~= "" then return model end
		end
	end
	return nil
end

-- Картинка предмета: значок гри, фото за посиланням або прев'ю моделі
local function ItemArt(item)
	local iconPath = string.Trim(tostring(item.icon or ""))
	local remoteURL
	if string.sub(string.lower(iconPath), 1, 8) == "https://" then remoteURL = iconPath iconPath = "" end
	if not remoteURL then
		iconPath = ZPH.GameIconPath(iconPath, item.class)
		if string.sub(string.lower(iconPath), -4) == ".mdl" then iconPath = "" end
	end
	local material = iconPath ~= "" and Material(iconPath, "smooth") or nil
	if material and material:IsError() then material = nil end
	local modelPath = not material and not remoteURL and ItemModel(item) or nil
	return function(x, y, w, h)
		local K = ZPH.AppKit
		local mat = material or (remoteURL and ZPH.RemoteMaterial(remoteURL))
		if mat then
			draw.RoundedBox(S(12), x, y, w, h, C.card2)
			local sz = math.min(w, h) - S(12)
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(x + (w - sz) / 2, y + (h - sz) / 2, sz, sz)
		elseif modelPath then
			K.DrawModel(modelPath, x, y, w, h, KIND_ICON[item.kind] or "bag", KIND_COLOR[item.kind])
		else
			local col = KIND_COLOR[item.kind] or C.accent
			draw.RoundedBox(S(12), x, y, w, h, K.Alpha(col, 50))
			UI.Icon(KIND_ICON[item.kind] or "bag", x + w / 2, y + h / 2, math.min(w, h) * 0.42, col, S(2))
		end
	end
end

-- Рюкзак з речами
local function BagArt(x, y, w, h)
	local s = math.min(w, h)
	local cx, cy = x + w * 0.56, y + h * 0.52
	UI.Circle(cx, cy - s * 0.02, s * 0.46, Color(255, 255, 255, 24), 40)
	local bob = math.sin(RealTime() * 2) * S(2)
	draw.RoundedBox(s * 0.12, cx - s * 0.26, cy - s * 0.2 + bob, s * 0.52, s * 0.52, color_white)
	UI.Ring(cx, cy - s * 0.2 + bob, s * 0.13, math.max(2, S(4)), color_white, 180, 360, 20)
	draw.RoundedBox(s * 0.05, cx - s * 0.18, cy + bob, s * 0.36, s * 0.16, Color(80, 170, 255))
	draw.RoundedBox(s * 0.02, cx - s * 0.04, cy + s * 0.04 + bob, s * 0.08, s * 0.08, color_white)
end

ZPH.RegisterApp("inventory", {
	name = "Inventory", icon = "box", asset = "", c1 = Color(80, 195, 255), c2 = Color(45, 115, 210),
	build = function(root)
		local K = ZPH.AppKit
		local header = UI.Header(root, "Inventory", ZPH.Home)
		local refresh = UI.IconButton(header, "refresh", function() ZPH.Send("inventory_get") end, C.accent, C.fill)
		refresh:SetSize(S(34), S(34))
		local clearAll = UI.IconButton(header, "trash", function()
			local items = (ZPH.Data.inventory or {}).list or {}
			if #items == 0 then ZPH.Notify("Inventory is already empty", nil, "info") return end
			ConfirmDelete("Clear Inventory", "Delete all " .. #items .. (#items == 1 and " item?" or " items?"), "Delete all", function()
				ZPH.Send("inventory_clear")
			end)
		end, C.red, C.fill)
		clearAll:SetSize(S(34), S(34))
		header.PerformLayout = function(s, w)
			refresh:SetPos(w - S(48), S(8))
			clearAll:SetPos(w - S(88), S(8))
		end

		local list = UI.Scroll(root)
		list:Dock(FILL)
		list:DockMargin(S(16), S(4), S(16), S(6))

		local function Totals()
			local items = (ZPH.Data.inventory or {}).list or {}
			local sum = 0
			for _, it in ipairs(items) do sum = sum + (tonumber(it.purchasePrice) or 0) end
			return #items, sum
		end

		function root:Rebuild()
			local data = ZPH.Data.inventory
			if not data then return end
			local saved = list:GetVBar():GetScroll()
			list:Clear()

			K.Hero(list, {
				c1 = Color(90, 190, 255), c2 = Color(24, 70, 170), label = "IN YOUR POCKETS", art = BagArt,
				value = function()
					local n = Totals()
					return n == 1 and "1 item" or (n .. " items")
				end,
				sub = function()
					local _, sum = Totals()
					return "Worth " .. ZPH.Fmt(sum) .. " in the shop. Use them, sell them, or risk them in Upgrader."
				end,
			})

			local items = data.list or {}
			K.Section(list, "Items")
			if #items == 0 then
				K.Empty(list, "box", "Inventory is empty", "Everything you buy in Shop lands here.", Color(80, 170, 255))
			else
				local grid = vgui.Create("DPanel", list)
				grid:Dock(TOP)
				grid:DockMargin(0, 0, 0, S(14))
				grid.Paint = UI.Nop
				local tiles = {}
				for _, entry in ipairs(items) do
					local item = entry
					local isPass = item.kind == "noclip" and item.class == "temporary_noclip"
					local canSell = item.resellable == true and item.usedOnce ~= true and not (isPass and item.active)
					local art = ItemArt(item)
					local tile = vgui.Create("DPanel", grid)
					tile.ZPH_Label = item.name
					tile.Paint = function(s, w, h)
						draw.RoundedBox(S(16), 0, 0, w, h, C.card)
						art(S(10), S(10), w - S(20), w - S(34))
						draw.SimpleText(UI.Trunc(ZPH.NiceName(item.name or "Item"), "ZPH.head", w - S(24)), "ZPH.head", S(12), w - S(16), C.text)
						local detail, col
						if item.kind == "noclip" then
							detail, col = (item.active and "On · " or "Time left · ") .. TimeText(item.remainingSeconds), item.active and C.green or C.sub
						else
							detail, col = "Bought for " .. ZPH.Fmt(item.purchasePrice or 0), C.sub
						end
						draw.SimpleText(UI.Trunc(detail, "ZPH.xs", w - S(24)), "ZPH.xs", S(12), w + S(8), col)
						if item.resellable then K.Pill(S(16), S(16), "Resellable", C.purple, "ZPH.cap") end
					end
					local del = UI.IconButton(tile, "trash", function()
						ConfirmDelete("Delete Item", "Delete " .. tostring(item.name or "this item") .. "?", "Delete", function()
							ZPH.Send("inventory_delete", { id = item.id })
						end)
					end, C.red, C.card)
					local use = UI.Button(tile, isPass and (item.active and "Turn off" or "Turn on") or "Use", function()
						ZPH.Send(isPass and "inventory_toggle" or "inventory_use", { id = item.id })
					end, item.active and C.red or C.green, "ZPH.head")
					use.Radius = S(10)
					local sell = canSell and UI.Button(tile, "Sell", function() SellItem(item) end, C.purple, "ZPH.head") or nil
					if sell then sell.Radius = S(10) end
					tile.PerformLayout = function(s, w, h)
						del:SetSize(S(30), S(30))
						del:SetPos(w - S(46), S(16))
						if sell then
							local bw = (w - S(24) - S(8)) / 2
							use:SetSize(bw, S(36)) use:SetPos(S(12), h - S(48))
							sell:SetSize(bw, S(36)) sell:SetPos(S(12) + bw + S(8), h - S(48))
						else
							use:SetSize(w - S(24), S(36)) use:SetPos(S(12), h - S(48))
						end
					end
					tiles[#tiles + 1] = tile
				end
				local gap = S(10)
				grid.PerformLayout = function(s, w)
					if w <= 0 then return end
					local cols = math.max(2, math.floor(w / S(210)))
					local tw = math.floor((w - gap * (cols - 1)) / cols)
					local th = tw + S(82)
					for i, t in ipairs(tiles) do
						t:SetPos(((i - 1) % cols) * (tw + gap), math.floor((i - 1) / cols) * (th + gap))
						t:SetSize(tw, th)
					end
					local rows = math.ceil(#tiles / cols)
					local h = math.max(0, rows * th + (rows - 1) * gap)
					if s:GetTall() ~= h then s:SetTall(h) end
				end
			end

			K.Section(list, "What you can do")
			local g = UI.Group(list)
			UI.Row(g, { label = "Shop", sub = "Buy more items", drawIcon = K.Tile(Color(10, 132, 255), "bag"), chevron = true, onClick = function() ZPH.OpenApp("shop") end })
			UI.Row(g, { label = "Upgrader", sub = "Risk an item for a more expensive one", drawIcon = K.Tile(Color(255, 159, 10), "upgrader"), chevron = true, onClick = function() ZPH.OpenApp("upgrader") end })
			UI.Row(g, { label = "Marketplace", sub = "Resellable items go up for auction here", drawIcon = K.Tile(C.purple, "cart"), chevron = true, onClick = function() ZPH.OpenApp("market") end })

			list:InvalidateLayout(true)
			timer.Simple(0, function() if IsValid(list) then list:GetVBar():SetScroll(saved) end end)
		end

		function root:OnData(action)
			if action == "inventory" then self:Rebuild() end
		end

		root.NextPoll = CurTime() + 10
		root.Think = function(s)
			if CurTime() >= s.NextPoll then
				s.NextPoll = CurTime() + 10
				ZPH.Send("inventory_get")
			end
		end
		ZPH.Send("inventory_get")
		if ZPH.Data.inventory then root:Rebuild() end
	end,
})

