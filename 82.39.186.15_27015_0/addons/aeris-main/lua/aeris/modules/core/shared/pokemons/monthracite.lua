-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/monthracite.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "monthracite"
POKEMON.name = "Monthracite"
POKEMON.model = "models/aeris/swsh/monthracite.mdl"
POKEMON.description = "Il est d’une nature paisible, mais si les humains tentent de piller ses mines, il enrage et brûle tout avec des flammes à 1 500 °C."
POKEMON.tall = 2.8
POKEMON.weight = 310.5
POKEMON.hp = 155
POKEMON.type = {"rock", "fire"}
POKEMON.species = "Pokémon Charbon"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

