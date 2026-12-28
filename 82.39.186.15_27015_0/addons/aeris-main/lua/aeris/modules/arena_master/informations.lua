-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/arena_master/informations.lua
local tModule = {}

tModule["Name"] = "Arena Master"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "client/main.lua", realm = "cl"}
}

Aeris.ArenaMaster = {}

return tModule

