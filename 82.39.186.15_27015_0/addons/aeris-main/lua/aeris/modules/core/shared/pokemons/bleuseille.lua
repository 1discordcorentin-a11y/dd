-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bleuseille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bleuseille"
POKEMON.name = "Bleuseille"
POKEMON.model = "models/aeris/swsh/bleuseille.mdl"
POKEMON.description = "Après avoir surmonté tant de rudes combats, il a appris à déterminer avec précision la puissance de ses adversaires."
POKEMON.tall = 0.8
POKEMON.weight = 16.0
POKEMON.hp = 134
POKEMON.type = "air"
POKEMON.species = "Pokémon Corbeau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

