-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rivals/informations.lua
local tModule = {}

tModule["Name"] = "Rivals"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
}

Aeris.Rivals = Aeris.Rivals or {}

return tModule

