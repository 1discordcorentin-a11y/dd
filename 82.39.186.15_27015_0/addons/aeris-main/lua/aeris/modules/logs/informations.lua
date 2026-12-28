-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/logs/informations.lua
local tModule = {}

tModule["Name"] = "Logs"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "server/config.lua", realm = "sv"},
	{path = "server/main.lua", realm = "sv"},
	{path = "server/hooks.lua", realm = "sv"}
}

Aeris.Logs = {}

return tModule

