-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pyrobut.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pyrobut"
POKEMON.name = "Pyrobut"
POKEMON.model = "models/aeris/swsh/pyrobut.mdl"
POKEMON.description = "Il drible avec des pierres pour en faire des ballons enflammés, avant de tirer sur ses adversaires pour les brûler."
POKEMON.tall = 1.4
POKEMON.weight = 33.0
POKEMON.hp = 140
POKEMON.type = "fire"
POKEMON.species = "Pokémon Buteur"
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

