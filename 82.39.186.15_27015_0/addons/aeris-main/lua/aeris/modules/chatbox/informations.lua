-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/informations.lua
local tModule = {}

tModule["Name"] = "Chatbox"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "client/cl_interface.lua", realm = "cl" },
    { path = "shared/sh_network.lua", realm = "sh" },
    { path = "server/sv_functions.lua", realm = "sv" },
}

Aeris.Chatbox = Aeris.Chatbox or {}

return tModule

