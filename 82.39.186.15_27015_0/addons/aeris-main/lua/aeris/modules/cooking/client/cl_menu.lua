-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cooking/client/cl_menu.lua
local Cooking = Aeris.Cooking
local CFG = Cooking.Config
local FRAME_H = 600
local COLUMNS = 2
local GAP = 12
local CARD_H = 112
local ICON_SIZE = 76
local INGREDIENT_SIZE = 34
local DISH_SIZE = 170

local UI, COLORS

local function countItem(class)
	local inventory = Aeris.Inventory.Client

	return inventory and inventory.items and inventory.items[class] or 0
end

local function hasIngredients(recipe)
	for _, ingredient in ipairs(recipe.ingredients) do
		if countItem(ingredient.class) < ingredient.count then return false end
	end

	return true
end

local function drawIcon(class, x, y, size)
	Argon.RNDX.DrawMaterial(0, x, y, size, size, color_white, Argon:Material(Aeris.Items[class].icon))
end

local function drawIngredients(recipe, x, y)
	local size, font = RY(INGREDIENT_SIZE), Aeris:Font(18, "Bold")
	for _, ingredient in ipairs(recipe.ingredients) do
		local owned = countItem(ingredient.class)
		local text = math.min(owned, 99) .. "/" .. ingredient.count
		drawIcon(ingredient.class, x, y, size)
		x = x + size + RY(2)
		draw.SimpleText(text, font, x, y + size / 2, owned >= ingredient.count and COLORS.Good or COLORS.Danger,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + Argon:GetTextWidth(text, font) + RY(8)
	end
end

local function createCard(grid, recipe, state, width)
	local card = grid:Add("Aeris:Button")
	card:SetSize(width, RY(CARD_H))
	card:SetText("")
	card.Paint = function(self, w, h)
		local icon, pad = RY(ICON_SIZE), RY(12)
		local textX = pad * 2 + icon
		UI.DrawCard(self, w, h, state.recipe == recipe)
		drawIcon(recipe.class, pad, (h - icon) / 2, icon)
		draw.SimpleText(UI.Fit(recipe.name, Aeris:Font(22, "Bold"), w - textX - pad), Aeris:Font(22, "Bold"), textX,
			RY(32), COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		drawIngredients(recipe, textX, RY(58))
	end
	card.DoClick = function() state.recipe = recipe end

	return card
end

local function drawLevel(y, w)
	local Activities = Aeris.Activities
	local level, current, needed = Activities:GetLevel(Activities:GetXP("cooking"))
	local badge = RY(40)
	Activities:DrawBadge(0, y, badge, level)
	draw.SimpleText("Cuisine", Aeris:Font(21, "Bold"), badge + RY(12), y + RY(12), COLORS.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	Activities:DrawBar(badge + RY(12), y + RY(28), w - badge - RY(12), RY(7), current / needed)
	draw.SimpleText(Activities:FormatBonus("cooking", level), Aeris:Font(18, "SemiBold"), 0, y + badge + RY(16),
		COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawDish(recipe, w)
	local size, skyH = RY(DISH_SIZE), RY(DISH_SIZE + 30)
	UI.DrawSky(RY(20), 0, 0, w, skyH)
	drawIcon(recipe.class, (w - size) / 2, (skyH - size) / 2, size)

	local font = Aeris:Font(22, "Bold")
	local lines = string.Explode("\n", DarkRP.textWrap(recipe.name, font, w))
	for i, line in ipairs(lines) do
		draw.SimpleText(line, font, w / 2, skyH + RY(24) + (i - 1) * RY(26), COLORS.Text, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	local textY = skyH + RY(24) + #lines * RY(26)
	draw.SimpleText("Rend " .. recipe.hunger .. " de faim", Aeris:Font(19, "SemiBold"), w / 2, textY, COLORS.Good,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("+" .. recipe.xp .. " XP de cuisine", Aeris:Font(19, "SemiBold"), w / 2, textY + RY(24),
		COLORS.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function createSide(frame, state, cook)
	local top, buttonH = RY(UI.CONTENT_Y), RY(48)
	local side = frame:Add("DPanel")
	side:SetPos(RY(UI.PADDING), top)
	side:SetSize(RY(UI.SIDE_W), frame:GetTall() - top - RY(UI.PADDING))
	side.Paint = function(_, w, h)
		drawDish(state.recipe, w)
		drawLevel(h - buttonH - RY(88), w)
	end

	local button = UI.CreateButton(side, function()
		return {label = "Cuisiner", run = hasIngredients(state.recipe) and cook or nil}
	end)
	button:SetSize(side:GetWide(), buttonH)
	button:SetPos(0, side:GetTall() - buttonH)
	UI.SlideIn(side, frame, 0.05, -1, 0)
end

function Cooking:OpenMenu(kitchen)
	UI = Aeris.NPC.UI
	COLORS = UI.Colors

	local state = {page = 1, perPage = #CFG.Recipes, recipe = CFG.Recipes[1]}
	local frame = UI.CreateFrame(self, FRAME_H, "Cuisine")
	frame.Tick = function()
		if not self:GetKitchen(kitchen) or not self:CanReach(LocalPlayer(), kitchen) then frame:Close() end
	end

	createSide(frame, state, function()
		net.Start("Aeris.Cooking:Start")
		net.WriteEntity(kitchen)
		net.WriteUInt(table.KeyFromValue(CFG.Recipes, state.recipe), self.RECIPE_BITS)
		net.SendToServer()
		frame:Close()
	end)

	local grid = frame:Add("DPanel")
	grid:SetPos(RY(UI.MAIN_X), RY(UI.CONTENT_Y))
	grid:SetSize(RY(UI.MAIN_W), frame:GetTall() - RY(UI.CONTENT_Y + UI.PADDING))
	grid.Paint = nil

	local width = (grid:GetWide() - RY(GAP)) / COLUMNS
	UI.FillGrid(grid, state, CFG.Recipes, COLUMNS, RY(GAP), "", function(parent, recipe)
		return createCard(parent, recipe, state, width)
	end)
end

