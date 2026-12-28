-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/exagide.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "exagide"
POKEMON.name = "Exagide"
POKEMON.model = "models/aeris/swsh/exagide.mdl"
POKEMON.description = "Ils ont fait le bonheur de générations de rois. Leurs pouvoirs psychiques leur permettent de contrôler hommes et Pokémon."
POKEMON.tall = 1.7
POKEMON.weight = 53.0
POKEMON.hp = 130
POKEMON.type = {"steel", "ghost"}
POKEMON.species = "Pokémon Noble Lame"
POKEMON.defenses = {
    ["ghost"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["fire"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fight"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

