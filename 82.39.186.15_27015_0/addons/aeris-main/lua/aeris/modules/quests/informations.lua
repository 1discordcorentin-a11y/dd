-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/informations.lua
Aeris.Quests = Aeris.Quests or {}
Aeris.Quests.Kinds = Aeris.Quests.Kinds or {}

return {
	Name = "Quests",
	Author = "Aeris",
	FilePriority = {
		{path = "shared/config.lua", realm = "sh"},
		{path = "shared/sh_main.lua", realm = "sh"},
		{path = "server/sv_save.lua", realm = "sv"},
		{path = "server/sv_main.lua", realm = "sv"},
		{path = "client/cl_main.lua", realm = "cl"},
		{path = "client/cl_fx.lua", realm = "cl"},
		{path = "client/cl_shapes.lua", realm = "cl"},
	},
}

