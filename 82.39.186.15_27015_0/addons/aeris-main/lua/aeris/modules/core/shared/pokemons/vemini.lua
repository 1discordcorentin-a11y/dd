-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vemini.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vemini"
POKEMON.name = "Vémini"
POKEMON.model = "models/aeris/pokemon/vemini/vemini.mdl"
POKEMON.description = "Dans son monde, cette Ultra-Chimère est fort appréciée pour son naturel conciliant, qui fait d’elle un compagnon de voyage idéal."
POKEMON.tall = 0.6
POKEMON.weight = 1.8
POKEMON.hp = 134
POKEMON.type = "poison"
POKEMON.species = "Pokémon Vénépic"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

