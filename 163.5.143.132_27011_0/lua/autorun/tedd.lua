-- oink.industries
-- lua source: lua/autorun/tedd.lua
player_manager.AddValidModel( "T.E.D.D", 				"models/error/tedd/tedd_pm.mdl" )
list.Set( "PlayerOptionsModel",  "T.E.D.D",				"models/error/tedd/tedd_pm.mdl" )
player_manager.AddValidHands( "T.E.D.D", "models/error/tedd/tedd_arms.mdl", 0, "00000000" )

local Category = "T.E.D.D"

local NPC = {	Name = "T.E.D.D - Good",
				Class = "npc_citizen",
				Model = 
"models/error/tedd/tedd_npc.mdl",
				Health = "250",
				KeyValues = { citizentype = 4 },
				Category = Category }
list.Set( "NPC", "tedd_good", NPC )


local NPC = {	Name = "T.E.D.D - Bad",
				Class = "npc_combine_s",
				Model = 
"models/error/tedd/tedd_npc_combine.mdl",
				Health = "250",
				Category = Category }
list.Set( "NPC", "tedd_bad", NPC )
