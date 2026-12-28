-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/poltchageist.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "poltchageist"
POKEMON.name = "Poltchageist"
POKEMON.model = "models/aeris/pokemon/poltchageist/poltchageist.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.1
POKEMON.weight = 1.1
POKEMON.hp = 120
POKEMON.type = {"plant", "ghost"}
POKEMON.species = "Matcha"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

