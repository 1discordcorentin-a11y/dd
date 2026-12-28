-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pondralugon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pondralugon"
POKEMON.name = "Pondralugon"
POKEMON.model = "models/aeris/pokemon/pondralugon/pondralugon.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.0
POKEMON.weight = 60.0
POKEMON.hp = 145
POKEMON.type = {"steel", "dragon"}
POKEMON.species = "Alliage"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

