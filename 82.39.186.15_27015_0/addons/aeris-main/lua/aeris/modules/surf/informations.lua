-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/informations.lua
Aeris.Surf = Aeris.Surf or {}

return {
	Name = "Surf",
	Author = "Aeris",
	FilePriority = {
		{path = "shared/config.lua", realm = "sh"},
		{path = "shared/sh_main.lua", realm = "sh"},
		{path = "client/cl_board.lua", realm = "cl"},
		{path = "client/cl_effects.lua", realm = "cl"},
	},
}

