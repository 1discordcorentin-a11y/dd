-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/informations.lua
local tModule = {}

tModule["Name"] = "Maisons"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Houses = Aeris.Houses or {}

return tModule

