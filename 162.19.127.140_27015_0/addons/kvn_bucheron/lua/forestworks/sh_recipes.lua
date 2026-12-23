-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_recipes.lua





local FW = ForestWorks

function FW.BuildRecipes()
	FW.Recipes, FW.RecipeOrder = {}, {}

	for _, recipe in ipairs(FW.Config.Recipes) do
		FW.Recipes[recipe.id] = recipe
		FW.RecipeOrder[#FW.RecipeOrder + 1] = recipe
	end
end


function FW.VisibleRecipes()
	local list = {}

	for _, recipe in ipairs(FW.RecipeOrder) do
		if not recipe.hidden then list[#list + 1] = recipe end
	end

	return list
end


local KINDS = { plank = true, plank_quality = true, plank_refined = true }
local QUALITY_KINDS = { plank_quality = true, plank_refined = true }


function FW.IsQualityPlank(def, quality)
	if not def or not KINDS[def.kind] then return false end
	if QUALITY_KINDS[def.kind] then return true end

	return (quality or 0) >= (FW.Config.Workbench.QualityPlank or 90)
end


function FW.RecipeStacks(inventory, recipe, species)
	if recipe.species ~= "any" then species = recipe.species end

	local found, total = {}, 0

	for stack, count in pairs(inventory or {}) do
		local item, quality, def = FW.ParseStack(stack)

		local fits = item and (recipe.quality and FW.IsQualityPlank(def, quality) or not recipe.quality and KINDS[def.kind])

		if fits and count > 0 and (not species or def.species == species) then
			found[#found + 1] = { stack = stack, count = count, quality = quality, value = FW.BasePrice(item, quality) }
			total = total + count
		end
	end

	table.sort(found, function(a, b)
		if a.value ~= b.value then return a.value < b.value end

		return a.stack < b.stack
	end)

	return found, total
end


function FW.PickIngredients(inventory, recipe, species)
	local found, total = FW.RecipeStacks(inventory, recipe, species)
	if total < recipe.planks then return end

	local picked, remaining, quality = {}, recipe.planks, 0

	for _, row in ipairs(found) do
		local take = math.min(remaining, row.count)
		picked[row.stack] = take
		quality = quality + row.quality * take
		remaining = remaining - take

		if remaining == 0 then break end
	end

	return picked, quality / recipe.planks
end

FW.BuildRecipes()

