-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/thirdperson/informations.lua
local tModule = {}

tModule["Name"] = "Third Person"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{path = "client/config.lua", realm = "cl"}
}

Aeris.ThirdPerson = Aeris.ThirdPerson or {}

return tModule
