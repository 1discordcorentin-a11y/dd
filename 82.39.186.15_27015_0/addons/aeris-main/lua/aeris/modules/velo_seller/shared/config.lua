-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/shared/config.lua
Aeris.VeloSeller.Config = Aeris.VeloSeller.Config or {}

local CFG = Aeris.VeloSeller.Config

CFG.NPCClass = "ent_aeris_npc_velo"
CFG.MaxDistance = 200

CFG.BikeSpawnDistance = 60
CFG.BikeCooldown = 2

CFG.Items = {
	{class = "rollers", vehicle = "rollers", price = 2500},
	{class = "bike_city", vehicle = "bike_city", price = 8000},
	{class = "bike", vehicle = "bike", price = 15000}
}

CFG.Vehicles = {
	bike = {
		label = "Motismart",
		need = "le Motismart",
		item = "bike",
		entity = "aeris_velo",
		canFloat = true,
		model = "models/aeris/velo/velo_motismart.mdl",
		defaultName = "Classique"
	},
	bike_city = {
		label = "Vélo de ville",
		need = "le vélo de ville",
		item = "bike_city",
		entity = "aeris_velo",
		canFloat = false,
		model = "models/aeris/velo/velo_pnj.mdl",
		defaultName = "Classique"
	},
	rollers = {
		label = "Rollers",
		need = "les rollers",
		item = "rollers",
		model = Aeris.Rollers.Config.Models.left,
		defaultName = "Classique"
	},
	[Aeris.Surf.Config.Vehicle] = {
		label = "Planche de surf",
		model = "models/hunter/blocks/cube025x025x025.mdl"
	}
}

for _, tBoard in ipairs(Aeris.Surf.Config.Boards) do
	CFG.Items[#CFG.Items + 1] = {
		class = tBoard.class,
		vehicle = Aeris.Surf.Config.Vehicle,
		price = Aeris.Surf.Config.Price
	}
end

CFG.VehicleOrder = {"bike", "bike_city", "rollers"}

CFG.Outfits = {
	male = "models/aeris/dresseur/homme/tenue/spw0000_cycle.mdl",
	female = "models/aeris/dresseur/femme/tenue/spw0000_cycle.mdl"
}

CFG.Skins = {
	{
		id = "motismart_bleu",
		vehicle = "bike",
		name = "Bleu",
		rarity = 1,
		price = 4000,
		color = Color(40, 110, 235),
		materials = {
			[0] = "aeris/velo/skins/motismart_bleu_ob0005_00_obja_col",
			[1] = "aeris/velo/skins/motismart_bleu_ob0005_00_objb_col"
		}
	},
	{
		id = "motismart_vert",
		vehicle = "bike",
		name = "Vert",
		rarity = 1,
		price = 4000,
		color = Color(55, 175, 75),
		materials = {
			[0] = "aeris/velo/skins/motismart_vert_ob0005_00_obja_col",
			[1] = "aeris/velo/skins/motismart_vert_ob0005_00_objb_col"
		}
	},
	{
		id = "motismart_violet",
		vehicle = "bike",
		name = "Violet",
		rarity = 2,
		price = 4000,
		color = Color(140, 70, 215),
		materials = {
			[0] = "aeris/velo/skins/motismart_violet_ob0005_00_obja_col",
			[1] = "aeris/velo/skins/motismart_violet_ob0005_00_objb_col"
		}
	},
	{
		id = "motismart_jaune",
		vehicle = "bike",
		name = "Jaune",
		rarity = 1,
		price = 4000,
		color = Color(245, 200, 30),
		materials = {
			[0] = "aeris/velo/skins/motismart_jaune_ob0005_00_obja_col",
			[1] = "aeris/velo/skins/motismart_jaune_ob0005_00_objb_col"
		}
	},
	{
		id = "motismart_noir",
		vehicle = "bike",
		name = "Noir",
		rarity = 2,
		price = 4000,
		color = Color(45, 45, 52),
		materials = {
			[0] = "aeris/velo/skins/motismart_noir_ob0005_00_obja_col",
			[1] = "aeris/velo/skins/motismart_noir_ob0005_00_objb_col"
		}
	},
	{
		id = "ville_rouge",
		vehicle = "bike_city",
		name = "Rouge",
		rarity = 1,
		price = 2500,
		color = Color(220, 50, 45),
		materials = {[0] = "aeris/velo/skins/ville_rouge_ob0019_00_obj_col"}
	},
	{
		id = "ville_vert",
		vehicle = "bike_city",
		name = "Vert",
		rarity = 1,
		price = 2500,
		color = Color(55, 175, 75),
		materials = {[0] = "aeris/velo/skins/ville_vert_ob0019_00_obj_col"}
	},
	{
		id = "ville_rose",
		vehicle = "bike_city",
		name = "Rose",
		rarity = 2,
		price = 2500,
		color = Color(240, 110, 175),
		materials = {[0] = "aeris/velo/skins/ville_rose_ob0019_00_obj_col"}
	},
	{
		id = "ville_orange",
		vehicle = "bike_city",
		name = "Orange",
		rarity = 1,
		price = 2500,
		color = Color(245, 135, 30),
		materials = {[0] = "aeris/velo/skins/ville_orange_ob0019_00_obj_col"}
	},
	{
		id = "ville_noir",
		vehicle = "bike_city",
		name = "Noir",
		rarity = 2,
		price = 2500,
		color = Color(45, 45, 52),
		materials = {[0] = "aeris/velo/skins/ville_noir_ob0019_00_obj_col"}
	},
	{
		id = "rollers_bleu",
		vehicle = "rollers",
		name = "Bleu",
		rarity = 1,
		price = 1500,
		color = Color(40, 110, 235),
		material = "aeris/rollers/skins/rollers_bleu_roller"
	},
	{
		id = "rollers_vert",
		vehicle = "rollers",
		name = "Vert",
		rarity = 1,
		price = 1500,
		color = Color(55, 175, 75),
		material = "aeris/rollers/skins/rollers_vert_roller"
	},
	{
		id = "rollers_violet",
		vehicle = "rollers",
		name = "Violet",
		rarity = 2,
		price = 1500,
		color = Color(140, 70, 215),
		material = "aeris/rollers/skins/rollers_violet_roller"
	},
	{
		id = "rollers_jaune",
		vehicle = "rollers",
		name = "Jaune",
		rarity = 1,
		price = 1500,
		color = Color(245, 200, 30),
		material = "aeris/rollers/skins/rollers_jaune_roller"
	},
	{
		id = "rollers_rose",
		vehicle = "rollers",
		name = "Rose",
		rarity = 2,
		price = 1500,
		color = Color(240, 110, 175),
		material = "aeris/rollers/skins/rollers_rose_roller"
	}
}

CFG.UI = {
	title = "Vendeur de vélos",
	npc_model = "models/aeris/animateur/concurrent_electrik.mdl",
	per_page = 6
}

CFG.Filters = {
	{id = "all", label = "Tous les articles"},
	{id = "bike", label = "Motismart"},
	{id = "bike_city", label = "Vélo de ville"},
	{id = "rollers", label = "Rollers"},
	{id = Aeris.Surf.Config.Vehicle, label = "Planches de surf"},
	{id = "owned", label = "Possédés"}
}

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Vendeur de vélos",
	steps = {
		[1] = {
			texts = {
				"Salut ! Envie de rouler plus vite ?",
				"Je vends des vélos, des rollers, des planches de surf, et des skins pour les personnaliser.",
				"Tu peux aussi changer le skin de ce que tu possèdes déjà, c'est gratuit."
			},
			buttons = {
				{
					text = "Ouvrir.",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						timer.Simple(1.5, function()
							Aeris.VeloSeller:OpenInterface(eNPC)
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

