-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/autorun/__priavte_rooms_loader.lua
CLib.Require("include/wildcard")
CLib.Require("chat/addtext")
CLib.Require("table/remove")
CLib.Require("ents/trigger_shared")

CLib.IncludeWildcard(
	{ "private_rooms/init_*.lua", "private_rooms/*.lua", "private_rooms/features/*.lua" },
	{ absolute = true }
)

