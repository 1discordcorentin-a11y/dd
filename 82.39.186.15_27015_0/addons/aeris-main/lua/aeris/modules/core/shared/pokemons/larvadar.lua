-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/larvadar.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "larvadar"
POKEMON.name = "Larvadar"
POKEMON.model = "models/aeris/swsh/larvadar.mdl"
POKEMON.description = "Comme il passe tout son temps à recueillir des informations, son intelligence est très développée, mais sa force physique laisse à désirer."
POKEMON.tall = 0.4
POKEMON.weight = 8.0
POKEMON.hp = 112
POKEMON.type = "insect"
POKEMON.species = "Pokémon Larve"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

