-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/slavic_father_pm-npc.lua
player_manager.AddValidModel( "Grigopnik", "models/Majka/Half-Life_2/Slavic_Father_PM.mdl" )
player_manager.AddValidHands( "Grigopnik", "models/Majka/Half-Life_2/Slavic_Father_c_arms.mdl", 0, "00000000" )


local Category = "Grigopnik"

local NPC = {	Name = "Slavic Father - Ally",
				Class = "npc_citizen",
				Model = "models/Majka/Half-Life_2/Slavic_Father_ally.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
				Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun" },
				Category = Category }
				

list.Set( "NPC", "Slavic_Father_Ally", NPC )


local Category = "Grigopnik"

local NPC = {	Name = "Slavic Father - Enemy",
				Class = "npc_combine_s",
				Model = "models/Majka/Half-Life_2/Slavic_Father_enemy.mdl",
				Health = "100",
				Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun" },
				Category = Category }

list.Set( "NPC", "Slavic_Father_Enemy", NPC )
