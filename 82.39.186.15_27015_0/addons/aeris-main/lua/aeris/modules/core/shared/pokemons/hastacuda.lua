-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hastacuda.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hastacuda"
POKEMON.name = "Hastacuda"
POKEMON.model = "models/aeris/swsh/hastacuda.mdl"
POKEMON.description = "Sa mâchoire pointue comme une lance est aussi dure que l’acier, et sa chair serait, contre toute attente, succulente."
POKEMON.tall = 1.3
POKEMON.weight = 30.0
POKEMON.hp = 130
POKEMON.type = "water"
POKEMON.species = "Pokémon Transperceur"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

