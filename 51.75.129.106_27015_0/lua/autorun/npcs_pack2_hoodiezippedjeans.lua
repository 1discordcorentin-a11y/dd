-- oink.industries
-- lua source: lua/autorun/npcs_pack2_hoodiezippedjeans.lua
-- Friendly --

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 01 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_01_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_01_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 02 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_02_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 03 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_03_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_03_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 04 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_04_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_04_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 06 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_06_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_06_f", NPC )

local Category = "Smalls Civilian Pack 2 | Zipped Hoodie Jeans Female"

local NPC = {
	Name = "Female 07 Zipped Hoodie Jeans F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_07_hoodiezippedjeans_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipped_hoodie_jeans_female_07_f", NPC )

-- Randomize Bodygroups --

local smallsciviliansmodels_pack2_tshirt_sweatpants = {
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_01_hoodiezippedjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_03_hoodiezippedjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_04_hoodiezippedjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_06_hoodiezippedjeans_npc.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_07_hoodiezippedjeans_npc.mdl"
}

hook.Add( "PlayerSpawnedNPC", "RandomZippedJeansBodygroups", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack2_tshirt_sweatpants, npc:GetModel() ) then
			npc:SetBodygroup( 1, math.random(0,5) );
			npc:SetBodygroup( 2, math.random(0,9) );
			npc:SetBodygroup( 3, math.random(0,10) );
		end
end)
