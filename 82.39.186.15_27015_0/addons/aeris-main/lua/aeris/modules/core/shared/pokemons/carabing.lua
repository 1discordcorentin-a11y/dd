-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carabing.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carabing"
POKEMON.name = "Carabing"
POKEMON.model = "models/aeris/swsh/carabing.mdl"
POKEMON.description = "Un Pokémon mystérieux qui évolue quand il reçoit un stimulus électrique en étant proche d’un Escargaume."
POKEMON.tall = 0.5
POKEMON.weight = 5.9
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Carabe"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

