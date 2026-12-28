-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/devlog/informations.lua
local tModule = {}

tModule["Name"] = "Devlog"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
}

Aeris.Devlog = Aeris.Devlog or {}

return tModule

