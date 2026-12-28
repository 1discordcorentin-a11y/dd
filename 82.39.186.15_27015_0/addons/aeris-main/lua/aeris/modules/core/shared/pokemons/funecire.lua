-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/funecire.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "funecire"
POKEMON.name = "Funécire"
POKEMON.model = "models/aeris/swsh/funecire.mdl"
POKEMON.description = "Sa flamme brûle en consumant l’énergie vitale des gens et des Pokémon."
POKEMON.tall = 0.3
POKEMON.weight = 3.1
POKEMON.hp = 125
POKEMON.type = {"ghost", "fire"}
POKEMON.species = "Pokémon Chandelle"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

