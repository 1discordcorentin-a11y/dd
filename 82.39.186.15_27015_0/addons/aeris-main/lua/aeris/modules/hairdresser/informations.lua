-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hairdresser/informations.lua
local tModule = {}

tModule["Name"] = "Coiffeur"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Hairdresser = Aeris.Hairdresser or {}

return tModule

