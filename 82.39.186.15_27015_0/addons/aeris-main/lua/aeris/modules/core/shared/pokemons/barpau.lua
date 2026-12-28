-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/barpau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "barpau"
POKEMON.name = "Barpau"
POKEMON.model = "models/aeris/swsh/barpau.mdl"
POKEMON.description = "Ce Pokémon a peut-être un physique disgracieux, mais il est robuste et peut survivre dans très peu d’eau."
POKEMON.tall = 0.6
POKEMON.weight = 7.4
POKEMON.hp = 110
POKEMON.type = "water"
POKEMON.species = "Pokémon Poisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

