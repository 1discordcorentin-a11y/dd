-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ursaring.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ursaring"
POKEMON.name = "Ursaring"
POKEMON.model = "models/aeris/pokemon/ursaring/ursaring.mdl"
POKEMON.description = "Il marque de ses griffes les arbres de son territoire qui portent des Baies ou des fruits."
POKEMON.tall = 1.8
POKEMON.weight = 125.8
POKEMON.hp = 145
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Hibernant"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

