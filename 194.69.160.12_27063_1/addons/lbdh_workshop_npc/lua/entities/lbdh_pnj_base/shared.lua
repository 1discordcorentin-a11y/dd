-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/entities/lbdh_pnj_base/shared.lua
--[[ Base commune aux quatre PNJ d'accueil (lbdh_workshop_npc, lbdh_discord_npc, lbdh_reglement_npc,
     lbdh_specialites_npc). Chaque PNJ ne garde que son nom, son modèle et son genre (ENT.Genre : clé de
     LBDH_PNJ.Genres, lua/lbdh_workshop_npc/shared/10_config.lua). Cette base n'apparaît pas dans le menu d'apparition. ]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.Spawnable = false
ENT.Category = "LBDH NPC"

