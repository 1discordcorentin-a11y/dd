-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/informations.lua
local tModule = {}

tModule["Name"]   = "Healer"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "server/main.lua", realm = "sv"},
	{path = "client/ik.lua", realm = "cl"},
	{path = "client/scene.lua", realm = "cl"},
	{path = "client/cinematic.lua", realm = "cl"},
	{path = "client/main.lua", realm = "cl"},
}

Aeris.Healer = {}

return tModule

