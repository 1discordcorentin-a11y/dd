-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ptyranidur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ptyranidur"
POKEMON.name = "Ptyranidur"
POKEMON.model = "models/aeris/pokemon/ptyranidur/ptyranidur.mdl"
POKEMON.description = "Ramené à la vie à partir d’un fossile, ce Pokémon très capricieux devient violent à la moindre contrariété."
POKEMON.tall = 0.8
POKEMON.weight = 26.0
POKEMON.hp = 129
POKEMON.type = {"rock", "dragon"}
POKEMON.species = "Pokémon Prince"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

