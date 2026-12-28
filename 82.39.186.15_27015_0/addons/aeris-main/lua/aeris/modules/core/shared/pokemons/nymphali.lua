-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nymphali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nymphali"
POKEMON.name = "Nymphali"
POKEMON.model = "models/aeris/swsh/nymphali.mdl"
POKEMON.description = "Pour arrêter le combat, il émet des ondes apaisantes avec ses rubans."
POKEMON.tall = 1.0
POKEMON.weight = 23.5
POKEMON.hp = 148
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Attachant"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

