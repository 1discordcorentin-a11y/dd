-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vaututrice.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vaututrice"
POKEMON.name = "Vaututrice"
POKEMON.model = "models/aeris/swsh/vaututrice.mdl"
POKEMON.description = "Il construit des nids en os. Il attrape les proies affaiblies avec ses serres et les transporte allègrement au nid."
POKEMON.tall = 1.2
POKEMON.weight = 39.5
POKEMON.hp = 155
POKEMON.type = {"dark", "air"}
POKEMON.species = "Pokémon Vostour"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

