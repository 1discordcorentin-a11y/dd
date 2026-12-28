-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/farm/informations.lua
local tModule = {}

tModule["Name"] = "Farm"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
}

Aeris.Farm = {}

return tModule

