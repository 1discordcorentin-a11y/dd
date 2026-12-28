-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meios.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meios"
POKEMON.name = "Méios"
POKEMON.model = "models/aeris/swsh/meios.mdl"
POKEMON.description = "Il possède deux cerveaux séparés qui le font parfois agir de façon totalement incohérente."
POKEMON.tall = 0.6
POKEMON.weight = 8.0
POKEMON.hp = 132
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Divisé"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

