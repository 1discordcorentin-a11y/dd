-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surnom/informations.lua
local tModule = {}

tModule["Name"] = "Surnom"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Surnom = Aeris.Surnom or {}

return tModule

