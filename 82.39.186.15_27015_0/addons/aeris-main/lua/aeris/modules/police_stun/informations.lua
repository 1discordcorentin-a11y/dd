-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/informations.lua
local tModule = {}

tModule["Name"] = "PoliceStun"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/sh_main.lua", realm = "sh"},
}

Aeris.PoliceStun = Aeris.PoliceStun or {}

return tModule

