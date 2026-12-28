-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tarinor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tarinor"
POKEMON.name = "Tarinor"
POKEMON.model = "models/aeris/pokemon/tarinor/tarinor.mdl"
POKEMON.description = "Face au danger, il se protège en augmentant son magnétisme et en attirant tout objet métallique."
POKEMON.tall = 1.0
POKEMON.weight = 97.0
POKEMON.hp = 115
POKEMON.type = "rock"
POKEMON.species = "Pokémon Boussole"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

