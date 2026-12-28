-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/etourmi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "etourmi"
POKEMON.name = "Étourmi"
POKEMON.model = "models/aeris/pokemon/etourmi/etourmi.mdl"
POKEMON.description = "La faiblesse des Étourmi les force à vivre en groupe, mais ils se chamaillent souvent."
POKEMON.tall = 0.3
POKEMON.weight = 2.0
POKEMON.hp = 120
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Étourneau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

