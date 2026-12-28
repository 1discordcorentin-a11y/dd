-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/portage/informations.lua
local tModule = {}

tModule["Name"] = "Portage"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"}
}

Aeris.Portage = Aeris.Portage or {}

return tModule

