-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tips/informations.lua
local tModule = {}

tModule["Name"] = "Tips"
tModule["Author"] = "Aeris"

tModule["FilePriority"] = {
	{ path = "shared/config.lua", realm = "sh" },
}

Aeris.Tips = Aeris.Tips or {}
Aeris.Tips.Custom = Aeris.Tips.Custom or {}

return tModule

