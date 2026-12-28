-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carmadura.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carmadura"
POKEMON.name = "Carmadura"
POKEMON.model = "models/aeris/pokemon/carmadura/carmadura.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.5
POKEMON.weight = 85.0
POKEMON.hp = 142
POKEMON.type = {"fire", "psychic"}
POKEMON.species = "Feu Guerrier"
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

