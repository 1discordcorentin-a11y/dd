-- oink.industries
-- lua source: @paradox/gamemode/librairies/player/sh_logs.lua
Paradox.Logs.Register("player.chat", {
category = "Jeu",
name = "Chat",
sentence = "{P} a dit « {S} »"
})

Paradox.Logs.Register("player.connect", {
category = "Jeu",
name = "Connexions",
sentence = "{P} s'est connecté"
})

Paradox.Logs.Register("player.disconnect", {
category = "Jeu",
name = "Connexions",
sentence = "{P} s'est déconnecté ({S})"
})

Paradox.Logs.Register("player.loaded", {
category = "Jeu",
name = "Connexions",
sentence = "{P} a terminé son chargement"
})

Paradox.Logs.Register("player.spawn", {
category = "Jeu",
name = "Réapparitions",
sentence = "{P} est réapparu"
})

Paradox.Logs.Register("player.rename", {
category = "Jeu",
name = "Noms Steam",
sentence = "{P} a changé de nom Steam de {S} à {S}"
})

