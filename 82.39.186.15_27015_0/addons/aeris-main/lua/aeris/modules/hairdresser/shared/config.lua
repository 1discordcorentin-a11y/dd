-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hairdresser/shared/config.lua
Aeris.Hairdresser.Config = Aeris.Hairdresser.Config or {}

local CFG = Aeris.Hairdresser.Config

CFG.NPCClass = "ent_aeris_npc_hairdresser"
CFG.MaxDistance = 200

CFG.Prices = {
	style = 2000,
	color = 1000
}

CFG.UI = {
	title = "Coiffeur",
	npc_model = "models/aeris/pnj/employe/employe.mdl"
}

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = "Coiffeur",
	blockCustomTrainer = true,
	steps = {
		[1] = {
			texts = {
				"Bienvenue dans mon salon !",
				"Nouvelle coupe, nouvelle couleur, ou les deux : tout est possible ici.",
				"Alors, on rafraîchit tout ça ?"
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

