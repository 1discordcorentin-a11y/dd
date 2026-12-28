-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/salameche.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "salameche"
POKEMON.name = "Salamèche"
POKEMON.model = "models/aeris/swsh/salameche.mdl"
POKEMON.description = "La flamme de sa queue symbolise sa vitalité. Elle est intense quand il est en bonne santé."
POKEMON.tall = 0.6
POKEMON.weight = 8.5
POKEMON.hp = 120
POKEMON.type = "fire"
POKEMON.species = "Pokémon Lézard"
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

