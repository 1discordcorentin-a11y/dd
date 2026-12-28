-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/craparoi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "craparoi"
POKEMON.name = "Craparoi"
POKEMON.model = "models/aeris/pokemon/craparoi/craparoi.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.3
POKEMON.weight = 79.0
POKEMON.hp = 135
POKEMON.type = "rock"
POKEMON.species = "Embuscade"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

