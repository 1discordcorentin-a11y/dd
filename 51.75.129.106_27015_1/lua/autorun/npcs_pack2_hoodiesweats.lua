-- oink.industries
-- lua source: lua/autorun/npcs_pack2_hoodiesweats.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 01 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 02 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_02_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 03 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_03_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 04 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 05 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_05_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_05_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 06 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_06_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_06_f", NPC )


local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 07 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_07_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_07_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 08 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_08_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Sweatpants Male"

local NPC = {
	Name = "Male 09 Hoodie Sweatpants F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_09_hoodiesweatpants_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiesweatpants_male_09_f", NPC )


-- Randomize Bodygroups Sweats Male --

local smallsciviliansmodels_pack2_hoodiesweatpants = {
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_02_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_03_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_05_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_06_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_07_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_09_hoodiesweatpants_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomHoodieSweatpantsBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_hoodiesweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,6) );
			npc:SetBodygroup( 2, math.random(0,1) );
			npc:SetBodygroup( 3, math.random(0,3) );
			npc:SetBodygroup( 4, math.random(0,8) );
		end
end)
