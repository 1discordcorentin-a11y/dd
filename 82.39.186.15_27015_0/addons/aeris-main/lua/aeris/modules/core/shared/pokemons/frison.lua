-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/frison.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "frison"
POKEMON.name = "Frison"
POKEMON.model = "models/aeris/pokemon/frison/frison.mdl"
POKEMON.description = "Son pelage fourni absorbe les chocs et lui permet d’asséner sans broncher le plus violent des coups de tête."
POKEMON.tall = 1.6
POKEMON.weight = 94.6
POKEMON.hp = 148
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Coup d’Bœuf"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

