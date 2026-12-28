-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/informations.lua
local tModule = {}

tModule["Name"] = "Police"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"},
	{path = "server/sv_database.lua", realm = "sv"},
	{path = "server/sv_network.lua", realm = "sv"},
	{path = "client/cl_network.lua", realm = "cl"},
	{path = "client/cl_components.lua", realm = "cl"},
}

Aeris.Police = Aeris.Police or {}

return tModule

