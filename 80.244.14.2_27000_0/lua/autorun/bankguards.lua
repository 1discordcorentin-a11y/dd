-- oink.industries
-- lua source: lua/autorun/bankguards.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
    
end

-- Bank Guards

AddPlayerModel( "ASVP 1","models/player/BankGuard/male_01.mdl")
AddPlayerModel( "ASVP 2","models/player/BankGuard/male_02.mdl")
AddPlayerModel( "ASVP 3","models/player/BankGuard/male_03.mdl")
AddPlayerModel( "ASVP 4","models/player/BankGuard/male_04.mdl")
AddPlayerModel( "ASVP 5","models/player/BankGuard/male_05.mdl")
AddPlayerModel( "ASVP 6","models/player/BankGuard/male_06.mdl")
AddPlayerModel( "ASVP 7","models/player/BankGuard/male_07.mdl")
AddPlayerModel( "ASVP 8","models/player/BankGuard/male_08.mdl")
AddPlayerModel( "ASVP 9","models/player/BankGuard/male_09.mdl")

local Category = "Bank Guards"

local NPC = {	Name = "ASVP 1",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_01_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_1", NPC )

local NPC = {	Name = "ASVP 2",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_02_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_2", NPC )

local NPC = {	Name = "ASVP 3",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_03_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_3", NPC )

local NPC = {	Name = "ASVP 4",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_04_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_4", NPC )



local NPC = {	Name = "ASVP 5",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_05_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_5", NPC )

local NPC = {	Name = "ASVP 6",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_06_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_6", NPC )

local NPC = {	Name = "ASVP 7",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_07_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_7", NPC )

local NPC = {	Name = "ASVP 8",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_08_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_8", NPC )

local NPC = {	Name = "ASVP 9",
				Class = "npc_citizen",
				Model = "models/humans/BankGuard/male_09_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_9", NPC )

local NPC = {	Name = "ASVP 1 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_01_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_1_Hostile", NPC )

local NPC = {	Name = "ASVP 2 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_02_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_2_Hostile", NPC )

local NPC = {	Name = "ASVP 3 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_03_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_3_Hostile", NPC )

local NPC = {	Name = "ASVP 4 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_04_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_4_Hostile", NPC )



local NPC = {	Name = "ASVP 5 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_05_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_5_Hostile", NPC )

local NPC = {	Name = "ASVP 6 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_06_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_6_Hostile", NPC )

local NPC = {	Name = "ASVP 7 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_07_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_7_Hostile", NPC )

local NPC = {	Name = "ASVP 8 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_08_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_8_Hostile", NPC )

local NPC = {	Name = "ASVP 9 Hostile",
				Class = "npc_combine_s",
				Model = "models/humans/BankGuard/male_09_npc.mdl",
				Health = "150",
				KeyValues = { citizentype = 4 },
				Category = Category }

list.Set( "NPC", "npc_BankGuard_9_Hostile", NPC )
