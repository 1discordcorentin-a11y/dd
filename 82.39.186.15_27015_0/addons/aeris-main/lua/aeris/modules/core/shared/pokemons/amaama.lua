-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amaama.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amaama"
POKEMON.name = "Ama-Ama"
POKEMON.model = "models/aeris/pokemon/amaama/amaama.mdl"
POKEMON.description = "Il est sorti d’une Ultra-Brèche. Il est composé de plusieurs petites entités qui s’assemblent pour n’en former qu’une seule."
POKEMON.tall = 5.5
POKEMON.weight = 820.0
POKEMON.hp = 130
POKEMON.type = {"rock", "steel"}
POKEMON.species = "Pokémon Muraille"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

