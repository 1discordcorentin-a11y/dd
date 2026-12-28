-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galeking.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galeking"
POKEMON.name = "Galeking"
POKEMON.model = "models/aeris/pokemon/galeking/galeking.mdl"
POKEMON.description = "Il creuse des galeries à travers la pierre avec ses cornes d’acier pour trouver le fer qu’il apprécie."
POKEMON.tall = 2.1
POKEMON.weight = 360.0
POKEMON.hp = 135
POKEMON.type = {"steel", "rock"}
POKEMON.species = "Pokémon Armurfer"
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

