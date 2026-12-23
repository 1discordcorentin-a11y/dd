-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_items.lua







local FW = ForestWorks

FW.Items = FW.Items or {}

local QUALITY_STEP = 5

function FW.StackID(item, quality)
	local def = FW.Items[item]
	if not def then return end
	if not def.quality then return item end

	quality = math.Clamp(tonumber(quality) or 0, 0, 100)

	return item .. "@" .. (math.floor(quality / QUALITY_STEP) * QUALITY_STEP)
end


function FW.ParseStack(stack)
	if not isstring(stack) or #stack > 64 then return end

	local item, text = string.match(stack, "^([%w_%.]+)@(%d+)$")

	if not item then
		local def = FW.Items[stack]
		if def and not def.quality then return stack, 100, def end

		return
	end

	local def = FW.Items[item]
	local quality = tonumber(text)
	if not def or not def.quality or not quality or quality > 100 or quality % QUALITY_STEP ~= 0 then return end
	if tostring(quality) ~= text then return end

	return item, quality, def
end

function FW.BuildItems()
	local cfg = FW.Config
	local items = {}

	for _, id in ipairs(cfg.SpeciesOrder) do
		local species = cfg.Species[id]
		local of = FW.L("of_" .. id)

		items["log." .. id] = {
			kind = "log", species = id, quality = true, virtual = false,
			name = FW.L("item_log", of), price = species.LogPrice,
		}
		items["plank." .. id] = {
			kind = "plank", species = id, quality = true, sell = true,
			name = FW.L("item_plank", of), price = species.PlankPrice,
		}
		items["plank_quality." .. id] = {
			kind = "plank_quality", species = id, quality = true, sell = true,
			name = FW.L("item_plank_quality", of),
			price = species.PlankPrice * cfg.Sawmill.QualityPriceMultiplier,
		}
		items["plank_refined." .. id] = {
			kind = "plank_refined", species = id, quality = true, sell = true,
			name = FW.L("item_plank_refined", of),
			price = species.RefinedPrice or species.PlankPrice * cfg.Refiner.PriceMultiplier,
		}
		items["seed." .. id] = {
			kind = "seed", species = id,
			name = FW.L("item_seed", of), buyPrice = species.SeedPrice,
		}
	end

	for _, recipe in ipairs(cfg.Recipes) do
		items["product." .. recipe.id] = {
			kind = "product", recipe = recipe.id, quality = true, sell = true,
			name = FW.L("recipe_" .. recipe.id), price = recipe.price,
			place = recipe.place, use = recipe.use, model = recipe.model,
		}
	end

	if cfg.Shop.SellProducts then
		for _, recipe in ipairs(cfg.Recipes) do


			local onSale = recipe.use and not recipe.hidden

			items["shop." .. recipe.id] = {
				kind = "bought", recipe = recipe.id,
				name = FW.L("item_bought", FW.L("recipe_" .. recipe.id)),
				buyPrice = onSale and math.ceil(recipe.price * (cfg.Shop.ProductMarkup or 1.5) / 5) * 5 or nil,
				place = recipe.place, use = recipe.use, model = recipe.model,
			}
		end
	end

	items.fuel = { kind = "fuel", use = "fuel", name = FW.L("item_fuel"), buyPrice = cfg.Shop.FuelCanPrice }

	for id, def in pairs(items) do def.id = id end

	FW.Items = items
end

function FW.ItemName(item)
	local def = FW.Items[item]

	return def and def.name or FW.L("unknown")
end

function FW.StackName(stack)
	local item, quality, def = FW.ParseStack(stack)
	if not item then return FW.L("unknown") end
	if not def.quality then return def.name end

	return FW.L("item_with_quality", def.name, quality)
end



function FW.SeedStock(inventory, item)
	local def, shop = FW.Items[item], FW.Config.Shop
	local limit = shop.SeedLimit or 0
	if not def or def.kind ~= "seed" or limit <= 0 then return end

	local total = 0
	for id in pairs(FW.Config.Species) do total = total + math.max(0, tonumber(inventory["seed." .. id]) or 0) end

	return total, limit
end


function FW.SeedRoom(inventory, item)
	local owned, limit = FW.SeedStock(inventory, item)

	return owned and math.max(0, limit - owned) or math.huge
end

function FW.BasePrice(item, quality)
	local def = FW.Items[item]
	if not def or not def.price then return 0 end

	local cfg = FW.Config.Economy

	return def.price * (cfg.QualityBase + (quality or 100) / cfg.QualityDivisor)
end





function FW.QuickPrice(item, quality, factor)
	local def = FW.Items[item]
	if not def then return 0 end

	local shop = FW.Config.Shop

	if def.buyPrice then return math.floor(def.buyPrice * shop.ResaleShare) end
	if not def.price then return 0 end

	return math.floor(math.max(1, FW.Util.Round(FW.BasePrice(item, quality) * (factor or 1))) * shop.QuickSellShare)
end


function FW.CanBuy(item)
	local def = FW.Items[item]

	return def ~= nil and def.buyPrice ~= nil and not def.sell
end


function FW.IsPlank(def)
	return def ~= nil and (def.kind == "plank" or def.kind == "plank_quality" or def.kind == "plank_refined")
end


function FW.SortedStacks(inventory)
	local list = {}

	for stack, count in pairs(inventory or {}) do
		local item, quality, def = FW.ParseStack(stack)
		if item and count > 0 then
			list[#list + 1] = { stack = stack, item = item, quality = quality, def = def, count = count }
		end
	end

	table.sort(list, function(a, b)
		if a.item ~= b.item then return a.item < b.item end

		return a.quality > b.quality
	end)

	return list
end

FW.BuildItems()

