-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charibari.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charibari"
POKEMON.name = "Charibari"
POKEMON.model = "models/aeris/swsh/charibari.mdl"
POKEMON.description = "Ce Pokémon est assez costaud pour porter des charges de cinq tonnes sans problème. Il utilise sa trompe pour creuser le sol."
POKEMON.tall = 1.2
POKEMON.weight = 100.0
POKEMON.hp = 136
POKEMON.type = "steel"
POKEMON.species = "Pokémon Pachycuivre"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

