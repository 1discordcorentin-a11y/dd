-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chongjian.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chongjian"
POKEMON.name = "Chongjian"
POKEMON.model = "models/aeris/pokemon/chongjian/chongjian.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.5
POKEMON.weight = 74.2
POKEMON.hp = 142
POKEMON.type = {"dark", "plant"}
POKEMON.species = "Fléau"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

