-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dogrino.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dogrino"
POKEMON.name = "Dogrino"
POKEMON.model = "models/aeris/pokemon/dogrino/dogrino.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.1
POKEMON.weight = 61.0
POKEMON.hp = 140
POKEMON.type = "dark"
POKEMON.species = "Parrain"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

