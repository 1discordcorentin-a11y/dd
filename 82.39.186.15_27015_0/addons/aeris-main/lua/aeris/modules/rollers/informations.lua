-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/informations.lua
local tModule = {}

tModule["Name"] = "Rollers"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Rollers = Aeris.Rollers or {}

return tModule

