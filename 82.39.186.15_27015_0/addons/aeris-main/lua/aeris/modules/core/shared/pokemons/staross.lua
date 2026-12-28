-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/staross.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "staross"
POKEMON.name = "Staross"
POKEMON.model = "models/aeris/pokemon/staross/staross.mdl"
POKEMON.description = "Un noyau rouge trône en son centre. Il envoie des signaux radio mystérieux vers le ciel nocturne."
POKEMON.tall = 1.1
POKEMON.weight = 80.0
POKEMON.hp = 130
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Pokémon Mystérieux"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

