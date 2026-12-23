-- oink.industries
-- lua source: lua/autorun/bioshock.lua
if SERVER then
AddCSLuaFile()
end

player_manager.AddValidModel("BioShock - Robert", "models/models/konnie/bioshock/robert.mdl")
player_manager.AddValidHands( "BioShock - Robert", "models/weapons/arms/v_arms_robert.mdl", 0, "00000000" )
player_manager.AddValidModel("BioShock - Rosalind", "models/models/konnie/bioshock/rosalind.mdl")
player_manager.AddValidHands( "BioShock - Rosalind", "models/weapons/arms/v_arms_rosalind.mdl", 0, "00000000" )

local Category = "Bioshock"

local function AddNPC( t, class )
list.Set( "NPC", class or t.Class, t )
end

AddNPC( {
Name = "Robert",
Class = "npc_citizen",
Category = Category,
Model = "models/models/konnie/bioshock/robert.mdl",
KeyValues = { citizentype = CT_UNIQUE, SquadName = "robertnpc" }
}, "npc_robertnpc_f" )

AddNPC( {
Name = "Rosalind",
Class = "npc_citizen",
Category = Category,
Model = "models/models/konnie/bioshock/rosalind.mdl",
KeyValues = { citizentype = CT_UNIQUE, SquadName = "rosalindnpc" }
}, "npc_rosalindnpc_f" )
