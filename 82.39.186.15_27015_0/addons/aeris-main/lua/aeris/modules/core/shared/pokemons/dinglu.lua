-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dinglu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dinglu"
POKEMON.name = "Dinglu"
POKEMON.model = "models/aeris/pokemon/dinglu/dinglu.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.7
POKEMON.weight = 699.7
POKEMON.hp = 178
POKEMON.type = {"dark", "ground"}
POKEMON.species = "Fléau"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["electrik"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

