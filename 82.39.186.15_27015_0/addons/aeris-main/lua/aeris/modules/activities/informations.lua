-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/activities/informations.lua
local tModule = {}

tModule["Name"] = "Activities"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Activities = Aeris.Activities or {}

return tModule

