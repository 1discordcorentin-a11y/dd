-- oink.industries
-- lua source: lua/autorun/flamethrowerendoar.lua
player_manager.AddValidModel( "Flamethrower Endo AR", "models/dravenjv01/fnafar/fnafarflamethrowerendopm.mdl" )
list.Set( "PlayerOptionsModel", "Flamethrower Endo AR", "models/dravenjv01/fnafar/fnafarflamethrowerendopm.mdl" )
player_manager.AddValidHands( "Flamethrower Endo AR", "models/dravenjv01/fnafar/c_arms/fnafarflamethrowerendo_arms.mdl", 0, "main" )
local NPC = {	Name = "Friendly Flamethrower Endo AR",
				Class = "npc_citizen",
				Model = "models/dravenjv01/fnafar/fnafarflamethrowerendopm.mdl",
				Health = "200",
				KeyValues = { citizentype = 4 },
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "flamethrowerendoar_friendly", NPC )


local NPC = {	Name = "Hostile Flamethrower Endo AR",
				Class = "npc_combine",
				Model = "models/dravenjv01/fnafar/fnafarflamethrowerendopm.mdl",
				Health = "200",
				Category = "FNAF AR : Special Delivery V2" }
list.Set( "NPC", "flamethrowerendoar_hostile", NPC )

