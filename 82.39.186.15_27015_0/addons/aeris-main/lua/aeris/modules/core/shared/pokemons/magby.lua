-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magby.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magby"
POKEMON.name = "Magby"
POKEMON.model = "models/aeris/pokemon/magby/magby.mdl"
POKEMON.description = "Son sang est chaud comme du magma et la température de son corps peut atteindre 600 °C."
POKEMON.tall = 0.7
POKEMON.weight = 21.4
POKEMON.hp = 122
POKEMON.type = "fire"
POKEMON.species = "Pokémon Charbon"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

