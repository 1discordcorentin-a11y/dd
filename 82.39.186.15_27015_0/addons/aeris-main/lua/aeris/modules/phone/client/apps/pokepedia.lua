-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/pokepedia.lua
local Phone = Aeris.Phone
local Pokepedia = Phone.Pokepedia
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LEFT, WIDTH = 14, 372
local ROW = 70
local CHIP, CHIP_GAP = 42, 5
local LIST_BOTTOM = Screen.H - Screen.Bottom
local TABS_TOP = LIST_BOTTOM - 56
local MAX_SEARCH = 24
local LINE_HEIGHT = 21
local ICON_RATIO = 0.74
local TAB_ITEMS = 1
local CATEGORY_ORDER = {
	"medical", "food", "equipables", "evolution", "farming", "keys", "sellables", "accessories",
}
local WHITE_ICONS = {accessories = true}

local function DrawEntryIcon(tEntry, x, y, iSize)
	D.Box(iSize * 0.28, x, y, iSize, iSize, tEntry.tint)

	local iIcon = iSize * ICON_RATIO
	x, y = x + (iSize - iIcon) / 2, y + (iSize - iIcon) / 2
	if not tEntry.model then return D.Image(Argon:Material(tEntry.icon), x, y, iIcon, iIcon) end

	if tEntry.ready then
		Aeris.Shop.UI.DrawModelIcon(tEntry.model, D.Px(x + D.ox), D.Px(y + D.oy), D.Px(iIcon))
	end
end

local function PrepareNextModel(tPage)
	local tEntry = table.remove(tPage.models)
	if not tEntry then return end

	Aeris.Shop.UI.DrawModelIcon(tEntry.model, 0, 0, 0)
	tEntry.ready = true
end

local function LoadEntries(tPage)
	tPage.items, tPage.guides, tPage.models = Pokepedia.GetItems(), Pokepedia.GetGuides(), {}
	for _, tEntry in ipairs(tPage.items) do
		if tEntry.model then table.insert(tPage.models, tEntry) end
	end
end

local function DrawRow(tEntry, y)
	local bClicked, bHovered = Screen:Button("entry" .. tEntry.id, 0, y, Screen.W, ROW)
	if bHovered then D.Box(0, 0, y, Screen.W, ROW, C.press) end

	DrawEntryIcon(tEntry, LEFT, y + 10, 50)
	D.Text(D.Fit(tEntry.name, 18, "Bold", 268), 18, "Bold", 76, y + 14, C.text)
	D.Text(D.Fit(tEntry.tag, 14, "Medium", 268), 14, "Medium", 76, y + 38, C.muted)
	D.Icon("next", 374, y + ROW / 2, 14, C.hint)
	D.Box(0, 76, y + ROW - 1, Screen.W - 76, 1, C.line)
	if bClicked then Screen:Open("pokepedia_entry", {entry = tEntry}) end
end

local function Filter(tEntries, sQuery, sCategory)
	local tFound, tOthers = {}, {}
	for _, tEntry in ipairs(tEntries) do
		if sCategory and tEntry.category ~= sCategory then continue end

		if string.find(tEntry.title, sQuery, 1, true) then
			tFound[#tFound + 1] = tEntry
		elseif string.find(tEntry.search, sQuery, 1, true) then
			tOthers[#tOthers + 1] = tEntry
		end
	end

	return table.Add(tFound, tOthers)
end

local function DrawCategories(tPage, y)
	local tCategories = Aeris.Inventory.Config.Categories
	for i, sCategory in ipairs(CATEGORY_ORDER) do
		local x = LEFT + (i - 1) * (CHIP + CHIP_GAP)
		local bSelected = tPage.category == sCategory
		local bClicked, bHovered = Screen:Button("category" .. sCategory, x, y, CHIP, CHIP)
		D.Box(12, x, y, CHIP, CHIP, bSelected and C.accent or C.card)
		if bHovered and not bSelected then D.Box(12, x, y, CHIP, CHIP, C.press) end

		local cIcon = WHITE_ICONS[sCategory] and not bSelected and C.muted or C.white
		D.Image(Argon:Material(tCategories[sCategory].icon), x + 7, y + 7, CHIP - 14, CHIP - 14, cIcon)
		if bClicked then
			tPage.category = not bSelected and sCategory or nil
			Screen:ResetScroll("pokepedia1")
		end
	end
end

local function DrawEntries(tEntries, iTab, iTop)
	local iHeight = TABS_TOP - 8 - iTop
	if #tEntries == 0 then return D.Empty("types", "Aucun résultat") end

	local flOffset = Screen:Scroll("pokepedia" .. iTab, 0, iTop, Screen.W, iHeight, #tEntries * ROW)
	D.PushClip(0, iTop, Screen.W, iHeight)
	for i, tEntry in ipairs(tEntries) do
		local y = iTop + (i - 1) * ROW - flOffset
		if y > iTop - ROW and y < iTop + iHeight then DrawRow(tEntry, y) end
	end
	D.PopClip()
end

local function GetTabLabel(sLabel, iCount, bSearching)
	return bSearching and sLabel .. " (" .. iCount .. ")" or sLabel
end

Phone:RegisterApp("pokepedia", {
	Draw = function(tPage)
		if not tPage.items then LoadEntries(tPage) end

		PrepareNextModel(tPage)
		tPage.tab = tPage.tab or TAB_ITEMS
		D.Background()

		local y = D.HeaderBottom + 12
		local sSearch = D.Field("search", LEFT, y, WIDTH, 44, {
			placeholder = "Rechercher",
			max = MAX_SEARCH,
			color = C.card,
		})
		local sQuery = Pokepedia.Fold(string.Trim(sSearch))
		local tItems = Filter(tPage.items, sQuery, tPage.category)
		local tGuides = Filter(tPage.guides, sQuery)
		y = y + 54
		if tPage.tab == TAB_ITEMS then
			DrawCategories(tPage, y)
			y = y + CHIP + 8
		end

		DrawEntries(tPage.tab == TAB_ITEMS and tItems or tGuides, tPage.tab, y)

		local bSearching = sQuery ~= ""
		D.Tabs(tPage, {
			GetTabLabel("Objets", #tItems, bSearching),
			GetTabLabel("Mécaniques", #tGuides, bSearching),
		}, TABS_TOP)
		D.Header("Poképédia")
	end,
})

local function DrawSectionCard(tSection, y)
	local tLines = D.WrapBullets(tSection.lines)
	local iHeight = #tLines * LINE_HEIGHT + 24
	y = D.Section(tSection.title, y)
	D.Card(18, LEFT, y, WIDTH, iHeight)
	D.Bullets(tLines, y + 12, C.text, C.accent)

	return y + iHeight + 16
end

Phone:RegisterApp("pokepedia_entry", {
	Draw = function(tPage)
		D.Background()
		local tEntry = tPage.entry
		local iTop = D.HeaderBottom
		local iHeight = LIST_BOTTOM - iTop
		local flOffset = Screen:Scroll("entry" .. tEntry.id, 0, iTop, Screen.W, iHeight, tPage.height or 0)
		local flStart = iTop + 18 - flOffset
		D.PushClip(0, iTop, Screen.W, iHeight)
		DrawEntryIcon(tEntry, Screen.W / 2 - 52, flStart, 104)

		local y = flStart + 116
		for _, sLine in ipairs(D.Wrap(tEntry.name, 24, "Bold", WIDTH)) do
			D.Text(sLine, 24, "Bold", Screen.W / 2, y, C.text, TEXT_ALIGN_CENTER)
			y = y + 28
		end

		D.Text(tEntry.tag, 15, "SemiBold", Screen.W / 2, y + 2, tEntry.color, TEXT_ALIGN_CENTER)
		y = y + 34
		for _, tSection in ipairs(tEntry.sections) do
			y = DrawSectionCard(tSection, y)
		end
		D.PopClip()

		tPage.height = y - flStart + 24
		D.Header("Poképédia")
	end,
})

