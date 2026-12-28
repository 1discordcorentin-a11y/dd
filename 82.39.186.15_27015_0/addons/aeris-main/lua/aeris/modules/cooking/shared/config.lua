-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cooking/shared/config.lua
Aeris.Cooking.Config = {
	Bind = "+reload",
	MaxDistance = 110,
	CookTime = 6,
	CheckInterval = 0.2,
	SizzleInterval = 1.6,

	Recipes = {
		{
			class = "compote_baies",
			name = "Compote de baies",
			description = "Des baies mijotées longtemps, douces et sucrées.",
			rarity = 1,
			hunger = 35,
			xp = 100,
			ingredients = {{class = "oran", count = 2}, {class = "pecha", count = 1}}
		},
		{
			class = "poelee_baies",
			name = "Poêlée de baies",
			description = "Une poêlée relevée, à manger bien chaude.",
			rarity = 1,
			hunger = 45,
			xp = 120,
			ingredients = {
				{class = "cheri", count = 1}, {class = "chesto", count = 1}, {class = "rawst", count = 1}
			}
		},
		{
			class = "salade_fruits",
			name = "Salade de fruits",
			description = "Des fruits frais servis dans une demi-noix de coco.",
			rarity = 2,
			hunger = 60,
			xp = 180,
			ingredients = {
				{class = "coconut", count = 1}, {class = "razz", count = 1}, {class = "nanab", count = 1},
				{class = "cheri", count = 1}
			}
		},
		{
			class = "smoothie_coco",
			name = "Smoothie coco",
			description = "Lait de coco et baies mixées, servi bien frais.",
			rarity = 2,
			hunger = 50,
			xp = 140,
			ingredients = {
				{class = "coconut", count = 1}, {class = "persim", count = 1}, {class = "aspear", count = 1}
			}
		},
		{
			class = "brochette_froussardine",
			name = "Brochette de Froussardine",
			description = "Grillée au feu de bois, avec un filet de jus de baie.",
			rarity = 2,
			hunger = 50,
			xp = 150,
			ingredients = {{class = "poisson_perroquet", count = 1}, {class = "oran", count = 1}}
		},
		{
			class = "magicarpe_grille",
			name = "Magicarpe grillé",
			description = "Beaucoup d'arêtes, mais une peau bien croustillante.",
			rarity = 2,
			hunger = 60,
			xp = 170,
			ingredients = {
				{class = "espadon", count = 1}, {class = "aspear", count = 1}, {class = "rawst", count = 1}
			}
		},
		{
			class = "soupe_mer",
			name = "Soupe de la mer",
			description = "Un bouillon de Tentacool et d'Écayon adouci au lait de coco.",
			rarity = 3,
			hunger = 80,
			xp = 220,
			ingredients = {
				{class = "poisson_archer", count = 1}, {class = "poisson_feu", count = 1}, {class = "coconut", count = 1}
			}
		},
		{
			class = "curry_biomes",
			name = "Curry des biomes",
			description = "Un curry qui réunit les fruits du désert, de la roche, des neiges et des îles.",
			rarity = 4,
			hunger = 100,
			xp = 350,
			ingredients = {
				{class = "petaya", count = 1}, {class = "charti", count = 1}, {class = "yache", count = 1},
				{class = "coconut", count = 1}
			}
		}
	}
}

Aeris.Items = Aeris.Items or {}

for _, recipe in ipairs(Aeris.Cooking.Config.Recipes) do
	Aeris.Items[recipe.class] = {
		name = recipe.name,
		description = recipe.description,
		icon = "aeris/items/plats/" .. recipe.class .. ".png",
		category = "food",
		rarity = recipe.rarity,
		useType = "food",
		useData = {
			hunger = recipe.hunger
		}
	}
end

