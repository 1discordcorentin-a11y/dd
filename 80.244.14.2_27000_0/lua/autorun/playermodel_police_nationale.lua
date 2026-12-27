-- oink.industries
-- lua source: lua/autorun/playermodel_police_nationale.lua
local NPC = {	Name = "Agent POLICE 1",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_1.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear1", NPC )

local NPC = {	Name = "Agent POLICE 2",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_2.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear2", NPC )

local NPC = {	Name = "Agent POLICE 3",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_3.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear3", NPC )


local NPC = {	Name = "Agent POLICE 4",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_4.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear4", NPC )

local NPC = {	Name = "Agent POLICE 5",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_5.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear5", NPC )

local NPC = {	Name = "Agent POLICE 6",
                Class = "npc_citizen",
                Model = "models/fear/npc/portal/male_6.mdl",
                Health = "100",
                KeyValues = { citizentype = 4 },
		Weapons = { "weapon_smg1" },
                Category = "Police Nationale",
} 
list.Set( "NPC", "fear6", NPC )

list.Set( "PlayerOptionsModel", "Agent_POLICE1", "models/fear/player/portal/male_1.mdl" )
player_manager.AddValidModel( "Agent_POLICE1", "models/fear/player/portal/male_1.mdl" )

list.Set( "PlayerOptionsModel", "Agent_POLICE2", "models/fear/player/portal/male_2.mdl" )
player_manager.AddValidModel( "Agent_POLICE2", "models/fear/player/portal/male_2.mdl" )

list.Set( "PlayerOptionsModel", "Agent_POLICE3", "models/fear/player/portal/male_3.mdl" )
player_manager.AddValidModel( "Agent_POLICE3", "models/fear/player/portal/male_3.mdl" )

list.Set( "PlayerOptionsModel", "Agent_POLICE4", "models/fear/player/portal/male_4.mdl" )
player_manager.AddValidModel( "Agent_POLICE4", "models/fear/player/portal/male_4.mdl" )

list.Set( "PlayerOptionsModel", "Agent_POLICE5", "models/fear/player/portal/male_5.mdl" )
player_manager.AddValidModel( "Agent_POLICE5", "models/fear/player/portal/male_5.mdl" )

list.Set( "PlayerOptionsModel", "Agent_POLICE6", "models/fear/player/portal/male_6.mdl" )
player_manager.AddValidModel( "Agent_POLICE6", "models/fear/player/portal/male_6.mdl" )


