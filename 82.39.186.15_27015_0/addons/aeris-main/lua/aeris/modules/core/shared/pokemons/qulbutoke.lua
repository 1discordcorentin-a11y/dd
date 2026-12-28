-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/qulbutoke.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "qulbutoke"
POKEMON.name = "Qulbutoké"
POKEMON.model = "models/aeris/swsh/qulbutoke.mdl"
POKEMON.description = "Il cherche désespérément à cacher sa queue noire. Certains pensent qu’elle renferme un secret."
POKEMON.tall = 1.3
POKEMON.weight = 28.5
POKEMON.hp = 195
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Patient"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

