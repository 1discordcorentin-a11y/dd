-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lokhlass.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lokhlass"
POKEMON.name = "Lokhlass"
POKEMON.model = "models/aeris/swsh/lokhlass.mdl"
POKEMON.description = "Il aime naviguer en portant des humains et des Pokémon sur son dos. Il comprend le langage humain."
POKEMON.tall = 2.5
POKEMON.weight = 220.0
POKEMON.hp = 165
POKEMON.type = {"water", "ice"}
POKEMON.species = "Pokémon Transport"
POKEMON.defenses = {
    ["plant"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

