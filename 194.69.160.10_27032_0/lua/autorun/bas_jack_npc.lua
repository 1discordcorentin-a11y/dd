-- oink.industries
-- lua source: lua/autorun/bas_jack_npc.lua
local Category = "Bioshock - Jack"

local NPC = { 	Name = "Jack - Burial At Sea (Enemy)", 
				Class = "npc_combine_s",
				Model = "models/player/RatedR4Ryan/NPCs/BAS_Jack_enemy_npc.mdl",
				Health = "700",
				Weapons = { "weapon_shotgun" },
                                Category = Category    }

list.Set( "NPC", "Jack_BAS_Enemy", NPC )

local NPC = { 	Name = "Jack - Burial At Sea (Friendly)", 
				Class = "npc_citizen",
				Model = "models/player/RatedR4Ryan/NPCs/BAS_Jack_friendly_npc.mdl",
				Health = "700",
				Weapons = { "weapon_shotgun" },
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "Jack_BAS_Friendly", NPC )


