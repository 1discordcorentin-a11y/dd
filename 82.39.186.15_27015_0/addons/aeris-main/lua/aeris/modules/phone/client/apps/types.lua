-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/types.lua
local Phone = Aeris.Phone
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LIST_BOTTOM = Screen.H - Screen.Bottom
local ORDER = {
	"neutral", "fire", "water", "plant", "electrik", "ice", "fight", "poison", "ground", "air", "psychic", "insect",
	"rock", "ghost", "dragon", "dark", "steel", "fairy",
}
local CHIP_WIDTH, CHIP_HEIGHT = 120, 34
local MAX_DEFENSE = 2

local ATTACK_GROUPS = {
	{mult = 2, label = "Super efficace", sign = "x2", color = Color(46, 176, 96)},
	{mult = 0.5, label = "Peu efficace", sign = "x½", color = Color(232, 140, 40)},
	{mult = 0, label = "Aucun effet", sign = "x0", color = Color(120, 126, 142)},
}
local DEFENSE_GROUPS = {
	{mult = 4, label = "Très vulnérable", sign = "x4", color = Color(206, 34, 48)},
	{mult = 2, label = "Vulnérable", sign = "x2", color = Color(238, 92, 62)},
	{mult = 0.5, label = "Résiste", sign = "x½", color = Color(46, 176, 96)},
	{mult = 0.25, label = "Résiste fortement", sign = "x¼", color = Color(24, 140, 110)},
	{mult = 0, label = "Immunisé", sign = "x0", color = Color(47, 127, 224)},
}

local function GetIcon(sType)
	return Argon:Material("aeris/hud/types/icons/" .. sType .. ".png")
end

local function DrawChip(sType, x, y, w, h, bDimmed)
	local tType = Aeris.Config.PokemonTypes[sType]
	local iAlpha = bDimmed and 90 or 255
	D.Box(h / 3, x, y, w, h, ColorAlpha(tType.color1, iAlpha))
	D.Image(GetIcon(sType), x, y + h / 2 - 19, 38, 38, ColorAlpha(C.white, iAlpha))
	D.Text(tType.name, 14, "Bold", x + 35, y + h / 2, ColorAlpha(C.white, iAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawPicker(tSelected, fnPick, iTop)
	for i, sType in ipairs(ORDER) do
		local x = 12 + (i - 1) % 6 * 63.5
		local y = iTop + math.floor((i - 1) / 6) * 66
		local bSelected = table.HasValue(tSelected, sType)
		local tType = Aeris.Config.PokemonTypes[sType]
		local bClicked, bHovered = Screen:Button("pick" .. sType, x, y, 58, 60)

		D.Box(14, x, y, 58, 60, bSelected and tType.color1 or C.card)
		if bHovered and not bSelected then D.Box(14, x, y, 58, 60, C.press) end

		if not bSelected then D.Circle(x + 29, y + 23, 32, tType.color1) end
		D.Image(GetIcon(sType), x + 7, y + 1, 44, 44)
		D.Text(tType.name, 11, "Bold", x + 29, y + 42, bSelected and C.white or C.text, TEXT_ALIGN_CENTER)
		if bClicked then fnPick(sType) end
	end
end

local function CollectGroups(tGroups, fnMultiplier)
	local tFound = {}
	for _, sType in ipairs(ORDER) do
		local flMult = fnMultiplier(sType)
		for iGroup, tGroup in ipairs(tGroups) do
			if tGroup.mult == flMult then
				tFound[iGroup] = tFound[iGroup] or {}
				table.insert(tFound[iGroup], sType)
			end
		end
	end

	return tFound
end

local function DrawGroups(sId, tGroups, tFound, iTop)
	local flContent = 0
	for iGroup in ipairs(tGroups) do
		if tFound[iGroup] then flContent = flContent + 44 + math.ceil(#tFound[iGroup] / 3) * 40 end
	end

	local iHeight = LIST_BOTTOM - 62 - iTop
	local flOffset = Screen:Scroll(sId, 0, iTop, Screen.W, iHeight, flContent)
	local y = iTop - flOffset
	D.PushClip(0, iTop, Screen.W, iHeight)
	for iGroup, tGroup in ipairs(tGroups) do
		if tFound[iGroup] then
			D.Box(9, 14, y + 6, 44, 26, tGroup.color)
			D.Text(tGroup.sign, 15, "Bold", 36, y + 19, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			D.Text(tGroup.label, 16, "Bold", 68, y + 19, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			y = y + 40
			for i, sType in ipairs(tFound[iGroup]) do
				DrawChip(sType, 14 + (i - 1) % 3 * 126, y + math.floor((i - 1) / 3) * 40, CHIP_WIDTH, CHIP_HEIGHT)
			end

			y = y + math.ceil(#tFound[iGroup] / 3) * 40 + 4
		end
	end
	D.PopClip()
end

local function DrawAttack(tPage, iTop)
	tPage.attack = tPage.attack or "electrik"
	D.Text("Type de l'attaque", 15, "SemiBold", 14, iTop + 8, C.muted)
	DrawPicker({tPage.attack}, function(sType)
		tPage.attack = sType
		Screen:ResetScroll("types-attack")
	end, iTop + 32)

	DrawGroups("types-attack", ATTACK_GROUPS, CollectGroups(ATTACK_GROUPS, function(sType)
		return Aeris.Fight:GetTypeEffectiveness(tPage.attack, sType)
	end), iTop + 234)
end

local function DrawDefense(tPage, iTop)
	tPage.defense = tPage.defense or {"water"}
	D.Text("Types du Pokémon (2 maximum)", 15, "SemiBold", 14, iTop + 8, C.muted)
	DrawPicker(tPage.defense, function(sType)
		Screen:ResetScroll("types-defense")
		if table.RemoveByValue(tPage.defense, sType) then return end
		if #tPage.defense >= MAX_DEFENSE then table.remove(tPage.defense, 1) end

		table.insert(tPage.defense, sType)
	end, iTop + 32)

	if #tPage.defense == 0 then
		D.Text("Choisissez un type", 16, "Medium", 200, iTop + 300, C.muted, TEXT_ALIGN_CENTER)
		return
	end

	DrawGroups("types-defense", DEFENSE_GROUPS, CollectGroups(DEFENSE_GROUPS, function(sType)
		return Aeris.Fight:GetTypeEffectiveness(sType, tPage.defense)
	end), iTop + 234)
end

local CELL = 19.5
local TABLE_X, TABLE_Y = 42, 58
local CELL_COLORS = {
	[2] = {color = Color(46, 176, 96), text = "2"},
	[0.5] = {color = Color(238, 92, 62), text = "½"},
	[0] = {color = Color(52, 58, 74), text = "0"},
}

local function DrawTable(iTop)
	local iX, iY = TABLE_X, iTop + TABLE_Y
	local sAttack, sDefense
	D.Text("Attaque en ligne, défense en colonne", 14, "SemiBold", 200, iTop + 8, C.muted, TEXT_ALIGN_CENTER)
	D.Box(6, iX, iY, CELL * 18, CELL * 18, C.card)

	for iRow, sRow in ipairs(ORDER) do
		local y = iY + (iRow - 1) * CELL
		for iColumn, sColumn in ipairs(ORDER) do
			local x = iX + (iColumn - 1) * CELL
			local tCell = CELL_COLORS[Aeris.Fight:GetTypeEffectiveness(sRow, sColumn)]
			if Screen:IsHovered(x, y, CELL, CELL) then sAttack, sDefense = sRow, sColumn end
			if tCell then
				D.Box(4, x + 1, y + 1, CELL - 2, CELL - 2, tCell.color)
				D.Text(tCell.text, 12, "Bold", x + CELL / 2, y + CELL / 2, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	for i, sType in ipairs(ORDER) do
		local tType = Aeris.Config.PokemonTypes[sType]
		local flAt = (i - 0.5) * CELL
		D.Circle(iX - 13, iY + flAt, 18, tType.color1)
		D.Image(GetIcon(sType), iX - 26, iY + flAt - 13, 26, 26)
		D.Circle(iX + flAt, iY - 13, 18, tType.color1)
		D.Image(GetIcon(sType), iX + flAt - 13, iY - 26, 26, 26)
	end

	if not sAttack then
		D.Text("Survolez une case pour le détail", 16, "Medium", 200, iY + CELL * 18 + 46, C.muted, TEXT_ALIGN_CENTER)
		return
	end

	local iAttack, iDefense = table.KeyFromValue(ORDER, sAttack), table.KeyFromValue(ORDER, sDefense)
	D.Outline(4, iX, iY + (iAttack - 1) * CELL, CELL * 18, CELL, C.accent, 1.5)
	D.Outline(4, iX + (iDefense - 1) * CELL, iY, CELL, CELL * 18, C.accent, 1.5)

	local y = iY + CELL * 18 + 22
	local flMult = Aeris.Fight:GetTypeEffectiveness(sAttack, sDefense)
	DrawChip(sAttack, 24, y, CHIP_WIDTH + 10, 40)
	D.Icon("next", 200, y + 20, 26, C.muted)
	DrawChip(sDefense, 246, y, CHIP_WIDTH + 10, 40)

	local tCell = CELL_COLORS[flMult]
	D.Text("Dégâts x" .. (tCell and tCell.text or "1"), 22, "Bold", 200, y + 56, tCell and tCell.color or C.text,
		TEXT_ALIGN_CENTER)
end

Phone:RegisterApp("types", {
	Draw = function(tPage)
		D.Background()
		local iTop = D.HeaderBottom
		local iTab = tPage.tab or 1
		if iTab == 1 then
			DrawAttack(tPage, iTop)
		elseif iTab == 2 then
			DrawDefense(tPage, iTop)
		else
			DrawTable(iTop + 40)
		end

		D.Tabs(tPage, {"Attaque", "Défense", "Tableau"}, LIST_BOTTOM - 56)
		D.Header("Table des types")
	end,
})

