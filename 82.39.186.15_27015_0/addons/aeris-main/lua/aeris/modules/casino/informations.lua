-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/informations.lua
local tModule = {}

tModule["Name"] = "Casino"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"},
	{path = "shared/sh_rules.lua", realm = "sh"},
	{path = "server/sv_main.lua", realm = "sv"},
	{path = "client/cl_main.lua", realm = "cl"},
	{path = "client/cl_atlas.lua", realm = "cl"},
	{path = "client/cl_shapes.lua", realm = "cl"},
	{path = "client/cl_interface.lua", realm = "cl"}
}

Aeris.Casino = Aeris.Casino or {}

return tModule

