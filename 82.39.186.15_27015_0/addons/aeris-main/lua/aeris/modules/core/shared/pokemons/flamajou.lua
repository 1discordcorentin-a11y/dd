-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flamajou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flamajou"
POKEMON.name = "Flamajou"
POKEMON.model = "models/aeris/pokemon/flamajou/flamajou.mdl"
POKEMON.description = "Quand il s’énerve, la mèche sur sa tête chauffe à 300 °C. Il s’en sert pour griller des Baies et les manger."
POKEMON.tall = 0.6
POKEMON.weight = 11.0
POKEMON.hp = 125
POKEMON.type = "fire"
POKEMON.species = "Pokémon Brûlant"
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

