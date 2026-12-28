-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/informations.lua
local tModule = {}

tModule["Name"] = "Shop"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"},
	{path = "shared/functions.lua", realm = "sh"},
	{path = "client/cl_ui.lua", realm = "cl"}
}

Aeris.Shop = {}

return tModule

