-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/footsteps/informations.lua
local tModule = {}

tModule["Name"] = "Footsteps"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/overrides.lua", realm = "sh"},
	{path = "shared/fly_locomotion.lua", realm = "sh"},
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/main.lua", realm = "sh"}
}

Aeris.Footsteps = Aeris.Footsteps or {}

return tModule

