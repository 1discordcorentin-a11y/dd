-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_menu.lua




local FW = ForestWorks
local M = FW.Menu

FW.MenuUI = FW.MenuUI or {}
local MenuUI = FW.MenuUI
local UI = FW.UI
local D = FW.D

local frame, overview, openedAt

local function signed(format, value)
	local rounded = math.floor(value + 0.5)

	if rounded == 0 then format = string.gsub(format, "^[%+%-]", "") end

	return string.format(format, rounded)
end

function MenuUI.TimeLeft(seconds)
	seconds = math.max(0, math.floor(seconds))

	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end




local pending, pendingUntil = nil, 0

function MenuUI.Confirm(key, text, click, options)
	local armed = pending == key and RealTime() < pendingUntil
	local button = options or {}

	button.text = armed and FW.L("confirm") or text
	button.danger = armed or nil

	button.click = function()
		if pending == key and RealTime() < pendingUntil then
			pending = nil
			click()
		else
			pending, pendingUntil = key, RealTime() + 3

			timer.Create("ForestWorks.Confirm", 3.05, 1, function() MenuUI.ScheduleRefresh() end)
		end

		MenuUI.ScheduleRefresh()
	end

	return button
end





function MenuUI.ContractCard(parent, contract, active, startedAt, actions, blocked)
	local def = FW.Items[contract.item]
	if not def then return end

	local icon, color = UI.ItemIcon(contract.item)
	local quality = contract.quality > 0 and FW.L("order_quality", contract.quality) or FW.L("order_any_quality")
	local minutes = math.floor((contract.duration or 0) / 60)
	local buttons, progress, sub = {}, nil, quality .. " · " .. FW.L("contract_time", minutes)

	if active then
		local have, isLog = contract.have or 0, def.kind == "log"


		if not actions and not isLog then
			have = 0

			for _, row in ipairs(FW.SortedStacks(FW.Local.inventory)) do
				if row.item == contract.item and row.quality >= contract.quality then have = have + row.count end
			end
		end

		sub = function()
			local left = MenuUI.TimeLeft(contract.left - (CurTime() - startedAt))

			if isLog and not actions then return quality .. " · " .. FW.L("contract_mine_logs", contract.delivered, contract.amount, left) end

			return quality .. " · " .. FW.L("contract_mine", contract.delivered, contract.amount, have, left)
		end

		progress = function() return contract.delivered / math.max(1, contract.amount) end

		if actions then
			buttons[1] = MenuUI.Confirm("drop" .. contract.id, FW.L("contract_drop"), function() actions.drop(contract.id) end)
			buttons[2] = {
				text = FW.L(isLog and "contract_deliver_logs" or "contract_deliver", math.min(have, contract.amount - contract.delivered)),
				icon = "ui_check", primary = true, enabled = have > 0,
				click = function() actions.deliver(contract.id) end,
			}
		end
	elseif actions then
		buttons[1] = {
			text = FW.L("contract_take"), icon = "ui_check", primary = not blocked, enabled = not blocked,
			click = function() actions.take(contract.id) end,
		}
	end

	local s = UI.Scale
	local block = UI.Block(parent, s(#buttons > 0 and 178 or 132), s(8))
	local edge = block.FWWide - s(14)

	for index = #buttons, 1, -1 do
		local def2 = buttons[index]
		local button = UI.Button(block, def2.text, def2.click, def2)

		edge = edge - button:GetWide()
		button:SetPos(edge, block.FWTall - button:GetTall() - s(14))
		edge = edge - s(8)
	end

	local title = FW.L("order_text", contract.amount, FW.ItemName(contract.item))
	local quality2 = contract.quality > 0 and FW.L("order_quality", contract.quality) or FW.L("order_any_quality")
	local species = def.species

	function block:Paint(w, h)
		local gold = UI.Color("Gold")

		if active then UI.HeroSurface(0, 0, w, h, D.OR) else UI.Surface(0, 0, w, h) end


		UI.Tile(s(16), s(16), s(100), s(100), species and FW.SpeciesData(species) and select(2, UI.Rarity(species)) or D.SARCELLE, 70)
		UI.Icon(icon, s(20), s(20), s(92), color)


		UI.Text(FW.L("contract_reward"), "FW.Tiny", w - s(18), s(26), UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		UI.Text(FW.FormatMoney(contract.reward), "FW.Title", w - s(18), s(54), gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		local x = s(134)
		local room = w - x - s(190)

		UI.Text(UI.Fit(title, "FW.Body", room), "FW.Body", x, s(28), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


		local px = x
		px = px + UI.Pill(quality2, px, s(48), nil, nil) + s(6)
		px = px + UI.Pill(FW.L("contract_time", minutes), px, s(48), nil, nil) + s(6)
		if species and FW.SpeciesData(species) then UI.RarityTag(species, px, s(50), true) end

		if progress then
			local text = isfunction(sub) and sub() or ""
			UI.Text(UI.Fit(text, "FW.Small", w - x - s(20)), "FW.Small", x, s(94), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			D.Barre(x, s(108), w - x - s(18), s(6), progress(), D.OR)
		else
			UI.Text(UI.Fit(FW.L("contract_offer_hint"), "FW.Small", w - x - s(20)), "FW.Small", x, s(94), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

local function contractColor(def)
	if def and def.species and FW.SpeciesData(def.species) then return select(2, UI.Rarity(def.species)) end

	return UI.Color("Accent")
end


local function perforation(x, y, length, vertical, color)
	local s = UI.Scale
	local dot, step = math.max(2, s(3)), s(10)

	for k = 0, math.floor(length / step) do
		if vertical then D.Boite(x - dot / 2, y + k * step, dot, dot, dot / 2, D.CRAIE, 26) else D.Boite(x + k * step, y - dot / 2, dot, dot, dot / 2, D.CRAIE, 26) end
	end
end


local function activeTicket(parent, contract, startedAt, actions)
	local def = FW.Items[contract.item]
	if not def then return end

	local s = UI.Scale
	local icon, iconColor = UI.ItemIcon(contract.item)
	local isLog = def.kind == "log"
	local have = contract.have or 0

	if not actions and not isLog then
		have = 0

		for _, row in ipairs(FW.SortedStacks(FW.Local.inventory)) do
			if row.item == contract.item and row.quality >= contract.quality then have = have + row.count end
		end
	end

	local block = UI.Block(parent, s(212), s(10))
	local edge = block.FWWide - s(18)

	if actions then
		local deliver = UI.Button(block, FW.L(isLog and "contract_deliver_logs" or "contract_deliver", math.min(have, contract.amount - contract.delivered)),
			function() actions.deliver(contract.id) end, { icon = "ui_check", primary = true, enabled = have > 0 })

		edge = edge - deliver:GetWide()
		deliver:SetPos(edge, block.FWTall - deliver:GetTall() - s(16))

		local confirm = MenuUI.Confirm("drop" .. contract.id, FW.L("contract_drop"), function() actions.drop(contract.id) end)
		local drop = UI.Button(block, confirm.text, confirm.click, confirm)

		edge = edge - drop:GetWide() - s(8)
		drop:SetPos(edge, block.FWTall - drop:GetTall() - s(16))
	end

	local accent = contractColor(def)
	local title = FW.L("order_text", contract.amount, FW.ItemName(contract.item))
	local quality = contract.quality > 0 and FW.L("order_quality", contract.quality) or FW.L("order_any_quality")

	function block:Paint(w, h)
		local gold = UI.Color("Gold")
		local stub = s(170)
		local left = math.max(0, contract.left - (CurTime() - startedAt))
		local urgent = left < 300

		UI.HeroSurface(0, 0, w, h, D.OR)
		D.Masque(0, 0, w, h, s(UI.R_CARD))
		D.Rect(0, 0, stub, h, D.NUIT, 110)
		D.FinMasque()
		perforation(stub, s(14), h - s(28), true)


		UI.Text(FW.L("contract_ticket", contract.id), "FW.Tiny", stub / 2, s(22), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		D.Lumiere(stub / 2, s(130), s(70), s(50), accent, 60)
		UI.Icon(icon, (stub - s(112)) / 2, s(40), s(112), iconColor)
		UI.Text(FW.L(contract.special and "contract_special_tag" or "contract_in_progress"), "FW.Tiny", stub / 2, h - s(24), gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local x = stub + s(22)
		local timerW = s(150)
		local room = w - x - timerW - s(36)

		UI.Text(UI.Fit(title, "FW.Name", room), "FW.Name", x, s(34), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local px = x
		px = px + UI.Pill(quality, px, s(58), nil, nil) + s(6)
		if def.species and FW.SpeciesData(def.species) then UI.RarityTag(def.species, px, s(60), true) end


		local segments = math.min(20, contract.amount)
		local segGap = s(3)
		local segW = (room - segGap * (segments - 1)) / segments
		local filled = math.floor(contract.delivered / math.max(1, contract.amount) * segments + 0.0001)

		for k = 1, segments do
			if k <= filled then
				D.Boite(x + (k - 1) * (segW + segGap), s(100), segW, s(10), s(3), D.OR)
			else
				D.Boite(x + (k - 1) * (segW + segGap), s(100), segW, s(10), s(3), D.CRAIE, 22)
			end
		end

		UI.Text(FW.L("contract_delivered", contract.delivered, contract.amount), "FW.Small", x, s(132), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if not isLog then UI.Text(FW.L("contract_ready", have), "FW.Small", x + room, s(132), have > 0 and UI.Color("Good") or UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end


		local tx = w - timerW - s(18)

		D.Boite(tx, s(16), timerW, s(72), s(UI.R_CONTROL), D.NUIT, 130)
		D.Filet(tx, s(16), timerW, s(72), s(UI.R_CONTROL), urgent and D.CORAIL or D.CRAIE, urgent and 90 or 14)
		UI.Text(FW.L("contract_time_left"), "FW.Tiny", tx + timerW / 2, s(32), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.Text(MenuUI.TimeLeft(left), "FW.Title", tx + timerW / 2, s(62), UI.Color(urgent and "Bad" or "Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.Text(FW.L("contract_reward"), "FW.Tiny", tx + timerW, s(104), UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		UI.Text(FW.FormatMoney(contract.reward), "FW.Title", tx + timerW, s(132), gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end


local function offerTicket(cell, contract, actions, blocked)
	local def = FW.Items[contract.item]
	if not def then return end

	local s = UI.Scale
	local icon, iconColor = UI.ItemIcon(contract.item)
	local accent = contractColor(def)
	local minutes = math.floor((contract.duration or 0) / 60)
	local quality = contract.quality > 0 and FW.L("order_quality_short", contract.quality) or FW.L("order_any_quality")

	if actions then
		local button = UI.Button(cell, FW.L(blocked and "contract_busy_short" or "contract_take"), function() actions.take(contract.id) end,
			{ icon = "ui_check", primary = not blocked, enabled = not blocked })

		button:SetWide(cell.FWWide - s(32))
		button:SetPos(s(16), cell.FWTall - button:GetTall() - s(16))
	end

	function cell:Paint(w, h)
		local special = contract.special
		local r = s(UI.R_CARD)


		UI.Surface(0, 0, w, h, r)
		D.Masque(0, 0, w, h, r)
		D.Lumiere(w / 2, s(96), w * 0.7, s(110), special and D.OR or accent, special and 52 or 40)
		D.FinMasque()
		if special then D.Filet(0, 0, w, h, r, D.OR, 110) end

		UI.Text(FW.L(special and "contract_special_tag" or "contract_offer_tag"), "FW.Tiny", s(16), s(24), special and UI.Color("Gold") or UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(FW.L("contract_ticket", contract.id), "FW.Tiny", w - s(16), s(24), UI.Color("Text", D.T3), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		UI.Icon(icon, w / 2 - s(50), s(46), s(100), iconColor)

		UI.Text("× " .. contract.amount, "FW.Title", w / 2, s(170), UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.Text(UI.Fit(FW.ItemName(contract.item), "FW.Small", w - s(24)), "FW.Small", w / 2, s(198), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local qw = UI.TextWidth(quality, "FW.Tiny") + s(18)
		local tw = UI.TextWidth(FW.L("contract_minutes", minutes), "FW.Tiny") + s(18)
		local px = (w - qw - tw - s(6)) / 2

		UI.Pill(quality, px, s(218), nil, nil)
		UI.Pill(FW.L("contract_minutes", minutes), px + qw + s(6), s(218), nil, nil)

		perforation(s(16), s(260), w - s(32), false)

		UI.Text(FW.L("contract_reward"), "FW.Tiny", w / 2, s(280), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.Text(FW.FormatMoney(contract.reward), "FW.Title", w / 2, s(308), UI.Color("Gold"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function MenuUI.Contracts(parent, board, startedAt, actions)
	local s = UI.Scale
	local offers = board.offers or {}
	local cfg = FW.Config.Contracts
	local rankIndex, rank = FW.ContractRank(FW.Local.level)
	local scale


	if cfg.Pay and not board.logs then
		local reward, minutes, duration = FW.ContractPayPreview(FW.Local.level)
		scale = FW.L("contracts_pay_scale", FW.FormatMoney(math.floor(reward / 500 + 0.5) * 500), math.floor(minutes + 0.5), math.floor(duration / 60))
	else
		local _, bonus, duration = FW.ContractScale(FW.Local.level, board.logs and FW.Config.LogContracts or nil)
		scale = FW.L("contracts_scale", (string.gsub(string.format("%.1f", bonus), "%.", ",")), math.floor(duration / 60))
	end
	local hero = UI.Block(parent, s(150), s(10))


	function hero:Paint(w, h)
		local gold = UI.Color("Gold")

		UI.HeroSurface(0, 0, w, h, D.OR)


		local cx, cy, r = s(66), s(64), s(46)
		local cernes = D.Mat("cernes")
		D.Boite(cx - r, cy - r, r * 2, r * 2, r, D.NUIT, 220)
		if cernes then
			D.Masque(cx - r, cy - r, r * 2, r * 2, r)
			D.Image(cernes, cx - r * 1.06, cy - r * 1.06, r * 2.12, r * 2.12, D.AUBIER, 40)
			D.FinMasque()
		end
		D.Anneau(cx, cy, r, 1, D.OR, 200)
		UI.Icon("ui_star", cx - s(18), cy - s(18), s(36), gold)
		UI.Text(UI.Fit(FW.L("rank_" .. rank.id), "FW.Tiny", s(120)), "FW.Tiny", cx, s(130), gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local x = s(136)

		UI.Text(UI.Fit(FW.L("contracts_book"), "FW.Name", w - x - s(20)), "FW.Name", x, s(32), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(UI.Fit(scale, "FW.Small", w - x - s(20)), "FW.Small", x, s(60), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


		local ranks = cfg.Ranks
		local gap = s(6)
		local each = (w - x - s(20) - gap * (#ranks - 1)) / #ranks



		local fh = draw.GetFontHeight("FW.Tiny")
		local most = 1
		for _, def in ipairs(ranks) do
			most = math.max(most, #UI.Wrap(FW.L("rank_" .. def.id), "FW.Tiny", each - s(8), 2))
		end
		local chipH = math.max(s(28), most * fh + s(4))
		local chipY = s(98) - chipH / 2
		local levelY = math.max(s(128), chipY + chipH + s(2) + fh / 2)

		for k, def in ipairs(ranks) do
			local rx = x + (k - 1) * (each + gap)
			local reached = k <= rankIndex

			if k == rankIndex then
				D.Boite(rx, chipY, each, chipH, s(UI.R_CONTROL), D.OR, 60)
				D.Filet(rx, chipY, each, chipH, s(UI.R_CONTROL), D.OR, 140)
			else
				D.Boite(rx, chipY, each, chipH, s(UI.R_CONTROL), D.CRAIE, reached and 18 or 8)
			end

			local nameLines = UI.Wrap(FW.L("rank_" .. def.id), "FW.Tiny", each - s(8), 2)
			for li, ln in ipairs(nameLines) do
				UI.Text(ln, "FW.Tiny", rx + each / 2, s(98) + (li - (#nameLines + 1) / 2) * fh,
					k == rankIndex and gold or UI.Color("Text", reached and 255 or D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			UI.Text(FW.L("level", def.level), "FW.Tiny", rx + each / 2, levelY, UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end


	local steps = UI.Block(parent, s(46), s(10))

	function steps:Paint(w, h)
		local each = w / 3

		for k = 1, 3 do
			local x = (k - 1) * each

			D.Boite(x, s(9), s(28), s(28), s(14), D.SARCELLE, 50)
			UI.Text(tostring(k), "FW.Num", x + s(14), s(23), UI.Color("Accent"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			UI.Text(UI.Fit(FW.L("contract_step_" .. k), "FW.Small", each - s(48)), "FW.Small", x + s(38), s(23), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if board.active then
		UI.Heading(parent, FW.L("contract_current"), "ui_bolt")
		activeTicket(parent, board.active, startedAt, actions)
	end

	UI.Heading(parent, FW.L("contract_offers"), "ui_board")

	if #offers == 0 then UI.Empty(parent, "ui_board", FW.L("contracts_empty")) end

	local grid = UI.Grid(parent, 3, s(actions and 396 or 340))

	for _, offer in ipairs(offers) do offerTicket(grid(), offer, actions, board.active ~= nil) end

	if board.active then UI.Paragraph(parent, FW.L("contracts_busy")) end
end




local function jobButton(ply)
	if not (FW.IsDarkRP() and FW.JobTeam()) then
		local active = ply:GetNWBool("FW.Job", false)

		return {
			text = FW.L(active and "job_leave" or "job_join"),
			primary = not active,
			click = function() FW.SendMenu(M.ToggleJob) end,
		}
	end

	if FW.IsLumberjack(ply) then return end

	return {
		text = FW.L("job_join"),
		primary = true,
		click = function() RunConsoleCommand("say", "/" .. FW.Config.DarkRP.Job.Command) end,
	}
end

local SKILL_ICONS = { cutting = "ui_axe", transport = "ui_cart", fuel = "ui_fuel", quality = "ui_star" }
local UNLOCK_ICONS = { Cart = "item_log_cart_upgraded", Sawmill = "item_sawmill", Advanced = "item_table", Durability = "item_repair_kit", Master = "ui_star" }

local STATS = {
	{ "felled", "ui_tree" }, { "precise", "ui_bolt" }, { "logs", "ui_axe" },
	{ "planks", "ui_blade" }, { "crafted", "ui_hammer" }, { "orders", "ui_board" },
	{ "planted", "ui_leaf" }, { "matured", "ui_check" }, { "refined", "ui_star" },
	{ "earned", "ui_coin" },
}


local PATH_ICONS = { Cart = "item_log_cart_upgraded", Sawmill = "item_sawmill", Durability = "item_repair_kit", Master = "ui_star",
	transport = "ui_cart", cutting = "ui_axe", quality = "ui_star", fuel = "ui_fuel" }

local function milestones()
	local list, cfg = {}, FW.Config.Levels

	for _, recipe in ipairs(FW.Config.Recipes) do
		if (recipe.level or 1) > 1 then
			list[#list + 1] = { level = recipe.level, icon = recipe.icon, title = FW.L("path_recipe", FW.L("recipe_" .. recipe.id)), sub = FW.L("path_recipe_desc") }
		end
	end

	for name, level in pairs(cfg.Unlocks) do
		if name ~= "Advanced" then
			list[#list + 1] = { level = level, icon = PATH_ICONS[name], title = FW.L("path_" .. string.lower(name)), sub = FW.L("path_" .. string.lower(name) .. "_desc") }
		end
	end

	for id, perk in pairs(cfg.Perks or {}) do
		list[#list + 1] = { level = perk.level, icon = PATH_ICONS[id], title = FW.L("path_" .. id), sub = FW.L("path_" .. id .. "_desc") }
	end

	table.sort(list, function(a, b) return a.level == b.level and a.title < b.title or a.level < b.level end)

	return list
end

local function progressPage(parent)
	local profile = FW.Local
	local level = profile.level
	local need = FW.XPToNext(level)
	local s = UI.Scale
	local ply = LocalPlayer()
	local path = milestones()
	local nextStep

	for _, step in ipairs(path) do
		if step.level > level then nextStep = step break end
	end

	local hero = UI.Block(parent, s(162), s(8))
	local button = jobButton(ply)
	local buttonLeft = hero.FWWide

	if button then
		local created = UI.Button(hero, button.text, button.click, button)

		buttonLeft = hero.FWWide - created:GetWide() - s(18)
		created:SetPos(buttonLeft, s(18))
	end

	local rank = FW.HasUnlock(level, "Master") and FW.L("master_title") or FW.L("job_title")
	local ecology = overview.ecology or 0

	function hero:Paint(w, h)
		UI.HeroSurface(0, 0, w, h)


		UI.Medal(s(66), s(64), s(42), level, need > 0 and profile.xp / need or 1, "FW.Big")
		UI.Text(FW.L("level_caption"), "FW.Tiny", s(66), s(136), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local x = s(136)

		UI.Text(UI.Fit(rank, "FW.Name", buttonLeft - x - s(12)), "FW.Name", x, s(34), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(need > 0 and FW.L("xp_progress", profile.xp, need) or FW.L("xp_max"), "FW.Small", x, s(62), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		D.Barre(x, s(80), w - x - s(18), s(8), need > 0 and profile.xp / need or 1, D.SARCELLE)

		local line = nextStep and FW.L("path_next", nextStep.level, nextStep.title) or FW.L("path_all_done")
		UI.Text(UI.Fit(line, "FW.Small", w - x - s(18)), "FW.Small", x, s(106), UI.Color("Gold"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local danger = ecology <= (FW.Config.Ecology.WantedWarnBelow or 0)
		local tone = danger and UI.Color("Bad") or UI.Color("Forest")

		UI.Icon("ui_leaf", x, h - s(36), s(13), tone)
		UI.Text(FW.L("ecology", ecology), "FW.Tiny", x + s(19), h - s(30), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if danger then UI.Text(UI.Fit(FW.L("ecology_wanted_hint"), "FW.Tiny", w - x - s(220)), "FW.Tiny", w - s(18), h - s(30), UI.Color("Bad"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
		D.Barre(x, h - s(18), w - x - s(18), s(4), ecology / 100, tone)
	end



	local tuto = FW.Config.Tutorial
	local step = profile.tutorial or 0

	if tuto and tuto.Enabled and step >= 1 and step <= #tuto.Steps and FW.IsLumberjack(ply) then
		UI.Row(parent, {
			height = 86,
			icon = "ui_leaf", iconSize = 54,
			title = FW.L("tuto_row", step, #tuto.Steps),
			sub = FW.L("tuto_" .. tuto.Steps[step] .. "_title"),
			accent = UI.Color("Accent"),
			buttons = { { text = FW.L("tuto_skip"), click = function() FW.SendMenu(M.TutorialSkip) end } },
		})
	end


	UI.Heading(parent, FW.L("path_axe_title"), "ui_axe")
	MenuUI.AxeSection(parent)


	UI.Heading(parent, FW.L("path_title"), "ui_star")

	for _, milestone in ipairs(path) do
		local reached = level >= milestone.level
		local upcoming = milestone == nextStep
		local block = UI.Block(parent, s(64), s(4))

		function block:Paint(w, h)
			local r = s(UI.R_CONTROL)


			if upcoming then
				D.Boite(0, 0, w, h, r, D.OR, 22)
				D.Filet(0, 0, w, h, r, D.OR, 80)
			else
				D.Boite(0, 0, w, h, r, D.CRAIE, reached and 12 or 6)
			end

			local cx, cy, rr = s(32), h / 2, s(18)

			if reached then
				D.Boite(cx - rr, cy - rr, rr * 2, rr * 2, rr, D.SARCELLE, 60)
			else
				D.Boite(cx - rr, cy - rr, rr * 2, rr * 2, rr, upcoming and D.OR or D.CRAIE, upcoming and 60 or 16)
			end

			UI.Text(tostring(milestone.level), "FW.Num", cx, cy, reached and UI.Color("Text") or (upcoming and UI.Color("Gold") or UI.Color("Text", D.T2)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local glyph = UI.IsGlyph(milestone.icon)
			UI.Icon(milestone.icon, s(64) + (glyph and s(10) or 0), (h - (glyph and s(24) or s(44))) / 2, glyph and s(24) or s(44),
				glyph and UI.Color("Accent", reached and 255 or 110) or UI.Color("White", reached and 255 or 110))

			UI.Text(UI.Fit(milestone.title, "FW.Body", w - s(170)), "FW.Body", s(122), s(22), UI.Color("Text", reached and 255 or D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.Text(UI.Fit(milestone.sub, "FW.Small", w - s(170)), "FW.Small", s(122), s(43), UI.Color("Text", reached and D.T2 or D.T3), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if reached then
				UI.Icon("ui_check", w - s(34), h / 2 - s(9), s(18), UI.Color("Good"))
			else
				UI.Icon("ui_lock", w - s(34), h / 2 - s(9), s(18), upcoming and UI.Color("Gold") or UI.Color("Text", D.T3))
			end
		end
	end

	UI.Heading(parent, FW.L("stats_title"), "ui_chart")

	local stats = overview.stats or {}
	local tiles = UI.Grid(parent, 4, s(76))

	for _, stat in ipairs(STATS) do
		local value = stats[stat[1]] or 0
		local cell = tiles()

		function cell:Paint(w, h)
			UI.Figure(0, 0, w, h, stat[1] == "earned" and FW.FormatMoney(value) or tostring(value), FW.L("stat_" .. stat[1]), stat[1] == "earned" and UI.Color("Gold") or nil)
		end
	end
end






local VERROU = Color(190, 200, 200, 170)

local function axeTimeline(parent, steps, level)
	local s = UI.Scale
	local block = UI.Block(parent, s(150), s(8))
	local current = 1

	for index, step in ipairs(steps) do
		if level >= step.level then current = index end
	end

	function block:Paint(w, h)
		UI.Surface(0, 0, w, h)

		local n = #steps
		local left, right, y = s(64), w - s(64), s(56)
		local gap = (right - left) / math.max(1, n - 1)
		local nextStep = steps[current + 1]
		local part = nextStep and math.Clamp((level - steps[current].level) / math.max(1, nextStep.level - steps[current].level), 0, 1) or 0

		D.Boite(left, y - s(2), right - left, s(4), s(2), D.CRAIE, 20)
		D.Boite(left, y - s(2), gap * (current - 1 + part), s(4), s(2), D.SARCELLE)

		for index, step in ipairs(steps) do
			local cx = left + (index - 1) * gap
			local reached = level >= step.level
			local here = index == current
			local r = here and s(32) or s(26)


			if here then
				D.Boite(cx - r, y - r, r * 2, r * 2, r, D.NUIT, 255)
				D.Lumiere(cx, y + r * 0.3, r * 1.1, r, D.SARCELLE, 80)
				D.Anneau(cx, y, r, 1, D.SARCELLE, 255)
				UI.Icon(step.icon, cx - r * 0.74, y - r * 0.74, r * 1.48)
			elseif reached then
				D.Boite(cx - r, y - r, r * 2, r * 2, r, D.NUIT, 255)
				D.Filet(cx - r, y - r, r * 2, r * 2, r, D.CRAIE, 40)
				UI.Icon(step.icon, cx - r * 0.74, y - r * 0.74, r * 1.48)
				local b = s(16)
				D.Boite(cx + r * 0.7 - b / 2, y + r * 0.7 - b / 2, b, b, b / 2, D.VALIDE, 255)
				UI.Icon("ui_check", cx + r * 0.7 - s(5), y + r * 0.7 - s(5), s(10), UI.Color("Background"))
			else
				D.Boite(cx - r, y - r, r * 2, r * 2, r, D.CRAIE, 14)
				D.Filet(cx - r, y - r, r * 2, r * 2, r, D.CRAIE, 26)
				UI.Icon(step.icon, cx - r * 0.74, y - r * 0.74, r * 1.48, VERROU)
				local b = s(16)
				D.Boite(cx + r * 0.7 - b / 2, y + r * 0.7 - b / 2, b, b, b / 2, D.PROFOND, 255)
				UI.Icon("ui_lock", cx + r * 0.7 - s(5), y + r * 0.7 - s(5), s(10), UI.Color("Text", D.T2))
			end

			UI.Text(UI.Fit(step.name, "FW.Tiny", gap - s(8)), "FW.Tiny", cx, y + s(48), UI.Color("Text", reached and 255 or D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			UI.Text(FW.L("level", step.level), "FW.Tiny", cx, y + s(66), here and UI.Color("Accent") or UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function axePage(parent)
	local s = UI.Scale
	local profile = FW.Local
	local cfg = FW.Config.AxeProgress
	local level = profile.axeLevel
	local index, tier = FW.AxeTier(level)
	local need = FW.AxeXPToNext(level)
	local chainsaw = FW.HasChainsaw(profile)
	local goal

	if cfg.Tiers[index + 1] then
		goal = FW.L("axe_goal_next", FW.L("axe_tier_" .. cfg.Tiers[index + 1].id), cfg.Tiers[index + 1].level)
	else
		goal = FW.L("axe_goal_done")
	end

	local figures = {
		{ signed("+%d %%", (FW.AxeDamage(level) * (1 + FW.ToolBonus(profile, "axe", "damage")) - 1) * 100), FW.L("axe_damage") },
		{ signed("-%d %%", (1 - tier.wear * FW.WearMultiplier(profile) * math.max(0.2, 1 - FW.ToolBonus(profile, "axe", "wear"))) * 100), FW.L("axe_less_wear") },
		{ signed("%d %%", profile.axe), FW.L("axe_condition") },
	}


	local hero = UI.Block(parent, s(196), s(10))

	function hero:Paint(w, h)
		UI.HeroSurface(0, 0, w, h)
		UI.Tile(s(14), s(14), h - s(28), h - s(28), D.SARCELLE, 60)
		UI.Icon(tier.icon, s(18), s(18), h - s(36))

		local x, right = h + s(6), w - s(20)
		local pill = FW.L("axe_level_of", level, cfg.Max)
		local pillW = UI.TextWidth(pill, "FW.Tiny") + s(18)

		UI.Text(UI.Fit(FW.L("axe_tier_" .. tier.id), "FW.Name", right - x - pillW - s(14)), "FW.Name", x, s(34), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Pill(pill, right, s(22), UI.Color("Accent"), nil, true)
		D.Barre(x, s(62), right - x, s(8), need > 0 and profile.axeXP / need or 1, D.SARCELLE)

		local points = need > 0 and FW.L("axe_points", profile.axeXP, need) or FW.L("axe_max")
		local pointsW = UI.TextWidth(points, "FW.Tiny")
		UI.Text(points, "FW.Tiny", right, s(86), UI.Color("Text", D.T2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		UI.Text(UI.Fit(goal, "FW.Small", right - x - pointsW - s(16)), "FW.Small", x, s(86), UI.Color("Gold"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local gap = s(8)
		local each = (right - x - gap * (#figures - 1)) / #figures

		for number, figure in ipairs(figures) do
			UI.Figure(x + (number - 1) * (each + gap), h - s(82), each, s(68), figure[1], figure[2])
		end
	end



	UI.Heading(parent, FW.L("axe_path"), "ui_axe")

	local steps = {}

	for _, def in ipairs(cfg.Tiers) do
		steps[#steps + 1] = { name = FW.L("axe_short_" .. def.id), level = def.level, icon = def.icon }
	end

	axeTimeline(parent, steps, level)
end

MenuUI.AxeSection = axePage





local function ownedRows(parent, empty)
	local owned = overview.owned or {}
	local ply = LocalPlayer()
	local hasCart = FW.Config.Cart.RequirePurchase and FW.Local.cart == true

	if #owned == 0 and not hasCart then
		if empty then UI.Empty(parent, "ui_hammer", FW.L("shop_mine_empty")) end

		return
	end

	UI.Heading(parent, FW.L("equip_owned_title"), "ui_hammer")

	for _, row in ipairs(owned) do
		local item = FW.Equipment.Find(row.id)

		if item then
			local button

			if row.loaded then
				button = { text = FW.L("sell_unload_short"), enabled = false }
			else

				local label = (row.value or 0) > 0 and FW.L("sell_gear", FW.FormatMoney(row.value)) or FW.L("gear_remove")
				button = MenuUI.Confirm("gear" .. row.index, label, function() FW.SendMenu(M.Dismantle, tostring(row.index)) end)
			end

			UI.Row(parent, {
				height = 78,
				icon = item.icon, iconSize = 58,
				title = FW.L("equip_" .. item.id),
				sub = FW.L("equip_distance", row.distance),
				buttons = { button },
			})
		end
	end


	local carts = hasCart and FW.Equipment.CartCount(ply) or 0

	for index = 1, carts do
		local item = FW.Equipment.ByClass("fw_log_cart")
		local value = overview.cartValue or math.floor((FW.Local.cartPaid or (item and item.price) or 0) / carts * FW.Config.Equipment.SellShare)

		UI.Row(parent, {
			height = 78,
			icon = FW.HasUnlock(FW.GetLevel(ply), "Cart") and "item_log_cart_upgraded" or "item_log_cart", iconSize = 58,
			title = FW.L("ent_cart"),
			sub = FW.L("cart_sell_hint"),
			buttons = {
				MenuUI.Confirm("cart" .. index, value > 0 and FW.L("sell_gear", FW.FormatMoney(value)) or FW.L("gear_remove"), function() FW.SendMenu(M.SellCart) end),
			},
		})
	end
end

local function marketFactor(item)
	return (overview.factors or {})[item] or 1
end


local GROUPS = {
	{ id = "refined", icon = "ui_star", kinds = { plank_refined = true }, always = true },
	{ id = "planks", icon = "ui_blade", kinds = { plank = true, plank_quality = true } },
	{ id = "supplies", icon = "ui_leaf", kinds = { seed = true, fuel = true } },
	{ id = "objects", icon = "ui_bag", kinds = { product = true, bought = true } },
}

local GROUP_ACCENT = { refined = "Gold", planks = "Accent", supplies = "Forest", objects = "Muted" }

local function inventoryPage(parent)
	local s = UI.Scale
	local profile = FW.Local
	local ply = LocalPlayer()
	local cfg = FW.Config.AxeProgress
	local rows, total, worth = FW.SortedStacks(profile.inventory), 0, 0

	for _, row in ipairs(rows) do
		total = total + row.count
		worth = worth + FW.QuickPrice(row.item, row.quality, marketFactor(row.item)) * row.count
	end


	local summary = UI.Block(parent, s(84), s(10))
	local limit = FW.Config.Limits.Inventory

	function summary:Paint(w, h)
		local gap = s(10)
		local each = (w - gap * 2) / 3
		local tiles = {
			{ "ui_bag", FW.L("inv_space"), FW.L("inv_space_value", total, limit), total / math.max(1, limit) },
			FW.Config.Shop.QuickSell and { "ui_chart", FW.L("inv_worth"), FW.FormatMoney(worth) } or { "ui_tree", FW.L("inv_stored"), FW.L("inv_stored_value", profile.stored or 0) },
			{ "ui_coin", FW.L("money_caption"), FW.FormatMoney(FW.Money()) },
		}

		for index, tile in ipairs(tiles) do
			UI.Figure((index - 1) * (each + gap), 0, each, h, tile[3], tile[2], index == 3 and UI.Color("Gold") or nil,
				tile[4], tile[4] and tile[4] > 0.9 and D.CORAIL or nil)
		end
	end


	UI.Heading(parent, FW.L("equipment"), "ui_axe")

	local tools = UI.Grid(parent, 1, s(96))
	local _, axe = FW.AxeTier(profile.axeLevel)
	local hasSaw = FW.HasChainsaw(profile)
	local maxCount, maxWeight, upgraded = FW.CartCapacity(profile)
	local hasCart = FW.Equipment.HasCart(ply)

	UI.Card(tools(), {
		icon = axe.icon, iconSize = 64,
		title = FW.L("axe_tier_" .. axe.id),
		sub = FW.L("axe_state", profile.axe),
		progress = function() return profile.axe / 100 end,
		progressColor = UI.Color(profile.axe > 20 and "Good" or "Bad"),
		buttons = { { text = FW.L("tools_get"), enabled = FW.CanUseTools(ply), click = function() FW.SendMenu(M.GiveTools) end } },
	})

	if profile.stored > 0 then
		UI.Row(parent, {
			height = 92,
			icon = "item_log", iconSize = 56,
			title = FW.L("stored_logs", profile.stored),
			sub = FW.L("stored_hint"),
			buttons = FW.Config.Shop.QuickSell and {
				MenuUI.Confirm("stored", FW.L("sell_all"), function() FW.SendMenu(M.SellStored) end),
				{ text = FW.L("stored_take"), click = function() FW.SendMenu(M.TakeStored) end },
			} or {
				{ text = FW.L("stored_take"), primary = true, click = function() FW.SendMenu(M.TakeStored) MenuUI.Close() end },
			},
		})
	end


	for _, group in ipairs(GROUPS) do
		local members, amount = {}, 0

		for _, row in ipairs(rows) do
			if group.kinds[row.def.kind] then
				members[#members + 1] = row
				amount = amount + row.count
			end
		end

		if #members > 0 or group.always then UI.Heading(parent, FW.L("inv_" .. group.id, amount), group.icon) end

		if #members > 0 and not FW.Config.Shop.QuickSell then
			if group.id == "refined" or group.id == "planks" then UI.Paragraph(parent, FW.L("inv_wood_hint"))
			elseif group.id == "supplies" then UI.Paragraph(parent, FW.L("inv_seed_hint")) end
		end

		if #members == 0 then
			if group.always then UI.Paragraph(parent, FW.L("inv_" .. group.id .. "_empty")) end
		else
			for _, row in ipairs(members) do
				local def, stack, count = row.def, row.stack, row.count
				local unit = FW.QuickPrice(row.item, row.quality, marketFactor(row.item))
				local buttons = {}

				if def.use then buttons[#buttons + 1] = { text = FW.L("action_use"), click = function() FW.SendMenu(M.Use, stack) end } end
				if def.place then buttons[#buttons + 1] = { text = FW.L("action_place"), click = function() FW.SendMenu(M.Place, stack) end } end
				if FW.IsPlank(def) then buttons[#buttons + 1] = { text = FW.L("action_bundle"), click = function() FW.SendMenu(M.Bundle, stack) end } end


				if def.kind == "seed" and FW.Config.Planting.Free ~= false then
					buttons[#buttons + 1] = { text = FW.L("action_plant"), click = function() FW.SendMenu(M.Plant, def.species) MenuUI.Close() end }
				end

				if unit > 0 and FW.Config.Shop.QuickSell then
					buttons[#buttons + 1] = MenuUI.Confirm("stack" .. stack, FW.L("sell_all"), function() FW.SendMenu(M.SellStack, stack .. ":all") end, { primary = true })
				end

				local icon, color = UI.ItemIcon(row.item)
				local details = {}

				if def.quality then details[#details + 1] = FW.L("quality_value", row.quality) end
				if FW.Config.Shop.QuickSell then
					details[#details + 1] = unit > 0 and FW.L("inv_unit_total", FW.FormatMoney(unit), FW.FormatMoney(unit * count)) or FW.L("sell_worthless")
				end
				if #details == 0 then details[1] = FW.L("quantity", count) end

				UI.Row(parent, {
					height = 72,
					icon = icon, iconColor = color, iconSize = 52,
					star = def.kind == "plank_quality" or def.kind == "plank_refined",
					title = (def.recipe and FW.L("recipe_" .. def.recipe) or def.name),
					sub = table.concat(details, " · "),
					badge = FW.L("quantity", count),
					badgeColor = UI.Color(GROUP_ACCENT[group.id] or "Accent"), badgeText = UI.Color("Background"),
					accent = UI.Color(GROUP_ACCENT[group.id] or "Accent"),
					buttons = buttons,
				})
			end
		end
	end

	UI.Paragraph(parent, FW.Config.Shop.QuickSell and FW.L("inventory_sell_hint", math.floor(FW.Config.Shop.QuickSellShare * 100)) or FW.L("inventory_no_sell"))

	ownedRows(parent)
end




local shopTab = "gear"



local SHOP_TABS = {
	{ id = "gear", icon = "ui_hammer" },
	{ id = "mine", icon = "ui_check" },
}


local function priceButton(text, cost, click, primary, allowed)
	if allowed == false then return { text = FW.L("shop_need_job"), enabled = false } end

	local missing = cost - FW.Money()
	if missing > 0 then return { text = FW.L("shop_missing", FW.FormatMoney(missing)), enabled = false } end

	return { text = text, primary = primary, click = click }
end

local function priceBadge(cost)
	return FW.FormatMoney(cost), UI.Color("Gold"), UI.Color("Background")
end


local function itemCard(cell, item, sub, allowed, icon)
	local def = FW.Items[item]
	local badge, background, foreground = priceBadge(def.buyPrice)
	local one = priceButton(FW.L("buy_one"), def.buyPrice, function() FW.SendMenu(M.BuyItem, item .. ":1") end, true, allowed)
	local buttons = { one }


	local room = FW.SeedRoom(FW.Local.inventory, item)
	if room < 1 then one.text, one.enabled, one.primary = FW.L("seed_full"), false, nil end

	if one.enabled ~= false then
		local cost = def.buyPrice * 5

		table.insert(buttons, 1, {
			text = FW.L("buy_five"),
			enabled = FW.Money() >= cost and room >= 5,
			click = function() FW.SendMenu(M.BuyItem, item .. ":5") end,
		})
	end

	local picture, tint = icon, nil
	if not picture then picture, tint = UI.ItemIcon(item) end

	UI.Card(cell, {
		icon = picture, iconColor = tint, iconSize = 86,
		title = def.recipe and FW.L("recipe_" .. def.recipe) or def.name,
		sub = sub,
		badge = badge, badgeColor = background, badgeText = foreground,
		stack = true,
		buttons = buttons,
	})
end

local shopPages = {}

function shopPages.gear(parent, allowed)
	local ply = LocalPlayer()
	local owned = overview.owned or {}

	UI.Paragraph(parent, FW.L(FW.IsDarkRP() and FW.Config.Equipment.F4 and "equip_hint_f4" or "equip_hint"))


	local grid = UI.Grid(parent, 2, UI.Scale(186))

	local forSale = {}
	for _, item in ipairs(FW.Config.Equipment.Items) do
		if not item.retired then forSale[#forSale + 1] = item end
	end

	for _, item in ipairs(forSale) do
		local count = 0

		for _, row in ipairs(owned) do
			local other = FW.Equipment.Find(row.id)

			if row.id == item.id or (item.group and other and other.group == item.group) then count = count + 1 end
		end

		local isCart = item.class == "fw_log_cart"
		local extra
		local ok, key = FW.Equipment.Check(ply, item, count)
		local badge, background, foreground = priceBadge(item.price)
		local sub = FW.L("equip_desc_" .. item.id)
		local button

		if item.group then
			sub = sub .. " · " .. FW.L("equip_group_" .. item.group)
		elseif not isCart then
			sub = sub .. " · " .. FW.L("equip_count", count, item.max)
		end

		if item.vip then sub = sub .. " · " .. FW.L("equip_vip_tag") end

		if isCart and FW.Equipment.HasCart(ply) then


			local carts = FW.Equipment.CartCount(ply)
			local out = overview.cartsOut or (overview.cart and 1 or 0)

			sub = sub .. " · " .. FW.L("equip_count", carts, item.max)

			if out < carts then
				badge, background = FW.L("equip_owned_cart"), UI.Color("Good")
				button = {
					text = FW.L("cart_summon"),
					enabled = allowed,
					click = function()
						FW.SendMenu(M.SummonCart)
						MenuUI.Close()
					end,
				}
			elseif ok then
				button = priceButton(FW.L("equip_buy"), item.price, function() FW.SendMenu(M.BuyEquipment, item.id) end, true, allowed)
			else
				badge, background = FW.L("equip_owned_cart"), UI.Color("Good")
				button = { text = FW.L("cart_in_world"), enabled = false }
			end
		elseif ok or not allowed then
			button = priceButton(FW.L("equip_buy"), item.price, function() FW.SendMenu(M.BuyEquipment, item.id) end, true, allowed)
		else
			button = { text = FW.Equipment.FailText(ply, item, count), enabled = false }
		end

		UI.Card(grid(), {
			icon = item.icon, iconSize = 86,
			title = FW.L("equip_" .. item.id),
			sub = sub,
			badge = badge, badgeColor = background, badgeText = foreground,
			dim = key == "equip_level",
			stack = true,
			buttons = extra and { extra, button } or { button },
		})
	end
end

function shopPages.care(parent, allowed)
	local profile = FW.Local
	local grid = UI.Grid(parent, 2, UI.Scale(170))
	local cost = FW.Config.Shop.RepairPrice
	local badge, background, foreground = priceBadge(cost)
	local _, axe = FW.AxeTier(profile.axeLevel)
	local button

	if allowed and profile.axe >= 100 and profile.saw >= 100 then
		button = { text = FW.L("shop_repair_none"), enabled = false }
	else
		button = priceButton(FW.L("shop_repair"), cost, function() FW.SendMenu(M.RepairTools) end, true, allowed)
	end

	itemCard(grid(), "fuel", FW.L("shop_fuel_desc", profile.inventory.fuel or 0), allowed, "item_fuel_can")

	UI.Card(grid(), {
		icon = axe.icon, iconSize = 86,
		title = FW.L("repair_title"),
		sub = FW.L("repair_detail", profile.axe, profile.saw),
		badge = badge, badgeColor = background, badgeText = foreground,
		stack = true,
		buttons = { button },
	})

	for _, recipe in ipairs(FW.RecipeOrder) do
		local item = "shop." .. recipe.id
		local def = FW.Items[item]

		if def and def.use and def.buyPrice and not recipe.hidden then
			itemCard(grid(), item, FW.L("shop_desc_" .. recipe.id, profile.inventory[item] or 0), allowed)
		end
	end
end

function shopPages.seeds(parent, allowed)
	local grid = UI.Grid(parent, 2, UI.Scale(170))

	for _, id in ipairs(FW.Config.SpeciesMenuOrder or FW.Config.SpeciesOrder) do
		local item = "seed." .. id
		local def = FW.Items[item]

		if def then
			local growth = FW.Config.Planter.Growth[id] or FW.SpeciesData(id).Growth
			local tier = UI.Rarity(id)

			itemCard(grid(), item, FW.L("seed_detail", FW.L("rarity_" .. tier), FW.FormatMinutes(growth / 60), FW.Local.inventory[item] or 0), allowed)
		end
	end

	UI.Paragraph(parent, FW.L("shop_seeds_hint"))
end

function shopPages.items(parent, allowed)
	UI.Paragraph(parent, FW.L("shop_items_hint"))

	local grid = UI.Grid(parent, 2, UI.Scale(170))

	for _, recipe in ipairs(FW.RecipeOrder) do
		local item = "shop." .. recipe.id
		local def = FW.Items[item]

		if def and def.place then
			itemCard(grid(), item, FW.L("seed_owned", FW.Local.inventory[item] or 0), allowed)
		end
	end
end

function shopPages.mine(parent)
	ownedRows(parent, true)
end

MenuUI.CarePage = function(parent) shopPages.care(parent, FW.Equipment.CanShop(LocalPlayer())) end
MenuUI.ItemsPage = function(parent) shopPages.items(parent, FW.Equipment.CanShop(LocalPlayer())) end

local function shopPage(parent)
	local s = UI.Scale
	local ply = LocalPlayer()
	local allowed = FW.Equipment.CanShop(ply)

	if not allowed then
		UI.Row(parent, {
			height = 92,
			icon = "ui_lock", iconSize = 60,
			title = FW.L("shop_job_title"),
			sub = FW.L("shop_job_text"),
			buttons = { jobButton(ply) },
		})
	end


	local bar = UI.Block(parent, s(36))
	local x, gap = 0, s(7)

	for _, tab in ipairs(SHOP_TABS) do
		local id = tab.id

		local button = UI.Segment(bar, FW.L("shop_tab_" .. id), tab.icon, shopTab == id, function()
			shopTab = id
			if IsValid(frame) then frame:Rebuild(false) end
		end)

		if x > 0 and x + button:GetWide() > bar.FWWide then
			bar = UI.Block(parent, s(36))
			x = 0
			button:SetParent(bar)
		end

		button:SetPos(x, 0)
		x = x + button:GetWide() + gap
	end

	if not shopPages[shopTab] or (shopTab ~= "gear" and shopTab ~= "mine") then shopTab = "gear" end

	shopPages[shopTab](parent, allowed)
end




local SUBTITLES = {
	progress = "sub_progress", axe = "sub_axe", inventory = "sub_inventory",
	equipment = "sub_equipment", prices = "sub_prices",
}

local function footer(x, y, w, h)
	local s = UI.Scale
	local profile = FW.Local
	local need = FW.AxeXPToNext(profile.axeLevel)
	local _, tier = FW.AxeTier(profile.axeLevel)

	UI.Surface(x, y, w, h, s(UI.R_CARD), 9, 14)
	UI.Tile(x + s(10), y + s(10), s(56), s(56), D.SARCELLE, 50)
	UI.Icon(tier.icon, x + s(12), y + s(12), s(52))
	UI.Text(UI.Fit(FW.L("axe_short_" .. tier.id), "FW.Body", w - s(90)), "FW.Body", x + s(78), y + s(28), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(FW.L("axe_level_short", profile.axeLevel), "FW.Tiny", x + s(78), y + s(50), UI.Color("Accent"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	D.Barre(x + s(12), y + s(78), w - s(24), s(5), need > 0 and profile.axeXP / need or 1, D.SARCELLE)

	UI.Icon("ui_coin", x + s(12), y + s(98), s(20), UI.Color("Gold"))
	UI.Text(UI.Fit(FW.FormatMoney(FW.Money()), "FW.NumM", w - s(50)), "FW.NumM", x + s(40), y + s(108), UI.Color("Gold"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function MenuUI.Close()
	if IsValid(frame) then frame:Close() end
end

function MenuUI.IsOpen()
	return IsValid(frame)
end

function MenuUI.Open(data)
	MenuUI.CloseAll()
	MenuUI.Inscrire()

	overview, openedAt = data, CurTime()

	local window = UI.Window({
		title = FW.L("menu_title"),
		subtitle = function(id) return FW.L(SUBTITLES[id]) end,
		footer = footer,
		pages = {
			{ id = "progress", text = FW.L("tab_progress"), icon = "ui_star", build = progressPage },
			{ id = "equipment", text = FW.L("tab_equipment"), icon = "ui_coin", build = shopPage },
			{ id = "inventory", text = FW.L("tab_inventory"), icon = "ui_bag", build = inventoryPage },
		},
	})

	local lastJob = FW.IsLumberjack(LocalPlayer())
	local lastMoney = FW.Money()

	function window:Think()
		DFrame.Think(self)

		local job, money = FW.IsLumberjack(LocalPlayer()), FW.Money()


		if job ~= lastJob or money ~= lastMoney then
			lastJob, lastMoney = job, money
			self:Rebuild(true)
		end
	end

	frame = window
end

function MenuUI.CloseAll()
	MenuUI.Close()

	if FW.StationUI then FW.StationUI.Close() end
end


function MenuUI.AnyOpen()
	return IsValid(frame) or (FW.StationUI ~= nil and FW.StationUI.IsOpen ~= nil and FW.StationUI.IsOpen())
end



function MenuUI.Inscrire()
	local Menus = KAVEN and KAVEN.Menus
	if not Menus or not isfunction(Menus.FermerAutres) then return end

	if isfunction(Menus.Enregistrer) then
		Menus.Enregistrer("bucheron", function() return MenuUI.AnyOpen() == true end, function() MenuUI.CloseAll() end)
	end

	Menus.FermerAutres("bucheron")
end


function MenuUI.ScheduleRefresh()
	timer.Create("ForestWorks.MenuRefresh", 0.08, 1, function()
		if IsValid(frame) then frame:Rebuild(true) end
		if FW.StationUI then FW.StationUI.Refresh() end
	end)
end

net.Receive("ForestWorks.OpenMenu", function()
	local data = FW.ReadBlob()
	if not data then return end


	if data.refresh then
		if IsValid(frame) then
			overview, openedAt = data, CurTime()
			frame:Rebuild(true)
		end

		return
	end


	if IsValid(frame) then return MenuUI.Close() end

	MenuUI.Open(data)
end)

