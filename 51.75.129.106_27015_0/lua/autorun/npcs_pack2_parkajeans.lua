-- oink.industries
-- lua source: lua/autorun/npcs_pack2_parkajeans.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 01 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_01_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 02 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_02_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 03 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_03_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 04 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_04_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 06 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_06_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_06_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Jeans Female"

local NPC = {
	Name = "Female 07 Parka Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkajeans/female_07_parkajeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_07_f", NPC )

-- Randomize Bodygroups --

local smallsciviliansmodels_pack2_tshirt_sweatpants = {
	"models/smalls_civilians/pack2/female/parkajeans/female_01_parkajeans_npc.mdl",
	"models/smalls_civilians/pack2/female/parkajeans/female_02_parkajeans_npc.mdl",
	"models/smalls_civilians/pack2/female/parkajeans/female_03_parkajeans_npc.mdl",
	"models/smalls_civilians/pack2/female/parkajeans/female_04_parkajeans_npc.mdl",
	"models/smalls_civilians/pack2/female/parkajeans/female_06_parkajeans_npc.mdl",
	"models/smalls_civilians/pack2/female/parkajeans/female_07_parkajeans_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomParkaJeansBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_tshirt_sweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,8) );
			npc:SetBodygroup( 2, math.random(0,9) );
			npc:SetBodygroup( 3, math.random(0,6) );
		end
end)
