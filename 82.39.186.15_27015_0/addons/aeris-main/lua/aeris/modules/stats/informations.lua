-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/informations.lua
local tModule = {}

tModule["Name"] = "Stats"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "shared/functions.lua", realm = "sh" },
    { path = "shared/player.lua", realm = "sh" },
    { path = "shared/combat.lua", realm = "sh" },
    { path = "server/sv_main.lua", realm = "sv" },
    { path = "client/cl_main.lua", realm = "cl" },
    { path = "client/cl_interface.lua", realm = "cl" },
}

Aeris = Aeris or {}
Aeris.Stats = Aeris.Stats or {}

return tModule

