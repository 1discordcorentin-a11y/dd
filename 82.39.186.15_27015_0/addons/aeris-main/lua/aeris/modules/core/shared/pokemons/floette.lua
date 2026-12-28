-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/floette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "floette"
POKEMON.name = "Floette"
POKEMON.model = "models/aeris/pokemon/floette/floette.mdl"
POKEMON.description = "Il survole les champs de fleurs, et prend soin de celles qui sont sur le point de faner. Au combat, il fait appel à leur force cachée."
POKEMON.tall = 0.2
POKEMON.weight = 0.9
POKEMON.hp = 127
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

