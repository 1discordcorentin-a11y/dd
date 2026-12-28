-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/itemspawner/informations.lua
local tModule = {}

tModule["Name"] = "ItemSpawner"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.ItemSpawner = Aeris.ItemSpawner or {}

return tModule

