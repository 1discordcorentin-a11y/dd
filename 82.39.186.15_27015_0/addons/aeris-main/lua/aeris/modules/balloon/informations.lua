-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/informations.lua
local tModule = {}

tModule["Name"] = "Montgolfière"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{path = "shared/config.lua", realm = "sh"}
}

Aeris.Balloon = Aeris.Balloon or {}

return tModule

