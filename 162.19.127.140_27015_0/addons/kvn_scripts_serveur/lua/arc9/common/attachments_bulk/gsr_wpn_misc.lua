-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/arc9/common/attachments_bulk/gsr_wpn_misc.lua
local ATT = {}









local sharedcode = {
	Description = "This is unlocalized!",
	SortOrder = 0,
	MenuCategory = "ARC9 - CSGO Attachments",
	Free = true,
}



ATT = {}

ATT.PrintName = "Grenade Fuse (3 Seconds)"

ATT.FuseTimer = 3

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_nade_timer.png", "mips smooth")
ATT.Category = "go_nade_type"

ARC9.LoadAttachment(ATT, "csgo_nade_timer")

