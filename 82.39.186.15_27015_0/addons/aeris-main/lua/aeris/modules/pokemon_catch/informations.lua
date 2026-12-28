-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/informations.lua
local tModule = {}

tModule["Name"] = "Pokemon Catch"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "shared/deploy.lua", realm = "sh" },
    { path = "shared/team.lua", realm = "sh" },
    { path = "server/team.lua", realm = "sv" },
    { path = "server/main.lua", realm = "sv" },
    { path = "server/deploy.lua", realm = "sv" },
    { path = "server/faint.lua", realm = "sv" },
    { path = "client/team.lua", realm = "cl" },
    { path = "client/main.lua", realm = "cl" },
    { path = "client/hud.lua", realm = "cl" },
    { path = "client/deploy.lua", realm = "cl" },
}

Aeris.PokemonCatch = {}

return tModule
