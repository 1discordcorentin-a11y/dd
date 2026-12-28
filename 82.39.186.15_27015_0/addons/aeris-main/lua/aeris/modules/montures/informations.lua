-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/informations.lua
local tModule = {}

tModule["Name"] = "Montures"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"}
}

Aeris.Montures = Aeris.Montures or {}

return tModule

