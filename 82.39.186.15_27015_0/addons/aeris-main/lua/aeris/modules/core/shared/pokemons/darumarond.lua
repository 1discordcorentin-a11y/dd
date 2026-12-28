-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/darumarond.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "darumarond"
POKEMON.name = "Darumarond"
POKEMON.model = "models/aeris/swsh/darumarond.mdl"
POKEMON.description = "Quand le feu brûle dans son corps, il est tout excité et court partout. Quand le feu s’apaise, il s’endort."
POKEMON.tall = 0.6
POKEMON.weight = 37.5
POKEMON.hp = 135
POKEMON.type = "fire"
POKEMON.species = "Pokémon Daruma"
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

