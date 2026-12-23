-- oink.industries
-- lua source: lua/autorun/darkwaterendo.lua
player_manager.AddValidModel( "Dark Water Endo AR", "models/dravenjv01/fnafar/fnafardarkwaterendopm.mdl" )
list.Set( "PlayerOptionsModel", "Dark Water Endo AR", "models/dravenjv01/fnafar/fnafardarkwaterendopm.mdl" )
player_manager.AddValidHands( "Dark Water Endo AR", "models/dravenjv01/fnafar/c_arms/darkwaterendoc_arms.mdl", 0, "main" )
local NPC = {	Name = "Friendly Dark Water Endo AR",
				Class = "npc_citizen",
				Model = "models/dravenjv01/fnafar/fnafardarkwaterendopm.mdl",
				Health = "200",
				KeyValues = { citizentype = 4 },
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "darkwaterendoar_friendly", NPC )


local NPC = {	Name = "Hostile Dark Water Endo AR",
				Class = "npc_combine",
				Model = "models/dravenjv01/fnafar/fnafardarkwaterendopm.mdl",
				Health = "200",
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "darkwaterendoar_hostile", NPC )

