-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flamoutan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flamoutan"
POKEMON.name = "Flamoutan"
POKEMON.model = "models/aeris/pokemon/flamoutan/flamoutan.mdl"
POKEMON.description = "Il adore les aliments sucrés. Ils lui servent d’énergie pour alimenter le feu à l’intérieur de son corps."
POKEMON.tall = 1.0
POKEMON.weight = 28.0
POKEMON.hp = 138
POKEMON.type = "fire"
POKEMON.species = "Pokémon Braise"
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

