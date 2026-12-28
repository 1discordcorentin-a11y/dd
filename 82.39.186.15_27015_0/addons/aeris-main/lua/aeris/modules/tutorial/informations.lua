-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tutorial/informations.lua
local tModule = {}

tModule["Name"] = "Tutorial"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
}

Aeris.Tutorial = Aeris.Tutorial or {}

return tModule

