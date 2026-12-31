-- oink.industries
-- lua source: lua/autorun/npcs_pack2_hoodiejeans.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 01 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 02 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_02_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 03 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 04 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_04_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 05 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_05_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_05_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 06 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_06_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_06_f", NPC )


local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 07 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_07_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 08 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_08_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_08_f", NPC )

local Category = "Smalls Civilian Pack 2 | Hoodie Jeans Male"

local NPC = {
	Name = "Male 09 Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_hoodiejeans_male_09_f", NPC )


-- Randomize Bodygroups Hoodie Male --

local smallsciviliansmodels_pack2_hoodiejeans = {
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_02_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_04_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_05_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_06_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_08_hoodiejeans_npc.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomHoodieJeansBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_hoodiejeans, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,6) );
			npc:SetBodygroup( 2, math.random(0,1) );
			npc:SetBodygroup( 3, math.random(0,9) );
			npc:SetBodygroup( 4, math.random(0,9) );
		end
end)
