-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/groudon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "groudon"
POKEMON.name = "Groudon"
POKEMON.model = "models/aeris/pokemon/groudon/groudon.mdl"
POKEMON.description = "Il dormait dans le magma souterrain depuis sa lutte féroce contre Kyogre, il y a longtemps de cela."
POKEMON.tall = 3.5
POKEMON.weight = 950.0
POKEMON.hp = 150
POKEMON.type = "ground"
POKEMON.species = "Pokémon Continent"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

