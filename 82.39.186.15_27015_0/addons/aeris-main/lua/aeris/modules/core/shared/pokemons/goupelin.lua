-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/goupelin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "goupelin"
POKEMON.name = "Goupelin"
POKEMON.model = "models/aeris/pokemon/goupelin/goupelin.mdl"
POKEMON.description = "Peut prédire l’avenir s’il se concentre en fixant la flamme qui danse au bout de sa canne."
POKEMON.tall = 1.5
POKEMON.weight = 39.0
POKEMON.hp = 138
POKEMON.type = {"fire", "psychic"}
POKEMON.species = "Pokémon Renard"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["fairy"] = true,
    ["ice"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

