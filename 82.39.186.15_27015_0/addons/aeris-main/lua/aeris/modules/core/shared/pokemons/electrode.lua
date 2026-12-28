-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/electrode.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "electrode"
POKEMON.name = "Électrode"
POKEMON.model = "models/aeris/pokemon/electrode/electrode.mdl"
POKEMON.description = "Il se laisse porter par les vents lorsque son corps est gonflé d’électricité à en éclater."
POKEMON.tall = 1.2
POKEMON.weight = 66.6
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Balle"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

