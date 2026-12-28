-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pomdramour.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pomdramour"
POKEMON.name = "Pomdramour"
POKEMON.model = "models/aeris/pokemon/pomdramour/pomdramour.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 9.7
POKEMON.hp = 140
POKEMON.type = {"plant", "dragon"}
POKEMON.species = "Sirop Pomme"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

