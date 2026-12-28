-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/limagma.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "limagma"
POKEMON.name = "Limagma"
POKEMON.model = "models/aeris/pokemon/limagma/limagma.mdl"
POKEMON.description = "Son corps est fait de magma. S’il cesse de bouger, il refroidit et durcit."
POKEMON.tall = 0.7
POKEMON.weight = 35.0
POKEMON.hp = 120
POKEMON.type = "fire"
POKEMON.species = "Pokémon Lave"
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

