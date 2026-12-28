-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/shared/config.lua
Aeris.Shop.Config = Aeris.Shop.Config or {}

Aeris.Shop.Config.Rarities = {
	{
		name = "Commun",
		color = Color(100, 100, 100),
		chance = 100
	},
	{
		name = "Non commun",
		color = Color(0, 175, 0),
		chance = 50
	},
	{
		name = "Rare",
		color = Color(62, 179, 221),
		chance = 20
	},
	{
		name = "Epique",
		color = Color(203, 84, 232),
		chance = 5
	},
	{
		name = "Légendaire",
		color = Color(252, 203, 43),
		chance = 1
	}
}

local EGG_RARITY_RATES = {50, 36, 10, 3, 1}
local EGG_WEIGHT_SCALE = 6

local function EggLoot(...)
	local tLoot = {}
	for iRarity, tIds in ipairs({...}) do
		tIds = istable(tIds) and tIds or {tIds}
		local iWeight = EGG_RARITY_RATES[iRarity] * EGG_WEIGHT_SCALE / #tIds

		for _, sId in ipairs(tIds) do
			tLoot[#tLoot + 1] = {item = sId, chance = iWeight, rarity = iRarity}
		end
	end

	return tLoot
end

Aeris.Shop.Config.EggCrop = {x = 112, y = 54, w = 288, h = 406, ref = 512}

Aeris.Shop.Config.Packs = {
	{
		name = "Oeuf Prairie",
		description = "Des Pokémon des plaines et des forêts (Plante, Insecte)",
		price = 350,
		color = Color(95, 203, 104),
		image = "prairie",
		loot_table = EggLoot(
				{"keunotor", "chenipan", "mystherbe"},
				{"paras", "ponchiot"},
				"insecateur",
				"goinfrex",
				"evoli"
			)
	},
	{
		name = "Oeuf Rivage",
		description = "Des Pokémon des mers et des glaces (Eau, Glace)",
		price = 350,
		color = Color(79, 168, 232),
		image = "rivage",
		loot_table = EggLoot(
				{"magicarpe", "nosferapti", "tentacool"},
				{"psykokwak", "marcacrin"},
				"ramoloss",
				"barpau",
				"frigodo"
			)
	},
	{
		name = "Oeuf Chance",
		description = "Des Pokémon mystérieux (Spectre, Dragon, Fée)",
		price = 350,
		color = Color(155, 93, 229),
		image = "chance",
		canUse = function(ply)
			return Aeris:IsVIP(ply)
		end,
		loot_table = EggLoot(
				{"gringolem", "sepiatop", "tylton"},
				{"pifeuil", "polichombr"},
				"fantominus",
				"solochi",
				"minidraco"
			)
	}
}

Aeris.Shop.Config.Duplicates = {
	LevelShares = {0.5, 0.75, 1, 1.5, 2},
	MinLevel = 10,
	MaxLevelRefund = 0.1
}

Aeris.Shop.Config.ChestsAnimationTime = 5

local function Wear(sKey)
	return {male = sKey, female = sKey}
end

local function AsList(xTier)
	if xTier == nil then return {} end
	if isstring(xTier) or xTier[1] == nil then return {xTier} end

	return xTier
end

local function ChestLoot(tAccessories, tOutfits)
	local tLoot = {}

	for iRarity, flRate in ipairs(EGG_RARITY_RATES) do
		local tAcc, tWear = AsList(tAccessories[iRarity]), AsList(tOutfits[iRarity])
		local flShare = (#tAcc > 0 and #tWear > 0) and 0.5 or 1

		for _, sId in ipairs(tAcc) do
			tLoot[#tLoot + 1] = {classname = sId, chance = flRate * flShare / #tAcc, rarity = iRarity}
		end

		for _, tPair in ipairs(tWear) do
			tLoot[#tLoot + 1] = {wear = tPair, chance = flRate * flShare / #tWear, rarity = iRarity}
		end
	end

	return tLoot
end

Aeris.Shop.Config.SaddlesAvailableAt = 1798066800
Aeris.Shop.Config.SaddlesSoonText = "Disponible dès demain"
Aeris.Shop.Config.Saddles = {
	{kind = "ground", price = 1200},
	{kind = "swim", price = 1500},
	{kind = "fly", price = 2500}
}

Aeris.Shop.Config.Chests = {
	{
		name = "Coffre de Plage",
		price = 400,
		image = "plage",
		theme = "blue",
		subtitle = "Été",
		items = ChestLoot({
			{"beach_hat", "vacation_hat", "casual_hat"},
			{"sports_cap", "athletics_cap"},
			"chapeau",
			"corbeau_glass",
			"pikachapeau"
		}, {
			Wear("chaussures:3"),
			Wear("lunettes:3")
		})
	},
	{
		name = "Coffre Street",
		price = 400,
		image = "collection",
		theme = "gold",
		subtitle = "Urbain",
		items = ChestLoot({
			{"streets_cap", "triby_hat"},
			{"sports_cap", "athletics_cap"},
			"casual_hat",
			"nylon_backpack"
		}, {
			Wear("chapeau:3"),
			Wear("haut:6"),
			nil,
			nil,
			Wear("tenue:3")
		})
	},
	{
		name = "Coffre Voyageur",
		price = 400,
		image = "voyageur",
		theme = "green",
		subtitle = "Aventure",
		items = ChestLoot({
			{"messenger_bag", "satchel_bag", "vacation_bag"},
			{"sporty_bag", "active_bag"},
			"nylon_shoulder_bag",
			"ruffled_shoulder_bag",
			{"scout_pack", "leather_backpack", "sporty_backpack"}
		}, {
			Wear("chapeau:5"),
			Wear("sac:2"),
			Wear("chapeau:4")
		})
	},
	{
		name = "Coffre Prestige",
		price = 400,
		image = "prestige",
		theme = "purple",
		subtitle = "Ultra rares",
		items = ChestLoot({
			{"nurse_joy_cap", "kommoo_cap", "lurantis_cap"},
			"noel_hat_2",
			"pikachapeau",
			"lys_chaine_pourpre",
			"joliflor"
		}, {
			Wear("boucles:3"),
			Wear("tenue:4")
		})
	}
}

Aeris.Shop.Config.StatsOffers = {
	reroll_nature = 200,
	reroll_iv = 80,
	reset_ev_stat = 100,
	reset_ev_all = 400
}

Aeris.Shop.Config.CreatorCodes = {
	["ATSUKODEV"] = "STEAM_0:0:458956889"
}

Aeris.Shop.Config.CreatorCodePercent = 10

Aeris.Shop.Config.RarityThresholds = {
	eggs = {30, 21, 11, 6, 0},
	chests = {17, 10, 6, 1, 0}
}

Aeris.Shop.Config.GiftMessageLength = 80

