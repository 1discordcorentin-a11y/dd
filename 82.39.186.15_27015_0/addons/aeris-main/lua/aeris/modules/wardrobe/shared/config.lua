-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/wardrobe/shared/config.lua
Aeris.Wardrobe.Config = Aeris.Wardrobe.Config or {}

local CFG = Aeris.Wardrobe.Config

CFG.NPCClass = "ent_aeris_npc_clothes"
CFG.MaxDistance = 200

CFG.LootClass = "wear"

CFG.Prices = {
	haut = 4000,
	bas = 3500,
	tenue = 6000,
	chaussures = 3000,
	chapeau = 2500,
	lunettes = 2500,
	boucles = 2000,
	gants = 2000,
	sac = 2500
}

CFG.Refund = {
	Prices = {
		tshirt = 4000,
		jacket = 6000,
		pants = 3500,
		shoes = 3000,
		gloves = 2000,
		glasses = 2500
	},
	ChestSwaps = {
		male = {
			["shoes:19"] = "chaussures:3",
			["glasses:21"] = "lunettes:3",
			["shoes:20"] = "chapeau:3",
			["tshirt:73"] = "haut:6",
			["jacket:39"] = "tenue:3",
			["shoes:21"] = "chapeau:5",
			["pants:53"] = "sac:2",
			["jacket:42"] = "chapeau:4",
			["pants:52"] = "boucles:3",
			["pants:54"] = "tenue:4"
		},
		female = {
			["shoes:16"] = "chaussures:3",
			["glasses:13"] = "lunettes:3",
			["shoes:19"] = "chapeau:3",
			["jacket:36"] = "haut:6",
			["pants:65"] = "chapeau:5",
			["jacket:37"] = "sac:2",
			["pants:66"] = "boucles:3",
			["jacket:39"] = "tenue:4"
		}
	}
}

CFG.UI = {
	title = "Vendeur de tenues",
	npc_model = "models/aeris/pnj/npc_vetement/npc_vetement.mdl",
	per_page = 6
}

CFG.ShopFilters = {
	{id = "all", label = "Toutes les origines"},
	{id = "shop", label = "En boutique"},
	{id = "chest", label = "Dans les coffres"},
	{id = "missing", label = "Non possédées"}
}

CFG.WardrobeFilters = {
	{id = "all", label = "Toutes les origines"},
	{id = "free", label = "Tenues de base"},
	{id = "shop", label = "Achetées"},
	{id = "chest", label = "Coffres"}
}

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Vendeur de tenues",
	blockCustomTrainer = true,
	steps = {
		[1] = {
			texts = {
				"Bienvenue dans ma boutique de vêtements !",
				"Je vends des tenues neuves, et je garde aussi toute ta garde-robe sous la main.",
				"Alors, on change de style aujourd'hui ?"
			},
			buttons = {
				{
					text = "Ouvrir.",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						timer.Simple(1.5, function()
							Aeris.Wardrobe:OpenInterface(eNPC)
						end)
					end
				},
				{
					text = "Quitter",
					callback = function(vFrame)
						vFrame:Remove()
					end
				}
			}
		}
	}
}

