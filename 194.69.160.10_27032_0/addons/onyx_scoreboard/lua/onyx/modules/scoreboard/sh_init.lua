-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/sh_init.lua
-- by p1ng :D

onyx:Addon('scoreboard', {
    color = Color(65, 162, 211),
    author = 'tochnonement',
    version = '1.1.0',
    licensee = '76561198111699194'
})

-- Rank display name max length (uniqueID stays shorter).
onyx.scoreboard.RANK_NAME_MAX = 32
onyx.scoreboard.RANK_ID_MAX = 24

----------------------------------------------------------------

onyx.Include('sv_sql.lua')
onyx.IncludeFolder('onyx/modules/scoreboard/languages/')
onyx.IncludeFolder('onyx/modules/scoreboard/core/', true)
onyx.IncludeFolder('onyx/modules/scoreboard/cfg/', true)
onyx.IncludeFolder('onyx/modules/scoreboard/ui/')

onyx.scoreboard:Print('Finished loading.')
