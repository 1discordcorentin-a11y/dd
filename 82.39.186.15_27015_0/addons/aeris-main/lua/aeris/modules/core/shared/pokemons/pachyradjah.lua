-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pachyradjah.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pachyradjah"
POKEMON.name = "Pachyradjah"
POKEMON.model = "models/aeris/swsh/pachyradjah.mdl"
POKEMON.description = "Sa peau verte résiste bien à l’eau. Il s’est installé dans la région il y a longtemps et a travaillé en coopération avec les Hommes."
POKEMON.tall = 3.0
POKEMON.weight = 650.0
POKEMON.hp = 161
POKEMON.type = "steel"
POKEMON.species = "Pokémon Pachycuivre"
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

