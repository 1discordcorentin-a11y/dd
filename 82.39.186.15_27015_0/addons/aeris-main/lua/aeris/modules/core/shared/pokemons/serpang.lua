-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/serpang.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "serpang"
POKEMON.name = "Serpang"
POKEMON.model = "models/aeris/pokemon/serpang/serpang.mdl"
POKEMON.description = "Il vit loin sous la mer. Il appâte les proies crédules avec sa queue qui rappelle un petit poisson."
POKEMON.tall = 1.7
POKEMON.weight = 27.0
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Abysse"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

