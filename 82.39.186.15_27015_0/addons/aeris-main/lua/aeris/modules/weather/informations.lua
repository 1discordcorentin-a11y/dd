-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/informations.lua
local tModule = {}

tModule["Name"] = "Weather"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "client/cl_main.lua", realm = "cl"}
}

Aeris.Weather = Aeris.Weather or {}

return tModule

