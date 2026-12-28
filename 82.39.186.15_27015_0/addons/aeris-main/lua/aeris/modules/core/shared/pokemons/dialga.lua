-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dialga.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dialga"
POKEMON.name = "Dialga"
POKEMON.model = "models/aeris/pokemon/dialga/dialga.mdl"
POKEMON.description = "On dit que le temps s’écoule au rythme des battements de cœur de ce Pokémon légendaire de Sinnoh."
POKEMON.tall = 5.4
POKEMON.weight = 683.0
POKEMON.hp = 150
POKEMON.type = {"steel", "dragon"}
POKEMON.species = "Pokémon Temps"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

