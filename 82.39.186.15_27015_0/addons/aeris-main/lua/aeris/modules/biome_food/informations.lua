-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biome_food/informations.lua
local tModule = {}

tModule["Name"] = "BiomeFood"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.BiomeFood = Aeris.BiomeFood or {}

return tModule

