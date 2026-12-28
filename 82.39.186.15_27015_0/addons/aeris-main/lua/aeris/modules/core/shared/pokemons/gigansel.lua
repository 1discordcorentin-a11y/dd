-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gigansel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gigansel"
POKEMON.name = "Gigansel"
POKEMON.model = "models/aeris/pokemon/gigansel/gigansel.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.3
POKEMON.weight = 240.0
POKEMON.hp = 150
POKEMON.type = "rock"
POKEMON.species = "Halite"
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

