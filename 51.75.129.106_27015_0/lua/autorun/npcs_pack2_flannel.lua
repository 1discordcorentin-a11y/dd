-- oink.industries
-- lua source: lua/autorun/npcs_pack2_flannel.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 01 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_01_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 02 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_02_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 03 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_03_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 04 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_04_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 05 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_05_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_05_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 06 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_06_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_06_f", NPC )


local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 07 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_07_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_07_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 08 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_08_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_08_f", NPC )

local Category = "Smalls Civilian Pack 2 | Flannel Male"

local NPC = {
	Name = "Male 09 Flannel F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/male/flannel/male_09_flannel_npc.mdl",
	KeyValues = { citizentype = 4
},
	Category = Category,
	Health = "25",
	Weapons = { ""
},
}

list.Set( "NPC", "npc_flannel_male_09_f", NPC )


-- Randomize Bodygroups Flannel Male --

local smallsciviliansmodels_pack2_flannel = {
	"models/smalls_civilians/pack2/male/flannel/male_01_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_02_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_03_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_04_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_05_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_06_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_07_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_08_flannel_npc.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_09_flannel_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomFlannelBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_flannel, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,12) );
			npc:SetBodygroup( 2, math.random(0,7) );
			npc:SetBodygroup( 3, math.random(0,5) );
		end
end)
