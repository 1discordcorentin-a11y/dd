-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/settings/informations.lua
local tModule = {}

tModule["Name"] = "Settings"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "client/config.lua", realm = "cl"},
	{path = "client/ui.lua", realm = "cl"}
}

Aeris.Settings = Aeris.Settings or {}

return tModule

