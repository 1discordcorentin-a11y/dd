-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_pokepedia.lua
local Phone = Aeris.Phone

Phone.Pokepedia = Phone.Pokepedia or {}

local Pokepedia = Phone.Pokepedia
local FOLDED = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["ç"] = "c", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
	["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["œ"] = "oe",
	["À"] = "a", ["Â"] = "a", ["Ç"] = "c", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o",
	["Œ"] = "oe", ["’"] = "'",
}

function Pokepedia.Fold(sText)
	return (string.gsub(string.lower(sText), utf8.charpattern, FOLDED))
end

function Pokepedia.Percent(flValue)
	return string.Replace(math.Round(flValue * 100, 1), ".", ",") .. " %"
end

local Percent = Pokepedia.Percent

local function Money(iAmount)
	return DarkRP.formatMoney(iAmount)
end

local function GetNPCName(sClass)
	return Aeris.NPC.Config[sClass].name
end

local function GetTypeName(sType)
	local tType = Aeris.Config.PokemonTypes[Aeris.PokemonCatch.Config.HeldItemTypeAliases[sType] or sType]

	return tType and tType.name
end

local function GetCampSources(Add)
	local tCamps = Aeris.Camps.Config
	for _, tLoot in ipairs(tCamps.Loot) do
		Add(tLoot.classname, "Camps de Pokémon sauvages")
	end

	local tLevels = {}
	for _, tDifficulty in ipairs(tCamps.Difficulties) do
		for _, tLoot in ipairs(tDifficulty.treasure.loot) do
			tLevels[tLoot.classname] = tLevels[tLoot.classname] or {}
			table.insert(tLevels[tLoot.classname], string.lower(tDifficulty.name))
		end
	end
	for sClass, tNames in pairs(tLevels) do
		Add(sClass, "Camps de difficulté " .. table.concat(tNames, ", "))
	end
end

local function GetShopSources(Add)
	for _, tEntry in ipairs(Aeris.Vendor.Config.Items) do
		Add(tEntry.classname, GetNPCName("ent_aeris_vendor") .. " : " .. Money(tEntry.price))
	end
	for _, tDrink in ipairs(Aeris.Cafe.Config.Drinks) do
		Add(tDrink.classname, GetNPCName(Aeris.Cafe.Config.NPCClass) .. " : " .. Money(tDrink.price))
	end
	for _, tEntry in ipairs(Aeris.VeloSeller.Config.Items) do
		Add(tEntry.class, GetNPCName("ent_aeris_npc_velo") .. " : " .. Money(tEntry.price))
	end
	for _, tEntry in ipairs(Aeris.Marchand.Config.Items) do
		if tEntry.rate > 0 then
			Add(tEntry.classname, GetNPCName("ent_aeris_npc_marchand") .. ", selon son stock : " .. Money(tEntry.price))
		end
	end
	for _, tSaddle in ipairs(Aeris.Shop.Config.Saddles) do
		Add(Aeris.Montures.Config.Saddles[tSaddle.kind].item, "Boutique : " .. tSaddle.price .. " diamants")
	end
	for _, tChest in ipairs(Aeris.Shop.Config.Chests) do
		for _, tLoot in ipairs(tChest.items) do
			if tLoot.classname then Add(tLoot.classname, "Boutique : " .. tChest.name) end
		end
	end
end

function Pokepedia.FormatIngredients(tRecipe)
	local tNames = {}
	for i, tIngredient in ipairs(tRecipe.ingredients) do
		tNames[i] = tIngredient.count .. "x " .. Aeris.Items[tIngredient.class].name
	end

	return table.concat(tNames, ", ")
end

local function GetWorldSources(Add)
	for _, tLoot in ipairs(Aeris.Chest.Config.Items) do
		if tLoot.rate > 0 then Add(tLoot.classname, "Coffres de la map") end
	end
	for _, tLoot in ipairs(Aeris.Bushes.Config.Loot) do
		Add(tLoot.class, "Fouille des buissons")
	end
	for sBiome, tDrops in SortedPairs(Aeris.BiomeFood.Config.Drops) do
		for sKind, sClass in pairs(tDrops) do
			local sTrees = Aeris.BiomeFood.Config.KindNames[sKind]
			Add(sClass, "Tombe sous " .. sTrees .. ", biome " .. Aeris.Weather.Config.BiomeNames[sBiome])
		end
	end
	for _, tLoot in ipairs(Aeris.ItemSpawner.Config.Items) do
		Add(tLoot.class, "Par terre, un peu partout sur la map")
	end
	for _, tRarity in pairs(Aeris.Fishing.Config.Fishs) do
		for sClass in pairs(tRarity.fishs) do
			Add(sClass, "Pêche, prise " .. string.lower(tRarity.name))
		end
	end
	for _, tRecipe in ipairs(Aeris.Cooking.Config.Recipes) do
		Add(tRecipe.class, "Cuisine : " .. Pokepedia.FormatIngredients(tRecipe))
	end
	for _, tOre in pairs(Aeris.Farm.Rocks.Ores) do
		local sBiome = Aeris.Weather.Config.BiomeNames[tOre.biome]
		Add(tOre.item, "Minage" .. (sBiome and ", biome " .. sBiome or ", dans tous les biomes"))
	end
end

function Pokepedia.GetSources()
	local tSources = {}
	local function Add(sClass, sText)
		tSources[sClass] = tSources[sClass] or {}
		if not table.HasValue(tSources[sClass], sText) then table.insert(tSources[sClass], sText) end
	end

	GetShopSources(Add)
	GetWorldSources(Add)
	GetCampSources(Add)

	return tSources
end

local STATUS_NAMES = {
	burn = "la brûlure",
	freeze = "le gel",
	sleep = "le sommeil",
	poison = "l'empoisonnement",
	paralysis = "la paralysie",
}

local EFFECTS = {
	food = function(tData)
		return {"Rend " .. tData.hunger .. " points de faim sur " .. Aeris.Hunger.Config.Max}
	end,
	drink = function(tData)
		return {
			"Rend " .. tData.hunger .. " points de faim sur " .. Aeris.Hunger.Config.Max,
			"Se prend en main, puis se boit d'un clic gauche"
		}
	end,
	pokeball = function(tData)
		local flBest = math.min(tData.rate + Aeris.PokemonCatch.Config.CaptureLowHealthBonus, 1)

		return {
			"Capture : " .. Percent(tData.rate) .. " de chances",
			"Jusqu'à " .. Percent(flBest) .. " si le Pokémon n'a presque plus de PV",
		}
	end,
	["pokemon-equipable-by-trainer"] = function(tData)
		local tLines = {}
		if tData.giveHealth then tLines[1] = "Rend " .. tData.giveHealth .. " % des PV d'un Pokémon" end
		for _, sStatus in ipairs(tData.cures or {}) do
			tLines[#tLines + 1] = "Soigne " .. STATUS_NAMES[sStatus]
		end

		return #tLines > 0 and tLines or {"Aucun effet en jeu pour le moment"}
	end,
	["pokemon-inventory-equipable-by-trainer"] = function(tData)
		local sType = GetTypeName(tData.boostType)
		if not sType then return {} end

		return {
			"Attaques " .. sType .. " : +" .. Percent(Aeris.PokemonCatch.Config.HeldItemBoost - 1) .. " de dégâts",
			"À confier à un Pokémon de votre équipe",
		}
	end,
	["pokemon-candy"] = function(_, tItem)
		if tItem.xp then return {"Donne " .. string.Comma(tItem.xp, " ") .. " XP au Pokémon qui le mange"} end

		return {"Fait gagner " .. (tItem.levels or 1) .. " niveau au Pokémon qui le mange"}
	end,
	pickaxe = function(tData)
		return {"Chances de minerai : +" .. Percent(tData.drop_chance) .. " à chaque coup"}
	end,
	bag = function(_, tItem)
		return {"+" .. tItem.bagSlots .. " emplacements d'inventaire"}
	end,
}

local function GetEffects(sClass, tItem)
	local fnEffects = EFFECTS[tItem.useType]
	local tLines = fnEffects and fnEffects(tItem.useData or {}, tItem) or {}

	local tBait = Aeris.Fishing.Config.Baits[sClass]
	if tBait then
		tLines[#tLines + 1] = "Pêche : +" .. Percent(tBait.multiplier - 1) .. " de chances de prise rare ou mieux"
		tLines[#tLines + 1] = "Un appât est utilisé à chaque touche"
	end

	local sCharacter = Aeris.Inventory.Config.UseTypeAllowedCharacter[tItem.useType]
	if sCharacter then
		tLines[#tLines + 1] = "Réservé aux " .. (sCharacter == "trainer" and "dresseurs" or "joueurs Pokémon")
	end
	if tItem.preventDrop then tLines[#tLines + 1] = "Ne peut être ni jeté, ni donné, ni mis en vente" end

	return tLines
end

local function GetEvolutions()
	local tEvolutions = {}
	for sFrom, tList in SortedPairs(Aeris.Evolution.Config.Evolutions) do
		for _, tEvolution in ipairs(tList) do
			local tFrom, tTo = Aeris.Config.Pokemons[sFrom], Aeris.Config.Pokemons[tEvolution.to]
			if tEvolution.item and tFrom and tTo then
				tEvolutions[tEvolution.item] = tEvolutions[tEvolution.item] or {}
				table.insert(tEvolutions[tEvolution.item], tFrom.name .. " évolue en " .. tTo.name)
			end
		end
	end

	return tEvolutions
end

local function GetResale(sClass, tItem)
	local iOre, iFish = Aeris.OreSeller.Config.OrePrices[sClass], Aeris.FishSeller.Config.FishPrices[sClass]
	if iOre then return {GetNPCName("ent_aeris_ore_seller") .. " : " .. Money(iOre)} end
	if iFish then return {GetNPCName("ent_aeris_fish_seller") .. " : " .. Money(iFish)} end
	if tItem.category ~= "sellables" then return {} end

	return {GetNPCName("ent_aeris_sellables_seller") .. " : " .. Money(tItem.price)}
end

function Pokepedia.AddSection(tEntry, sTitle, tLines)
	if #tLines > 0 then table.insert(tEntry.sections, {title = sTitle, lines = tLines}) end
end

function Pokepedia.GetItems()
	local Draw, AddSection = Aeris.Inventory.Draw, Pokepedia.AddSection
	local tSources, tEvolutions = Pokepedia.GetSources(), GetEvolutions()
	local tItems = {}
	for sClass, tSource in pairs(tSources) do
		local tItem = Aeris.Items[sClass]
		if not tItem then continue end

		local tRarity = Draw.GetRarity(tItem.rarity)
		local tCategory = Aeris.Inventory.Config.Categories[tItem.category]
		local tEntry = {
			id = sClass,
			name = tItem.name,
			category = tItem.category,
			icon = tItem.icon,
			model = Draw.ShouldUseModel(tItem) and tItem.model,
			tint = ColorAlpha(tRarity.color, 50),
			color = tRarity.color,
			tag = tCategory.name .. " · " .. tRarity.name,
			sections = {},
		}
		AddSection(tEntry, "Description", {tItem.description})
		AddSection(tEntry, "Effet", GetEffects(sClass, tItem))
		AddSection(tEntry, "Évolutions", tEvolutions[sClass] or {})
		AddSection(tEntry, "Où l'obtenir", tSource)
		AddSection(tEntry, "Revente", GetResale(sClass, tItem))
		tItems[#tItems + 1] = tEntry
	end

	return Pokepedia.Prepare(tItems)
end

function Pokepedia.Prepare(tEntries)
	for _, tEntry in ipairs(tEntries) do
		local tTexts = {tEntry.tag}
		for _, tSection in ipairs(tEntry.sections) do
			table.Add(tTexts, tSection.lines)
		end

		tEntry.title = Pokepedia.Fold(tEntry.name)
		tEntry.search = Pokepedia.Fold(table.concat(tTexts, "\n"))
	end
	table.SortByMember(tEntries, "title", true)

	return tEntries
end

