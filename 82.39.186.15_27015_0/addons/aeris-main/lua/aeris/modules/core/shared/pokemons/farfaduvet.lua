-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/farfaduvet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "farfaduvet"
POKEMON.name = "Farfaduvet"
POKEMON.model = "models/aeris/swsh/farfaduvet.mdl"
POKEMON.description = "Il se faufile comme le vent par les espaces les plus étroits, en laissant une touffe de poils blancs."
POKEMON.tall = 0.7
POKEMON.weight = 6.6
POKEMON.hp = 130
POKEMON.type = {"plant", "fairy"}
POKEMON.species = "Pokémon Vole Vent"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

