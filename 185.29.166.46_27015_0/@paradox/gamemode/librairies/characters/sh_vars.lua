-- oink.industries
-- lua source: @paradox/gamemode/librairies/characters/sh_vars.lua





















Paradox.RegisterCharacterVar("name", Paradox.Types.STRING, {
onChanged = function(character, name)
hook.Run("Paradox:CharacterNameChanged", character, name)
end,
nullable = false,
defaultValue = "",
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = "20261115" },
})

Paradox.RegisterCharacterVar("model", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = "20261115" },
})

Paradox.RegisterCharacterVar("job", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = "20261115" },
})

Paradox.RegisterCharacterVar("bodygroup", Paradox.Types.TABLE, {
nullable = false,
defaultValue = {},
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = {
date = "20261115",
encode = util.TableToJSON,
decode = util.JSONToTable,
},
})

Paradox.RegisterCharacterVar("money", Paradox.Types.INT, {
onChanged = function(character, amount, previous)
hook.Run("Paradox:CharacterMoneyChanged", character, amount, previous)
end,
nullable = false,
defaultValue = 0,
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = { date = "20261117", type = "INT DEFAULT 0" },
})

