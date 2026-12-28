-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/safezones/informations.lua
local tModule = {}

tModule["Name"] = "Zones sûres"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.SafeZones = Aeris.SafeZones or {}

return tModule

