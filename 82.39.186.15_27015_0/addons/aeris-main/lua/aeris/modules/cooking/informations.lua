-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cooking/informations.lua
local tModule = {}

tModule["Name"] = "Cooking"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Cooking = Aeris.Cooking or {}

return tModule

