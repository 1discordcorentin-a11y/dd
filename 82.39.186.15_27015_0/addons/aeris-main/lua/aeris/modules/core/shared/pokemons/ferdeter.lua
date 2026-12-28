-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ferdeter.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ferdeter"
POKEMON.name = "Ferdeter"
POKEMON.model = "models/aeris/pokemon/ferdeter/ferdeter.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.5
POKEMON.weight = 310.0
POKEMON.hp = 135
POKEMON.type = "steel"
POKEMON.species = "Ver de Terre"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

