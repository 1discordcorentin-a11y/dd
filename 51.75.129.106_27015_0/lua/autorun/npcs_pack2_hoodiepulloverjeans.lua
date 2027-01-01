-- oink.industries
-- lua source: lua/autorun/npcs_pack2_hoodiepulloverjeans.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 01 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_01_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 02 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_02_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 03 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 04 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_04_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 06 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_06_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_06_f", NPC )

local Category = "Smalls Civilian Pack 2 | Pullover Hoodie Jeans Female"

local NPC = {
	Name = "Female 07 Pullover Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_07_hoodiepulloverjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_pullover_hoodie_female_07_f", NPC )

-- Randomize Bodygroups --

local smallsciviliansmodels_pack2_tshirt_sweatpants = {
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_01_hoodiepulloverjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_02_hoodiepulloverjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_04_hoodiepulloverjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_06_hoodiepulloverjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_07_hoodiepulloverjeans_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomPulloverHoodieBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_tshirt_sweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,5) );
			npc:SetBodygroup( 2, math.random(0,10) );
			npc:SetBodygroup( 3, math.random(0,10) );
		end
end)
