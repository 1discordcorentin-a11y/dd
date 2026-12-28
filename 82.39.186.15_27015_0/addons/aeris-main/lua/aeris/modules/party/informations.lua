-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/party/informations.lua
local tModule = {}

tModule["Name"] = "Party"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
}

Aeris.Party = Aeris.Party or {}

return tModule

