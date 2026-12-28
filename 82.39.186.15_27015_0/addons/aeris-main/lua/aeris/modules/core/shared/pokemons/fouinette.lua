-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fouinette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fouinette"
POKEMON.name = "Fouinette"
POKEMON.model = "models/aeris/pokemon/fouinette/fouinette.mdl"
POKEMON.description = "Ce Pokémon très nerveux prend appui sur sa queue pour observer ses alentours."
POKEMON.tall = 0.8
POKEMON.weight = 6.0
POKEMON.hp = 118
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Espion"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

