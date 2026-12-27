-- oink.industries
-- lua source: @paradox/gamemode/librairies/gameplay_behavior/sh_logs.lua
Paradox.Logs.Register(Paradox.Logs.Combat, {
category = "Combat",
name = "Échanges de tirs",
sentence = "{P} a infligé {S} dégâts avec {S} à {P}, qui lui a infligé {S} dégâts avec {S}"
})

Paradox.Logs.Register("combat.kill", {
category = "Combat",
name = "Morts",
sentence = "{P} a tué {P} avec {S}"
})

Paradox.Logs.Register("combat.death", {
category = "Combat",
name = "Morts",
sentence = "{P} est mort ({S})"
})

