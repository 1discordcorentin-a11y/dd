-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/informations.lua
local tModule = {}

tModule["Name"] = "Seats"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Seats = Aeris.Seats or {}

return tModule

