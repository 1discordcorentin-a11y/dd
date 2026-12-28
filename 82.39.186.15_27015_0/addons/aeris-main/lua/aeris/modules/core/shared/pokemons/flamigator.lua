-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flamigator.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flamigator"
POKEMON.name = "Flâmigator"
POKEMON.model = "models/aeris/pokemon/flamigator/flamigator.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.6
POKEMON.weight = 326.5
POKEMON.hp = 152
POKEMON.type = {"fire", "ghost"}
POKEMON.species = "Chanteur"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

