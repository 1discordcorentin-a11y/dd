-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/shared/config.lua
Aeris.Restaurant.Config = Aeris.Restaurant.Config or {}

local CFG = Aeris.Restaurant.Config

CFG.NPCClass = "ent_aeris_npc_restaurant"
CFG.DishClass = "ent_aeris_restaurant_dish"
CFG.WaiterModel = "models/aeris/animateur/za_majordome.mdl"

CFG.MaxDistance = 150
CFG.MaxDishes = 3

CFG.SitTime = 90
CFG.LeaveGrace = 10
CFG.PrepTime = 7

CFG.PickTime = 1
CFG.PutTime = 0.8

CFG.BitesPerPortion = 5
CFG.BiteTime = 2
CFG.BiteMoment = 0.55
CFG.PokemonReach = 110

CFG.ClearDelay = 4
CFG.UnattendedTime = 20
CFG.DishLifetime = 600

CFG.Tables = {
	["models/aeris/ville/lieux/gastro_table_ronde.mdl"] = {
		spots = {Vector(15, 15, 30.6), Vector(-15, 15, 30.6), Vector(-15, -15, 30.6), Vector(15, -15, 30.6)},
		stands = {Vector(47, 0, 0), Vector(0, 47, 0), Vector(-47, 0, 0), Vector(0, -47, 0)}
	},
	["models/aeris/ville/lieux/gastro_table_carree.mdl"] = {
		spots = {Vector(11, -11, 30.3), Vector(-11, -11, 30.3)},
		stands = {Vector(0, -34, 0), Vector(0, 34, 0)}
	}
}
CFG.SeatRadius = 50

CFG.Dishes = {
	{
		classname = "soupe_oran",
		name = "Velouté de baies Oran",
		price = 300,
		hunger = 30,
		sated = 5,
		color = Color(74, 128, 226),
		steam = true
	},
	{
		classname = "salade_plaine",
		name = "Salade de la plaine",
		price = 300,
		hunger = 30,
		sated = 5,
		color = Color(96, 176, 72)
	},
	{
		classname = "burger_chef",
		name = "Burger du chef",
		price = 600,
		hunger = 60,
		sated = 10,
		color = Color(208, 138, 62)
	},
	{
		classname = "spaghetti_tamato",
		name = "Spaghetti sauce Tamato",
		price = 700,
		hunger = 70,
		sated = 10,
		color = Color(206, 58, 40),
		steam = true
	},
	{
		classname = "curry_hauteciel",
		name = "Curry de Hauteciel",
		price = 800,
		hunger = 80,
		sated = 15,
		color = Color(196, 116, 34),
		steam = true
	},
	{
		classname = "tarte_framby",
		name = "Tarte aux baies Framby",
		price = 300,
		hunger = 25,
		sated = 5,
		color = Color(222, 62, 96)
	},
	{
		classname = "pizza_iles",
		name = "Pizza des îles",
		price = 2000,
		hunger = 60,
		sated = 10,
		portions = 4,
		color = Color(236, 180, 60),
		steam = true
	},
	{
		classname = "piece_montee",
		name = "Pièce montée",
		price = 900,
		hunger = 25,
		sated = 5,
		portions = 4,
		color = Color(238, 190, 120)
	}
}

CFG.UI = {
	title = "Restaurant",
	npc_model = "models/aeris/animateur/noble_rouge.mdl"
}

CFG.DishIndexes = {}

for iIndex, tDish in ipairs(CFG.Dishes) do
	tDish.portions = tDish.portions or 1
	tDish.icon = "aeris/items/restaurant/" .. tDish.classname .. ".png"
	CFG.DishIndexes[tDish.classname] = iIndex
end

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Maître d'hôtel",
	steps = {
		[1] = {
			texts = {
				"Bienvenue au restaurant de Hauteciel.",
				"Choisissez jusqu'à " .. CFG.MaxDishes .. " plats, puis installez-vous à la table de votre choix.",
				"La serveuse vous les apporte un par un. Vous payez chaque plat quand il arrive."
			},
			buttons = {
				{
					text = "Voir la carte",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						timer.Simple(1.5, function()
							Aeris.Restaurant:OpenInterface(eNPC)
						end)
					end
				},
				{
					text = "Au revoir",
					callback = function(vFrame)
						vFrame:Remove()
					end
				}
			}
		}
	}
}

