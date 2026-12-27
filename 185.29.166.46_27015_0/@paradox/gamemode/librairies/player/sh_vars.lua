-- oink.industries
-- lua source: @paradox/gamemode/librairies/player/sh_vars.lua













Paradox.RegisterPlayerVar("charID", Paradox.Types.INT, {
nullable = false,
defaultValue = 0,
globalShare = true,
onChanged = function(ply, id, oldID)
Paradox.Character.OnSelectionChanged(ply, id, oldID)
end,
})

Paradox.RegisterPlayerVar("XP", Paradox.Types.INT, {
nullable = false,
defaultValue = 0,
globalShare = false,
saveSQL = { date = "20261116", type = "INT DEFAULT 0" },
})

Paradox.RegisterPlayerVar("level", Paradox.Types.INT, {
onChanged = function(ply, level)
hook.Run("Paradox:LevelChanged", ply, level)
end,
nullable = false,
defaultValue = 1,
globalShare = Paradox.Config ~= nil and Paradox.Config.PublicPlayerLevel == true,
saveSQL = { date = "20261116", type = "INT DEFAULT 1" },
})

