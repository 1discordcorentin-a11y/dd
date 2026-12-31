-- oink.industries
-- lua source: lua/autorun/npcs_pack2_parkasweats.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 01 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_01_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 02 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_02_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 03 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_03_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 04 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_04_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 06 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_06_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_06_f", NPC )

local Category = "Smalls Civilian Pack 2 | Parka Sweats Female"

local NPC = {
	Name = "Female 07 Parka Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/parkasweats/female_07_parkasweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_parka_jeans_female_07_f", NPC )

-- Randomize Bodygroups --

local smallsciviliansmodels_pack2_tshirt_sweatpants = {
	"models/smalls_civilians/pack2/female/parkasweats/female_01_parkasweats_npc.mdl",
	"models/smalls_civilians/pack2/female/parkasweats/female_02_parkasweats_npc.mdl",
	"models/smalls_civilians/pack2/female/parkasweats/female_03_parkasweats_npc.mdl",
	"models/smalls_civilians/pack2/female/parkasweats/female_04_parkasweats_npc.mdl",
	"models/smalls_civilians/pack2/female/parkasweats/female_06_parkasweats_npc.mdl",
	"models/smalls_civilians/pack2/female/parkasweats/female_07_parkasweats_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomParkaSweatsBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_tshirt_sweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,8) );
			npc:SetBodygroup( 2, math.random(0,8) );
			npc:SetBodygroup( 3, math.random(0,7) );
		end
end)
