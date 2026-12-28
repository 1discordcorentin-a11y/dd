-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/motorizard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "motorizard"
POKEMON.name = "Motorizard"
POKEMON.model = "models/aeris/pokemon/motorizard/motorizard.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.6
POKEMON.weight = 63.0
POKEMON.hp = 135
POKEMON.type = {"dragon", "neutral"}
POKEMON.species = "Monture"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fight"] = false,
    ["fairy"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

