-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/leveling/informations.lua
local tModule = {}

tModule["Name"] = "Leveling"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "shared/functions.lua", realm = "sh" },
    { path = "shared/player.lua", realm = "sh" },
    { path = "server/sv_leveling.lua", realm = "sv" },
}

Aeris = Aeris or {}
Aeris.Leveling = Aeris.Leveling or {}

return tModule


