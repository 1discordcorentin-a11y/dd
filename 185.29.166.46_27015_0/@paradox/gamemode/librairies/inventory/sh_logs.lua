-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/sh_logs.lua
Paradox.Logs.Register("inventory.add", {
category = "Inventaire",
name = "Ajouts",
sentence = "{P} a reçu {S} × {S}"
})

Paradox.Logs.Register("inventory.remove", {
category = "Inventaire",
name = "Retraits",
sentence = "{P} a retiré {S} × {S}"
})

Paradox.Logs.Register("inventory.use", {
category = "Inventaire",
name = "Utilisations",
sentence = "{P} a utilisé {S} depuis son inventaire"
})

Paradox.Logs.Register("inventory.drop", {
category = "Inventaire",
name = "Dépôts au sol",
sentence = "{P} a lâché {S}"
})

