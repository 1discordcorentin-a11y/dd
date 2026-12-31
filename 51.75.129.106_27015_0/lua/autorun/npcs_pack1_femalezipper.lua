-- oink.industries
-- lua source: lua/autorun/npcs_pack1_femalezipper.lua
-- Female Zipper Friendly


local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 01 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_01_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_01_f", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 02 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_02_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_02_f", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 03 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_03_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_03_f", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 04 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_04_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_04_f", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 06 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_06_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_06_f", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 07 Zipper Jacket F",
	Class = "npc_citizen",
	Model = "models/smalls_civilians/pack1/zipper_female_07_f_npc.mdl",
	KeyValues = { citizentype = 4 },
	Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_07_f", NPC )

--[[
-- Female Zipper Hostile


local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 01 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_01_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_01_e", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 02 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_02_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_02_e", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 03 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_03_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_03_e", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 04 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_04_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_04_e", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 06 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_06_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_06_e", NPC )

local Category = "Smalls Civilian Pack 1"

local NPC = {
	Name = "Female 07 Zipper Jacket E",
	Class = "npc_combine_s",
	Model = "models/smalls_civilians/pack1/zipper_female_07_e_npc.mdl",
		Category = Category,
	Health = "25",
	Weapons = { "" },
}

list.Set( "NPC", "npc_zipperjacket_female_07_e", NPC )
--]]

-- Randomize Bodygroups Zipper Female


local smallsciviliansmodels_pack1_zipper = { "models/smalls_civilians/pack1/zipper_female_01_f_npc.mdl",
						"models/smalls_civilians/pack1/zipper_female_02_f_npc.mdl",
						"models/smalls_civilians/pack1/zipper_female_03_f_npc.mdl",
						"models/smalls_civilians/pack1/zipper_female_04_f_npc.mdl",
						"models/smalls_civilians/pack1/zipper_female_06_f_npc.mdl",
						"models/smalls_civilians/pack1/zipper_female_07_f_npc.mdl"
}

--[[
hook.Add( "PlayerSpawnedNPC", "RandomSkin", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack1_zipper, npc:GetModel() ) then npc:SetSkin( math.random(1,2) );
		end
end)
--]]

hook.Add( "PlayerSpawnedNPC", "RandomZipperBodygroup", function(ply,npc)
		if table.HasValue( smallsciviliansmodels_pack1_zipper, npc:GetModel() ) then npc:SetBodygroup( 1, math.random(0,4) );
		npc:SetBodygroup( 2, math.random(0,7) );
		npc:SetBodygroup( 3, math.random(0,9) );
		end
end)

