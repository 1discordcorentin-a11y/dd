-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/virevorreur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "virevorreur"
POKEMON.name = "Virevorreur"
POKEMON.model = "models/aeris/pokemon/virevorreur/virevorreur.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 6.0
POKEMON.hp = 128
POKEMON.type = {"plant", "ghost"}
POKEMON.species = "Virevoltant"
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

