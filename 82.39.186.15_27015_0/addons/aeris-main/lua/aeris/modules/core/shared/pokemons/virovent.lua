-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/virovent.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "virovent"
POKEMON.name = "Virovent"
POKEMON.model = "models/aeris/pokemon/virovent/virovent.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.6
POKEMON.weight = 0.6
POKEMON.hp = 120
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

