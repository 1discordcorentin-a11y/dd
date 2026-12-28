-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/afk/informations.lua
local tModule = {}

tModule["Name"] = "Afk"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Afk = Aeris.Afk or {}

return tModule

