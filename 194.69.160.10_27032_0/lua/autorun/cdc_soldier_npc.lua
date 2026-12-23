-- oink.industries
-- lua source: lua/autorun/cdc_soldier_npc.lua
local NPC =
{
	Name = "Friendly COD BO2 CDC",
	Class = "npc_citizen",
	KeyValues =
	{
		citizentype = 4
	},
	Model = "models/npc/cdc_soldier_npc_friendly.mdl",
	Health = "200",
	Category = "Call Of Duty Black Ops 2 CDC"
}
list.Set( "NPC", "npc_fcobo2cdc", NPC )
//
local NPC =
{
	Name = "Hostile COD BO2 CDC",
	Class = "npc_combine_s",
	Model = "models/npc/cdc_soldier_npc_hostile.mdl",
	Health = "200",
	Category = "Call Of Duty Black Ops 2 CDC"
}
list.Set( "NPC", "npc_hcobo2cdc", NPC )
//
