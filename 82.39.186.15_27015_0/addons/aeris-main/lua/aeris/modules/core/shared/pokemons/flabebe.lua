-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flabebe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flabebe"
POKEMON.name = "Flabébé"
POKEMON.model = "models/aeris/pokemon/flabebe/flabebe.mdl"
POKEMON.description = "Il confectionne la couronne qui orne sa tête en récoltant du pollen. Elle recèle de nombreuses propriétés curatives."
POKEMON.tall = 0.1
POKEMON.weight = 0.1
POKEMON.hp = 122
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Uniflore"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

