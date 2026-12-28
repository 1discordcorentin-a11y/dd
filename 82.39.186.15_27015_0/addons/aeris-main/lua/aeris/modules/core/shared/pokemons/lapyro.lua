-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lapyro.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lapyro"
POKEMON.name = "Lapyro"
POKEMON.model = "models/aeris/swsh/lapyro.mdl"
POKEMON.description = "Son pelage épais lui permet de mieux résister au froid et d’augmenter la température de ses capacités Feu."
POKEMON.tall = 0.6
POKEMON.weight = 9.0
POKEMON.hp = 132
POKEMON.type = "fire"
POKEMON.species = "Pokémon Lapin"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

