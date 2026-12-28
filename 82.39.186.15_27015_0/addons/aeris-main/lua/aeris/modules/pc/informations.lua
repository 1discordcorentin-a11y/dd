-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/informations.lua
local tModule = {}

tModule["Name"] = "PC"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "shared/functions.lua", realm = "sh" },
    { path = "server/pokemon_characters.lua", realm = "sv" },
    { path = "server/main.lua", realm = "sv" },
    { path = "client/main.lua", realm = "cl" },
    { path = "client/interface.lua", realm = "cl" },
}

Aeris.PC = Aeris.PC or {}

return tModule

