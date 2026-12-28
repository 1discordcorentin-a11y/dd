-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cafe/shared/config.lua
Aeris.Cafe.Config = Aeris.Cafe.Config or {}

local CFG = Aeris.Cafe.Config

CFG.NPCClass = "ent_aeris_npc_cafe"
CFG.Weapon = "aeris_cafe_drink"
CFG.CupModel = "models/props_junk/garbage_coffeemug001a.mdl"
CFG.CupHandle = 4

CFG.MaxDistance = 150
CFG.MaxQuantity = 10

CFG.DrinkTime = 3.6
CFG.Gulps = {
	{time = 1, sound = "npc/barnacle/barnacle_gulp1.wav"},
	{time = 1.9, sound = "npc/barnacle/barnacle_gulp2.wav"},
	{time = 2.7, sound = "npc/barnacle/barnacle_gulp1.wav"}
}

CFG.Drinks = {
	{
		classname = "cafe_noir",
		name = "Café noir",
		description = "Un café serré, servi bien chaud.",
		price = 100,
		hunger = 10,
		cup = Color(245, 240, 232),
		liquid = Color(54, 28, 14),
		edge = Color(104, 58, 28)
	},
	{
		classname = "the_menthe",
		name = "Thé à la menthe",
		description = "Un thé vert infusé avec des feuilles de menthe.",
		price = 100,
		hunger = 10,
		cup = Color(150, 205, 170),
		liquid = Color(150, 158, 58),
		edge = Color(190, 190, 96)
	},
	{
		classname = "cafe_au_lait",
		name = "Café au lait",
		description = "Moitié café, moitié lait, tout en douceur.",
		price = 150,
		hunger = 15,
		cup = Color(120, 170, 225),
		liquid = Color(176, 122, 76),
		edge = Color(204, 158, 112)
	},
	{
		classname = "cappuccino",
		name = "Cappuccino",
		description = "Un café coiffé d'une épaisse mousse de lait.",
		price = 200,
		hunger = 20,
		cup = Color(228, 120, 104),
		liquid = Color(248, 236, 216),
		edge = Color(168, 108, 62)
	},
	{
		classname = "chocolat_chaud",
		name = "Chocolat chaud",
		description = "Un chocolat onctueux qui réchauffe après l'aventure.",
		price = 250,
		hunger = 25,
		cup = Color(240, 200, 96),
		liquid = Color(92, 48, 28),
		edge = Color(142, 86, 54)
	},
	{
		classname = "lait_meumeu_chaud",
		name = "Lait Meumeu chaud",
		description = "Du lait d'Écrémeuh chauffé avec une cuillère de miel.",
		price = 300,
		hunger = 30,
		cup = Color(238, 160, 190),
		liquid = Color(252, 244, 226),
		edge = Color(240, 218, 176)
	}
}

CFG.UI = {
	title = "Café",
	npc_model = "models/aeris/animateur/za_patronne_cafe.mdl"
}

CFG.DrinksByClass = {}
Aeris.Items = Aeris.Items or {}

for _, tDrink in ipairs(CFG.Drinks) do
	CFG.DrinksByClass[tDrink.classname] = tDrink
	Aeris.Items[tDrink.classname] = {
		name = tDrink.name,
		description = tDrink.description,
		icon = "aeris/items/cafe/" .. tDrink.classname .. ".png",
		category = "food",
		rarity = 1,
		world = {
			model = CFG.CupModel,
			material = "models/debug/debugwhite",
			color = tDrink.cup,
			scale = 1,
			radius = 4
		},
		useType = "drink",
		useData = {
			hunger = tDrink.hunger
		}
	}
end

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Patronne du café",
	steps = {
		[1] = {
			texts = {
				"Bienvenue au café ! Ça sent bon, non ?",
				"Cafés, thé, chocolat… tout est préparé à la commande et servi bien chaud.",
				"Une boisson, et la faim s'en va un peu. Qu'est-ce que je te sers ?"
			},
			buttons = {
				{
					text = "Commander",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						timer.Simple(1.5, function()
							Aeris.Cafe:OpenInterface(eNPC)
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

