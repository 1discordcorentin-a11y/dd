-- oink.industries
-- lua source: @paradox/gamemode/librairies/characters/sh_logs.lua
Paradox.Logs.Register("character.select", {
category = "Personnages",
name = "Chargement",
sentence = "{P} joue le personnage {S} (#{S})"
})

Paradox.Logs.Register("character.leave", {
category = "Personnages",
name = "Chargement",
sentence = "{P} a quitté son personnage #{S}"
})

Paradox.Logs.Register("character.name", {
category = "Personnages",
name = "Noms",
sentence = "{P} a changé de nom pour {S}"
})

Paradox.Logs.Register("character.money", {
category = "Argent",
name = "Solde",
sentence = "Le solde de {P} a changé de {S} (solde actuel {S})"
})

