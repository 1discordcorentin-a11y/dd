-- oink.industries
-- lua source: lua/autorun/eric.lua
if SERVER then
	AddCSLuaFile()
end

player_manager.AddValidModel("Eric LaChappa", "models/models/konnie/eric/eric.mdl")
player_manager.AddValidHands( "Eric LaChappa", "models/weapons/arms/v_arms_eric.mdl", 0, "00000000" )

local Category = "Friday the 13th Game"

local function AddNPC( t, class )
	list.Set( "NPC", class or t.Class, t )
end

AddNPC( {
	Name = "Eric LaChappa",
	Class = "npc_citizen",
	Category = Category,
	Model = "models/models/konnie/eric/eric_f.mdl",
	KeyValues = { citizentype = CT_UNIQUE, SquadName = "F13EL" }
}, "npc_ericl_f" )
