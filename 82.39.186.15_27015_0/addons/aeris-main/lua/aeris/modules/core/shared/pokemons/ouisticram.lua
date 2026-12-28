-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ouisticram.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ouisticram"
POKEMON.name = "Ouisticram"
POKEMON.model = "models/aeris/pokemon/ouisticram/ouisticram.mdl"
POKEMON.description = "Il est très agile. Il fait toujours attention d’éteindre la flamme de sa queue avant de se coucher."
POKEMON.tall = 0.5
POKEMON.weight = 6.2
POKEMON.hp = 122
POKEMON.type = "fire"
POKEMON.species = "Pokémon Chimpanzé"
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

