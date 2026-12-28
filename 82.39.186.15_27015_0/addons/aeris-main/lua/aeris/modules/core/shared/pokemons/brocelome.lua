-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brocelome.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brocelome"
POKEMON.name = "Brocélôme"
POKEMON.model = "models/aeris/swsh/brocelome.mdl"
POKEMON.description = "Ce Pokémon apparaît lorsqu’un esprit possède un arbre en décomposition. Il vit dans les forêts où les humains n’osent pas s’aventurer."
POKEMON.tall = 0.4
POKEMON.weight = 7.0
POKEMON.hp = 122
POKEMON.type = {"ghost", "plant"}
POKEMON.species = "Pokémon Souche"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

