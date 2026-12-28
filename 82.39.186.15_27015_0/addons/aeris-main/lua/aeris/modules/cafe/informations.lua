-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cafe/informations.lua
local tModule = {}

tModule["Name"] = "Café"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "client/cl_cup.lua", realm = "cl"}
}

Aeris.Cafe = Aeris.Cafe or {}

return tModule

