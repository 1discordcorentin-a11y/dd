-- oink.industries
-- lua source: lua/zph/cl_app_upgrader.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function Percent(bps)
	local value = string.format("%.2f", (tonumber(bps) or 0) / 100)
	value = string.gsub(value, "0+$", "")
	value = string.gsub(value, "%.$", "")
	return value .. "%"
end

local function Multiplier(chanceBps)
	chanceBps = math.max(1, tonumber(chanceBps) or 1)
	return 10000 / chanceBps
end

local function ReadBet(entry)
	return math.floor(tonumber(IsValid(entry) and entry:GetText() or "") or 0)
end

local KIND_ICON = { hp = "plus", armor = "check", ammo = "star", weapon = "flag", entity = "box", prop = "hammer", npc = "user", vehicle = "car", noclip = "wind" }
local KIND_COLOR = {
	hp = Color(255, 75, 105), armor = Color(0, 170, 155), ammo = Color(255, 170, 35),
	weapon = Color(245, 75, 70), entity = Color(45, 145, 255), prop = Color(60, 185, 115),
	npc = Color(165, 95, 230), vehicle = Color(20, 175, 200), noclip = Color(100, 210, 255),
}
local avatarMaterials = {}

local function ItemAvatarMaterial(item)
	local path = string.Trim(tostring(item.icon or ""))
	if string.sub(string.lower(path), 1, 8) == "https://" then
		path = ZPH.RemoteImage(path)
		if not path then return nil end
	else
		path = ZPH.GameIconPath(path, item.class)
	end
	if path == "" or string.sub(string.lower(path), -4) == ".mdl" then return nil end
	if not avatarMaterials[path] then avatarMaterials[path] = Material(path, "smooth") end
	local material = avatarMaterials[path]
	return material and not material:IsError() and material or nil
end

local function DrawItemAvatar(item, x, y, size)
	local color = KIND_COLOR[item.kind] or Color(80, 105, 135)
	draw.RoundedBox(S(9), x, y, size, size, color)
	local material = ItemAvatarMaterial(item)
	if material then
		surface.SetMaterial(material)
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(x + S(3), y + S(3), size - S(6), size - S(6))
	else
		UI.Icon(KIND_ICON[item.kind] or "bag", x + size / 2, y + size / 2, size * 0.52, color_white, S(2))
	end
end

local function ItemModel(item)
	if item.kind == "weapon" and weapons and weapons.GetStored then
		local definition = weapons.GetStored(item.class)
		if definition and isstring(definition.WorldModel) and definition.WorldModel ~= "" then return definition.WorldModel end
	end
	if item.kind == "prop" and isstring(item.class) and string.sub(string.lower(item.class), -4) == ".mdl" then return item.class end
	local lists = {
		entity = "SpawnableEntities", npc = "NPC", vehicle = "Vehicles",
	}
	local listName = lists[item.kind]
	if listName and list and list.Get then
		local entries = list.Get(listName) or {}
		local definition = entries[item.class]
		if definition then
			local model = definition.Model
			if item.kind == "npc" and definition.Model == nil and istable(definition.Models) then model = definition.Models[1] end
			if isstring(model) and model ~= "" then return model end
		end
	end
	return nil
end

ZPH.RegisterApp("upgrader", {
	name = "Upgrader", icon = "upgrader", asset = "",
	c1 = Color(255, 211, 35), c2 = Color(194, 115, 0),
	build = function(root)
		root.Paint = function(s, w, h) draw.RoundedBox(0, 0, 0, w, h, Color(13, 14, 18)) end
		UI.Header(root, "UPGRADER", ZPH.Home)
		root.Data = ZPH.Data.upgrader
		root.AvailableChanceBps = {}
		root.SelectedChanceBps = root.SelectedChanceBps or 5000
		root.PendingSpin = false

		local content = UI.Scroll(root)
		content:Dock(FILL)
		content:DockMargin(S(12), 0, S(12), S(8))
		root.Mode = root.Mode or "money"
		root.SelectedInventoryID = root.SelectedInventoryID or 0
		root.SelectedTargetID = root.SelectedTargetID or 0
		root.ExtraValue = root.ExtraValue or "0"

		local modeBar = vgui.Create("DPanel", content)
		modeBar:Dock(TOP)
		modeBar:SetTall(S(50))
		modeBar:DockMargin(0, S(4), 0, S(7))
		modeBar.Paint = UI.Nop
		local moneyModeButton = UI.Button(modeBar, "Money Upgrade", function()
			if root.SetMode then root:SetMode("money") end
		end, Color(54, 61, 77), "ZPH.xs")
		local itemModeButton = UI.Button(modeBar, "Shop Item Upgrade", function()
			if root.SetMode then root:SetMode("item") end
		end, Color(54, 61, 77), "ZPH.xs")
		modeBar.PerformLayout = function(s)
			local half = (s:GetWide() - S(8)) / 2
			moneyModeButton:SetPos(0, 0)
			moneyModeButton:SetSize(half, s:GetTall())
			itemModeButton:SetPos(half + S(8), 0)
			itemModeButton:SetSize(half, s:GetTall())
		end

		local setup = vgui.Create("DPanel", content)
		setup:Dock(TOP)
		setup:SetTall(S(166))
		setup:DockMargin(0, S(4), 0, S(8))
		local betEntry
		setup.Paint = function(s, w, h)
			local half = (w - S(8)) / 2
			draw.RoundedBox(S(16), 0, 0, half, h, Color(27, 29, 37))
			draw.RoundedBox(S(16), half + S(8), 0, half, h, Color(27, 29, 37))
			draw.SimpleText("Your bet", "ZPH.sm", S(12), S(16), Color(185, 190, 204))
			local data = root.Data
			draw.SimpleText("Balance  " .. ZPH.Fmt(data and data.balance or 0), "ZPH.xs", S(12), S(39), C.green)
			local bet = ReadBet(betEntry)
			draw.SimpleText("If you win  " .. ZPH.Fmt(math.floor(bet * Multiplier(root.SelectedChanceBps or 5000))), "ZPH.xs", S(12), S(118), C.orange)

			local x = half + S(20)
			local chance = root.SelectedChanceBps or 5000
			draw.SimpleText("Win chance", "ZPH.sm", x, S(16), Color(185, 190, 204))
			draw.SimpleText("Real chance · " .. Percent(chance), "ZPH.xs", x, S(43), C.text)
			draw.SimpleText("Payout  ×" .. string.format("%.2f", Multiplier(chance)), "ZPH.sm", x, S(70), C.orange)
			draw.SimpleText("Win returns bet × multiplier", "ZPH.xs", x, S(146), C.sub)
		end

		betEntry = UI.Entry(setup, "Enter amount", true)
		betEntry:SetText(root.BetValue or tostring(root.Data and root.Data.minBet or 1))
		betEntry.OnChange = function(s) root.BetValue = s:GetText() or "" end
		betEntry.PerformLayout = function(s)
			local half = (setup:GetWide() - S(8)) / 2
			s:SetPos(S(10), S(76))
			s:SetSize(half - S(20), S(36))
		end

		local chanceCycle
		local ownedList, targetList, extraEntry
		local function SetChoiceEnabled(enabled)
			if IsValid(chanceCycle) then
				for _, child in ipairs(chanceCycle:GetChildren()) do child:SetEnabled(enabled) end
			end
			if IsValid(betEntry) then betEntry:SetEnabled(enabled) end
			if IsValid(ownedList) then ownedList:SetMouseInputEnabled(enabled) end
			if IsValid(targetList) then targetList:SetMouseInputEnabled(enabled) end
			if IsValid(extraEntry) then extraEntry:SetEnabled(enabled) end
		end
		local function RefreshChanceCycle()
			local chances = root.Data and root.Data.chances or {}
			local options, selectedIndex, selectedFound = {}, 1, false
			root.AvailableChanceBps = {}
			for i, chanceBps in ipairs(chances) do
				chanceBps = tonumber(chanceBps) or 0
				if chanceBps > 0 then
					root.AvailableChanceBps[#root.AvailableChanceBps + 1] = chanceBps
					options[#options + 1] = Percent(chanceBps)
					if root.SelectedChanceBps == chanceBps then
						selectedIndex = #options
						selectedFound = true
					end
				end
			end
			if #options == 0 then options[1] = "Loading…" end
			if #root.AvailableChanceBps > 0 then
				if not selectedFound then
					selectedIndex = 1
					for i, chanceBps in ipairs(root.AvailableChanceBps) do
						if chanceBps == 5000 then selectedIndex = i break end
					end
				end
				root.SelectedChanceBps = root.AvailableChanceBps[selectedIndex]
			else
				root.SelectedChanceBps = nil
			end
			if IsValid(chanceCycle) then
				chanceCycle.Opts = options
				chanceCycle.Idx = selectedIndex
			end
		end

		chanceCycle = UI.Cycle(setup, { "Loading…" }, 1, function(index)
			local chanceBps = root.AvailableChanceBps[index]
			if not chanceBps then return end
			root.SelectedChanceBps = chanceBps
			if IsValid(root.Wheel) then
				root.Wheel.Result = nil
				root.Wheel.ResultShown = false
			end
		end)
		chanceCycle.PerformLayout = function(s)
			local half = (setup:GetWide() - S(8)) / 2
			s:SetPos(half + S(10), S(91))
			s:SetSize(half - S(20), S(36))
		end

		local itemPanel = vgui.Create("DPanel", content)
		itemPanel:Dock(TOP)
		itemPanel:SetTall(S(342))
		itemPanel:DockMargin(0, S(2), 0, S(8))
		ownedList = UI.Scroll(itemPanel)
		targetList = UI.Scroll(itemPanel)
		local itemTileSize = 0
		local function LayoutItemLists(s)
			local width = s:GetWide()
			if width <= S(100) then return end
			itemTileSize = math.floor((width - S(32)) / 2)
			local ownTop = S(27)
			local targetLabel = ownTop + itemTileSize + S(8)
			local targetTop = targetLabel + S(17)
			local extraLabel = targetTop + itemTileSize + S(8)
			local extraTop = extraLabel + S(17)
			local chanceY = extraTop + S(43)
			s.TargetLabelY = targetLabel
			s.ExtraLabelY = extraLabel
			s.ExtraEntryY = extraTop
			s.ChanceY = chanceY
			ownedList:SetPos(S(10), ownTop)
			ownedList:SetSize(width - S(20), itemTileSize)
			targetList:SetPos(S(10), targetTop)
			targetList:SetSize(width - S(20), itemTileSize)
			local totalHeight = chanceY + S(20)
			if math.abs(s:GetTall() - totalHeight) > 1 then s:SetTall(totalHeight) end
		end
		itemPanel.PerformLayout = LayoutItemLists
		itemPanel.Paint = function(s, w, h)
			local data = root.Data or {}
			local selected = root.SelectedUpgradeItem
			local target = root.SelectedUpgradeTarget
			local extra = math.max(0, math.floor(tonumber(IsValid(extraEntry) and extraEntry:GetText() or root.ExtraValue) or 0))
			draw.RoundedBox(S(16), 0, 0, w, h, Color(27, 29, 37))
			draw.SimpleText("YOUR ITEMS · scroll or swipe to choose", "ZPH.xs", S(10), S(13), Color(185, 190, 204))
			draw.SimpleText("SHOP TARGET · must cost more", "ZPH.xs", S(10), s.TargetLabelY or S(145), Color(185, 190, 204))
			draw.SimpleText("Add wallet money", "ZPH.xs", S(10), s.ExtraLabelY or S(279), Color(185, 190, 204))
			draw.SimpleText("Wallet " .. ZPH.Fmt(data.balance or 0), "ZPH.xs", w - S(10), s.ExtraLabelY or S(279), C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			local chanceText = "Chance —"
			if selected and target and target.price > 0 then
				local rawChance = math.floor((selected.purchasePrice + extra) * 10000 / target.price)
				local chance = math.min(tonumber(data.maxChanceBps) or 2500, rawChance)
				chanceText = "Chance " .. Percent(chance)
			end
			draw.SimpleText(chanceText, "ZPH.sm", w - S(10), s.ChanceY or S(322), C.yellow, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		local function MakeChoiceTile(parent, item, price, selected, tileSize, onTap)
			local tile = vgui.Create("DButton", parent)
			tile:SetText("")
			tile:SetSize(tileSize, tileSize)
			tile.DoClick = function()
				if not root.PendingSpin then onTap() end
			end
			local avatar = ItemAvatarMaterial(item)
			local remoteIcon = string.sub(string.lower(tostring(item.icon or "")), 1, 8) == "https://"
			local modelPath = not avatar and not remoteIcon and ItemModel(item) or nil
			local imageSize = math.floor(tileSize * 0.55)
			if modelPath and util.IsValidModel(modelPath) then
				local model = vgui.Create("SpawnIcon", tile)
				model:SetSize(imageSize, imageSize)
				model:SetPos(math.floor((tileSize - imageSize) / 2), S(6))
				model:SetModel(modelPath)
				model:SetMouseInputEnabled(false)
				model:SetKeyboardInputEnabled(false)
			else
				modelPath = nil
			end
			tile.Paint = function(s, w, h)
				local background = selected and Color(49, 76, 103) or Color(36, 40, 50)
				draw.RoundedBox(S(15), 0, 0, w, h, background)
				if selected then
					surface.SetDrawColor(100, 198, 255, 190)
					draw.RoundedBoxOutlined(S(15), 0, 0, w, h, Color(0, 0, 0, 0), Color(100, 198, 255, 220), S(1))
				end
				if not modelPath then DrawItemAvatar(item, math.floor((w - imageSize) / 2), S(6), imageSize) end
				draw.SimpleText(UI.Trunc(item.name or "Item", "ZPH.xs", w - S(10)), "ZPH.xs", w / 2, h - S(36), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(ZPH.Fmt(price), "ZPH.xs", w / 2, h - S(18), selected and C.yellow or C.green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return tile
		end

		local function RefreshItemPanel()
			local data = root.Data or {}
			if itemPanel:GetWide() <= S(100) then
				root.ItemPanelRefreshPending = true
				return
			end
			LayoutItemLists(itemPanel)
			if itemTileSize <= S(80) then
				root.ItemPanelRefreshPending = true
				return
			end
			root.ItemPanelRefreshPending = false
			local ownedItems = data.ownedItems or {}
			local shopItems = data.shopItems or {}
			local extra = math.max(0, math.floor(tonumber(IsValid(extraEntry) and extraEntry:GetText() or root.ExtraValue) or 0))
			root.ExtraValue = tostring(extra)
			local ownedScroll = ownedList:GetVBar():GetScroll()
			local targetScroll = targetList:GetVBar():GetScroll()
			local selectedItem
			for _, item in ipairs(ownedItems) do
				if tonumber(item.id) == tonumber(root.SelectedInventoryID) then selectedItem = item break end
			end
			if #ownedItems > 0 and not selectedItem then
				selectedItem = ownedItems[1]
				root.SelectedInventoryID = tonumber(selectedItem.id) or 0
			end
			root.SelectedUpgradeItem = selectedItem
			ownedList:Clear()
			if #ownedItems == 0 then
				local empty = vgui.Create("DPanel", ownedList)
				empty:Dock(TOP)
				empty:SetTall(itemTileSize)
				empty.Paint = function(s, w, h) draw.SimpleText("No unused items in Inventory", "ZPH.xs", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			else
				local grid = vgui.Create("DIconLayout", ownedList)
				grid:Dock(TOP)
				grid:SetWide(itemTileSize * 2 + S(8))
				grid:SetSpaceX(S(8))
				grid:SetSpaceY(S(8))
				for _, item in ipairs(ownedItems) do
					local choice = item
					local tile = MakeChoiceTile(grid, choice, choice.purchasePrice or 0, tonumber(choice.id) == tonumber(root.SelectedInventoryID), itemTileSize, function()
						if root.PendingSpin then return end
						root.SelectedInventoryID = tonumber(choice.id) or 0
						if IsValid(root.Wheel) and not root.PendingSpin then root.Wheel.Result = nil root.Wheel.ResultShown = false end
						RefreshItemPanel()
					end)
					grid:Add(tile)
				end
				grid:InvalidateLayout(true)
			end
			ownedList:GetVBar():SetScroll(ownedScroll)

			local eligibleTargets, selectedTarget = {}, nil
			local minTargetPrice = selectedItem and ((tonumber(selectedItem.purchasePrice) or 0) + extra) or 0
			for _, item in ipairs(shopItems) do
				if (tonumber(item.price) or 0) > minTargetPrice then
					eligibleTargets[#eligibleTargets + 1] = item
					if tonumber(item.id) == tonumber(root.SelectedTargetID) then
						selectedTarget = item
					end
				end
			end
			if #eligibleTargets > 0 and not selectedTarget then selectedTarget = eligibleTargets[1] end
			root.SelectedTargetID = selectedTarget and (tonumber(selectedTarget.id) or 0) or 0
			root.SelectedUpgradeTarget = selectedTarget
			targetList:Clear()
			if #eligibleTargets == 0 then
				local empty = vgui.Create("DPanel", targetList)
				empty:Dock(TOP)
				empty:SetTall(itemTileSize)
				empty.Paint = function(s, w, h) draw.SimpleText("No more expensive Shop items for this stake", "ZPH.xs", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			else
				local grid = vgui.Create("DIconLayout", targetList)
				grid:Dock(TOP)
				grid:SetWide(itemTileSize * 2 + S(8))
				grid:SetSpaceX(S(8))
				grid:SetSpaceY(S(8))
				for _, item in ipairs(eligibleTargets) do
					local choice = item
					local tile = MakeChoiceTile(grid, choice, choice.price or 0, tonumber(choice.id) == tonumber(root.SelectedTargetID), itemTileSize, function()
						if root.PendingSpin then return end
						root.SelectedTargetID = tonumber(choice.id) or 0
						if IsValid(root.Wheel) and not root.PendingSpin then root.Wheel.Result = nil root.Wheel.ResultShown = false end
						RefreshItemPanel()
					end)
					grid:Add(tile)
				end
				grid:InvalidateLayout(true)
			end
			targetList:GetVBar():SetScroll(targetScroll)
			root.ItemChanceBps = nil
			if selectedItem and selectedTarget then
				local rawChance = math.floor((selectedItem.purchasePrice + extra) * 10000 / selectedTarget.price)
				root.ItemChanceBps = math.min(tonumber(data.maxChanceBps) or 2500, rawChance)
			end
		end

		extraEntry = UI.Entry(itemPanel, "0", true)
		extraEntry:SetText(root.ExtraValue)
		extraEntry.OnChange = function(s)
			root.ExtraValue = s:GetText() or "0"
			if IsValid(root.Wheel) and not root.PendingSpin then root.Wheel.Result = nil root.Wheel.ResultShown = false end
			RefreshItemPanel()
		end
		extraEntry.PerformLayout = function(s)
			s:SetPos(S(10), itemPanel.ExtraEntryY or S(297))
			s:SetSize((itemPanel:GetWide() - S(28)) / 2, S(32))
		end
		RefreshItemPanel()


		local wheel = vgui.Create("DPanel", content)
		root.Wheel = wheel
		wheel:Dock(TOP)
		wheel:SetTall(S(298))
		wheel:DockMargin(0, 0, 0, S(8))
		wheel.PointerAngle = 90
		wheel.Paint = function(s, w, h)
			draw.RoundedBox(S(18), 0, 0, w, h, Color(18, 20, 26))
			local itemMode = root.Mode == "item"
			local currentChance = itemMode and (root.ItemChanceBps or 0) or (root.SelectedChanceBps or 5000)
			local chanceBps = math.max(1, s.Spinning and (s.ActiveChanceBps or currentChance) or currentChance)
			local chance = chanceBps / 10000
			local bet = ReadBet(betEntry)
			local payout = math.floor(bet * Multiplier(chanceBps))
			local selectedItem = root.SelectedUpgradeItem
			local selectedTarget = root.SelectedUpgradeTarget
			local extra = math.max(0, math.floor(tonumber(IsValid(extraEntry) and extraEntry:GetText() or root.ExtraValue) or 0))
			local itemStake = selectedItem and ((tonumber(selectedItem.purchasePrice) or 0) + extra) or extra
			local cx, cy = w / 2, S(126)
			local radius = math.min(w * 0.43, S(106))
			UI.Ring(cx, cy, radius + S(10), S(2), Color(48, 49, 53), 0, 360, 72)
			UI.Ring(cx, cy, radius, S(18), Color(48, 49, 53), 0, 360, 72)
			local sweep = chance * 360
			UI.Ring(cx, cy, radius, S(18), Color(255, 190, 0), 90 - sweep / 2, 90 + sweep / 2, math.max(12, math.ceil(sweep / 3)))
			local angle = math.rad(s.PointerAngle or 90)
			local px, py = cx + math.cos(angle) * radius, cy + math.sin(angle) * radius
			UI.Circle(px, py, S(10), Color(255, 231, 54), 24)
			UI.Circle(cx, cy, radius - S(24), Color(29, 31, 38), 56)

			local result = s.Result
			draw.SimpleText(Percent(chanceBps), "ZPH.xxl", cx, cy - S(12), Color(255, 220, 38), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local centerDetail = itemMode and (selectedTarget and ("TARGET ×" .. string.format("%.2f", selectedTarget.price / math.max(1, itemStake))) or "Select target") or ("×" .. string.format("%.2f", Multiplier(chanceBps)))
			draw.SimpleText(centerDetail, "ZPH.md", cx, cy + S(25), Color(255, 190, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if s.Spinning then
				draw.SimpleText("ROLLING…", "ZPH.xs", cx, cy + S(49), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			local bottom = itemMode and ("RISK  " .. ZPH.Fmt(itemStake) .. "     ·     TARGET  " .. ZPH.Fmt(selectedTarget and selectedTarget.price or 0)) or ("BET  " .. ZPH.Fmt(bet) .. "     ·     WIN PAYOUT  " .. ZPH.Fmt(payout))
			local bottomColor = C.sub
			if result and s.ResultShown then
				if result.error then
					bottom, bottomColor = result.message or "No roll was made", C.orange
				elseif itemMode and result.itemUpgrade then
					bottom = result.won and ("WON  " .. tostring(result.targetName) .. " · " .. ZPH.Fmt(result.targetPrice)) or ("MISSED  " .. tostring(result.itemName) .. " was lost")
					bottomColor = result.won and C.green or C.red
				elseif not itemMode and not result.itemUpgrade and result.stake then
					bottom = result.won and ("WON  +" .. ZPH.Fmt(result.payout or 0)) or ("MISSED  -" .. ZPH.Fmt(result.stake or 0))
					bottomColor = result.won and C.green or C.red
				end
			elseif s.Spinning then
				bottom = "ROLLING…  GOOD LUCK"
			end
			draw.SimpleText(UI.Trunc(bottom, "ZPH.xs", w - S(20)), "ZPH.xs", w / 2, h - S(16), bottomColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		wheel.Think = function(s)
			if not s.Spinning then return end
			local now = CurTime()
			if s.Result and s.Result.error then
				if now >= (s.ErrorStopAt or now) then
					s.Spinning = false
					s.ResultShown = true
					root.PendingSpin = false
					SetChoiceEnabled(true)
					root:ApplyHeld()
				else
					s.PointerAngle = ((s.PointerAngle or 90) + FrameTime() * 1080) % 360
				end
				return
			end
			if not s.Result then
				s.PointerAngle = ((s.PointerAngle or 90) + FrameTime() * 1080) % 360
				return
			end
			if not s.DecelStarted then
				s.DecelStarted = now
				s.DecelFromAngle = s.PointerAngle or 90
				local chanceBps = tonumber(s.Result.chanceBps) or root.SelectedChanceBps or 5000
				local target = math.random(0, 359)
				if tonumber(s.Result.roll) then
					local sweep = chanceBps / 10000 * 360
					target = 90 - sweep / 2 + (tonumber(s.Result.roll) / 10000) * 360
				end
				local offset = (target - (s.DecelFromAngle % 360)) % 360
				s.DecelToAngle = s.DecelFromAngle + 360 * 5 + offset
				s.DecelDuration = math.max(2.5, 5.5 - (now - (s.SpinStarted or now)))
			end
			local progress = math.Clamp((now - s.DecelStarted) / s.DecelDuration, 0, 1)
			local remain = 1 - progress
			local eased = 1 - remain * remain * remain * remain
			s.PointerAngle = Lerp(eased, s.DecelFromAngle, s.DecelToAngle)
			if progress >= 1 then
				s.Spinning = false
				s.ResultShown = true
				root.PendingSpin = false
				SetChoiceEnabled(true)
				root:ApplyHeld()
			end
		end

		local rollButton = UI.Button(content, "↑  Improve", function()
			local data = root.Data
			local bet = ReadBet(betEntry)
			local chanceBps = root.SelectedChanceBps
			if not data or not chanceBps or bet < (data.minBet or 1) or bet > (data.maxBet or 100000000) or bet > (data.balance or 0) then return end
			root.PendingSpin = true
			SetChoiceEnabled(false)
			wheel.Result = nil
			wheel.ResultShown = false
			wheel.Spinning = true
			wheel.SpinStarted = CurTime()
			wheel.ActiveChanceBps = chanceBps
			wheel.DecelStarted = nil
			wheel.DecelToAngle = nil
			wheel.ErrorStopAt = nil
			-- ставку знімаємо з показаного балансу одразу; підсумок - лише коли колесо зупиниться
			data.balance = (data.balance or 0) - bet
			ZPH.Send("upgrader_roll", { amount = bet, chanceBps = chanceBps })
		end, C.yellow, "ZPH.mdb")
		rollButton.Paint = function(s, w, h)
			s.Hov = Lerp(FrameTime() * 12, s.Hov, (s:IsHovered() and s:IsEnabled()) and 1 or 0)
			local lift = s:IsEnabled() and 18 * s.Hov or 0
			local alpha = s:IsEnabled() and 255 or 100
			draw.RoundedBox(S(14), 0, 0, w, h, Color(255, math.min(235, 204 + lift), math.min(90, lift * 2), alpha))
			draw.SimpleText(s.Label, s.Font, w / 2, h / 2, Color(24, 24, 26, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		rollButton:Dock(TOP)
		rollButton:SetTall(S(62))
		rollButton:DockMargin(S(18), 0, S(18), S(8))
		rollButton.Think = function(s)
			local data = root.Data
			local bet = ReadBet(betEntry)
			s:SetEnabled(not root.PendingSpin and data ~= nil and root.SelectedChanceBps ~= nil and bet >= (data and data.minBet or 1) and bet <= (data and data.maxBet or 100000000) and bet <= (data and data.balance or 0))
			local multiplier = Multiplier(root.SelectedChanceBps or 5000)
			s.Label = "↑  Improve  ·  ×" .. string.format("%.2f", multiplier)
		end

		local itemRollButton = UI.Button(content, "↑  Upgrade Item", function()
			local data = root.Data
			local item = root.SelectedUpgradeItem
			local target = root.SelectedUpgradeTarget
			local extra = math.max(0, math.floor(tonumber(IsValid(extraEntry) and extraEntry:GetText() or "") or 0))
			local chanceBps = root.ItemChanceBps
			if not data or not item or not target or not chanceBps then return end
			if extra > (data.maxBet or 100000000) or extra > (data.balance or 0) or chanceBps < (data.minChanceBps or 500) then return end
			root.PendingSpin = true
			SetChoiceEnabled(false)
			wheel.Result = nil
			wheel.ResultShown = false
			wheel.Spinning = true
			wheel.SpinStarted = CurTime()
			wheel.ActiveChanceBps = chanceBps
			wheel.DecelStarted = nil
			wheel.DecelToAngle = nil
			wheel.ErrorStopAt = nil
			data.balance = (data.balance or 0) - extra
			ZPH.Send("upgrader_item_roll", {
				inventoryID = item.id, targetID = target.id, extra = extra,
			})
		end, C.yellow, "ZPH.mdb")
		itemRollButton.Paint = function(s, w, h)
			s.Hov = Lerp(FrameTime() * 12, s.Hov, (s:IsHovered() and s:IsEnabled()) and 1 or 0)
			local lift = s:IsEnabled() and 18 * s.Hov or 0
			local alpha = s:IsEnabled() and 255 or 100
			draw.RoundedBox(S(14), 0, 0, w, h, Color(255, math.min(235, 204 + lift), math.min(90, lift * 2), alpha))
			draw.SimpleText(s.Label, s.Font, w / 2, h / 2, Color(24, 24, 26, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		itemRollButton:Dock(TOP)
		itemRollButton:SetTall(S(62))
		itemRollButton:DockMargin(S(18), 0, S(18), S(8))
		itemRollButton.Think = function(s)
			local data = root.Data
			local item = root.SelectedUpgradeItem
			local target = root.SelectedUpgradeTarget
			local extra = math.max(0, math.floor(tonumber(IsValid(extraEntry) and extraEntry:GetText() or "") or 0))
			local chanceBps = root.ItemChanceBps or 0
			local canRoll = data ~= nil and item ~= nil and target ~= nil
				and extra <= (data and data.maxBet or 100000000) and extra <= (data and data.balance or 0)
				and chanceBps >= (data and data.minChanceBps or 500)
			s:SetEnabled(not root.PendingSpin and canRoll)
			s.Label = "↑  Upgrade item  ·  " .. Percent(chanceBps)
		end

		local help = vgui.Create("DPanel", content)
		help:Dock(TOP)
		help:SetTall(S(48))
		help:DockMargin(S(4), 0, S(4), S(8))
		help.Paint = function(s, w, h)
			local data = root.Data
			if root.Mode == "item" then
				draw.SimpleText("Chance: (value + extra) / target × 100%", "ZPH.xs", w / 2, S(12), C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("A miss loses the item and extra money", "ZPH.xs", w / 2, S(34), C.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText("HARD MODE · real win chance up to " .. Percent(data and data.maxChanceBps or 2500), "ZPH.xs", w / 2, S(12), C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("A miss loses the bet · a win returns bet × payout", "ZPH.xs", w / 2, S(34), C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		function root:SetMode(mode)
			self.Mode = mode == "item" and "item" or "money"
			local itemMode = self.Mode == "item"
			setup:SetVisible(not itemMode)
			itemPanel:SetVisible(itemMode)
			rollButton:SetVisible(not itemMode)
			itemRollButton:SetVisible(itemMode)
			help:SetVisible(true)
			moneyModeButton.Label = itemMode and "Money Upgrade" or "✓ Money Upgrade"
			itemModeButton.Label = itemMode and "✓ Shop Item Upgrade" or "Shop Item Upgrade"
		end
		root:SetMode(root.Mode)

		-- Поки колесо крутиться, новий баланс і список речей не показуємо: інакше результат видно наперед.
		function root:ApplyHeld()
			local held, bal = self.HeldData, self.HeldBalance
			self.HeldData, self.HeldBalance = nil, nil
			if held then self:OnData("upgrader", held)
			elseif bal and self.Data then self.Data.balance = bal end
		end

		function root:OnData(action, data)
			if action == "upgrader" then
				if self.PendingSpin then self.HeldData = data or ZPH.Data.upgrader return end
				self.Data = data or ZPH.Data.upgrader
				if not self.Data then return end
				RefreshChanceCycle()
				RefreshItemPanel()
				if IsValid(betEntry) and not betEntry:HasFocus() and (not self.BetValue or self.BetValue == "") then
					betEntry:SetText(tostring(self.Data.minBet or 1))
				end
			elseif action == "upgrader_result" then
				local result = data or ZPH.Data.upgrader_result or {}
				self.Result = result
				wheel.Result = result
				wheel.ResultShown = false
				self.HeldBalance = tonumber(result.balance)
				if not self.PendingSpin then self:ApplyHeld() end
				if result.error then
					wheel.ErrorStopAt = CurTime() + 0.75
				else
					wheel.DecelStarted = nil
				end
			end
		end

		root.NextRefresh = CurTime() + 10
		root.Think = function(s)
			if s.ItemPanelRefreshPending and IsValid(itemPanel) and itemPanel:GetWide() > S(100) then
				RefreshItemPanel()
			end
			if CurTime() >= s.NextRefresh and not s.PendingSpin then
				s.NextRefresh = CurTime() + 10
				ZPH.Send("upgrader_get")
			end
		end

		RefreshChanceCycle()
		ZPH.Send("upgrader_get")
	end,
})

