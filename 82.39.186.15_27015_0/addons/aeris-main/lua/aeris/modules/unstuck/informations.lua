-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/unstuck/informations.lua
local tModule = {}

tModule["Name"] = "Unstuck"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Unstuck = Aeris.Unstuck or {}

return tModule

