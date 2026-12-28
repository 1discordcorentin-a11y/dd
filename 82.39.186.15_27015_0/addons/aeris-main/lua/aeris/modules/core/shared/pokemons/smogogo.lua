-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/smogogo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "smogogo"
POKEMON.name = "Smogogo"
POKEMON.model = "models/aeris/swsh/smogogo.mdl"
POKEMON.description = "Il grandit en absorbant les gaz des détritus. Des triplés existent, bien qu’ils soient fort rares."
POKEMON.tall = 1.2
POKEMON.weight = 9.5
POKEMON.hp = 132
POKEMON.type = "poison"
POKEMON.species = "Pokémon Gaz Mortel"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

