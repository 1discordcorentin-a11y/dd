-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cocotine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cocotine"
POKEMON.name = "Cocotine"
POKEMON.model = "models/aeris/swsh/cocotine.mdl"
POKEMON.description = "Ce Pokémon est capable d’émettre toutes sortes d’odeurs pour incommoder son adversaire et augmenter ses chances de gagner."
POKEMON.tall = 0.8
POKEMON.weight = 15.5
POKEMON.hp = 150
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Parfum"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

