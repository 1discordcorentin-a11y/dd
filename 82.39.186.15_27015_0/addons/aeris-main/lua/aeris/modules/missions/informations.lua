-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/missions/informations.lua
local tModule = {}

tModule["Name"] = "Missions"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
}

Aeris.Missions = Aeris.Missions or {}

return tModule

