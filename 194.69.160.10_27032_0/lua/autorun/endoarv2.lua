-- oink.industries
-- lua source: lua/autorun/endoarv2.lua
player_manager.AddValidModel( "Endo AR V2", "models/dravenjv01/fnafar/fnafarendopmv2.mdl" )
list.Set( "PlayerOptionsModel", "Endo AR V2", "models/dravenjv01/fnafar/fnafarendopmv2.mdl" )
player_manager.AddValidHands( "Endo AR V2", "models/dravenjv01/fnafar/c_arms/endov2c_arms.mdl", 0, "main" )
local NPC = {	Name = "Friendly Endo AR V2",
				Class = "npc_citizen",
				Model = "models/dravenjv01/fnafar/fnafarendopmv2.mdl",
				Health = "200",
				KeyValues = { citizentype = 4 },
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "endoarv2_friendly", NPC )


local NPC = {	Name = "Hostile Endo AR V2",
				Class = "npc_combine",
				Model = "models/dravenjv01/fnafar/fnafarendopmv2.mdl",
				Health = "200",
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "endoarv2_hostile", NPC )

