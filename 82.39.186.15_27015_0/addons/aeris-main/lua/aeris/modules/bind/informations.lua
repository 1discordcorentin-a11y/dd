-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bind/informations.lua
local tModule = {}

tModule["Name"] = "Bind"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{ realm = "cl", path = "client/constants.lua" }
}

Aeris.Bind = {}

return tModule



