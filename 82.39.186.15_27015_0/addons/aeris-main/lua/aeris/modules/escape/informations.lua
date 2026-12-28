-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/informations.lua
local tModule = {}

tModule["Name"] = "Escape Menu"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "client/layout.lua", realm = "cl"},
	{path = "client/character.lua", realm = "cl"},
	{path = "client/scene.lua", realm = "cl"}
}

Aeris.Escape = {}

return tModule

