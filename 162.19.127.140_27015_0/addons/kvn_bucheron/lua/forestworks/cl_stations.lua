-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_stations.lua





local FW = ForestWorks
local A = FW.Action

FW.StationUI = FW.StationUI or {}
local StationUI = FW.StationUI
local UI = FW.UI
local D = FW.D

local frame, station, state, receivedAt
local recipeSpecies = {}

local function send(action, argument, amount)
	FW.SendStation(station, action, argument and tostring(argument) or "", amount)
end

local function growthOf(id)
	return FW.Config.Planter.Growth[id] or FW.SpeciesData(id).Growth
end

local function speciesAccent(id)
	local def = id and FW.SpeciesData(id)

	return def and FW.Util.Color(def.Color) or nil
end




local function queueRows(parent)
	local jobs = state.jobs or {}

	UI.Heading(parent, FW.L("queue", #jobs, state.queueMax or 0), "ui_chart")

	if #jobs == 0 then return UI.Paragraph(parent, FW.L("queue_empty")) end

	for _, job in ipairs(jobs) do
		local buttons = {}

		if job.mine then
			buttons[1] = { text = FW.L("cancel"), click = function() send(A.Cancel, job.id) end }
		end

		local status, progress = FW.L("waiting"), nil
		local working = { sawmill = "sawing", refiner = "refining" }

		if job.running then
			status = FW.L(working[state.kind] or "crafting")

			local left, total, at = job.left or 0, math.max(0.1, job.total or 1), receivedAt

			progress = function() return 1 - (left - (CurTime() - at)) / total end
		end

		local icons = { sawmill = "ui_blade", refiner = "ui_star" }

		UI.Row(parent, {
			height = 78,
			icon = icons[state.kind] or "ui_hammer", iconSize = 46,
			title = FW.L(job.mine and "queue_yours" or "queue_other", job.name),
			sub = status,
			progress = progress,
			accent = job.mine and UI.Color("Accent") or nil,
			buttons = buttons,
		})
	end
end

local function productionPage(parent)
	local output = state.output or {}

	if #output == 0 then
		return UI.Empty(parent, "ui_bag", FW.Config.Storage.Auto and FW.L("output_auto", FW.KeyName("fw_key_menu", FW.Config.Keys.Menu)) or FW.L("output_empty"))
	end

	local buttons = { { text = FW.L("take_all"), primary = true, click = function() send(A.TakeOutput) end } }

	if state.kind == "sawmill" or state.kind == "refiner" then
		table.insert(buttons, 1, { text = FW.L("take_bundle"), click = function() send(A.TakeBundles) end })
	end

	local total = 0
	for _, row in ipairs(output) do total = total + row.count end

	UI.Row(parent, {
		height = 78,
		icon = "ui_check", iconColor = UI.Color("Good"),
		title = FW.L("output_ready"),
		sub = FW.L("output_total", total),
		buttons = buttons,
	})

	local grid = UI.Grid(parent, 2, UI.Scale(96))

	for _, row in ipairs(output) do
		local item, quality, def = FW.ParseStack(row.stack)

		if item then
			local icon, color = UI.ItemIcon(item)

			UI.Card(grid(), {
				icon = icon, iconColor = color, iconSize = 72,
				star = def.kind == "plank_quality" or def.kind == "plank_refined",
				title = def.name,
				sub = def.quality and FW.L("quality_value", quality) or nil,
				badge = FW.L("quantity", row.count),
				accent = speciesAccent(def.species),
			})
		end
	end
end




local function upgradesPage(parent)
	local s = UI.Scale
	local row = (state.upgrades or {})[1]


	if #(state.output or {}) > 0 then productionPage(parent) end

	if not row then return UI.Empty(parent, "ui_bolt", FW.L("machine_upgrades_none")) end

	local level, maxLevel = row.rank + 1, row.max + 1
	local vipLevel = row.vipFrom + 1
	local hero = UI.Block(parent, s(150), s(8))

	function hero:Paint(w, h)
		UI.HeroSurface(0, 0, w, h)
		UI.Text(FW.L("machine_level_title"), "FW.Tiny", s(20), s(24), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(FW.L("machine_level_value", level, maxLevel), "FW.Big", s(20), s(58), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


		local left, gap = s(20), s(8)
		local each = (w - left * 2 - gap * (maxLevel - 1)) / maxLevel

		for index = 1, maxLevel do
			local x = left + (index - 1) * (each + gap)
			local vip = index >= vipLevel
			local reached = index <= level

			if reached then
				D.Boite(x, s(94), each, s(8), s(4), vip and D.OR or D.SARCELLE)
			else
				D.Boite(x, s(94), each, s(8), s(4), vip and D.OR or D.CRAIE, vip and 50 or 22)
			end

			local teinte = reached and (vip and UI.Color("Gold") or UI.Color("Text")) or (vip and UI.Color("Gold", 170) or UI.Color("Text", D.T3))
			local label = vip and FW.L("machine_level_vip", index) or tostring(index)


			if vip and UI.TextWidth(label, "FW.Tiny") > each - s(4) then
				UI.Text(tostring(index), "FW.Tiny", x + each / 2, s(116), teinte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				UI.Text(FW.L("vip_badge"), "FW.Tiny", x + each / 2, s(134), teinte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				UI.Text(label, "FW.Tiny", x + each / 2, s(122), teinte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end


	local preview = station and FW.Config.LevelPreviews and FW.Config.LevelPreviews[station:GetClass()]

	if preview then
		local shots = UI.Grid(parent, 2, s(230))

		for k, at in ipairs({ level, math.min(maxLevel, level + 1) }) do
			local cell = shots()
			local next = k == 2 and level < maxLevel
			local vip = at >= vipLevel

			function cell:Paint(w, h)
				local r = s(UI.R_CARD)


				UI.Surface(0, 0, w, h, r, next and 14 or 10, next and 24 or 16)
				D.Masque(0, 0, w, h, r)
				D.Lumiere(w / 2, h * 0.62, w * 0.5, h * 0.55, next and (vip and D.OR or D.SARCELLE) or D.CRAIE, next and 60 or 30)
				D.FinMasque()
				D.Lumiere(w / 2, s(196), s(80), s(10), D.ENCRE0, 150)
				UI.Icon(preview .. at, (w - s(190)) / 2, s(14), s(190))
				UI.Pill(FW.L(next and "machine_preview_next" or "machine_preview_now", at), s(12), s(12), next and UI.Color("Gold") or nil, nil)

				local name = FW.L("tier_" .. preview .. at)
				if name ~= "tier_" .. preview .. at then UI.Text(UI.Fit(name, "FW.Body", w - s(24)), "FW.Body", w / 2, h - s(22), vip and UI.Color("Gold") or UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
				if k == 2 and level >= maxLevel then UI.Pill(FW.L("upgrade_maxed"), w - s(12), s(12), UI.Color("Gold"), nil, true) end
			end
		end
	end


	local compare = UI.Grid(parent, 2, s(110))
	local cards = {
		{ title = FW.L("machine_level_now"), time = row.time, yield = row.yield, capacity = row.capacity, accent = "Muted" },
		row.nextTime and { title = FW.L("machine_level_next", level + 1), time = row.nextTime, yield = row.nextYield, capacity = row.nextCapacity, accent = "Gold" } or nil,
	}

	for _, card in ipairs(cards) do
		local cell = compare()

		function cell:Paint(w, h)
			local tone = card.accent == "Gold" and D.OR or (card.accent == "Good" and D.VALIDE or nil)

			UI.Surface(0, 0, w, h)
			if tone then
				D.Masque(0, 0, w, h, s(UI.R_CARD))
				D.Lumiere(0, 0, w * 0.6, h * 1.2, tone, 34)
				D.FinMasque()
			end

			UI.Text(card.title, "FW.Body", s(18), s(26), tone and UI.Color(card.accent) or UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.Icon("ui_bolt", s(18), s(50), s(16), UI.Color("Accent"))
			UI.Text(FW.L("machine_level_time", string.gsub(tostring(card.time or 0), "%.", ",")), "FW.Small", s(42), s(58), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if card.yield then
				UI.Icon("ui_star", s(18), s(78), s(16), UI.Color("Accent"))
				UI.Text(FW.L("machine_level_yield", card.yield), "FW.Small", s(42), s(86), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			elseif card.capacity then
				UI.Icon("ui_cart", s(18), s(78), s(16), UI.Color("Accent"))
				UI.Text(FW.L("machine_level_capacity", card.capacity), "FW.Small", s(42), s(86), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	local maxed = row.rank >= row.max
	local needVIP = not maxed and row.rank + 1 >= row.vipFrom and not state.vip
	local block = UI.Block(parent, s(56), s(10))
	local button

	if maxed then
		button = UI.Button(block, FW.L("upgrade_maxed"), function() end, { enabled = false })
	elseif needVIP then
		button = UI.Button(block, FW.L("machine_upgrade_vip_button"), function() end, { icon = "ui_lock", enabled = false })
	else
		button = UI.Button(block, FW.L("machine_level_buy", level + 1, FW.FormatMoney(row.price or 0)), function() send(A.MachineUpgrade, "level") end,
			{ icon = "ui_bolt", primary = true, enabled = FW.Money() >= (row.price or 0) })
	end

	button:SetPos(block.FWWide - button:GetWide(), s(8))

	UI.Paragraph(parent, FW.L("machine_level_hint", vipLevel - 1, vipLevel))
end

local function sawmillPage(parent)
	local cfg = FW.Config.Sawmill
	local condition = state.condition or 100
	local detail = FW.L(condition < cfg.PoorCondition and "condition_poor" or "condition_good")

	local service = {
		{
			text = FW.L("machine_service", FW.FormatMoney(cfg.MaintenanceCost)),
			enabled = condition < 99,
			click = function() send(A.Service) end,
		},
	}

	if state.fuel then
		detail = FW.L("machine_fuel", state.fuel)
		service[2] = { text = FW.L("machine_refuel"), click = function() send(A.Refuel) end }
	end

	UI.Row(parent, {
		height = 88,
		icon = "ui_hammer",
		title = FW.L("machine_condition", condition),
		sub = detail,
		progress = function() return condition / 100 end,
		progressColor = UI.Color(condition < cfg.PoorCondition and "Bad" or "Good"),
		buttons = service,
	})

	UI.Heading(parent, FW.L("logs_near"), "ui_tree")

	local logs = state.logs or {}

	if #logs == 0 then UI.Empty(parent, "ui_cart", FW.L("logs_none")) end

	for _, log in ipairs(logs) do
		local premium = (log.premium or 0) > 0

		UI.Row(parent, {
			height = 88,
			icon = "item_log_" .. log.species, iconSize = 68,
			title = FW.ItemName("log." .. log.species),
			sub = FW.L("log_detail", log.quality, log.weight),
			accent = speciesAccent(log.species),
			buttons = {
				{
					text = premium and FW.L("saw_quality_count", log.premium) or FW.L("saw_quality"),
					icon = "ui_star",
					enabled = premium,
					click = function() send(A.SawQuality, log.ref) end,
				},
				{
					text = FW.L("saw_normal_count", log.normal or 0),
					icon = "ui_blade",
					primary = true,
					click = function() send(A.SawNormal, log.ref) end,
				},
			},
		})
	end

	if #logs > 1 then
		local block = UI.Block(parent, UI.Scale(38))
		local all = UI.Button(block, FW.L("saw_all"), function() send(A.SawAll) end, { icon = "ui_blade" })

		all:SetPos(block.FWWide - all:GetWide(), 0)
	end

	queueRows(parent)
end


local function queuedState(name)
	for _, job in ipairs(state.jobs or {}) do
		if job.mine and job.name == name then return job.running and "running" or "waiting" end
	end
end






local function recipeCard(cell, recipe, info)
	local s = UI.Scale
	local w, h = cell.FWWide, cell.FWTall
	local pad = s(14)
	local tile = s(86)

	local make = UI.Button(cell, FW.L("recipe_make"), info.make, {
		primary = true, enabled = info.unlocked and info.enough and info.money,
	})
	make:SetPos(w - pad - make:GetWide(), h - make:GetTall() - s(12))

	if info.pick then

		local pick = vgui.Create("DButton", cell)
		local label = info.species and FW.SpeciesName(info.species) or FW.L("species_auto")

		pick.FWText = label
		pick.FWHover = 0
		pick:SetText("")
		pick:SetSize(UI.TextWidth(label, "FW.Small") + s(40), s(30))
		pick:SetPos(pad + tile + s(14) - s(8), h - s(30) - s(15))
		pick:SetTooltip(FW.L("recipe_pick_species"))

		function pick:Paint(pw, ph)
			self.FWHover = math.Approach(self.FWHover, self:IsHovered() and 1 or 0, FrameTime() * 8)
			if self.FWHover > 0 then D.Boite(0, 0, pw, ph, s(UI.R_CONTROL), D.CRAIE, 16 * self.FWHover) end

			local c = UI.Color("Text", D.T2 + (255 - D.T2) * self.FWHover)
			UI.Icon("ui_tree", s(8), (ph - s(14)) / 2, s(14), UI.Color("Accent"))
			UI.Text(self.FWText, "FW.Small", s(28), ph / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		function pick:DoClick()
			surface.PlaySound("garrysmod/ui_click.wav")
			info.pick()
		end
	end

	local title = FW.L("recipe_" .. recipe.id)
	local textX = pad + tile + s(14)
	local room = w - textX - pad


	local stateIcon, stateColor, stateText

	if not info.unlocked then
		stateIcon, stateColor, stateText = "ui_lock", UI.Color("Text", D.T2), FW.L("recipe_locked", recipe.level)
	elseif info.queued then
		stateIcon, stateColor, stateText = "ui_bolt", UI.Color("Accent"), FW.L(info.queued == "running" and "recipe_running" or "recipe_waiting")
	elseif not info.enough then
		stateIcon, stateColor, stateText = "ui_cross", UI.Color("Bad"), FW.L("recipe_missing", recipe.planks - info.available)
	elseif not info.money then
		stateIcon, stateColor, stateText = "ui_cross", UI.Color("Bad"), FW.L("recipe_money_missing", FW.FormatMoney((recipe.money or 0) - FW.Money()))
	else
		stateIcon, stateColor, stateText = "ui_check", UI.Color("Good"), FW.L("recipe_have", info.available)
	end

	function cell:Paint(pw, ph)
		local r = s(UI.R_CARD)

		UI.Surface(0, 0, pw, ph, r, info.unlocked and 11 or 6, info.unlocked and 16 or 10)

		UI.Tile(pad, pad, tile, tile, info.unlocked and (info.enough and D.SARCELLE or nil) or nil, 50)


		local teinte
		if not info.unlocked then teinte = UI.Color("Muted", 200) end
		UI.Icon(recipe.icon, pad + tile * 0.05, pad + tile * 0.05, tile * 0.9, teinte)

		if recipe.quality == true then
			local st = s(18)
			D.Boite(pad + tile - st - s(4), pad + s(4), st, st, st / 2, D.NUIT, 200)
			UI.Icon("ui_star", pad + tile - st - s(1), pad + s(7), st - s(6), UI.Color("Gold"))
		end

		UI.Text(UI.Fit(title, "FW.Body", room), "FW.Body", textX, s(26), UI.Color("Text", info.unlocked and 255 or D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(UI.Fit(info.cost, "FW.Small", room), "FW.Small", textX, s(48), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		UI.Icon(stateIcon, textX, s(64), s(14), stateColor)
		UI.Text(UI.Fit(stateText, "FW.Small", room - s(22)), "FW.Small", textX + s(22), s(71), stateColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function recipesPage(parent)
	local profile = FW.Local
	local order = FW.Config.SpeciesOrder
	local stock = table.Copy(profile.inventory)


	for stack, count in pairs(state.bundles or {}) do stock[stack] = (stock[stack] or 0) + count end


	if FW.HasChainsaw(profile) then
		local chain = math.floor(profile.saw or 100)
		local price = FW.Config.Workbench.SharpenPrice or 0

		UI.Row(parent, {
			height = 78,
			icon = "ui_saw", iconSize = 46,
			title = FW.L("bench_sharpen_title"),
			sub = FW.L("bench_sharpen_sub", chain),
			accent = UI.Color(FW.ChainSharpness(chain) < 1 and "Gold" or "Forest"),
			buttons = { { text = FW.L("bench_sharpen_button", FW.FormatMoney(price)), icon = "ui_saw", primary = chain < 100, enabled = chain < 100, click = function() send(A.Sharpen) end } },
		})
	end

	UI.Paragraph(parent, FW.L("bench_bundles_hint"))

	local grid = UI.Grid(parent, 2, UI.Scale(154))

	for _, recipe in ipairs(FW.VisibleRecipes()) do
		local id = recipe.id
		local index = recipeSpecies[id] or 0
		if index > #order then index = 0 end

		local species = order[index]
		local _, available = FW.RecipeStacks(stock, recipe, species)
		local unlocked = profile.level >= recipe.level
		local enough = available >= recipe.planks
		local qualityText = recipe.quality and FW.L("recipe_quality") or ""

		local cost

		if (recipe.money or 0) > 0 then
			cost = FW.L("recipe_cost_money", recipe.planks, qualityText, FW.FormatMoney(recipe.money), recipe.time)
		else
			cost = FW.L("recipe_cost", recipe.planks, qualityText, recipe.time)
		end

		recipeCard(grid(), recipe, {
			cost = cost, species = species, unlocked = unlocked, enough = enough, available = available,
			money = FW.Money() >= (recipe.money or 0),
			queued = queuedState(FW.ItemName("product." .. id)),
			pick = unlocked and recipe.species == "any" and function()
				recipeSpecies[id] = (index + 1) % (#order + 1)
				StationUI.Refresh()
			end or nil,
			make = function() send(A.Craft, id .. ":" .. (species or "")) end,
		})
	end

	queueRows(parent)
end




local function seedsPage(parent)
	local ecology = state.ecology or 0

	UI.Row(parent, {
		height = 88,
		icon = "ui_leaf", iconColor = UI.Color("Forest"),
		title = FW.L("ecology", ecology),
		sub = FW.L("seeds_hint"),
		progress = function() return ecology / 100 end,
		progressColor = UI.Color("Forest"),
	})

	UI.Heading(parent, FW.L("nursery_title"), "ui_tree")

	local s = UI.Scale
	local grid = UI.Grid(parent, 2, s(214))

	for _, id in ipairs(FW.Config.SpeciesMenuOrder) do
		local item = "seed." .. id
		local def = FW.Items[item]
		local species = FW.SpeciesData(id)

		if def and species then
			local cell = grid()
			local owned = FW.Local.inventory[item] or 0
			local _, color = UI.Rarity(id)
			local tier = UI.Rarity(id)
			local room = FW.SeedRoom(FW.Local.inventory, item)
			local seeds, seedLimit = FW.SeedStock(FW.Local.inventory, item)
			local full = room < 1
			local buttons = {

				{ text = FW.L(full and "seed_full" or "buy_one"), primary = true, enabled = not full, click = function() send(A.Buy, item, 1) end },
				{ text = FW.L("buy_five"), enabled = room >= 5, click = function() send(A.Buy, item, 5) end },
			}
			local stock = FW.L("nursery_stock", owned)

			if seeds then stock = FW.L("nursery_stock_limit", owned, seeds, seedLimit) end

			local edge = cell.FWWide - s(12)

			for index = #buttons, 1, -1 do
				local def2 = buttons[index]
				local button = UI.Button(cell, def2.text, def2.click, def2)

				edge = edge - button:GetWide()
				button:SetPos(edge, cell.FWTall - button:GetTall() - s(12))
				edge = edge - s(7)
			end

			local name = FW.SpeciesName(id)


			local refiner = FW.Config.Refiner
			local perLog = math.max(1, math.floor(math.max(1, math.floor(species.Planks * 1.05 + 0.5)) * refiner.Output / refiner.Input + 0.5))
			local perTree = species.Yield * perLog * (species.RefinedPrice or species.PlankPrice * 2) * 0.96 * (FW.Config.CordBuyer.PriceMultiplier or 1)
			local value = FW.L("nursery_refined", FW.FormatMoney(math.floor(perTree / 5 + 0.5) * 5))
			local growth = FW.L("nursery_growth", FW.FormatMinutes(growthOf(id) / 60))

			function cell:Paint(w, h)

				UI.Surface(0, 0, w, h)

				local tx, ty, ts = s(14), s(14), s(128)

				UI.Tile(tx, ty, ts, ts, color, 40 + tier * 12)
				D.Lumiere(tx + ts / 2, ty + ts - s(14), ts * 0.3, s(6), D.ENCRE0, 150)
				UI.Icon("item_tree_" .. id, tx + s(6), ty + s(4), ts - s(12))

				local x = s(158)
				local right = w - s(14)
				local priceW = UI.Pill(FW.FormatMoney(def.buyPrice), right, s(14), UI.Color("Gold"), nil, true)

				UI.Text(UI.Fit(name, "FW.Heading", right - x - priceW - s(10)), "FW.Heading", x, s(26), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


				for k = 1, 5 do
					UI.Icon("ui_star", x + (k - 1) * s(16), s(46), s(13), k <= tier and color or UI.Color("Text", 40))
				end

				UI.Text(FW.L("rarity_" .. tier), "FW.Small", x + s(86), s(53), color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				UI.Text(UI.Fit(growth, "FW.Small", right - x), "FW.Small", x, s(84), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				UI.Text(UI.Fit(value, "FW.Small", right - x), "FW.Small", x, s(108), UI.Color("Gold"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				UI.Text(UI.Fit(stock, "FW.Small", right - x), "FW.Small", x, s(132), owned > 0 and UI.Color("Text") or UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
end




local function trendColor(factor)
	if factor >= 103 then return UI.Color("Good"), UI.Color("Background") end
	if factor <= 92 then return UI.Color("Bad"), UI.Color("Background") end

	return UI.Color("PanelLight")
end

local function sellPage(parent)
	local logs, prices = state.logs or {}, state.prices or {}
	local factors = state.factors or {}

	local cargo = state.cargo or {}

	if #logs == 0 and #prices == 0 and #cargo == 0 then return UI.Empty(parent, "ui_coin", FW.L("sell_nothing")) end

	if #cargo > 0 then
		UI.Heading(parent, FW.L("cargo_bundles"), "ui_cart")

		local grid = UI.Grid(parent, 2, UI.Scale(92))

		for _, row in ipairs(cargo) do
			local item, quality, def = FW.ParseStack(row.stack)
			local icon, color = UI.ItemIcon(item)

			UI.Card(grid(), {
				icon = icon, iconColor = color, iconSize = 64,
				star = def and def.kind ~= "plank",
				title = def and def.name or "?",
				sub = FW.L("cargo_detail", row.count, FW.FormatMoney(row.price)),
				accent = speciesAccent(def and def.species),
			})
		end

		local block = UI.Block(parent, UI.Scale(38))
		local all = UI.Button(block, FW.L("sell_cargo", FW.FormatMoney(state.cargoTotal or 0)), function() send(A.SellAllLogs) end, { icon = "ui_coin", primary = true })

		all:SetPos(block.FWWide - all:GetWide(), 0)
	end

	if #logs > 0 then
		UI.Heading(parent, FW.L("logs_near"), "ui_tree")

		for _, log in ipairs(logs) do
			local factor = factors["log." .. log.species] or 100
			local background, foreground = trendColor(factor)

			UI.Row(parent, {
				height = 88,
				icon = "item_log_" .. log.species, iconSize = 68,
				title = FW.ItemName("log." .. log.species),
				sub = FW.L("log_detail", log.quality, log.weight),
				badge = FW.L("market_trend", factor), badgeColor = background, badgeText = foreground,
				accent = speciesAccent(log.species),
				buttons = {
					{ text = FW.L("sell_for", FW.FormatMoney(log.price)), primary = true, click = function() send(A.SellLog, log.ref) end },
				},
			})
		end

		if #logs > 1 then
			local block = UI.Block(parent, UI.Scale(38))
			local all = UI.Button(block, FW.L("sell_all_logs"), function() send(A.SellAllLogs) end, { icon = "ui_coin" })

			all:SetPos(block.FWWide - all:GetWide(), 0)
		end
	end

	if #prices == 0 then return end

	UI.Heading(parent, FW.L("sell_stock"), "ui_bag")

	for _, row in ipairs(prices) do
		local stack = row.stack
		local count = FW.Local.inventory[stack] or 0
		local item, quality, def = FW.ParseStack(stack)

		if item and count > 0 then
			local batch = math.min(count, FW.Config.Economy.SellBatch)
			local buttons = { { text = FW.L("sell_one"), click = function() send(A.SellItem, stack, 1) end } }

			if batch > 1 then
				buttons[2] = { text = FW.L("sell_stack", batch), primary = true, click = function() send(A.SellItem, stack, batch) end }
			end

			local factor = factors[item] or 100
			local background, foreground = trendColor(factor)
			local icon, color = UI.ItemIcon(item)

			UI.Row(parent, {
				height = 88,
				icon = icon, iconColor = color, iconSize = 68,
				star = def.kind == "plank_quality",
				title = def.name,
				sub = FW.L("sell_detail", count, quality, FW.FormatMoney(row.price)),
				badge = FW.L("market_trend", factor), badgeColor = background, badgeText = foreground,
				accent = speciesAccent(def.species),
				buttons = buttons,
			})
		end
	end
end


local function cordSellPage(parent)
	local s = UI.Scale
	local vehicles = state.vehicles or {}


	local guide = UI.Block(parent, s(92), s(8))
	local steps = { { "ui_cart", "cord_step_1" }, { "ui_lock", "cord_step_2" }, { "ui_coin", "cord_step_3" } }

	function guide:Paint(w, h)
		UI.HeroSurface(0, 0, w, h, D.OR)

		local each = w / #steps

		for index, step in ipairs(steps) do
			local x = (index - 1) * each

			D.Boite(x + s(18), h / 2 - s(16), s(32), s(32), s(16), D.OR, 50)
			UI.Text(tostring(index), "FW.Num", x + s(34), h / 2, UI.Color("Gold"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local lines = UI.Wrap(FW.L(step[2]), "FW.Small", each - s(82), 3)
			local top = (h - #lines * s(19)) / 2

			for line, text in ipairs(lines) do
				UI.Text(text, "FW.Small", x + s(70), top + (line - 1) * s(19), UI.Color("Text"))
			end
		end
	end

	UI.Heading(parent, FW.L("cord_zone_title"), "ui_cart")

	if #vehicles == 0 then return UI.Empty(parent, "ui_cart", FW.L("log_buyer_nothing")) end

	for _, vehicle in ipairs(vehicles) do
		local block = UI.Block(parent, s(104), s(6))
		local icon = vehicle.trailer and (vehicle.heavy and "item_log_trailer_heavy" or "item_log_trailer") or "item_log_cart"
		local name = FW.L(vehicle.trailer and (vehicle.heavy and "cord_vehicle_heavy" or "cord_vehicle_trailer") or "cord_vehicle_cart")
		local status = vehicle.parked and "cord_ready" or (vehicle.hitched and "cord_hitched" or (vehicle.pushed and "cord_pushed" or "cord_moving"))
		local good = vehicle.parked

		function block:Paint(w, h)
			local tone = good and D.VALIDE or D.CORAIL

			UI.Surface(0, 0, w, h)
			UI.Tile(s(14), s(12), s(80), s(80), tone, 50)
			UI.Icon(icon, s(16), s(14), s(76))

			UI.Text(UI.Fit(name, "FW.Body", w - s(330)), "FW.Body", s(110), s(26), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.Text(UI.Fit(FW.L("cord_load", vehicle.bundles or 0), "FW.Small", w - s(330)), "FW.Small", s(110), s(50), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local pw = UI.Pill(FW.L(status), s(110), s(66), good and UI.Color("Good") or UI.Color("Bad"), nil)

			if (vehicle.skipped or 0) > 0 then
				UI.Text(UI.Fit(FW.L("cord_only_refined", vehicle.skipped), "FW.Tiny", w - s(330) - pw), "FW.Tiny", s(120) + pw, s(78), UI.Color("Bad"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			UI.Text(FW.L("cord_value"), "FW.Tiny", w - s(18), s(30), UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			UI.Text(FW.FormatMoney(vehicle.value or 0), "FW.Title", w - s(18), s(60), good and UI.Color("Gold") or UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local total = state.total or 0
	local block = UI.Block(parent, s(54), s(10))
	local sell = UI.Button(block, FW.L("cord_sell_all", FW.FormatMoney(total)), function() send(A.SellAllLogs) end,
		{ icon = "ui_coin", primary = true, enabled = total > 0 })

	sell:SetPos(block.FWWide - sell:GetWide(), s(8))
end


local function cordRatesPage(parent)
	local s = UI.Scale
	local rates = state.rates or {}
	local left = FW.MenuUI.TimeLeft(state.bonusLeft or 0)
	local top = 1

	for _, rate in ipairs(rates) do top = math.max(top, rate.price or 0) end


	local head = UI.Block(parent, s(104), s(10))

	function head:Paint(w, h)
		UI.HeroSurface(0, 0, w, h, D.OR)
		D.Boite(s(20), s(20), s(44), s(44), s(UI.R_CONTROL), D.OR, 40)
		UI.Icon("ui_chart", s(31), s(31), s(22), UI.Color("Gold"))

		local pillText = FW.L("cord_bonus_left", left)
		local pillW = UI.TextWidth(pillText, "FW.Tiny") + s(18)

		UI.Text(UI.Fit(FW.L("rates_title"), "FW.Name", w - s(80) - pillW - s(36)), "FW.Name", s(80), s(34), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Pill(pillText, w - s(20), s(22), UI.Color("Gold"), nil, true)


		for index, line in ipairs(UI.Wrap(FW.L("rates_lead"), "FW.Small", w - s(100), 2)) do
			UI.Text(line, "FW.Small", s(80), s(52) + (index - 1) * s(20), UI.Color("Text", D.T2))
		end
	end


	for index, rate in ipairs(rates) do
		local block = UI.Block(parent, s(70), s(4))
		local bonus = rate.bonus or 0
		local _, rarity = UI.Rarity(rate.species)

		function block:Paint(w, h)
			local r = s(UI.R_CONTROL)


			if bonus > 0 then
				D.Boite(0, 0, w, h, r, D.OR, 20)
				D.Filet(0, 0, w, h, r, D.OR, 70)
			else
				D.Boite(0, 0, w, h, r, D.CRAIE, index % 2 == 1 and 11 or 6)
			end

			UI.Icon("item_plank_refined_" .. rate.species, s(14), s(7), s(56))
			UI.Text(UI.Fit(FW.SpeciesName(rate.species), "FW.Body", s(170)), "FW.Body", s(84), s(22), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.RarityTag(rate.species, s(84), s(38), true)


			local bx, bw = s(270), w - s(270) - s(270)
			D.Barre(bx, h / 2 - s(4), bw, s(8), (rate.price or 0) / top, bonus > 0 and D.OR or D.SARCELLE)

			local right = w - s(20)
			local price = FW.FormatMoney(rate.price or 0)
			UI.Text(price, "FW.NumM", right, h / 2, bonus > 0 and UI.Color("Gold") or UI.Color("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			local pw = UI.TextWidth(price, "FW.NumM")

			if bonus > 0 then
				UI.Pill(FW.L("cord_bonus", bonus), right - pw - s(12), h / 2 - s(12), UI.Color("Gold"), nil, true)
			else
				local tint, onTint = trendColor(rate.factor)
				UI.Text(FW.L("market_trend", rate.factor), "FW.Tiny", right - pw - s(14), h / 2, onTint and tint or UI.Color("Text", D.T3), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end

	UI.Paragraph(parent, FW.L("log_rates_hint"))
end

local function contractsPage(parent)
	FW.MenuUI.Contracts(parent, state.board or {}, receivedAt, {
		take = function(id) send(A.ContractTake, id) end,
		deliver = function(id) send(A.ContractDeliver, id) end,
		drop = function(id) send(A.ContractDrop, id) end,
	})
end




local function cartPage(parent)
	local logs = state.logs or {}
	local top = {}

	if state.owner then

		top[#top + 1] = {
			text = FW.L(state.locked and "cart_unlock" or "cart_lock"),
			icon = "ui_lock",
			click = function() send(A.CartLock) end,
		}
	end

	if state.trailer then

		local loose = #logs > 0 and not state.strapped

		if state.owner and loose then
			top[#top + 1] = {
				text = FW.L("trailer_strap"),
				icon = "ui_lock", primary = true,
				click = function() send(A.TrailerStrap) end,
			}
		end

		if state.owner then
			top[#top + 1] = {
				text = FW.L(state.hitched and "trailer_unhitch" or "trailer_hitch"),
				icon = "ui_cart", primary = not state.hitched and not loose,
				click = function() send(A.TrailerHitch) end,
			}
		end
	else
		top[#top + 1] = { text = FW.L("cart_push"), primary = true, click = function() send(A.CartPush) end }
	end

	if state.trailer then UI.Paragraph(parent, FW.L("trailer_help", FW.UseKey())) end


	local s = UI.Scale
	local hero = UI.Block(parent, s(132), s(10))
	local edge = hero.FWWide - s(16)

	for index = #top, 1, -1 do
		local def = top[index]
		local button = UI.Button(hero, def.text, def.click, def)

		edge = edge - button:GetWide()
		button:SetPos(edge, hero.FWTall - button:GetTall() - s(16))
		edge = edge - s(8)
	end

	local logsText = FW.L("cart_fig_logs_value", #logs, state.maxCount or 0)
	local weightText = FW.L("cart_fig_weight_value", state.weight or 0, state.maxWeight or 0)
	local load = (state.weight or 0) / math.max(1, state.maxWeight or 1)

	function hero:Paint(w, h)
		UI.HeroSurface(0, 0, w, h)

		local fw = math.min(s(190), (w - s(42)) / 2)
		UI.Figure(s(16), s(16), fw, s(68), logsText, FW.L("cart_fig_logs"))
		UI.Figure(s(16) + fw + s(10), s(16), fw, s(68), weightText, FW.L("cart_fig_weight"))
		D.Barre(s(16), s(100), fw * 2 + s(10), s(6), load, load > 0.9 and D.CORAIL or D.SARCELLE)
	end

	local block = UI.Block(parent, UI.Scale(38))
	local load = UI.Button(block, FW.L(state.trailer and not FW.Config.Trailer.AcceptLogs and "trailer_load_bundles" or "cart_load"), function() send(A.CartLoad) end)
	local one = UI.Button(block, FW.L("cart_unload_one"), function() send(A.CartUnload) end)

	local all = UI.Button(block, FW.L("cart_unload_all"), function() send(A.CartUnloadAll) end)

	load:SetPos(0, 0)
	all:SetPos(block.FWWide - all:GetWide(), 0)
	one:SetPos(block.FWWide - all:GetWide() - UI.Scale(8) - one:GetWide(), 0)

	if #logs == 0 then return UI.Empty(parent, "ui_cart", FW.L(state.trailer and "trailer_empty" or "cart_empty")) end

	local grid = UI.Grid(parent, 2, UI.Scale(92))

	for _, log in ipairs(logs) do
		if log.stack then
			local item, quality, def = FW.ParseStack(log.stack)
			local icon, color = UI.ItemIcon(item)

			UI.Card(grid(), {
				icon = icon, iconColor = color, iconSize = 64,
				star = def and def.kind ~= "plank",
				title = def and def.name or "?",
				sub = FW.L("cargo_detail", log.count or 0, FW.L("quality_value", quality or 0)),
				accent = speciesAccent(def and def.species),
				buttons = { { text = FW.L(FW.Config.Storage.WoodInInventory and "cart_take" or "cart_unload"), click = function() send(A.CartTake, log.serial) end } },
			})
		else
			UI.Card(grid(), {
				icon = "item_log_" .. log.species, iconSize = 64,
				title = FW.ItemName("log." .. log.species),
				sub = FW.L("log_detail", log.quality, log.weight),
				accent = speciesAccent(log.species),
				buttons = { { text = FW.L("cart_take"), click = function() send(A.CartTake, log.serial) end } },
			})
		end
	end
end




local STATUS = {
	working = { "status_working", "Good" },
	idle = { "status_idle", "PanelLight" },
	blocked = { "status_blocked", "Bad" },
	nopower = { "status_unlinked", "Bad" },
	unlinked = { "status_unlinked", "Bad" },
	other = { "status_other", "PanelLight" },
	planter = { "status_planter", "Forest" },
}

local MACHINE_ICONS = {
	sawmill = "item_sawmill", workbench = "item_workbench", refiner = "item_refiner",
	conveyor = "item_conveyor", planter = "item_planter", sawline = "item_sawline",
}

local MACHINE_NAMES = {
	sawmill = "ent_sawmill", workbench = "ent_workbench", refiner = "ent_refiner",
	conveyor = "ent_conveyor", planter = "ent_planter", sawline = "ent_sawline",
}

local function powerWarning(parent)
	if state.powered ~= false then return end

	UI.Row(parent, {
		height = 72,
		icon = "ui_bolt", iconColor = UI.Color("Bad"),
		title = FW.L("power_missing"),
		sub = FW.L("power_missing_hint", math.floor(FW.Config.Power.Radius / 52.5)),
		accent = UI.Color("Bad"),
	})
end

local function tabletPage(parent)
	local s = UI.Scale
	local tank = math.max(1, state.tank or 100)
	local fuel = (state.fuel or 0) / tank
	local stock = FW.Local.inventory.fuel or 0
	local running = state.on and (state.fuel or 0) > 0

	UI.Row(parent, {
		height = 132,
		icon = "item_generator", iconSize = 104,
		title = FW.L(running and "tablet_running" or (state.on and "tablet_dry" or "tablet_stopped")),
		sub = FW.L("tablet_fuel_detail", math.floor(fuel * 100 + 0.5), state.perMinute or 0),
		badge = UI.Phrase(FW.L(running and "tablet_on" or "tablet_off")),
		badgeColor = UI.Color(running and "Good" or "Bad"), badgeText = UI.Color("Background"),
		progress = function() return fuel end,
		progressColor = UI.Color(fuel < 0.2 and "Bad" or "Accent"),
		stack = true,
		buttons = {
			{ text = FW.L("tablet_pour", stock), icon = "ui_fuel", enabled = stock > 0 and fuel < 0.995, click = function() send(A.PowerRefuel) end },
			{ text = FW.L("tablet_buy_pour", FW.FormatMoney(state.canPrice or 0)), enabled = fuel < 0.995, click = function() send(A.PowerBuyFuel) end },
			{ text = FW.L(state.on and "tablet_turn_off" or "tablet_turn_on"), icon = "ui_bolt", primary = not state.on, click = function() send(A.PowerToggle) end },
		},
	})

	local totals = state.totals or {}
	local tiles = UI.Grid(parent, 3, s(76))
	local figures = {
		{ "ui_bolt", FW.L("tablet_tile_links", state.links or 0, state.maxLinks or 0), FW.L("tablet_tile_links_sub") },
		{ "ui_check", tostring(totals.working or 0), FW.L("tablet_tile_working") },
		{ "ui_chart", tostring(totals.made or 0), FW.L("tablet_tile_made") },
		{ "ui_fuel", state.minutes and FW.L("tablet_tile_minutes", state.minutes) or "—", FW.L("tablet_tile_autonomy") },
		{ "ui_drop", FW.L("tablet_tile_burned", state.burned or 0), FW.L("tablet_tile_burned_sub") },
		{ "ui_tree", FW.L("tablet_tile_radius", state.radius or 0), FW.L("tablet_tile_radius_sub") },
	}


	for _, figure in ipairs(figures) do
		local cell = tiles()
		function cell:Paint(w, h) UI.Figure(0, 0, w, h, figure[2], figure[3]) end
	end

	UI.Paragraph(parent, FW.L("tablet_help", state.maxLinks or 0, state.radius or 0))
end

local function machinesPage(parent)
	local list = state.machines or {}

	if #list == 0 then return UI.Empty(parent, "ui_bolt", FW.L("tablet_no_machine")) end

	UI.Paragraph(parent, FW.L("tablet_sockets"))

	for _, row in ipairs(list) do
		local status = STATUS[row.status] or STATUS.idle
		local parts = {}

		if row.kind == "planter" then
			parts[#parts + 1] = FW.L("tablet_planter", row.growing or 0, row.trees or 0)
			if row.next then parts[#parts + 1] = FW.L("tablet_planter_next", FW.MenuUI.TimeLeft(row.next)) end
		else
			local logs = row.kind == "conveyor" or row.kind == "sawline"
			if row.queue then parts[#parts + 1] = FW.L(logs and "tablet_logs" or "tablet_queue", row.queue) end
			parts[#parts + 1] = FW.L(row.kind == "conveyor" and "tablet_fed" or "tablet_made", row.made or 0)
			parts[#parts + 1] = FW.L("tablet_usage", row.usage or 0)
			if row.condition then parts[#parts + 1] = FW.L("tablet_condition", row.condition) end
			if (row.output or 0) > 0 then parts[#parts + 1] = FW.L("tablet_output", row.output) end
			if row.kind == "conveyor" and not row.target then parts[#parts + 1] = FW.L("panel_conveyor_none") end
		end

		parts[#parts + 1] = FW.L("tablet_distance", row.distance or 0)

		local progress

		if row.left and row.progress then
			local left, start, at = row.left, row.progress, receivedAt
			local total = left / math.max(0.01, 1 - start)

			progress = function() return math.Clamp(start + (CurTime() - at) / math.max(0.1, total), 0, 1) end
		end

		UI.Row(parent, {
			height = row.kind ~= "planter" and 136 or (progress and 96 or 86),
			icon = MACHINE_ICONS[row.kind], iconSize = 66,
			title = FW.L(MACHINE_NAMES[row.kind] or "ent_base"),
			sub = table.concat(parts, " · "),
			badge = FW.L(status[1]),
			badgeColor = UI.Color(status[2]),
			badgeText = UI.Color(status[2] == "PanelLight" and "Text" or "Background"),
			progress = progress,
			progressColor = UI.Color("Good"),
			accent = UI.Color(status[2]),
			stack = row.kind ~= "planter",
			buttons = row.kind ~= "planter" and {
				row.linked and { text = FW.L("power_unlink"), icon = "ui_cross", click = function() send(A.PowerLink, row.index) end }
					or row.canLink and { text = FW.L("power_link"), icon = "ui_bolt", primary = true, click = function() send(A.PowerLink, row.index) end }
					or { text = FW.L(row.status == "other" and "power_other" or "power_too_far", math.floor(FW.Config.Power.Radius / 52.5)), enabled = false },
			} or nil,
		})
	end
end




local function refinerPage(parent)
	local cfg = FW.Config.Refiner

	powerWarning(parent)

	UI.Heading(parent, FW.L("refine_planks"), "ui_bag")

	local planks = state.planks or {}

	if #planks == 0 then UI.Empty(parent, "ui_bag", FW.L("refine_none")) end

	for _, plank in ipairs(planks) do
		local batches = math.floor(plank.count / cfg.Input)

		UI.Row(parent, {
			height = 88,
			icon = "item_plank_bundle_" .. plank.species, iconSize = 68,
			title = FW.ItemName("plank." .. plank.species),
			sub = FW.L("refine_detail", plank.count, plank.quality, plank.result),
			badge = plank.price and FW.L("refine_worth", FW.FormatMoney(plank.price)) or nil,
			badgeColor = UI.Color("Gold"), badgeText = UI.Color("Background"),
			accent = speciesAccent(plank.species),
			buttons = {
				{
					text = FW.L("refine_button", cfg.Input, cfg.Output),
					icon = "ui_star",
					primary = true,
					enabled = batches > 0,
					click = function() send(A.Refine, plank.stack) end,
				},
			},
		})
	end

	if #planks > 0 then
		local block = UI.Block(parent, UI.Scale(38))
		local all = UI.Button(block, FW.L("refine_all"), function() send(A.RefineAll) end, { icon = "ui_star" })

		all:SetPos(block.FWWide - all:GetWide(), 0)
	end

	queueRows(parent)
end




local function conveyorPage(parent)
	local logs = state.logs or {}
	local status, color = "conveyor_status_ready", "Good"

	if not state.powered then
		status, color = "conveyor_status_power", "Bad"
	elseif not state.target then
		status, color = "conveyor_status_none", "Bad"
	elseif state.wrong then
		status, color = "conveyor_status_wrong", "Bad"
	end

	UI.Row(parent, {
		height = 110,
		icon = "item_conveyor", iconSize = 86,
		title = FW.L("conveyor_contents", #logs, state.capacity or 0),
		sub = FW.L(status, state.range or 0),
		subColor = color ~= "Good" and "Bad" or nil,
		progress = function() return #logs / math.max(1, state.capacity or 1) end,
		buttons = {
			{
				text = FW.L(state.premium and "conveyor_mode_premium" or "conveyor_mode_normal", FW.Config.Sawmill.QualityMinimum),
				icon = state.premium and "ui_star" or "ui_blade",
				primary = state.premium,
				click = function() send(A.ConveyorMode) end,
			},
		},
	})

	UI.Paragraph(parent, FW.L("conveyor_help", FW.UseKey()))
	UI.Paragraph(parent, FW.L("conveyor_chain_hint"))

	if #logs == 0 then return UI.Empty(parent, "ui_cart", FW.L("conveyor_empty")) end

	local grid = UI.Grid(parent, 2, UI.Scale(92))

	for index, log in ipairs(logs) do
		if log.stack then
			local item, _, def = FW.ParseStack(log.stack)
			local icon, color = UI.ItemIcon(item)

			UI.Card(grid(), {
				icon = icon, iconColor = color, iconSize = 64,
				title = FW.L("conveyor_slot", index, def and def.name or "?"),
				sub = log.moving and FW.L("conveyor_feeding") or FW.L("conveyor_pack", log.count or 0, FW.L("ent_refiner")),
				accent = speciesAccent(def and def.species),
				buttons = not log.moving and { { text = FW.L(FW.Config.Storage.WoodInInventory and "cart_take" or "cart_unload"), click = function() send(A.ConveyorTake, log.serial) end } } or nil,
			})
		else
		UI.Card(grid(), {
			icon = "item_log_" .. log.species, iconSize = 64,
			title = FW.L("conveyor_slot", index, FW.ItemName("log." .. log.species)),
			sub = log.moving and FW.L("conveyor_feeding") or FW.L("log_detail", log.quality, log.weight),
			accent = speciesAccent(log.species),
			buttons = not log.moving and { { text = FW.L("cart_take"), click = function() send(A.ConveyorTake, log.serial) end } } or nil,
		})
		end
	end
end




local function logDeckPage(parent)
	local logs = state.logs or {}
	local capacity = state.capacity or 0
	local ready = state.target == true

	UI.Row(parent, {
		height = 124,
		icon = "item_log_deck", iconSize = 86,
		title = FW.L("deck_contents", #logs, capacity),
		sub = FW.L(ready and "deck_status_ready" or "deck_status_none", state.range or 0),
		subColor = not ready and "Bad" or nil,
		progress = function() return #logs / math.max(1, capacity) end,
		buttons = {
			{
				text = FW.L(state.premium and "conveyor_mode_premium" or "conveyor_mode_normal", FW.Config.Sawmill.QualityMinimum),
				icon = state.premium and "ui_star" or "ui_blade",
				primary = state.premium,
				click = function() send(A.ConveyorMode) end,
			},
		},
	})


	local vehicle = state.vehicle

	if vehicle then
		UI.Row(parent, {
			height = 84,
			icon = vehicle.kind == "trailer" and "item_log_trailer" or "item_log_cart", iconSize = 60,
			title = FW.L("deck_vehicle_" .. vehicle.kind, vehicle.count),
			sub = FW.L(state.unloading and "deck_vehicle_busy" or "deck_vehicle_hint"),
			accent = UI.Color("Accent"),
			buttons = { {
				text = FW.L("deck_unload_button"), icon = "ui_cart", primary = true,
				enabled = not state.unloading and #logs < capacity,
				click = function() send(A.DeckUnload) end,
			} },
		})
	else
		UI.Row(parent, {
			height = 72,
			icon = "item_log_cart", iconSize = 52,
			title = FW.L("deck_vehicle_none"),
			sub = FW.L("deck_vehicle_none_hint", state.unloadRadius or 0),
		})
	end

	UI.Paragraph(parent, FW.L("deck_help", FW.UseKey()))
	UI.Paragraph(parent, FW.L("deck_chain_hint"))

	if #logs == 0 then return UI.Empty(parent, "ui_cart", FW.L("deck_empty")) end

	local grid = UI.Grid(parent, 2, UI.Scale(92))

	for index, log in ipairs(logs) do
		UI.Card(grid(), {
			icon = "item_log_" .. log.species, iconSize = 64,
			title = FW.L("conveyor_slot", index, FW.ItemName("log." .. log.species)),
			sub = log.moving and FW.L("deck_feeding") or FW.L("log_detail", log.quality, log.weight),
			accent = speciesAccent(log.species),
			buttons = not log.moving and { { text = FW.L("cart_take"), click = function() send(A.ConveyorTake, log.serial) end } } or nil,
		})
	end
end









local function sawlinePage(parent)
	local s = UI.Scale
	local logs = state.logs or {}
	local capacity = state.capacity or 0
	local fuel, tank = state.fuel or 0, state.tank or 100
	local empty = fuel < FW.Config.SawLine.FuelPerLog
	local working = state.saw ~= nil or state.plane ~= nil


	local head = UI.Block(parent, s(128), s(10))
	local refuel = UI.Button(head, (state.refuelCost or 0) > 0 and FW.L("sawline_refuel", FW.FormatMoney(state.refuelCost)) or FW.L("fuel_full_short"),
		function() send(A.Refuel) end, { primary = (state.refuelCost or 0) > 0, enabled = (state.refuelCost or 0) > 0 })

	function head:PerformLayout(w, h)
		refuel:SetPos(w - refuel:GetWide() - s(16), h - refuel:GetTall() - s(16))
	end

	local fuelText = FW.L("sawline_fuel_value", math.floor(fuel), tank)

	function head:Paint(w, h)

		local tone = empty and "Bad" or (working and "Accent" or "Muted")
		local label = UI.Phrase(FW.L(empty and "line_screen_empty" or (working and "line_screen_running" or "line_screen_idle")))
		local c = UI.Color(tone)


		UI.HeroSurface(0, 0, w, h, empty and D.CORAIL or (working and D.SARCELLE or nil))
		D.Boite(s(20), s(23), s(10), s(10), s(5), c)
		UI.Text(label, "FW.Name", s(38), s(28), c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local fw = math.min(s(300), w - refuel:GetWide() - s(60))
		UI.Figure(s(16), s(50), fw, s(62), fuelText, FW.L("sawline_fuel_label"), nil, fuel / math.max(1, tank), empty and D.CORAIL or nil)
	end


	local stages = {
		{ "sawline_stage_saw", "ui_blade", state.saw },
		{ "sawline_stage_belt", "ui_cart", (state.packs or 0) > 0 and { count = state.packs } or nil },
		{ "sawline_stage_plane", "ui_star", state.plane },
		{ "sawline_stage_stack", "ui_check", state.plane and { stack = true } or nil },
	}
	local block = UI.Block(parent, s(96), s(10))
	local at = receivedAt

	function block:Paint(w, h)
		local gap = s(8)
		local each = (w - gap * 3) / 4

		for index, stage in ipairs(stages) do
			local x = (index - 1) * (each + gap)
			local data = stage[3]
			local busy = data ~= nil
			local r = s(UI.R_CARD)


			UI.Surface(x, 0, each, h, r, busy and 12 or 7, busy and 18 or 12)
			if busy then
				D.Masque(x, 0, each, h, r)
				D.Lumiere(x + each / 2, h, each * 0.6, h * 0.8, D.SARCELLE, 44)
				D.FinMasque()
			end

			UI.Text(UI.Fit(FW.L(stage[1]), "FW.Body", each - s(28)), "FW.Body", x + s(14), s(24), busy and UI.Color("Text") or UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if not busy then
				UI.Text(FW.L("sawline_stage_idle"), "FW.Tiny", x + s(14), s(54), UI.Color("Text", D.T3), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			elseif data.total then
				local left = math.max(0, data.left - (CurTime() - at))
				local time = FW.MenuUI.TimeLeft(left)

				UI.Text(UI.Fit(FW.SpeciesName(data.species), "FW.Tiny", each - s(28) - UI.TextWidth(time, "FW.Tiny") - s(8)), "FW.Tiny", x + s(14), s(54), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				UI.Text(time, "FW.Tiny", x + each - s(14), s(54), UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				D.Barre(x + s(14), h - s(22), each - s(28), s(6), 1 - left / math.max(0.1, data.total), D.SARCELLE)
			elseif data.stack then
				UI.Text(UI.Fit(FW.L("sawline_stage_stacking"), "FW.Tiny", each - s(28)), "FW.Tiny", x + s(14), s(54), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			else
				UI.Text(UI.Fit(FW.L("sawline_packs", data.count), "FW.Tiny", each - s(28)), "FW.Tiny", x + s(14), s(54), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end


	local bySpecies, order = {}, {}

	for _, log in ipairs(logs) do
		if not bySpecies[log.species] then bySpecies[log.species] = 0 order[#order + 1] = log.species end
		bySpecies[log.species] = bySpecies[log.species] + 1
	end

	UI.Heading(parent, FW.L("deck_contents", #logs, capacity), "ui_tree")

	if #logs == 0 then
		UI.Paragraph(parent, FW.L("sawline_feed_hint"), "Muted")
	else
		local grid = UI.Grid(parent, 4, s(64))

		for _, species in ipairs(order) do
			UI.Card(grid(), {
				icon = "item_log_" .. species, iconSize = 44,
				title = FW.SpeciesName(species),
				sub = "× " .. bySpecies[species],
				accent = speciesAccent(species),
			})
		end
	end

	UI.Paragraph(parent, FW.L("sawline_made", state.made or 0), "Muted")


	local vehicle = state.vehicle

	if vehicle then
		UI.Row(parent, {
			height = 78,
			icon = vehicle.kind == "trailer" and "item_log_trailer" or "item_log_cart", iconSize = 54,
			title = FW.L("deck_vehicle_" .. vehicle.kind, vehicle.count),
			sub = FW.L(state.unloading and "deck_vehicle_busy" or "deck_vehicle_hint"),
			accent = UI.Color("Accent"),
			buttons = { {
				text = FW.L("deck_unload_button"), icon = "ui_cart", primary = true,
				enabled = not state.unloading and #logs < capacity,
				click = function() send(A.DeckUnload) end,
			} },
		})
	end
end



local planterChoice = {}
local planterPreferred

local function rarityOf(id)
	return (UI.Rarity(id))
end





local function planterIrrigationCard(parent)
	local s = UI.Scale
	local vip = FW.IsVIP(LocalPlayer())
	local slots, at = state.slots or {}, receivedAt
	local block = UI.Block(parent, s(104))

	local function nextCycle()
		local best

		for _, row in ipairs(slots) do
			if row.state == "growing" then
				local wait = math.max(0, (row.boost or row.water or 0) - (CurTime() - at))
				best = best and math.min(best, wait) or wait
			end
		end

		return best
	end

	function block:Paint(w, h)
		local water = UI.Color("Water")

		UI.Surface(0, 0, w, h)
		if vip then
			D.Masque(0, 0, w, h, s(UI.R_CARD))
			D.Lumiere(s(56), h / 2, s(120), h, water, 40)
			D.FinMasque()
		end


		local cx, cy, r = s(56), h / 2, s(30)
		if vip then
			local wave = (RealTime() * 0.6) % 1
			local rw = r + wave * s(14)
			D.Filet(cx - rw, cy - rw, rw * 2, rw * 2, rw, water, 120 * (1 - wave))
		end
		D.Boite(cx - r, cy - r, r * 2, r * 2, r, vip and water or D.CRAIE, vip and 46 or 14)
		UI.Icon("ui_drop", cx - s(16), cy - s(16), s(32), vip and water or UI.Color("Text", D.T3))


		local x = s(104)
		local title = FW.L("planter_auto_title")
		local tw = UI.TextWidth(title, "FW.Body")

		UI.Text(title, "FW.Body", x, s(28), vip and UI.Color("Text") or UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Pill(FW.L("vip_badge"), x + tw + s(10), s(16), UI.Color("Gold"), nil)


		local size = s(40)
		local pitch = math.max(size + s(10), UI.TextWidth(FW.L("planter_zone", 4), "FW.Tiny") + s(10))
		local zonesW = 3 * pitch + size + s(30)
		if vip then
			UI.Text(UI.Fit(FW.L("planter_auto_on"), "FW.Small", w - x - zonesW), "FW.Small", x, s(52), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else

			for i, ligne in ipairs(UI.Wrap(FW.L("planter_auto_off"), "FW.Small", w - x - zonesW, 2)) do
				UI.Text(ligne, "FW.Small", x, s(52) + (i - 1) * s(20), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		if vip then
			local wait = nextCycle()
			local line = wait == nil and FW.L("planter_auto_idle")
				or wait <= 0.5 and FW.L("planter_auto_now")
				or FW.L("planter_auto_next", FW.MenuUI.TimeLeft(wait))
			UI.Text(UI.Fit(line, "FW.Small", w - x - zonesW), "FW.Small", x, s(76), water, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end


		local zx = w - s(18) - (pitch - size) / 2 - 3 * pitch - size

		for zone = 1, 4 do
			local row = slots[zone] or {}
			local zx0 = zx + (zone - 1) * pitch
			local growing = row.state == "growing"

			local wet = vip and growing and (row.boost or row.water or 0) - (CurTime() - at) > (FW.Config.Planter.VIPBoostEvery or 60) - 4
			local zy = h / 2 - size / 2 - s(8)

			if wet then
				D.Boite(zx0, zy, size, size, s(UI.R_CONTROL), water, 200)
			elseif vip and growing then
				D.Boite(zx0, zy, size, size, s(UI.R_CONTROL), water, 60)
			else
				D.Boite(zx0, zy, size, size, s(UI.R_CONTROL), D.CRAIE, 14)
			end

			UI.Icon(row.state == "tree" and "ui_tree" or growing and "ui_drop" or "ui_leaf", zx0 + s(11), zy + s(11), s(18),
				wet and UI.Color("Background") or UI.Color("Text", D.T2))
			UI.Text(FW.L("planter_zone", zone), "FW.Tiny", zx0 + size / 2, zy + size + s(12), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end





local function planterSeedsStrip(parent, owned, seeds)
	local s = UI.Scale

	if #owned == 0 then
		UI.Paragraph(parent, FW.L("planter_no_seeds"), "Gold")

		return
	end

	local gap, height = s(8), s(40)
	local titleWidth = UI.TextWidth(FW.L("planter_seeds_title"), "FW.Body") + s(14)
	local widths, rows, x = {}, 1, titleWidth

	for index, id in ipairs(owned) do
		widths[index] = s(44) + UI.TextWidth(FW.L("planter_seed_chip", FW.SpeciesName(id), seeds[id]), "FW.Small") + s(14)
		if x + widths[index] > parent.FWWide then rows, x = rows + 1, titleWidth end
		x = x + widths[index] + gap
	end

	local block = UI.Block(parent, rows * (height + gap) - gap + s(4), s(12))

	function block:Paint(w, h)
		UI.Text(FW.L("planter_seeds_title"), "FW.Body", 0, height / 2, UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local cx, cy = titleWidth, 0

	for index, id in ipairs(owned) do
		if cx + widths[index] > block.FWWide then cx, cy = titleWidth, cy + height + gap end

		local chip = vgui.Create("DButton", block)
		local label = FW.L("planter_seed_chip", FW.SpeciesName(id), seeds[id])
		local _, rarity = UI.Rarity(id)

		chip:SetText("")
		chip:SetPos(cx, cy)
		chip:SetSize(widths[index], height)

		function chip:Paint(w, h)
			local chosen = planterPreferred == id
			local hover = self:IsHovered()
			local r = s(UI.R_CONTROL)

			if chosen then
				D.Boite(0, 0, w, h, r, rarity, 40)
				D.Filet(0, 0, w, h, r, rarity, 140)
			else
				D.Boite(0, 0, w, h, r, D.CRAIE, hover and 26 or 14)
			end

			UI.Icon("item_tree_" .. id, s(4), s(2), h - s(4))
			UI.Text(label, "FW.Small", s(42), h / 2, chosen and UI.Color("Text") or UI.Color("Text", D.T2 + (hover and 60 or 0)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		function chip:DoClick()
			surface.PlaySound("ui/buttonclick.wav")
			planterPreferred = id
			planterChoice = {}
			StationUI.Refresh()
		end

		cx = cx + widths[index] + gap
	end
end





local function planterPick(parent, owned, seeds)
	local s = UI.Scale

	UI.Heading(parent, FW.L("plant_pick_tree"), "ui_tree")

	if #owned == 0 then return UI.Empty(parent, "ui_leaf", FW.L("planter_no_seeds")) end

	local columns = math.max(3, math.floor(parent.FWWide / s(150)))
	local grid = UI.Grid(parent, columns, s(176))

	for _, id in ipairs(owned) do
		local cell = grid()
		local card = vgui.Create("DButton", cell)
		local _, rarity = UI.Rarity(id)

		card:SetText("")
		card:SetPos(0, 0)
		card:SetSize(cell.FWWide, cell.FWTall)
		card.FWText = "seed:" .. id

		function card:Paint(w, h)
			local chosen, hover = planterPreferred == id, self:IsHovered()
			local r = s(UI.R_CARD)


			if chosen then
				D.Boite(0, 0, w, h, r, rarity, 34)
				D.Filet(0, 0, w, h, r, rarity, 150)
			else
				UI.Surface(0, 0, w, h, r, hover and 18 or 11, hover and 26 or 16)
			end

			local size = s(96)

			D.Lumiere(w / 2, s(10) + size * 0.62, size * 0.62, size * 0.5, rarity, chosen and 90 or 46)
			UI.Icon("item_tree_" .. id, (w - size) / 2 + s(5), s(15), size - s(10))
			UI.Text(UI.Fit(FW.SpeciesName(id), "FW.Body", w - s(16)), "FW.Body", w / 2, s(124), chosen and UI.Color("Text") or UI.Color("Text", 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			UI.Text(UI.Fit(FW.L("plant_seed_time", FW.FormatMinutes(growthOf(id) / 60)), "FW.Tiny", w - s(16)), "FW.Tiny", w / 2, s(146), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local count = FW.L("plant_seed_count", seeds[id])
			UI.Pill(count, w - s(8), s(8), nil, nil, true)
			if chosen then
				D.Boite(s(8), s(8), s(24), s(24), s(12), rarity, 255)
				UI.Icon("ui_check", s(13), s(13), s(14), UI.Color("Background"))
			end
		end

		function card:DoClick()
			surface.PlaySound("ui/buttonclick.wav")
			planterPreferred = id
			StationUI.Refresh()
		end
	end
end

local function circleAt(x, y, r, color, a) D.Boite(x - r, y - r, r * 2, r * 2, r, color, a) end



local HERBE, TERRE = Color(44, 82, 52), Color(30, 22, 16)

local function planterPlan(parent, owned, seeds)
	local s = UI.Scale

	UI.Heading(parent, FW.L("plant_pick_hole"), "ui_leaf")

	local side = math.min(s(330), math.floor(parent.FWWide * 0.5))
	local block = UI.Block(parent, side + s(16))
	local slots, at = state.slots or {}, receivedAt
	local hovered

	local function leftOf(row) return math.max(0, (row.left or 0) - (CurTime() - at)) end

	local function shareOf(row)
		local start = row.progress or 0
		local total = (row.left or 0) / math.max(0.01, 1 - start)

		return math.Clamp(start + (CurTime() - at) / math.max(1, total), 0, 1)
	end

	local chosen

	for _, id in ipairs(owned) do if id == planterPreferred then chosen = id end end
	chosen = chosen or owned[1]

	local function say(slot, row)
		if row.state == "growing" then
			local wait = math.ceil(math.max(0, (row.water or 0) - (CurTime() - at)))

			return wait > 0 and FW.L("plant_hole_wait", FW.SpeciesName(row.species), wait) or FW.L("plant_hole_water", FW.SpeciesName(row.species))
		elseif row.state == "tree" then
			return FW.L("plant_hole_tree", FW.SpeciesName(row.species))
		elseif row.mark then
			return FW.L("plant_hole_mark", FW.SpeciesName(row.mark))
		end

		return chosen and FW.L("plant_hole_free", slot, FW.SpeciesName(chosen)) or FW.L("plant_hole_none")
	end

	function block:Paint(w, h)
		local y0 = s(4)


		D.Boite(0, y0, side, side, s(UI.R_CARD), HERBE, 90)
		D.Masque(0, y0, side, side, s(UI.R_CARD))
		D.Lumiere(side * 0.3, y0 + side * 0.2, side * 0.8, side * 0.8, D.CRAIE, 12)
		D.FinMasque()
		D.Filet(0, y0, side, side, s(UI.R_CARD), D.CRAIE, 24)


		local x = side + s(22)
		local wide = w - x
		local row = hovered and slots[hovered]
		local y = y0 + s(8)
		local icon = row and (row.state ~= "empty" and row.species or row.mark) or chosen

		if icon then
			local _, rarity = UI.Rarity(icon)
			UI.Tile(x, y, s(92), s(92), rarity, 70)
			UI.Icon("item_tree_" .. icon, x + s(6), y + s(6), s(80))
			UI.Text(UI.Fit(FW.SpeciesName(icon), "FW.Heading", wide - s(110)), "FW.Heading", x + s(108), y + s(28), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.RarityTag(icon, x + s(108), y + s(50))
			y = y + s(112)
		end

		for _, line in ipairs(UI.Wrap(row and say(hovered, row) or FW.L("plant_pick_hint"), "FW.Body", wide, 4)) do
			UI.Text(line, "FW.Body", x, y, row and UI.Color("Accent") or UI.Color("Text", D.T2))
			y = y + s(26)
		end

		if row and row.state == "growing" then
			y = y + s(8)
			UI.Text(FW.L("planter_left", FW.MenuUI.TimeLeft(leftOf(row))), "FW.Small", x, y, UI.Color("Text"))
			D.Barre(x, y + s(26), wide, s(7), shareOf(row), D.VALIDE)
		end
	end


	for slot, row in ipairs(slots) do
		local size = math.floor(side * 0.33)
		local cx = side * ((slot % 2 == 1) and 0.28 or 0.72)
		local cy = s(4) + side * (slot <= 2 and 0.72 or 0.28)
		local hole = vgui.Create("DButton", block)

		hole:SetText("")
		hole:SetPos(math.floor(cx - size / 2), math.floor(cy - size / 2))
		hole:SetSize(size, size)
		hole.FWText = "hole:" .. slot

		function hole:Paint(w, h)
			local c, hover = w / 2, self:IsHovered()
			local pulse = math.sin(RealTime() * 3 + slot) * s(2)

			if hover then hovered = slot elseif hovered == slot then hovered = nil end


			local rr = c * 0.66
			circleAt(c, c, rr, TERRE, 110)
			D.Filet(c - rr, c - rr, rr * 2, rr * 2, rr, hover and D.SARCELLE or D.CRAIE, hover and 200 or 40)

			if row.state == "growing" or row.state == "tree" then
				local grown = row.state == "tree" and 1 or shareOf(row)
				local big = c * 2 * (0.42 + 0.52 * grown)
				local _, rarity = UI.Rarity(row.species)

				UI.Icon("item_tree_" .. row.species, c - big / 2, c - big / 2, big)
				D.Anneau(c, c, c * 0.95, grown, row.state == "tree" and D.VALIDE or rarity, 255, D.CRAIE, 30)

				if row.state == "growing" and (row.water or 0) - (CurTime() - at) <= 0 then
					circleAt(w - s(16), s(16), s(14), UI.Color("Water"))
					UI.Icon("ui_drop", w - s(24), s(8), s(16), UI.Color("Background"))
				elseif row.state == "tree" then
					circleAt(w - s(16), s(16), s(14), D.VALIDE)
					UI.Icon("ui_axe", w - s(24), s(8), s(16), UI.Color("Background"))
				end
			elseif row.mark then
				local _, rarity = UI.Rarity(row.mark)


				D.Anneau(c, c, c * 0.92 + pulse, 1, rarity, 230)
				UI.Icon("item_tree_" .. row.mark, c * 0.5, c * 0.5, c, UI.Color("White", 210))
				if hover then UI.Icon("ui_cross", w - s(28), s(8), s(20), UI.Color("Bad")) end
			elseif chosen then
				if hover then
					local _, rarity = UI.Rarity(chosen)

					D.Anneau(c, c, c * 0.92, 1, rarity, 200)
					UI.Icon("item_tree_" .. chosen, c * 0.5, c * 0.5, c, UI.Color("White", 150))
				else
					D.Boite(c - s(10), c - s(2), s(20), s(4), s(2), D.CRAIE, 170)
					D.Boite(c - s(2), c - s(10), s(4), s(20), s(2), D.CRAIE, 170)
				end
			end

			UI.TextShadow(tostring(slot), "FW.Num", s(10), h - s(12), UI.Color("Text", 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		function hole:DoClick()
			local now = SysTime()
			if (self.FWNext or 0) > now then return end

			self.FWNext = now + 0.25
			surface.PlaySound("ui/buttonclick.wav")

			if row.state == "growing" then
				send(A.PlanterWater, slot)
			elseif row.state == "empty" and row.mark then
				send(A.PlanterUnmark, slot)
			elseif row.state == "empty" and chosen then
				send(A.PlanterPlant, slot .. ":" .. chosen)
			end
		end
	end
end

local function planterPage(parent)
	local s = UI.Scale
	local cfg = FW.Config.Planter
	local seeds = state.seeds or {}
	local owned = {}

	for _, id in ipairs(FW.Config.SpeciesMenuOrder) do
		if (seeds[id] or 0) > 0 then owned[#owned + 1] = id end
	end

	if cfg.ByHand then

		local kept = false

		for _, id in ipairs(owned) do kept = kept or id == planterPreferred end
		if not kept then planterPreferred = owned[1] end

		planterPick(parent, owned, seeds)
		planterPlan(parent, owned, seeds)

		if cfg.VIPAutoWater then planterIrrigationCard(parent) end

		UI.Paragraph(parent, FW.L("planter_help", math.floor(cfg.WaterBoost * 100), math.ceil(cfg.WaterCooldown / 60)))

		return
	end

	planterSeedsStrip(parent, owned, seeds)

	local grid = UI.Grid(parent, 2, s(176))

	for slot, row in ipairs(state.slots or {}) do
		local options = { stack = true, iconSize = 96 }

		if row.state == "empty" then
			options.title = FW.L("planter_slot_empty", slot)

			if #owned == 0 then
				options.icon = "ui_leaf"
				options.sub = FW.L("planter_no_seeds")
			else

				local index = planterChoice[slot]

				if not index then
					index = 1
					for k, owner in ipairs(owned) do if owner == planterPreferred then index = k end end
				end

				if index > #owned then index = 1 end

				local id = owned[index]

				options.icon = "item_tree_" .. id
				options.sub = FW.L("planter_choice", FW.L("rarity_" .. rarityOf(id)), FW.FormatMinutes(growthOf(id) / 60))
				options.accent = speciesAccent(id)
				options.buttons = {
					{
						text = FW.L("planter_seed_button", FW.SpeciesName(id), seeds[id]),
						icon = "ui_tree",
						enabled = #owned > 1 or nil,
						click = function()
							planterChoice[slot] = index % #owned + 1
							StationUI.Refresh()
						end,
					},
					{ text = FW.L("planter_plant"), primary = true, click = function() send(A.PlanterPlant, slot .. ":" .. id) end },
				}
			end
		elseif row.state == "growing" then
			local left, at, start = row.left or 0, receivedAt, row.progress or 0
			local total = left / math.max(0.01, 1 - start)

			options.icon = "item_tree_" .. row.species
			options.title = FW.L("planter_slot_growing", FW.SpeciesName(row.species))
			options.sub = function() return FW.L("planter_left", FW.MenuUI.TimeLeft(left - (CurTime() - at))) end
			options.progress = function() return math.Clamp(start + (CurTime() - at) / math.max(1, total), 0, 1) end
			options.progressColor = UI.Color("Forest")
			options.accent = speciesAccent(row.species)
			options.buttons = {
				{
					text = (row.water or 0) > 0 and FW.L("planter_water_wait", row.water) or FW.L("planter_water"),
					icon = "ui_drop",
					primary = (row.water or 0) == 0,
					enabled = (row.water or 0) == 0,
					click = function() send(A.PlanterWater, slot) end,
				},
			}
		else
			options.icon = "item_tree_" .. row.species
			options.title = FW.L("planter_slot_tree", FW.SpeciesName(row.species))
			options.sub = FW.L("planter_tree_hint")
			options.badge = FW.L("planter_ready_badge")
			options.badgeColor = UI.Color("Good")
			options.badgeText = UI.Color("Background")
			options.accent = UI.Color("Good")
		end

		UI.Card(grid(), options)
	end

	if FW.Config.Planter.VIPAutoWater then planterIrrigationCard(parent) end


	UI.Paragraph(parent, FW.L("planter_help", math.floor(cfg.WaterBoost * 100), math.ceil(cfg.WaterCooldown / 60)))
end

local function payPage(parent)
	local fee = state.pay or 0
	local minutes = math.ceil(FW.Config.Access.StationPassTime / 60)

	UI.Row(parent, {
		height = 156,
		icon = "ui_lock", iconSize = 80,
		title = FW.L("station_locked"),
		sub = FW.L("station_pay", FW.FormatMoney(fee), minutes),
		stack = true,
		buttons = {
			{ text = FW.L("station_pay_button", FW.FormatMoney(fee)), primary = true, click = function() send(A.PayAccess) end },
		},
	})
end




local LAYOUTS = {
	sawmill = {
		title = "ent_sawmill", subtitle = "sub_sawmill", hero = "item_sawmill",
		pages = {
			{ id = "main", text = "tab_machine", icon = "ui_blade", build = sawmillPage },
			{ id = "upgrades", text = "tab_upgrades", icon = "ui_bolt", build = upgradesPage },
		},
	},
	workbench = {
		title = "ent_workbench", subtitle = "sub_workbench", hero = "item_workbench",
		pages = {

			{ id = "main", text = "tab_recipes", icon = "ui_hammer", build = recipesPage },
		},
	},
	saplings = {
		title = "ent_sapling_station", subtitle = "sub_saplings", hero = "item_sapling_station",
		pages = {
			{ id = "main", text = "tab_seeds", icon = "ui_leaf", build = seedsPage },
		},
	},
	buyer = {
		title = "ent_buyer", subtitle = "sub_buyer", hero = "item_wood_buyer",
		pages = {
			{ id = "main", text = "tab_contracts", icon = "ui_star", build = contractsPage },
		},
	},
	logbuyer = {
		title = "ent_log_buyer", subtitle = "sub_log_buyer", hero = "item_log_buyer",
		pages = {
			{ id = "main", text = "tab_log_sell", icon = "ui_coin", build = cordSellPage },
			{ id = "rates", text = "tab_log_rates", icon = "ui_chart", build = cordRatesPage },
		},
	},
	cart = {
		title = "ent_cart", subtitle = "sub_cart", hero = "item_log_cart",
		pages = {
			{ id = "main", text = "ent_cart", icon = "ui_cart", build = cartPage },
		},
	},
	generator = {
		title = "ent_generator", subtitle = "sub_generator", hero = "item_generator",
		pages = {
			{ id = "main", text = "tab_overview", icon = "ui_bolt", build = tabletPage },
			{ id = "machines", text = "tab_machines", icon = "ui_chart", build = machinesPage },
		},
	},
	refiner = {
		title = "ent_refiner", subtitle = "sub_refiner", hero = "item_refiner",
		pages = {
			{ id = "main", text = "tab_machine", icon = "ui_star", build = refinerPage },
			{ id = "upgrades", text = "tab_upgrades", icon = "ui_bolt", build = upgradesPage },
		},
	},
	conveyor = {
		title = "ent_conveyor", subtitle = "sub_conveyor", hero = "item_conveyor",
		pages = {
			{ id = "main", text = "ent_conveyor", icon = "ui_cart", build = conveyorPage },
			{ id = "upgrades", text = "tab_upgrades", icon = "ui_bolt", build = upgradesPage },
		},
	},
	sawline = {
		title = "ent_sawline", subtitle = "sub_sawline", hero = "item_sawline",
		pages = {
			{ id = "main", text = "tab_sawline", icon = "ui_blade", build = sawlinePage },
			{ id = "upgrades", text = "tab_upgrades", icon = "ui_bolt", build = upgradesPage },
		},
	},
	logdeck = {
		title = "ent_log_deck", subtitle = "sub_log_deck", hero = "item_log_deck",
		pages = {
			{ id = "main", text = "tab_deck_stock", icon = "ui_cart", build = logDeckPage },
			{ id = "upgrades", text = "tab_upgrades", icon = "ui_bolt", build = upgradesPage },
		},
	},
	planter = {
		title = "ent_planter", subtitle = "sub_planter", hero = "item_planter",
		pages = {
			{ id = "main", text = "tab_slots", icon = "ui_leaf", build = planterPage },
		},
	},
}

local function footer(x, y, w, h)
	local s = UI.Scale
	local top = y

	UI.Surface(x, top, w, s(80), s(UI.R_CARD), 9, 14)
	UI.Text(FW.L("money_caption"), "FW.Tiny", x + s(14), top + s(22), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Icon("ui_coin", x + s(14), top + s(42), s(22), UI.Color("Gold"))
	UI.Text(UI.Fit(FW.FormatMoney(FW.Money()), "FW.NumM", w - s(60)), "FW.NumM", x + s(44), top + s(53), UI.Color("Gold"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


function StationUI.Close(silent)
	if not IsValid(frame) then return end

	frame.FWSilent = silent
	frame:Close()
end

function StationUI.Refresh()
	if IsValid(frame) then frame:Rebuild(true) end
end

function StationUI.IsOpen()
	return IsValid(frame)
end


function StationUI.Entity()
	return IsValid(frame) and frame.FWEntity or nil
end

local function open(startPage)
	FW.MenuUI.Close()
	StationUI.Close(true)
	FW.MenuUI.Inscrire()

	local layout = LAYOUTS[state.kind]
	local opened, kind = station, state.kind
	local pages = {}

	if state.pay then
		pages[1] = { id = "pay", text = FW.L(layout.title), icon = "ui_lock", build = payPage }
	else
		for _, def in ipairs(layout.pages) do
			local text = def.text
			if kind == "cart" and state.trailer then text = "ent_trailer" end

			pages[#pages + 1] = { id = def.id, text = FW.L(text), icon = def.icon, build = def.build }
		end
	end

	local hero = layout.hero
	local title, subtitle = layout.title, layout.subtitle

	if kind == "cart" and opened:GetUpgraded() then hero = "item_log_cart_upgraded" end

	if kind == "cart" and state.trailer then
		hero = state.heavy and "item_log_trailer_heavy" or "item_log_trailer"
		title, subtitle = "ent_trailer", "sub_trailer"
	end

	local window = UI.Window({
		title = FW.L(title),
		subtitle = function(id)

			if kind == "workbench" and id == "care" then return FW.L("sub_workbench_care") end
			return FW.L(subtitle)
		end,
		hero = hero,
		footer = footer,
		footerHeight = 80,
		pages = pages,
		start = startPage,
	})

	window.FWKind, window.FWPay, window.FWEntity = kind, state.pay ~= nil, opened

	function window:OnRemove()
		if not self.FWSilent and IsValid(opened) then
			net.Start("ForestWorks.StationClose")
			net.WriteEntity(opened)
			net.SendToServer()
		end
	end

	function window:Think()
		DFrame.Think(self)

		if not IsValid(opened) or not LocalPlayer():Alive() then self:Close() end
	end

	frame = window
end

net.Receive("ForestWorks.Station", function()
	local ent = net.ReadEntity()
	local data = FW.ReadBlob()

	if not IsValid(ent) or not data or not LAYOUTS[data.kind] then return end

	local reuse = IsValid(frame) and frame.FWEntity == ent
		and frame.FWKind == data.kind and frame.FWPay == (data.pay ~= nil)

	station, state, receivedAt = ent, data, CurTime()

	if reuse then frame:Rebuild(true) else open() end
end)

net.Receive("ForestWorks.StationClosed", function()
	local index = net.ReadUInt(16)

	if not IsValid(frame) then return end

	local ent = frame.FWEntity

	if not IsValid(ent) or ent:EntIndex() == index then StationUI.Close(true) end
end)

