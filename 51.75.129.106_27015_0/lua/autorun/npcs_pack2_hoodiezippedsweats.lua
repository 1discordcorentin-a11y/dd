-- oink.industries
-- lua source: lua/autorun/npcs_pack2_hoodiezippedsweats.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 01 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_01_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 02 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_02_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 03 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_03_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 04 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_04_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 06 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_06_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_06_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Sweats Female"

local NPC = {
	Name = "Female 07 Zipped Hoodie Sweats F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedsweats/female_07_hoodiezippedsweats_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_sweats_female_07_f", NPC )

-- Randomize Bodygroups --

local smallsciviliansmodels_pack2_tshirt_sweatpants = {
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_01_hoodiezippedsweats_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_02_hoodiezippedsweats_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_03_hoodiezippedsweats_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_04_hoodiezippedsweats_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_06_hoodiezippedsweats_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedsweats/female_07_hoodiezippedsweats_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomZippedSweatsBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_tshirt_sweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,5) );
			npc:SetBodygroup( 2, math.random(0,12) );
			npc:SetBodygroup( 3, math.random(0,7) );
		end
end)
