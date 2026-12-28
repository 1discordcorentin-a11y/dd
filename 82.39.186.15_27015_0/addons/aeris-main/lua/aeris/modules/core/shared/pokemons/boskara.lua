-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/boskara.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "boskara"
POKEMON.name = "Boskara"
POKEMON.model = "models/aeris/pokemon/boskara/boskara.mdl"
POKEMON.description = "Il sait d’instinct où trouver une source d’eau pure. Il y transporte d’autres Pokémon sur son dos."
POKEMON.tall = 1.1
POKEMON.weight = 97.0
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Bosquet"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

