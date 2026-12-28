-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vigoroth.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vigoroth"
POKEMON.name = "Vigoroth"
POKEMON.model = "models/aeris/pokemon/vigoroth/vigoroth.mdl"
POKEMON.description = "Son cœur bat dix fois plus vite que la normale, c’est pourquoi il ne tient pas en place."
POKEMON.tall = 1.4
POKEMON.weight = 46.5
POKEMON.hp = 140
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Turbusinge"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

