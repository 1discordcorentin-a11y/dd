-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/informations.lua
local tModule = {}

tModule["Name"] = "Restaurant"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "client/cl_mesh.lua", realm = "cl"}
}

Aeris.Restaurant = Aeris.Restaurant or {}

return tModule

