-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/skilltree/informations.lua
local tModule = {}

tModule["Name"] = "Skilltree"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
}

Aeris.Skilltree = {}

return tModule
