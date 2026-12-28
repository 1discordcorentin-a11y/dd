-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miasmax.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miasmax"
POKEMON.name = "Miasmax"
POKEMON.model = "models/aeris/swsh/miasmax.mdl"
POKEMON.description = "Il étrangle ses ennemis avec son bras droit et les achève avec le gaz puant et empoisonné qu’il exhale par la bouche."
POKEMON.tall = 1.9
POKEMON.weight = 107.3
POKEMON.hp = 140
POKEMON.type = "poison"
POKEMON.species = "Pokémon Dépotoir"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

