-- oink.industries
-- lua source: lua/autorun/clowns.lua
player_manager.AddValidModel( "Clown",                     "models/winningrook/gtav/clowns/clown_000.mdl" )
list.Set( "PlayerOptionsModel",  "Clown",                     "models/winningrook/gtav/clowns/clown_000.mdl" ) 


--Add NPC
local Category = "Rookie's NPCs"

local NPC = { 	Name = "Clown Friendly", 
				Class = "npc_citizen",
				Model = "models/winningrook/gtav/clowns/clown_000.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "Clown_000Ally", NPC )

local Category = "Rookie's NPCs"

local NPC = { 	Name = "Clown Hostile", 
				Class = "npc_combine_s",
				Model = "models/winningrook/gtav/clowns/clown_000.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "Clown_000Hostile", NPC )

