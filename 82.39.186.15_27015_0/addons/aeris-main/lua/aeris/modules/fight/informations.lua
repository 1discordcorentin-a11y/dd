-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/informations.lua
local tModule = {}

tModule["Name"] = "Fight"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
    { path = "shared/config.lua", realm = "sh" },
    { path = "shared/sound.lua", realm = "sh" },
    { path = "shared/pokemon_animations.lua", realm = "sh" },
    { path = "shared/attacks/fight/blackleg_common.lua", realm = "sh" },
    { path = "shared/main.lua", realm = "sh" },
    { path = "shared/player.lua", realm = "sh" },
    { path = "shared/damage.lua", realm = "sh" },
    { path = "shared/type_chart.lua", realm = "sh" },
    { path = "shared/blur.lua", realm = "sh" },
    { path = "shared/stun.lua", realm = "sh" },
    { path = "shared/status_effects.lua", realm = "sh" },
    { path = "shared/helpers.lua", realm = "sh" },
    { path = "shared/spell_blockers.lua", realm = "sh" },
    { path = "shared/attack_debug.lua", realm = "sh" },
    { path = "shared/particles.lua", realm = "sh" },
    { path = "server/speed.lua", realm = "sv" },
    { path = "server/movements.lua", realm = "sv" },
    { path = "server/damage_pipeline.lua", realm = "sv" },
    { path = "server/derived_stats.lua", realm = "sv" },
}

Aeris.Fight = Aeris.Fight or {}

return tModule
