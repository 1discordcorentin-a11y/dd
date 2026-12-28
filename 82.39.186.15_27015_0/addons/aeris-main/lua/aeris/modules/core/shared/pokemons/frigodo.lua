-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/frigodo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "frigodo"
POKEMON.name = "Frigodo"
POKEMON.model = "models/aeris/pokemon/frigodo/frigodo.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.5
POKEMON.weight = 17.0
POKEMON.hp = 132
POKEMON.type = {"dragon", "ice"}
POKEMON.species = "Glaçaileron"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["dragon"] = false,
    ["steel"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

