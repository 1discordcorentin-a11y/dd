-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tattoo/shared/config.lua
Aeris.Tattoo.Config = Aeris.Tattoo.Config or {}

local CFG = Aeris.Tattoo.Config

CFG.NPCClass = "ent_aeris_npc_tattoo"
CFG.MaxDistance = 200

CFG.Prices = {
	add = 2500,
	remove = 1000
}

CFG.UI = {
	title = "Tatoueur",
	npc_model = AerisArenes.CITY and "models/aeris/animateur/eleve_tenebres_garcon.mdl" or "models/aeris/pnj/ouvrier/ouvrier.mdl"
}

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Tatoueur",
	blockCustomTrainer = true,
	steps = {
		[1] = {
			texts = {
				"Salut, installe-toi !",
				"Tatouages, cicatrices, peintures : tu choisis le motif, la couleur et l'endroit.",
				"Et si tu regrettes, je sais aussi les effacer."
			},
			buttons = {
				{
					text = "Ouvrir.",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						Aeris.Salon:Request(eNPC)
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

