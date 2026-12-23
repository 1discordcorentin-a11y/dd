-- oink.industries
-- lua source: lua/autorun/medusååå_npcs.lua
local Category = "Friendly Smite Gods"

local NPC = { 	Name = "Medusa", 
				Class = "npc_citizen",
				Model = "models/aileri/medusa/medusa_rebel.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "npc_medusa", NPC )

local Category = "Hostile Smite Gods"

local NPC = { 	Name = "Medusa", 
				Class = "npc_combine_s",
				Model = "models/aileri/medusa/medusa_combine.mdl",
				Health = "100",
				Squadname = "PLAGUE",
				Numgrenades = "4",
                                Category = Category    }

list.Set( "NPC", "npc_medusa_enemy", NPC )






