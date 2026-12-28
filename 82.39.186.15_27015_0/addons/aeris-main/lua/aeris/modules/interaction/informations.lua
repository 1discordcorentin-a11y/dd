-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/informations.lua
local tModule = {}

tModule["Name"]   = "Interaction"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua",         realm = "sh" },
    { path = "server/main.lua",           realm = "sv" },
    { path = "client/interface.lua",      realm = "cl" },
    { path = "client/main.lua",           realm = "cl" },
    { path = "client/nick_override.lua",  realm = "cl" },
}

Aeris.Interaction = {}

return tModule

